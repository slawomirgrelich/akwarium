// Product catalogue and store helpers shared by the purchase verification
// callables and the server notification handlers.
import {
  createHash,
  verify as cryptoVerify,
  X509Certificate,
} from 'node:crypto';
import { HttpsError } from 'firebase-functions/v2/https';

export const PLAY_PACKAGE_NAME = 'com.slawek.grelich.akwarium';
export const PLAY_SUBSCRIPTION_IDS = new Set([
  'akwarysta_pro_monthly',
  'akwarysta_pro_yearly',
]);
export const PLAY_LIFETIME_PRODUCT_ID = 'akwarysta_pro_lifetime';
export const APP_STORE_BUNDLE_ID = 'com.slawek.grelich.akwarium';

// SHA-256 fingerprint of "Apple Root CA - G3", the root of every App Store JWS.
const APPLE_ROOT_CA_G3_SHA256 =
  '63:34:3A:BF:B8:9A:6A:03:EB:B5:7E:9B:3F:5F:A7:BE:7C:4F:5C:75:6F:30:17:B3:A8:C4:88:C3:65:3E:91:79';
// DER-encoded marker extensions Apple puts on App Store signing certificates.
// Without them any certificate issued under the same root would be accepted.
const APPLE_LEAF_OID = Buffer.from('060a2a864886f76364060b01', 'hex');
const APPLE_INTERMEDIATE_OID = Buffer.from('060a2a864886f76364060201', 'hex');

export type AppleSignedPayload = Record<string, unknown>;

export function subscriptionPlanFor(productId: string, basePlanId?: string | null): string {
  const value = `${basePlanId ?? ''} ${productId}`.toLowerCase();
  if (value.includes('year') || value.includes('annual') || value.includes('rocz')) {
    return 'yearly';
  }
  return 'monthly';
}

export function subscriptionStatusFor(state?: string | null): string {
  switch (state) {
    case 'SUBSCRIPTION_STATE_ACTIVE':
    case 'SUBSCRIPTION_STATE_IN_GRACE_PERIOD':
      return 'ACTIVE';
    case 'SUBSCRIPTION_STATE_CANCELED':
      return 'CANCELED';
    case 'SUBSCRIPTION_STATE_EXPIRED':
      return 'EXPIRED';
    case 'SUBSCRIPTION_STATE_PENDING':
    case 'SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED':
      return 'PENDING';
    case 'SUBSCRIPTION_STATE_PAUSED':
      return 'PAUSED';
    case 'SUBSCRIPTION_STATE_ON_HOLD':
      return 'ON_HOLD';
    default:
      return 'UNKNOWN';
  }
}

export function purchaseTokenHash(purchaseToken: string): string {
  return createHash('sha256').update(purchaseToken).digest('hex');
}

/** Verifies the x5c chain (pinned to Apple Root CA G3) and the ES256 signature. */
export function decodeAppleSignedPayload(jws: string): AppleSignedPayload {
  const parts = jws.split('.');
  if (parts.length !== 3) {
    throw new HttpsError('invalid-argument', 'Malformed App Store payload.');
  }
  let valid = false;
  try {
    const header = JSON.parse(Buffer.from(parts[0], 'base64url').toString('utf8'));
    const chain: unknown = header?.x5c;
    if (header?.alg === 'ES256' && Array.isArray(chain) && chain.length >= 3) {
      const certificates = chain.map(
        (entry) => new X509Certificate(Buffer.from(String(entry), 'base64')),
      );
      const [leaf, intermediate, root] = certificates;
      const now = Date.now();
      valid =
        root.fingerprint256 === APPLE_ROOT_CA_G3_SHA256 &&
        root.verify(root.publicKey) &&
        intermediate.verify(root.publicKey) &&
        intermediate.ca &&
        intermediate.raw.includes(APPLE_INTERMEDIATE_OID) &&
        leaf.verify(intermediate.publicKey) &&
        leaf.raw.includes(APPLE_LEAF_OID) &&
        certificates.every(
          (certificate) =>
            Date.parse(certificate.validFrom) <= now &&
            now <= Date.parse(certificate.validTo),
        ) &&
        cryptoVerify(
          'sha256',
          Buffer.from(`${parts[0]}.${parts[1]}`),
          { key: leaf.publicKey, dsaEncoding: 'ieee-p1363' },
          Buffer.from(parts[2], 'base64url'),
        );
    }
  } catch (error) {
    console.warn('App Store JWS verification failed', error);
    valid = false;
  }
  if (!valid) {
    throw new HttpsError(
      'permission-denied',
      'The App Store signature could not be verified.',
    );
  }
  return JSON.parse(Buffer.from(parts[1], 'base64url').toString('utf8'));
}

export function appleMillis(value: unknown): number | null {
  const millis = typeof value === 'number' ? value : Number(value);
  return Number.isFinite(millis) && millis > 0 ? millis : null;
}

/** Maps App Store status codes to the vocabulary used for Google Play. */
export function appStoreSubscriptionStatusFor(
  status: number,
  autoRenewEnabled: boolean,
): string {
  switch (status) {
    case 1:
      return autoRenewEnabled ? 'ACTIVE' : 'CANCELED';
    case 4:
      return 'ACTIVE';
    case 2:
      return 'EXPIRED';
    case 3:
      return 'ON_HOLD';
    case 5:
      return 'REVOKED';
    default:
      return 'UNKNOWN';
  }
}
