// Server-side subscription updates pushed by the stores: Google Play Real-time
// Developer Notifications (Pub/Sub) and App Store Server Notifications v2.
//
// Idempotency: every processed notification gets a document in
// `store_notification_events`, written in the same transaction as the
// entitlement change.
import {
  DocumentData,
  DocumentSnapshot,
  FieldValue,
  Firestore,
  Timestamp,
  Transaction,
} from 'firebase-admin/firestore';
import type { androidpublisher_v3 } from 'googleapis';
import {
  APP_STORE_BUNDLE_ID,
  AppleSignedPayload,
  appleMillis,
  appStoreSubscriptionStatusFor,
  PLAY_LIFETIME_PRODUCT_ID,
  PLAY_PACKAGE_NAME,
  PLAY_SUBSCRIPTION_IDS,
  purchaseTokenHash,
  subscriptionPlanFor,
  subscriptionStatusFor,
} from './store_common';

export const NOTIFICATION_EVENTS_COLLECTION = 'store_notification_events';
const EVENT_RETENTION_MS = 90 * 24 * 60 * 60 * 1000;
const TOLERANCE_MS = 60_000;
const PLAY_NOTIFICATION_REVOKED = 12;
const PLAY_VOIDED_SUBSCRIPTION = 1;
const PLAY_VOIDED_ONE_TIME = 2;
const PLAY_PARTIAL_REFUND = 2;
const PERMANENT_PLAY_STATUSES = new Set([400, 404, 410]);

export type NotificationOutcome =
  | 'processed'
  | 'duplicate'
  | 'stale'
  | 'test'
  | 'ignored'
  | 'unknown-purchase'
  | 'unknown-user'
  | 'invalid';

/** State of one store purchase as confirmed by the store. */
export interface PurchaseState {
  lifetime: boolean;
  active: boolean;
  /** Refunded or revoked: access ends now, not at the end of the period. */
  revoked: boolean;
  expiresMillis: number | null;
}

export type EntitlementDecision =
  | { kind: 'keep' }
  | { kind: 'grant'; proUntilMillis: number | null }
  | { kind: 'shorten'; proUntilMillis: number }
  | { kind: 'revoke'; proUntilMillis: number };

function millisOf(value: unknown): number | null {
  return value instanceof Timestamp ? value.toMillis() : null;
}

/**
 * Decides how a purchase change affects `users/{uid}`. PRO granted by another
 * source (lifetime, admin, referral days, trial, the other store or a newer
 * purchase) must survive the expiry of this one.
 */
export function decideEntitlement({
  user,
  state,
  isCurrentSource,
  recordedExpiryMillis,
  now,
}: {
  user: DocumentData;
  state: PurchaseState;
  /** The user's current entitlement was written by this purchase. */
  isCurrentSource: boolean;
  recordedExpiryMillis: number | null;
  now: number;
}): EntitlementDecision {
  const until = millisOf(user.proUntil ?? user.proExpiryDate);
  const hasLifetime = user.subscriptionPlan === 'lifetime' && user.isPro === true;

  if (state.lifetime) {
    if (state.active) {
      return hasLifetime ? { kind: 'keep' } : { kind: 'grant', proUntilMillis: null };
    }
    return hasLifetime && isCurrentSource
      ? { kind: 'revoke', proUntilMillis: now }
      : { kind: 'keep' };
  }

  const adminGrant = user.adminGrantedPro === true && user.isPro === true;
  if (hasLifetime || (adminGrant && until == null)) return { kind: 'keep' };
  const expires = state.expiresMillis;

  if (state.active && expires != null) {
    const entitled = user.isPro === true && (until == null || until > now);
    if (!isCurrentSource && entitled && (until == null || until >= expires)) {
      return { kind: 'keep' };
    }
    return { kind: 'grant', proUntilMillis: Math.max(until ?? 0, expires) };
  }

  if (!isCurrentSource) return { kind: 'keep' };
  const adminStillActive = adminGrant && until != null && until > now;
  if (adminStillActive) return { kind: 'keep' };
  // Time on top of the store period (referral reward, trial).
  const reference = state.revoked
    ? recordedExpiryMillis
    : Math.max(recordedExpiryMillis ?? 0, expires ?? 0) || null;
  const extra = until != null && reference != null ? until - reference : 0;

  if (state.revoked) {
    if (until != null && extra > TOLERANCE_MS) {
      const remaining = Math.min(until, now + extra);
      if (remaining > now) return { kind: 'shorten', proUntilMillis: remaining };
    }
    return { kind: 'revoke', proUntilMillis: Math.min(until ?? now, now) };
  }
  if (extra > TOLERANCE_MS && until != null && until > now) return { kind: 'keep' };
  const end = expires ?? now;
  return { kind: 'revoke', proUntilMillis: Math.min(until ?? end, end) };
}

interface PurchaseUpdate {
  source: 'play' | 'app_store';
  eventId: string;
  eventType: string;
  purchaseCollection: string;
  purchaseId: string;
  /** Used only when the purchase is not recorded yet. */
  fallbackUid: string | null;
  isStale?: (purchase: DocumentSnapshot) => boolean;
  isCurrentSource: (user: DocumentData) => boolean;
  state: (purchase: DocumentSnapshot) => PurchaseState;
  status: (state: PurchaseState) => string;
  plan: string;
  basePlanId: string | null;
  orderId: string;
  purchasedAtMillis: number | null;
  purchaseFields: DocumentData;
  userFields: DocumentData;
}

function writeEvent(
  db: Firestore,
  transaction: Transaction,
  update: Pick<PurchaseUpdate, 'eventId' | 'eventType' | 'source'>,
  outcome: NotificationOutcome,
  now: number,
): void {
  transaction.set(
    db.collection(NOTIFICATION_EVENTS_COLLECTION).doc(update.eventId),
    {
      source: update.source,
      type: update.eventType,
      outcome,
      processedAt: FieldValue.serverTimestamp(),
      expireAt: Timestamp.fromMillis(now + EVENT_RETENTION_MS),
    },
  );
}

async function isDuplicate(db: Firestore, eventId: string): Promise<boolean> {
  return (await db.collection(NOTIFICATION_EVENTS_COLLECTION).doc(eventId).get())
    .exists;
}

async function applyPurchaseUpdate(
  db: Firestore,
  update: PurchaseUpdate,
  now: number,
): Promise<NotificationOutcome> {
  return db.runTransaction(async (transaction) => {
    const eventRef = db
      .collection(NOTIFICATION_EVENTS_COLLECTION)
      .doc(update.eventId);
    const purchaseRef = db
      .collection(update.purchaseCollection)
      .doc(update.purchaseId);
    const [event, purchase] = await Promise.all([
      transaction.get(eventRef),
      transaction.get(purchaseRef),
    ]);
    if (event.exists) return 'duplicate';
    const uid: unknown = purchase.get('uid') ?? update.fallbackUid;
    // Not recorded as processed: the app verifies the purchase later.
    if (typeof uid !== 'string' || !uid) return 'unknown-purchase';
    const userRef = db.collection('users').doc(uid);
    const user = await transaction.get(userRef);
    const userData = user.data();
    // Never recreate the profile of a deleted account.
    if (!userData) {
      writeEvent(db, transaction, update, 'unknown-user', now);
      return 'unknown-user';
    }
    if (update.isStale?.(purchase)) {
      writeEvent(db, transaction, update, 'stale', now);
      return 'stale';
    }

    const state = update.state(purchase);
    const status = update.status(state);
    const recorded = Number(purchase.get('expiryTimeMillis'));
    const decision = decideEntitlement({
      user: userData,
      state,
      isCurrentSource: update.isCurrentSource(userData),
      recordedExpiryMillis: Number.isFinite(recorded) && recorded > 0
        ? recorded
        : null,
      now,
    });
    const purchasedAt = update.purchasedAtMillis != null
      ? Timestamp.fromMillis(update.purchasedAtMillis)
      : null;

    transaction.set(purchaseRef, {
      ...update.purchaseFields,
      uid,
      status,
      plan: update.plan,
      ...(update.orderId ? { orderId: update.orderId } : {}),
      ...(state.expiresMillis != null
        ? { expiryTimeMillis: state.expiresMillis }
        : {}),
      verifiedAt: purchase.get('verifiedAt') ?? FieldValue.serverTimestamp(),
      lastVerifiedAt: FieldValue.serverTimestamp(),
      purchasedAt:
        purchase.get('purchasedAt') ?? purchasedAt ?? FieldValue.serverTimestamp(),
      lastNotificationType: update.eventType,
    }, { merge: true });

    if (decision.kind === 'grant') {
      const isNewOrder = userData.orderId !== update.orderId;
      transaction.set(userRef, {
        ...update.userFields,
        isPro: true,
        subscriptionStatus: status,
        subscriptionPlan: update.plan,
        basePlanId: update.basePlanId ?? FieldValue.delete(),
        proUntil: decision.proUntilMillis == null
          ? FieldValue.delete()
          : Timestamp.fromMillis(decision.proUntilMillis),
        proExpiryDate: FieldValue.delete(),
        ...(update.orderId ? { orderId: update.orderId } : {}),
        purchasedAt: (isNewOrder ? null : userData.purchasedAt) ??
          purchasedAt ?? FieldValue.serverTimestamp(),
        lastVerifiedAt: FieldValue.serverTimestamp(),
        purchaseVerifiedAt: FieldValue.serverTimestamp(),
      }, { merge: true });
    } else if (decision.kind !== 'keep') {
      transaction.set(userRef, {
        ...(decision.kind === 'revoke'
          ? { isPro: false, subscriptionStatus: status }
          : {}),
        proUntil: Timestamp.fromMillis(decision.proUntilMillis),
        proExpiryDate: FieldValue.delete(),
        lastVerifiedAt: FieldValue.serverTimestamp(),
      }, { merge: true });
    }
    writeEvent(db, transaction, update, 'processed', now);
    console.info(`${update.source} notification applied.`, {
      eventId: update.eventId,
      type: update.eventType,
      status,
      entitlement: decision.kind,
    });
    return 'processed';
  });
}

/** An App Store transaction id never starts like a Google Play order id. */
function hasPlayOrder(user: DocumentData): boolean {
  return typeof user.orderId === 'string' && user.orderId.startsWith('GPA.');
}

// ---------------------------------------------------------------------------
// Google Play Real-time Developer Notifications
// ---------------------------------------------------------------------------

export interface PlayPublisher {
  getSubscription(
    token: string,
  ): Promise<androidpublisher_v3.Schema$SubscriptionPurchaseV2>;
  getProduct(
    productId: string,
    token: string,
  ): Promise<androidpublisher_v3.Schema$ProductPurchase>;
}

interface PlayNotification {
  packageName?: string;
  testNotification?: unknown;
  subscriptionNotification?: {
    notificationType?: number;
    purchaseToken?: string;
  };
  oneTimeProductNotification?: {
    notificationType?: number;
    purchaseToken?: string;
    sku?: string;
  };
  voidedPurchaseNotification?: {
    purchaseToken?: string;
    orderId?: string;
    productType?: number;
    refundType?: number;
  };
}

function playErrorStatus(error: unknown): number {
  const details = error as { code?: unknown; response?: { status?: unknown } };
  return Number(details?.response?.status ?? details?.code);
}

/** Error text without request details, which contain the purchase token. */
export function safeErrorSummary(error: unknown): string {
  const status = playErrorStatus(error);
  const name = error instanceof Error ? error.name : typeof error;
  return Number.isFinite(status) ? `${name} (status ${status})` : name;
}

/**
 * Returns normally for events that can never succeed (they are acknowledged)
 * and throws for transient failures so Pub/Sub delivers them again.
 */
export async function handlePlayNotification(
  { db, publisher, now = Date.now }: {
    db: Firestore;
    publisher: PlayPublisher;
    now?: () => number;
  },
  message: { messageId: string; data: string },
): Promise<NotificationOutcome> {
  const eventId = `play_${message.messageId}`;
  let notification: PlayNotification | null = null;
  try {
    notification = JSON.parse(
      Buffer.from(message.data, 'base64').toString('utf8'),
    );
  } catch {
    // Reported below together with other unusable bodies.
  }
  if (!notification || typeof notification !== 'object') {
    console.error('Play notification is not valid JSON.', { eventId });
    return 'invalid';
  }
  if (notification.packageName !== PLAY_PACKAGE_NAME) {
    console.warn('Play notification for another package.', { eventId });
    return 'ignored';
  }
  if (notification.testNotification) {
    console.info('Play test notification received.', { eventId });
    return 'test';
  }

  const subscription = notification.subscriptionNotification;
  const oneTime = notification.oneTimeProductNotification;
  const voided = notification.voidedPurchaseNotification;
  const token =
    (subscription ?? oneTime ?? voided)?.purchaseToken?.trim() ?? '';
  if (!token) {
    console.warn('Play notification without a purchase token.', { eventId });
    return 'ignored';
  }
  const lifetime = !!oneTime || voided?.productType === PLAY_VOIDED_ONE_TIME;
  if (
    (oneTime && oneTime.sku !== PLAY_LIFETIME_PRODUCT_ID) ||
    (voided &&
      (voided.refundType === PLAY_PARTIAL_REFUND ||
        (voided.productType !== PLAY_VOIDED_SUBSCRIPTION &&
          voided.productType !== PLAY_VOIDED_ONE_TIME)))
  ) {
    return 'ignored';
  }
  if (await isDuplicate(db, eventId)) return 'duplicate';

  const eventType = subscription
    ? `subscription_${subscription.notificationType}`
    : oneTime
      ? `one_time_${oneTime.notificationType}`
      : 'voided';
  const tokenHash = purchaseTokenHash(token);
  const base = {
    source: 'play' as const,
    eventId,
    eventType,
    purchaseCollection: 'play_purchases',
    purchaseId: tokenHash,
    isCurrentSource: (user: DocumentData) =>
      user.purchaseToken === token && (!user.orderId || hasPlayOrder(user)),
  };

  if (lifetime) {
    let product: androidpublisher_v3.Schema$ProductPurchase | null = null;
    try {
      product = await publisher.getProduct(PLAY_LIFETIME_PRODUCT_ID, token);
    } catch (error) {
      if (!PERMANENT_PLAY_STATUSES.has(playErrorStatus(error))) throw error;
      // A voided purchase may no longer be readable; it is still revoked.
      if (!voided) {
        console.error('Google Play rejected a one-time purchase lookup.', {
          eventId,
          error: safeErrorSummary(error),
        });
        return 'invalid';
      }
    }
    // Pending purchases grant and revoke nothing.
    if (!voided && product?.purchaseState === 2) return 'ignored';
    const revoked = !!voided || product?.purchaseState === 1;
    const purchaseMillis = Number(product?.purchaseTimeMillis);
    return applyPurchaseUpdate(db, {
      ...base,
      fallbackUid: product?.obfuscatedExternalAccountId ?? null,
      state: (purchase) => {
        const isRevoked = revoked || purchase.get('status') === 'REVOKED';
        return {
          lifetime: true,
          active: !isRevoked && product?.purchaseState === 0,
          revoked: isRevoked,
          expiresMillis: null,
        };
      },
      status: (state) => (state.revoked ? 'REVOKED' : 'active'),
      plan: 'lifetime',
      basePlanId: null,
      orderId: product?.orderId ?? voided?.orderId ?? '',
      purchasedAtMillis:
        Number.isFinite(purchaseMillis) && purchaseMillis > 0
          ? purchaseMillis
          : null,
      purchaseFields: {
        productId: PLAY_LIFETIME_PRODUCT_ID,
        packageName: PLAY_PACKAGE_NAME,
        purchaseType: 'one_time',
      },
      userFields: {
        purchaseToken: token,
        playProductId: PLAY_LIFETIME_PRODUCT_ID,
      },
    }, now());
  }

  let remote: androidpublisher_v3.Schema$SubscriptionPurchaseV2;
  try {
    remote = await publisher.getSubscription(token);
  } catch (error) {
    if (!PERMANENT_PLAY_STATUSES.has(playErrorStatus(error))) throw error;
    console.error('Google Play rejected a subscription lookup.', {
      eventId,
      type: eventType,
      error: safeErrorSummary(error),
    });
    return 'invalid';
  }
  const expiryOf = (item: androidpublisher_v3.Schema$SubscriptionPurchaseLineItem) =>
    Date.parse(item.expiryTime ?? '') || 0;
  const lineItem = (remote.lineItems ?? [])
    .filter((item) => PLAY_SUBSCRIPTION_IDS.has(item.productId ?? ''))
    .sort((first, second) => expiryOf(second) - expiryOf(first))[0];
  if (!lineItem?.productId) {
    console.warn('Play notification for an unknown product.', { eventId });
    return 'ignored';
  }
  const expiresMillis = expiryOf(lineItem) || null;
  const apiActive =
    (
      remote.subscriptionState === 'SUBSCRIPTION_STATE_ACTIVE' ||
      remote.subscriptionState === 'SUBSCRIPTION_STATE_IN_GRACE_PERIOD' ||
      remote.subscriptionState === 'SUBSCRIPTION_STATE_CANCELED'
    ) &&
    expiresMillis != null &&
    expiresMillis > now();
  const revoked =
    subscription?.notificationType === PLAY_NOTIFICATION_REVOKED ||
    (!!voided && !apiActive);

  // A new token (resubscribe, plan change) may not be verified by the app yet.
  let fallbackUid =
    remote.externalAccountIdentifiers?.obfuscatedExternalAccountId ?? null;
  if (remote.linkedPurchaseToken) {
    const linked = await db
      .collection('play_purchases')
      .doc(purchaseTokenHash(remote.linkedPurchaseToken))
      .get();
    fallbackUid = linked.get('uid') ?? fallbackUid;
  }
  const basePlanId = lineItem.offerDetails?.basePlanId ?? null;

  return applyPurchaseUpdate(db, {
    ...base,
    fallbackUid,
    state: (purchase) => {
      // Revocation is final for a token, whatever order events arrive in.
      const isRevoked = revoked || purchase.get('status') === 'REVOKED';
      return {
        lifetime: false,
        active: !isRevoked && apiActive,
        revoked: isRevoked,
        expiresMillis,
      };
    },
    status: (state) => state.revoked
      ? 'REVOKED'
      : subscriptionStatusFor(remote.subscriptionState),
    plan: subscriptionPlanFor(lineItem.productId, basePlanId),
    basePlanId,
    orderId: lineItem.latestSuccessfulOrderId ?? '',
    purchasedAtMillis: Date.parse(remote.startTime ?? '') || null,
    purchaseFields: {
      productId: lineItem.productId,
      packageName: PLAY_PACKAGE_NAME,
      basePlanId,
    },
    userFields: {
      purchaseToken: token,
      playProductId: lineItem.productId,
    },
  }, now());
}

// ---------------------------------------------------------------------------
// App Store Server Notifications v2
// ---------------------------------------------------------------------------

/**
 * `decode` must verify the JWS signature; it is the only authentication of
 * this public endpoint and its errors propagate to the caller.
 */
export async function handleAppStoreNotification(
  { db, decode, now = Date.now }: {
    db: Firestore;
    decode: (jws: string) => AppleSignedPayload;
    now?: () => number;
  },
  signedPayload: string,
): Promise<NotificationOutcome> {
  const payload = decode(signedPayload);
  const notificationType = String(payload.notificationType ?? '');
  const subtype = String(payload.subtype ?? '');
  const uuid = String(payload.notificationUUID ?? '');
  if (notificationType === 'TEST') {
    console.info('App Store test notification received.', { uuid });
    return 'test';
  }
  const data = payload.data as Record<string, unknown> | undefined;
  if (
    !/^[A-Za-z0-9-]{1,64}$/.test(uuid) ||
    typeof data?.signedTransactionInfo !== 'string' ||
    notificationType === 'CONSUMPTION_REQUEST'
  ) {
    console.info('App Store notification without a purchase change.', {
      uuid,
      type: notificationType,
    });
    return 'ignored';
  }
  const transaction = decode(data.signedTransactionInfo);
  if (
    data.bundleId !== APP_STORE_BUNDLE_ID ||
    transaction.bundleId !== APP_STORE_BUNDLE_ID
  ) {
    console.warn('App Store notification for another application.', { uuid });
    return 'ignored';
  }
  const renewal = typeof data.signedRenewalInfo === 'string'
    ? decode(data.signedRenewalInfo)
    : null;
  const productId = String(transaction.productId ?? '');
  const lifetime = productId === PLAY_LIFETIME_PRODUCT_ID;
  const transactionId = String(transaction.transactionId ?? '');
  const originalTransactionId = String(transaction.originalTransactionId ?? '');
  if (
    (!lifetime && !PLAY_SUBSCRIPTION_IDS.has(productId)) ||
    !/^\d{1,40}$/.test(originalTransactionId)
  ) {
    console.warn('App Store notification for an unknown product.', { uuid });
    return 'ignored';
  }

  const expiresMillis = appleMillis(transaction.expiresDate);
  const accessUntilMillis = lifetime
    ? null
    : Math.max(
      expiresMillis ?? 0,
      appleMillis(renewal?.gracePeriodExpiresDate) ?? 0,
    ) || null;
  const revoked =
    transaction.revocationDate != null ||
    notificationType === 'REVOKE' ||
    Number(data.status) === 5;
  const appleStatus = revoked
    ? 5
    : Number(data.status) ||
      (expiresMillis != null && expiresMillis > now() ? 1 : 2);
  const active = lifetime
    ? !revoked
    : (appleStatus === 1 || appleStatus === 4) &&
      !revoked &&
      accessUntilMillis != null &&
      accessUntilMillis > now();
  const signedDate = appleMillis(payload.signedDate) ?? 0;
  const environment = String(data.environment ?? '');

  if (await isDuplicate(db, `apple_${uuid}`)) return 'duplicate';
  return applyPurchaseUpdate(db, {
    source: 'app_store',
    eventId: `apple_${uuid}`,
    eventType: subtype ? `${notificationType}.${subtype}` : notificationType,
    purchaseCollection: 'app_store_purchases',
    purchaseId: originalTransactionId,
    // Only the verification callable may link a purchase to an account.
    fallbackUid: null,
    // Retries arrive late: skip anything older than what is already applied.
    isStale: (purchase) => {
      const lastSigned = Number(purchase.get('lastNotificationSignedDate') ?? 0);
      const recorded = Number(purchase.get('expiryTimeMillis') ?? 0);
      return signedDate < lastSigned || (
        !lifetime &&
        purchase.get('transactionId') !== transactionId &&
        (accessUntilMillis ?? 0) < recorded - TOLERANCE_MS
      );
    },
    isCurrentSource: (user) =>
      user.appStoreOriginalTransactionId === originalTransactionId &&
      !hasPlayOrder(user),
    state: () => ({
      lifetime,
      active,
      revoked,
      expiresMillis: accessUntilMillis,
    }),
    status: () => revoked
      ? 'REVOKED'
      : lifetime
        ? 'active'
        : appStoreSubscriptionStatusFor(
          appleStatus,
          renewal == null || Number(renewal.autoRenewStatus) === 1,
        ),
    plan: lifetime ? 'lifetime' : subscriptionPlanFor(productId),
    basePlanId: null,
    orderId: lifetime ? originalTransactionId : transactionId,
    purchasedAtMillis:
      appleMillis(transaction.originalPurchaseDate) ??
      appleMillis(transaction.purchaseDate),
    purchaseFields: {
      productId,
      bundleId: APP_STORE_BUNDLE_ID,
      environment,
      transactionId,
      originalTransactionId,
      lastNotificationSignedDate: signedDate,
      ...(lifetime ? { purchaseType: 'one_time' } : { appleStatus }),
    },
    userFields: {
      store: 'app_store',
      appStoreProductId: productId,
      appStoreOriginalTransactionId: originalTransactionId,
      appStoreEnvironment: environment,
    },
  }, now());
}
