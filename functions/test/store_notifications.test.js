const assert = require('node:assert/strict');
const test = require('node:test');
const { FieldValue, Timestamp } = require('firebase-admin/firestore');
const {
  handleAppStoreNotification,
  handlePlayNotification,
} = require('../lib/store_notifications');
const { purchaseTokenHash } = require('../lib/store_common');

const NOW = Date.parse('2027-01-10T12:00:00Z');
const DAY = 24 * 60 * 60 * 1000;
const at = (millis) => Timestamp.fromMillis(millis);
const TOKEN = 'token-1';
const PURCHASE = `play_purchases/${purchaseTokenHash(TOKEN)}`;

function fakeDb(documents = {}) {
  const store = new Map(Object.entries(documents));
  const snapshot = (data) => ({
    exists: data !== undefined,
    data: () => data && { ...data },
    get: (field) => data?.[field],
  });
  const set = (ref, values) => {
    const next = { ...store.get(ref.path) };
    for (const [key, value] of Object.entries(values)) {
      if (value instanceof FieldValue && value.isEqual(FieldValue.delete())) {
        delete next[key];
      } else {
        next[key] = value;
      }
    }
    store.set(ref.path, next);
  };
  return {
    store,
    collection: (name) => ({
      doc: (id) => {
        const path = `${name}/${id}`;
        return { path, get: async () => snapshot(store.get(path)) };
      },
    }),
    runTransaction: (body) => body({ get: (ref) => ref.get(), set }),
  };
}

function playDb(user = {}, expiry = NOW - 1000) {
  return fakeDb({
    'users/u1': {
      isPro: true,
      subscriptionPlan: 'yearly',
      subscriptionStatus: 'ACTIVE',
      purchaseToken: TOKEN,
      orderId: 'GPA.1',
      proUntil: at(expiry),
      ...user,
    },
    [PURCHASE]: { uid: 'u1', expiryTimeMillis: expiry, orderId: 'GPA.1' },
  });
}

function subscription(state, expiry, extra = {}) {
  return {
    subscriptionState: `SUBSCRIPTION_STATE_${state}`,
    lineItems: [{
      productId: 'akwarysta_pro_yearly',
      expiryTime: new Date(expiry).toISOString(),
      latestSuccessfulOrderId: 'GPA.1',
    }],
    ...extra,
  };
}

function play(db, remote, body, messageId = 'm1') {
  const publisher = {
    calls: 0,
    async getSubscription() {
      this.calls += 1;
      if (remote instanceof Error) throw remote;
      return remote;
    },
    async getProduct() {
      return remote;
    },
  };
  const data = Buffer.from(JSON.stringify({
    packageName: 'com.slawek.grelich.akwarium',
    ...body,
  })).toString('base64');
  return {
    publisher,
    outcome: handlePlayNotification(
      { db, publisher, now: () => NOW },
      { messageId, data },
    ),
  };
}

const rtdn = (notificationType) => ({
  subscriptionNotification: { notificationType, purchaseToken: TOKEN },
});

test('Play expiry downgrades once; redelivery is ignored', async () => {
  const db = playDb();
  const remote = subscription('EXPIRED', NOW - 1000);
  assert.equal(await play(db, remote, rtdn(13)).outcome, 'processed');
  assert.equal(db.store.get('users/u1').isPro, false);
  assert.equal(db.store.get('users/u1').subscriptionStatus, 'EXPIRED');

  const again = play(db, remote, rtdn(13));
  assert.equal(await again.outcome, 'duplicate');
  assert.equal(again.publisher.calls, 0);
});

test('Play renewal extends and cancellation keeps access', async () => {
  const db = playDb();
  await play(db, subscription('CANCELED', NOW + 30 * DAY), rtdn(3)).outcome;
  const user = db.store.get('users/u1');
  assert.equal(user.isPro, true);
  assert.equal(user.subscriptionStatus, 'CANCELED');
  assert.equal(user.proUntil.toMillis(), NOW + 30 * DAY);
});

test('Play expiry keeps PRO coming from another source', async () => {
  for (const other of [
    { proUntil: at(NOW + 20 * DAY) },
    { subscriptionPlan: 'lifetime', proUntil: undefined },
    { adminGrantedPro: true, proUntil: undefined },
    { purchaseToken: 'newer-token', proUntil: at(NOW + 300 * DAY) },
    { orderId: '2000000123', proUntil: at(NOW + 5 * DAY) },
  ]) {
    const db = playDb();
    Object.assign(db.store.get('users/u1'), other);
    await play(db, subscription('EXPIRED', NOW - 1000), rtdn(13)).outcome;
    assert.equal(db.store.get('users/u1').isPro, true);
    assert.equal(db.store.get('users/u1').subscriptionStatus, 'ACTIVE');
  }
});

test('Play refund ends access at once but keeps referral days', async () => {
  const voided = {
    voidedPurchaseNotification: {
      purchaseToken: TOKEN,
      productType: 1,
      refundType: 1,
    },
  };
  const db = playDb({}, NOW + 200 * DAY);
  await play(db, subscription('EXPIRED', NOW - 1000), voided).outcome;
  assert.equal(db.store.get('users/u1').isPro, false);
  assert.equal(db.store.get('users/u1').subscriptionStatus, 'REVOKED');
  assert.ok(db.store.get('users/u1').proUntil.toMillis() <= NOW);

  const rewarded = playDb({}, NOW + 200 * DAY);
  rewarded.store.get('users/u1').proUntil = at(NOW + 230 * DAY);
  await play(rewarded, subscription('EXPIRED', NOW - 1000), rtdn(12)).outcome;
  assert.equal(rewarded.store.get('users/u1').isPro, true);
  assert.equal(
    rewarded.store.get('users/u1').proUntil.toMillis(),
    NOW + 30 * DAY,
  );
});

test('Play new token is linked by the account id; deleted users stay deleted', async () => {
  const body = rtdn(4);
  const remote = subscription('ACTIVE', NOW + DAY, {
    externalAccountIdentifiers: { obfuscatedExternalAccountId: 'u2' },
  });
  const missing = fakeDb();
  assert.equal(await play(missing, remote, body).outcome, 'unknown-user');
  assert.equal(missing.store.has('users/u2'), false);
  assert.equal(missing.store.has(PURCHASE), false);

  const db = fakeDb({ 'users/u2': { isPro: false } });
  assert.equal(await play(db, remote, body).outcome, 'processed');
  assert.equal(db.store.get('users/u2').isPro, true);
  assert.equal(db.store.get(PURCHASE).uid, 'u2');
});

test('Play API outage is retried, an invalid token is not', async () => {
  const failure = (status) =>
    Object.assign(new Error('x'), { response: { status } });
  await assert.rejects(play(playDb(), failure(503), rtdn(2)).outcome);
  await assert.rejects(play(playDb(), failure(403), rtdn(2)).outcome);
  assert.equal(await play(playDb(), failure(410), rtdn(2)).outcome, 'invalid');
});

test('refunded lifetime purchase is revoked and not granted again', async () => {
  const db = playDb();
  Object.assign(db.store.get('users/u1'), {
    subscriptionPlan: 'lifetime',
    proUntil: undefined,
  });
  const product = { purchaseState: 0, orderId: 'GPA.1' };
  await play(db, product, {
    voidedPurchaseNotification: {
      purchaseToken: TOKEN,
      productType: 2,
      refundType: 1,
    },
  }).outcome;
  assert.equal(db.store.get('users/u1').isPro, false);

  await play(db, product, {
    oneTimeProductNotification: {
      notificationType: 1,
      purchaseToken: TOKEN,
      sku: 'akwarysta_pro_lifetime',
    },
  }, 'm2').outcome;
  assert.equal(db.store.get('users/u1').isPro, false);
});

function appleDb() {
  return fakeDb({
    'users/u1': {
      isPro: true,
      subscriptionPlan: 'monthly',
      appStoreOriginalTransactionId: '100',
      orderId: '102',
      proUntil: at(NOW + 20 * DAY),
    },
    'app_store_purchases/100': {
      uid: 'u1',
      transactionId: '102',
      expiryTimeMillis: NOW + 20 * DAY,
    },
  });
}

// The fake "JWS" is plain JSON: signature checks are injected.
function apple(db, uuid, type, transaction, signedDate = NOW) {
  return handleAppStoreNotification(
    { db, decode: JSON.parse, now: () => NOW },
    JSON.stringify({
      notificationType: type,
      notificationUUID: uuid,
      signedDate,
      data: {
        bundleId: 'com.slawek.grelich.akwarium',
        environment: 'Production',
        status: type === 'EXPIRED' ? 2 : 1,
        signedTransactionInfo: JSON.stringify({
          bundleId: 'com.slawek.grelich.akwarium',
          productId: 'akwarysta_pro_monthly',
          originalTransactionId: '100',
          ...transaction,
        }),
      },
    }),
  );
}

test('App Store ignores late notifications and applies refunds', async () => {
  const db = appleDb();
  const older = { transactionId: '101', expiresDate: NOW - 10 * DAY };
  assert.equal(await apple(db, 'a', 'EXPIRED', older), 'stale');
  assert.equal(db.store.get('users/u1').isPro, true);

  const current = { transactionId: '102', expiresDate: NOW + 20 * DAY };
  assert.equal(
    await apple(db, 'b', 'REFUND', { ...current, revocationDate: NOW }),
    'processed',
  );
  assert.equal(db.store.get('users/u1').isPro, false);
  assert.equal(db.store.get('users/u1').subscriptionStatus, 'REVOKED');
  assert.equal(await apple(db, 'b', 'REFUND', current), 'duplicate');

  // A renewal signed before the refund must not restore access.
  assert.equal(await apple(db, 'c', 'DID_RENEW', current, NOW - DAY), 'stale');
  assert.equal(db.store.get('users/u1').isPro, false);
});

test('App Store renewal extends access', async () => {
  const db = appleDb();
  await apple(db, 'r', 'DID_RENEW', {
    transactionId: '103',
    expiresDate: NOW + 50 * DAY,
  });
  assert.equal(db.store.get('users/u1').proUntil.toMillis(), NOW + 50 * DAY);
  assert.equal(db.store.get('users/u1').orderId, '103');
});
