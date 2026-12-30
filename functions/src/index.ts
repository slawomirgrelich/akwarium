import {
  createHash,
  randomBytes,
  sign as cryptoSign,
  verify as cryptoVerify,
  X509Certificate,
} from 'node:crypto';
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { FieldValue, getFirestore, Timestamp } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { defineSecret } from 'firebase-functions/params';
import { auth } from 'firebase-functions/v1';
import { google } from 'googleapis';

initializeApp();
const db = getFirestore();
const MAX_REFERRALS_PER_REWARD = 3;
const CODE_LENGTH = 8;
const REFERRAL_CODE_PATTERN = /^[A-Z0-9-]{6,20}$/;
const storage = getStorage();
const PLAY_PACKAGE_NAME = 'com.slawek.grelich.akwarium';
const PLAY_SUBSCRIPTION_IDS = new Set([
  'akwarysta_pro_monthly',
  'akwarysta_pro_yearly',
]);
const PLAY_LIFETIME_PRODUCT_ID = 'akwarysta_pro_lifetime';
const APP_STORE_BUNDLE_ID = 'com.slawek.grelich.akwarium';
const appStoreKeyId = defineSecret('APP_STORE_KEY_ID');
const appStoreIssuerId = defineSecret('APP_STORE_ISSUER_ID');
const appStorePrivateKey = defineSecret('APP_STORE_PRIVATE_KEY');
const geminiApiKey = defineSecret('GEMINI_API_KEY');
const GEMINI_MODEL =
  process.env.GEMINI_MODEL?.trim() || 'gemini-3.5-flash-lite';
const MAX_IMAGE_BASE64_LENGTH = 8_000_000;
const MAX_IMAGE_BYTES = 6_000_000;
const SUPPORTED_IMAGE_MIME_TYPES = new Set([
  'image/jpeg',
  'image/png',
  'image/webp',
  'image/gif',
]);

function subscriptionPlanFor(productId: string, basePlanId?: string | null): string {
  const value = `${basePlanId ?? ''} ${productId}`.toLowerCase();
  if (value.includes('year') || value.includes('annual') || value.includes('rocz')) {
    return 'yearly';
  }
  return 'monthly';
}

function subscriptionStatusFor(state?: string | null): string {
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

function requireAuth(request: Parameters<typeof onCall>[0] extends never ? never : any) {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Authentication required.');
  return request.auth.uid;
}

function detectedImageMimeType(image: Buffer): string | null {
  if (
    image.length >= 3 &&
    image[0] === 0xff &&
    image[1] === 0xd8 &&
    image[2] === 0xff
  ) {
    return 'image/jpeg';
  }
  const pngSignature = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
  if (
    image.length >= pngSignature.length &&
    pngSignature.every((value, index) => image[index] === value)
  ) {
    return 'image/png';
  }
  const prefix = image.toString('ascii', 0, 6);
  if (prefix === 'GIF87a' || prefix === 'GIF89a') return 'image/gif';
  if (
    image.length >= 12 &&
    image.toString('ascii', 0, 4) === 'RIFF' &&
    image.toString('ascii', 8, 12) === 'WEBP'
  ) {
    return 'image/webp';
  }
  return null;
}

function decodeImage(imageBase64: string, mimeType: string): Buffer {
  const normalized = imageBase64.replace(/\s/g, '');
  let image: Buffer;
  try {
    image = Buffer.from(normalized, 'base64');
  } catch (error) {
    throw new HttpsError('invalid-argument', 'The imageBase64 value is invalid.', error);
  }
  if (
    image.length === 0 ||
    image.length > MAX_IMAGE_BYTES ||
    image
      .toString('base64')
      .replace(/=+$/, '') !== normalized.replace(/=+$/, '')
  ) {
    throw new HttpsError('invalid-argument', 'The imageBase64 value is invalid.');
  }
  const detectedMimeType = detectedImageMimeType(image);
  if (!detectedMimeType) {
    throw new HttpsError(
      'invalid-argument',
      'The uploaded image format is not supported.',
    );
  }
  if (detectedMimeType !== mimeType) {
    throw new HttpsError(
      'invalid-argument',
      'The image content does not match mimeType.',
      { declaredMimeType: mimeType, detectedMimeType },
    );
  }
  return image;
}

function summarizeGeminiError(raw: string): string {
  try {
    const parsed = JSON.parse(raw) as {
      error?: { message?: unknown; status?: unknown };
    };
    const status = typeof parsed.error?.status === 'string'
      ? parsed.error.status
      : 'UNKNOWN';
    const message = typeof parsed.error?.message === 'string'
      ? parsed.error.message
      : raw;
    return `${status}: ${message}`.slice(0, 1000);
  } catch {
    return raw.slice(0, 1000);
  }
}

async function requireAdmin(request: Parameters<typeof onCall>[0] extends never ? never : any) {
  const adminId = requireAuth(request);
  const admin = await db.collection('users').doc(adminId).get();
  if (admin.get('isAdmin') !== true && admin.get('role') !== 'admin') {
    throw new HttpsError('permission-denied', 'Administrator access required.');
  }
  return adminId;
}

function requiredUserId(value: unknown): string {
  if (typeof value !== 'string' || value.trim().length === 0 || value.length > 256) {
    throw new HttpsError('invalid-argument', 'A valid userId is required.');
  }
  return value.trim();
}

async function deleteMatchingDocuments(
  collection: string,
  field: string,
  userId: string,
): Promise<number> {
  const snapshot = await db.collection(collection).where(field, '==', userId).get();
  await Promise.all(snapshot.docs.map((document) => document.ref.delete()));
  return snapshot.size;
}

function normalizeCode(value: unknown): string {
  return typeof value === 'string' ? value.trim().toUpperCase() : '';
}

function isValidReferralCode(code: string): boolean {
  return REFERRAL_CODE_PATTERN.test(code);
}

function makeCode(): string {
  return randomBytes(8).toString('hex').slice(0, CODE_LENGTH).toUpperCase();
}

function normalizeDeviceId(value: unknown): string {
  if (typeof value !== 'string') {
    throw new HttpsError('invalid-argument', 'A valid deviceId is required.');
  }
  const deviceId = value.trim();
  if (deviceId.length < 8 || deviceId.length > 512) {
    throw new HttpsError('invalid-argument', 'A valid deviceId is required.');
  }
  return deviceId;
}

function purchaseTokenHash(purchaseToken: string): string {
  return createHash('sha256').update(purchaseToken).digest('hex');
}

async function createUniqueCode(): Promise<string> {
  for (let attempt = 0; attempt < 5; attempt += 1) {
    const code = makeCode();
    const ref = db.collection('referral_codes').doc(code);
    if (!(await ref.get()).exists) return code;
  }
  throw new HttpsError('resource-exhausted', 'Could not allocate referral code.');
}

export const onAuthUserCreated = auth.user().onCreate(async (user) => {
  const uid = user.uid;
  const userRef = db.collection('users').doc(uid);
  const current = await userRef.get();
  if (current.exists && current.get('referralCode')) return;

  const code = await createUniqueCode();
  await db.runTransaction(async (transaction) => {
    const freshUser = await transaction.get(userRef);
    const freshUserData = freshUser.data();
    if (freshUserData?.referralCode) return;
    transaction.set(userRef, {
      uid,
      email: user.email ?? null,
      referralCode: code,
      successfulReferralsCount: 0,
      authProviders: user.providerData.map((provider) => provider.providerId),
      isPro: freshUserData?.isPro === true,
      subscriptionStatus: freshUserData?.subscriptionStatus ?? 'free',
      createdAt: freshUserData?.createdAt ?? FieldValue.serverTimestamp(),
      lastActiveAt: freshUserData?.lastActiveAt ?? FieldValue.serverTimestamp(),
    }, { merge: true });
    transaction.create(db.collection('referral_codes').doc(code), {
      ownerId: uid,
      createdAt: FieldValue.serverTimestamp(),
    });

  });
});

const FREE_SCAN_PERIOD_DAYS = 7;
const FREE_SCANS_PER_PERIOD = 1;
const FREE_SCAN_PERIOD_MS = FREE_SCAN_PERIOD_DAYS * 24 * 60 * 60 * 1000;
const SCAN_RESERVATION_MS = 3 * 60 * 1000;
const PLANT_SCAN_GOALS = new Set(['identify', 'diagnose', 'both']);

type AiScanMode = 'species' | 'diagnosis' | 'plant';
type PlantScanGoal = 'identify' | 'diagnose' | 'both';

interface ScanQuota {
  plan: 'free' | 'pro';
  limit: number;
  remaining: number;
  periodDays: number;
  renewsAt: number | null;
}

/**
 * Global PRO promotion from `app_config/promo`. It only unlocks PRO limits for
 * its duration and never touches user documents or Google Play entitlements.
 */
async function isGlobalPromoActive(now = Date.now()): Promise<boolean> {
  try {
    const snapshot = await db.collection('app_config').doc('promo').get();
    if (snapshot.get('enabled') !== true) return false;
    const start = snapshot.get('startDate');
    const end = snapshot.get('endDate');
    if (!(start instanceof Timestamp) || !(end instanceof Timestamp)) {
      return false;
    }
    return start.toMillis() <= now && now <= end.toMillis();
  } catch {
    console.warn('Global promo lookup failed; treating promo as inactive.');
    return false;
  }
}

function hasActivePro(userData: FirebaseFirestore.DocumentData | undefined): boolean {
  const proUntil =
    (userData?.proUntil as Timestamp | undefined) ??
    (userData?.proExpiryDate as Timestamp | undefined);
  return userData?.isPro === true &&
    (!proUntil || proUntil.toDate() > new Date());
}

interface FreeQuotaStore {
  collection: string;
  lastUsedField: string;
  label: string;
  usedMessage: string;
  busyMessage: string;
}

const SCAN_QUOTA_STORE: FreeQuotaStore = {
  collection: 'ai_scan_quota',
  lastUsedField: 'lastScanAt',
  label: 'analyzeAquariumImage',
  usedMessage: 'The weekly Free scan has already been used.',
  busyMessage: 'Another Free scan is already in progress.',
};

const ADVISOR_QUOTA_STORE: FreeQuotaStore = {
  collection: 'ai_water_advisor_quota',
  lastUsedField: 'lastAnalysisAt',
  label: 'analyzeWaterParameters',
  usedMessage: 'The weekly Free water analysis has already been used.',
  busyMessage: 'Another Free water analysis is already in progress.',
};

/**
 * Reserves the single weekly Free use. The reservation is committed only
 * after a valid model answer, so network/model failures never consume it.
 * Quota documents live outside `users/` because clients may write there.
 */
async function reserveFreeQuota(store: FreeQuotaStore, uid: string): Promise<void> {
  const ref = db.collection(store.collection).doc(uid);
  await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    const now = Date.now();
    const lastUsedAt = (snapshot.get(store.lastUsedField) as Timestamp | undefined)
      ?.toMillis();
    const reservedUntil = (snapshot.get('reservedUntil') as Timestamp | undefined)
      ?.toMillis();
    if (lastUsedAt != null && now - lastUsedAt < FREE_SCAN_PERIOD_MS) {
      throw new HttpsError(
        'permission-denied',
        store.usedMessage,
        { reason: 'free-quota', renewsAt: lastUsedAt + FREE_SCAN_PERIOD_MS },
      );
    }
    if (reservedUntil != null && reservedUntil > now) {
      throw new HttpsError(
        'permission-denied',
        store.busyMessage,
        { reason: 'free-quota-busy' },
      );
    }
    transaction.set(ref, {
      reservedUntil: Timestamp.fromMillis(now + SCAN_RESERVATION_MS),
    }, { merge: true });
  });
}

async function commitFreeQuota(store: FreeQuotaStore, uid: string): Promise<number> {
  const now = Date.now();
  await db.collection(store.collection).doc(uid).set({
    [store.lastUsedField]: Timestamp.fromMillis(now),
    reservedUntil: FieldValue.delete(),
  }, { merge: true });
  return now + FREE_SCAN_PERIOD_MS;
}

async function releaseFreeQuota(store: FreeQuotaStore, uid: string): Promise<void> {
  try {
    await db.collection(store.collection).doc(uid).set({
      reservedUntil: FieldValue.delete(),
    }, { merge: true });
  } catch (_) {
    console.warn(`${store.label}: could not release quota reservation.`);
  }
}

function reserveFreeScan(uid: string): Promise<void> {
  return reserveFreeQuota(SCAN_QUOTA_STORE, uid);
}

function commitFreeScan(uid: string): Promise<number> {
  return commitFreeQuota(SCAN_QUOTA_STORE, uid);
}

function releaseFreeScan(uid: string): Promise<void> {
  return releaseFreeQuota(SCAN_QUOTA_STORE, uid);
}

/**
 * Closed list of partner offer categories, identical to `kPartnerOfferTags`
 * in lib/models/partner_offer.dart. Gemini only ever returns these tags;
 * shops, brands and URLs come exclusively from the admin-managed
 * `partner_offers` collection.
 */
const PARTNER_OFFER_TAGS = [
  'root_tabs',
  'micro_fertilizer',
  'macro_fertilizer',
  'water_tests',
  'algae_control',
  'co2_accessories',
  'bacteria_starter',
  'water_conditioner',
] as const;
const PARTNER_OFFER_TAG_SET: ReadonlySet<string> = new Set(PARTNER_OFFER_TAGS);
const MAX_RECOMMENDED_TAGS = 2;

/** Keeps at most 2 unique tags from [PARTNER_OFFER_TAGS]; drops the rest. */
function sanitizeRecommendedTags(raw: unknown): string[] {
  if (!Array.isArray(raw)) return [];
  const tags: string[] = [];
  for (const item of raw) {
    if (typeof item !== 'string') continue;
    const tag = item.trim().toLowerCase();
    if (!PARTNER_OFFER_TAG_SET.has(tag) || tags.includes(tag)) continue;
    tags.push(tag);
    if (tags.length >= MAX_RECOMMENDED_TAGS) break;
  }
  return tags;
}

const RECOMMENDED_TAGS_INSTRUCTION =
  'W "recommendedTags" podaj maks. 2 tagi WYŁĄCZNIE z listy: ' +
  `${PARTNER_OFFER_TAGS.join(', ')} – tylko gdy zakup preparatu, testu lub ` +
  'akcesorium realnie pomoże. Jeśli wystarczy podmiana wody, korekta ' +
  'światła albo dawkowania, zwróć pustą tablicę []. Nigdy nie podawaj nazw ' +
  'sklepów, marek ani linków.';

function plantScanPrompt(goal: PlantScanGoal, languageCode: string): string {
  const language = languageCode.startsWith('pl') ? 'polsku' : 'angielsku';
  const identification =
    '"identification":{"commonName":"...","latinName":"...","confidence":0,' +
    '"alternatives":[{"commonName":"...","latinName":"...","confidence":0}]}';
  const diagnosis =
    '"diagnosis":{"condition":"healthy|minor|attention|unknown","summary":"...",' +
    '"issues":[{"type":"deficiency|algae|leaf_loss|pest|other","name":"...",' +
    '"confidence":0,"details":"..."}],"actions":["..."],"recommendedTags":[]}';
  const sections = goal === 'identify'
    ? identification
    : goal === 'diagnose'
      ? diagnosis
      : `${identification},${diagnosis}`;
  const subject =
    'Analizuj główny obiekt na pierwszym planie zdjęcia: rybę akwariową, ' +
    'bezkręgowca (np. krewetkę, ślimaka) albo roślinę akwariową.';
  const identifyTask =
    'Rozpoznaj gatunek głównego obiektu na pierwszym planie (maks. 3 alternatywy).';
  const diagnoseTask =
    'Oceń kondycję głównego obiektu. Dla ryb i bezkręgowców: objawy chorób, ' +
    'pasożyty, uszkodzenia płetw lub łusek, stres, oznaki problemów z ' +
    'parametrami wody. Dla roślin: niedobory, glony, gubienie liści, szkodniki.';
  const issueTypes =
    'W "issues" używaj wyłącznie podanych typów: dla roślin deficiency, algae, ' +
    'leaf_loss, pest lub other; dla ryb i bezkręgowców "pest" (pasożyty) albo ' +
    '"other" (choroby, uszkodzenia płetw lub łusek, stres, problemy z wodą).';
  const task = goal === 'identify'
    ? identifyTask
    : goal === 'diagnose'
      ? `${diagnoseTask} Nie identyfikuj gatunku. ${issueTypes} ` +
        RECOMMENDED_TAGS_INSTRUCTION
      : `${identifyTask} ORAZ oddzielnie, w osobnej sekcji: ${diagnoseTask} ` +
        `${issueTypes} ${RECOMMENDED_TAGS_INSTRUCTION}`;
  return 'Jesteś ostrożnym ekspertem akwarystycznym (ryby, bezkręgowce i rośliny akwariowe). ' +
    `${subject} ${task} Odpowiadaj po ${language}. Pewność podawaj w skali 0-100. ` +
    'Jeśli nie masz pewności, obniż confidence zamiast zgadywać. ' +
    'W "subjectType" podaj rodzaj głównego obiektu: plant (roślina), fish (ryba), ' +
    'invertebrate (bezkręgowiec) albo unknown. ' +
    `Zwróć WYŁĄCZNIE poprawny JSON: {"subjectType":"plant|fish|invertebrate|unknown",${sections}}.`;
}

function legacyPrompt(mode: AiScanMode, languageCode: string): string {
  return mode === 'species'
    ? 'Przeanalizuj zdjęcie akwarystyczne. Zwróć WYŁĄCZNIE poprawny JSON: {"namePl":"...","nameLatin":"...","category":"...","description":"...","phRange":"...","tempRange":"...","difficulty":"...","minTankVolume":50}.'
    : `Jesteś ostrożnym diagnostą akwarystycznym. Odpowiadaj po ${
        languageCode.startsWith('pl') ? 'polsku' : 'angielsku'
      }. Zwróć WYŁĄCZNIE JSON: {"problemName":"...","category":"fish_disease|plant_issue|algae|other","confidence":0,"summary":"...","actions":["..."]}.`;
}

/**
 * Puts sanitized `recommendedTags` inside `diagnosis` (older app versions
 * ignore unknown keys there). Defaults to `[]` when the model omits them.
 */
function attachRecommendedTags(result: unknown): void {
  if (!result || typeof result !== 'object' || Array.isArray(result)) return;
  const record = result as Record<string, unknown>;
  const rootTags = record.recommendedTags;
  delete record.recommendedTags;
  const diagnosis = record.diagnosis;
  if (!diagnosis || typeof diagnosis !== 'object' || Array.isArray(diagnosis)) {
    return;
  }
  const diagnosisRecord = diagnosis as Record<string, unknown>;
  diagnosisRecord.recommendedTags = sanitizeRecommendedTags(
    diagnosisRecord.recommendedTags ?? rootTags,
  );
}

function isUsablePlantResult(value: unknown, goal: PlantScanGoal): boolean {
  if (!value || typeof value !== 'object') return false;
  const record = value as Record<string, unknown>;
  const hasIdentification = !!record.identification &&
    typeof record.identification === 'object';
  const hasDiagnosis = !!record.diagnosis && typeof record.diagnosis === 'object';
  if (goal === 'identify') return hasIdentification;
  if (goal === 'diagnose') return hasDiagnosis;
  return hasIdentification || hasDiagnosis;
}

const GEMINI_FALLBACK_MODEL =
  process.env.GEMINI_FALLBACK_MODEL?.trim() || 'gemini-3.8-flash';
const GEMINI_TIMEOUT_MS = 35_000;
const RETRYABLE_GEMINI_STATUSES = new Set([408, 429, 500, 502, 503, 504]);

interface GeminiImageInput {
  mimeType: string;
  data: Buffer;
}

interface GeminiCallOptions {
  /** Optional inline image; text-only prompts omit it. */
  image?: GeminiImageInput;
  /** Function name used as the log prefix. */
  logLabel: string;
  /** Request kind for logs (never user data). */
  mode: string;
}

function callGemini(
  apiKey: string,
  prompt: string,
  mimeType: string,
  image: Buffer,
  mode: AiScanMode,
): Promise<unknown> {
  return callGeminiJson(apiKey, prompt, {
    image: { mimeType, data: image },
    logLabel: 'analyzeAquariumImage',
    mode,
  });
}

/**
 * Calls Gemini (primary model, then fallback on network errors and
 * retryable statuses) and returns the parsed JSON answer. Thought parts are
 * dropped; logs contain model, status and sizes only.
 */
async function callGeminiJson(
  apiKey: string,
  prompt: string,
  options: GeminiCallOptions,
): Promise<unknown> {
  const { image, logLabel, mode } = options;
  const parts: Array<Record<string, unknown>> = [{ text: prompt }];
  if (image) {
    parts.push({
      inline_data: {
        mime_type: image.mimeType,
        data: image.data.toString('base64'),
      },
    });
  }
  const modelsToTry = Array.from(
    new Set([GEMINI_MODEL, GEMINI_FALLBACK_MODEL].filter(Boolean)),
  );

  let response: Response | null = null;
  let usedModel = GEMINI_MODEL;

  for (let i = 0; i < modelsToTry.length; i += 1) {
    const model = modelsToTry[i];
    const isLastModel = i === modelsToTry.length - 1;
    usedModel = model;
    response = null;

    try {
      response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`,
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          signal: AbortSignal.timeout(GEMINI_TIMEOUT_MS),
          body: JSON.stringify({
            contents: [{ parts }],
            generationConfig: {
              response_mime_type: 'application/json',
              thinkingConfig: {
                thinkingLevel: 'LOW',
              },
            },
          }),
        },
      );
    } catch (error) {
      const errorType = error instanceof Error ? error.name : typeof error;
      if (!isLastModel) {
        console.warn(`${logLabel}: Gemini request failed; falling back.`, {
          model,
          fallbackModel: modelsToTry[i + 1],
          errorType,
        });
        continue;
      }
      // Only the error class is logged: messages may echo request details.
      console.error(`${logLabel}: Gemini network request failed.`, {
        model,
        errorType,
      });
      throw new HttpsError(
        'unavailable',
        'Could not connect to Gemini.',
        { model },
      );
    }

    if (RETRYABLE_GEMINI_STATUSES.has(response.status) && !isLastModel) {
      await response.body?.cancel().catch(() => undefined);
      console.warn(`${logLabel}: Gemini overloaded; falling back.`, {
        model,
        fallbackModel: modelsToTry[i + 1],
        status: response.status,
      });
      continue;
    }

    break;
  }

  if (!response) {
    throw new HttpsError(
      'unavailable',
      'Gemini did not return a response.',
      { model: usedModel },
    );
  }

  if (!response.ok) {
    const details = await response.text();
    const providerError = summarizeGeminiError(details);
    console.error(`${logLabel}: Gemini request rejected.`, {
      model: usedModel,
      status: response.status,
      providerError,
    });
    throw new HttpsError(
      response.status === 429 || response.status === 503
        ? 'resource-exhausted'
        : response.status === 404
          ? 'failed-precondition'
          : response.status === 400
            ? 'invalid-argument'
            : response.status === 401 || response.status === 403
              ? 'failed-precondition'
              : response.status >= 500
                ? 'unavailable'
                : 'internal',
      `Gemini request failed with status ${response.status}.`,
      {
        model: usedModel,
        providerStatus: response.status,
        providerError,
      },
    );
  }

  const payload = await response.json() as {
    candidates?: Array<{
      content?: { parts?: Array<{ text?: string; thought?: boolean }> };
    }>;
  };
  const text = payload.candidates?.[0]?.content?.parts
    ?.filter((part) => !part.thought && typeof part.text === 'string')
    .map((part) => part.text)
    .join('')
    .trim();

  if (!text) {
    console.error(`${logLabel}: Gemini returned an empty response.`, {
      model: usedModel,
      mode,
    });
    throw new HttpsError('internal', 'Gemini returned an empty response.');
  }

  try {
    const parsed = JSON.parse(text.replace(/```(?:json)?|```/g, '').trim());
    console.info(`${logLabel}: Gemini request succeeded.`, {
      model: usedModel,
      mode,
    });
    return parsed;
  } catch (_) {
    console.error(`${logLabel}: Gemini returned invalid JSON.`, {
      model: usedModel,
      mode,
      responseLength: text.length,
    });
    throw new HttpsError(
      'internal',
      'Gemini returned an invalid JSON response.',
      { model: usedModel },
    );
  }
}


export const analyzeAquariumImage = onCall({
  region: 'us-central1',
  secrets: [geminiApiKey],
  timeoutSeconds: 120,
  memory: '512MiB',
}, async (request) => {
  const uid = requireAuth(request);
  const imageBase64 =
    typeof request.data?.imageBase64 === 'string'
      ? request.data.imageBase64.trim()
      : '';
  const mimeType =
    typeof request.data?.mimeType === 'string'
      ? request.data.mimeType.trim()
      : 'image/jpeg';
  const languageCode =
    typeof request.data?.languageCode === 'string'
      ? request.data.languageCode.trim()
      : 'pl';
  const mode: AiScanMode = request.data?.mode === 'species'
    ? 'species'
    : request.data?.mode === 'plant'
      ? 'plant'
      : 'diagnosis';
  const goal: PlantScanGoal = PLANT_SCAN_GOALS.has(request.data?.goal)
    ? request.data.goal as PlantScanGoal
    : 'both';
  if (!imageBase64 || imageBase64.length > MAX_IMAGE_BASE64_LENGTH) {
    throw new HttpsError('invalid-argument', 'A valid imageBase64 is required.');
  }
  if (!SUPPORTED_IMAGE_MIME_TYPES.has(mimeType)) {
    throw new HttpsError('invalid-argument', 'Unsupported image MIME type.');
  }
  const decodedImage = decodeImage(imageBase64, mimeType);

  const apiKey = geminiApiKey.value().trim();
  if (!apiKey) {
    console.error('analyzeAquariumImage: GEMINI_API_KEY secret is missing.', {
      model: GEMINI_MODEL,
    });
    throw new HttpsError(
      'failed-precondition',
      'Gemini API is not configured.',
      { model: GEMINI_MODEL, secret: 'GEMINI_API_KEY' },
    );
  }

  const user = await db.collection('users').doc(uid).get();
  const isPro = hasActivePro(user.data()) || await isGlobalPromoActive();
  if (!isPro) await reserveFreeScan(uid);

  console.info('analyzeAquariumImage: Gemini request started.', {
    mode,
    goal: mode === 'plant' ? goal : undefined,
    plan: isPro ? 'pro' : 'free',
    model: GEMINI_MODEL,
    mimeType,
    imageBytes: decodedImage.length,
  });
  let result: unknown;
  try {
    result = await callGemini(
      apiKey,
      mode === 'plant'
        ? plantScanPrompt(goal, languageCode)
        : legacyPrompt(mode, languageCode),
      mimeType,
      decodedImage,
      mode,
    );
    if (mode === 'plant' && !isUsablePlantResult(result, goal)) {
      console.error('analyzeAquariumImage: plant result is missing sections.', {
        model: GEMINI_MODEL,
        goal,
      });
      throw new HttpsError(
        'internal',
        'Gemini returned an incomplete plant scan.',
        { model: GEMINI_MODEL },
      );
    }
  } catch (error) {
    if (!isPro) await releaseFreeScan(uid);
    throw error;
  }

  if (mode === 'plant') attachRecommendedTags(result);
  const renewsAt = isPro ? null : await commitFreeScan(uid);
  if (mode !== 'plant') return result;
  const quota: ScanQuota = {
    plan: isPro ? 'pro' : 'free',
    limit: isPro ? -1 : FREE_SCANS_PER_PERIOD,
    remaining: isPro ? -1 : 0,
    periodDays: FREE_SCAN_PERIOD_DAYS,
    renewsAt,
  };
  return { goal, result, quota };
});

const MAX_ADVISOR_MEASUREMENTS = 6;
const PRO_ADVISOR_DAILY_LIMIT = 20;
const ADVISOR_MEASUREMENT_FIELDS = [
  'ph', 'kh', 'gh', 'no2', 'no3', 'po4', 'nh3', 'temperature', 'fe', 'k',
  'mg', 'co2', 'tds', 'chlorine',
] as const;
const ADVISOR_STATUSES = new Set(['optimal', 'attention', 'critical']);
const ADVISOR_FINDING_STATUSES = new Set(['ok', 'warn', 'danger']);
const MAX_ADVISOR_DATE_MS = 8.64e15;

type AdvisorMeasurement = Record<string, number | string>;

interface AdvisorTank {
  tankName?: string;
  volumeLiters?: number;
  tankType?: string;
  hasCo2?: boolean;
  hasPlants?: boolean;
}

interface AdvisorFinding {
  label: string;
  status: string;
  details: string;
}

interface AdvisorResult {
  status: string;
  headline: string;
  summary: string;
  keyFindings: AdvisorFinding[];
  actions: string[];
  recommendedTags: string[];
}

function invalidAdvisorInput(message: string): HttpsError {
  return new HttpsError('invalid-argument', message);
}

function optionalAdvisorText(value: unknown, field: string, max: number): string | undefined {
  if (value == null) return undefined;
  if (typeof value !== 'string' || value.length > max) {
    throw invalidAdvisorInput(`${field} must be a string up to ${max} characters.`);
  }
  const trimmed = value.trim();
  return trimmed || undefined;
}

function optionalAdvisorBool(value: unknown, field: string): boolean | undefined {
  if (value == null) return undefined;
  if (typeof value !== 'boolean') {
    throw invalidAdvisorInput(`${field} must be a boolean.`);
  }
  return value;
}

function parseAdvisorTank(data: Record<string, unknown>): AdvisorTank {
  const tank: AdvisorTank = {
    tankName: optionalAdvisorText(data.tankName, 'tankName', 80),
    tankType: optionalAdvisorText(data.tankType, 'tankType', 40),
    hasCo2: optionalAdvisorBool(data.hasCo2, 'hasCo2'),
    hasPlants: optionalAdvisorBool(data.hasPlants, 'hasPlants'),
  };
  const volume = data.volumeLiters;
  if (volume != null) {
    if (typeof volume !== 'number' || !Number.isFinite(volume) ||
      volume <= 0 || volume > 100_000) {
      throw invalidAdvisorInput('volumeLiters must be a positive number.');
    }
    tank.volumeLiters = Math.round(volume * 10) / 10;
  }
  return tank;
}

function advisorMeasuredAt(value: unknown): string | undefined {
  if (value == null) return undefined;
  let millis: number;
  if (typeof value === 'number') {
    millis = value;
  } else if (typeof value === 'string' && value.length <= 40) {
    millis = Date.parse(value);
  } else {
    throw invalidAdvisorInput('measuredAt must be an ISO date or epoch millis.');
  }
  if (!Number.isFinite(millis) || Math.abs(millis) > MAX_ADVISOR_DATE_MS) {
    throw invalidAdvisorInput('measuredAt is not a valid date.');
  }
  return new Date(millis).toISOString();
}

/** Validates 1–6 measurements; unknown keys are dropped, not forwarded. */
function parseAdvisorMeasurements(raw: unknown): AdvisorMeasurement[] {
  if (!Array.isArray(raw) || raw.length === 0) {
    throw invalidAdvisorInput('At least one measurement is required.');
  }
  if (raw.length > MAX_ADVISOR_MEASUREMENTS) {
    throw invalidAdvisorInput(
      `At most ${MAX_ADVISOR_MEASUREMENTS} measurements are allowed.`,
    );
  }
  const measurements = raw.map((item) => {
    if (!item || typeof item !== 'object' || Array.isArray(item)) {
      throw invalidAdvisorInput('Each measurement must be an object.');
    }
    const record = item as Record<string, unknown>;
    const measurement: AdvisorMeasurement = {};
    const measuredAt = advisorMeasuredAt(record.measuredAt);
    if (measuredAt) measurement.measuredAt = measuredAt;
    let values = 0;
    for (const field of ADVISOR_MEASUREMENT_FIELDS) {
      const value = record[field];
      if (value == null) continue;
      if (typeof value !== 'number' || !Number.isFinite(value) ||
        value < 0 || value > 10_000) {
        throw invalidAdvisorInput(`${field} must be a non-negative number.`);
      }
      measurement[field] = Math.round(value * 1000) / 1000;
      values += 1;
    }
    if (values === 0) {
      throw invalidAdvisorInput('A measurement must contain at least one value.');
    }
    return measurement;
  });
  return measurements.sort((first, second) =>
    String(first.measuredAt ?? '').localeCompare(String(second.measuredAt ?? '')));
}

function waterAdvisorPrompt(
  tank: AdvisorTank,
  measurements: AdvisorMeasurement[],
  languageCode: string,
): string {
  const language = languageCode.startsWith('pl')
    ? 'polsku'
    : languageCode.startsWith('de')
      ? 'niemiecku'
      : 'angielsku';
  return 'Jesteś ostrożnym ekspertem akwarystyki słodkowodnej. Przeanalizuj ' +
    'trendy z ostatnich pomiarów parametrów wody jednego zbiornika. ' +
    'Uwzględnij: cykl azotowy (NH3/NH4 jako "nh3", NO2, NO3), stosunek ' +
    'NO3:PO4 (Redfield, orientacyjnie ok. 10:1–20:1 w akwarium roślinnym), ' +
    'szacowane CO2 z pH i KH (CO2 ≈ 3 × KH × 10^(7 − pH)), jeśli oba są ' +
    'podane, stabilność temperatury oraz twardości (GH, KH). Stężenia są w ' +
    'mg/l, GH i KH w stopniach niemieckich, temperatura w °C. Brakujące ' +
    'parametry pomiń i nie zgaduj ich wartości. Nie stawiaj pewnych diagnoz – ' +
    'to wstępna wskazówka. "status": optimal (wszystko w normie), attention ' +
    '(wymaga obserwacji lub korekty) albo critical (pilna reakcja, np. ' +
    'wykryty NH3 lub NO2). W "keyFindings" maks. 6 obserwacji, w "actions" ' +
    `maks. 5 konkretnych działań. ${RECOMMENDED_TAGS_INSTRUCTION} ` +
    `Odpowiadaj po ${language}. Zwróć WYŁĄCZNIE poprawny JSON: ` +
    '{"status":"optimal|attention|critical","headline":"...","summary":"...",' +
    '"keyFindings":[{"label":"...","status":"ok|warn|danger","details":"..."}],' +
    '"actions":["..."],"recommendedTags":[]}. ' +
    `Dane zbiornika: ${JSON.stringify(tank)}. ` +
    `Pomiary od najstarszego do najnowszego: ${JSON.stringify(measurements)}.`;
}

function advisorText(value: unknown, max: number): string {
  return typeof value === 'string' ? value.trim().slice(0, max) : '';
}

/** Returns `null` when the answer has no usable content. */
function normalizeAdvisorResult(raw: unknown): AdvisorResult | null {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return null;
  const record = raw as Record<string, unknown>;
  const keyFindings: AdvisorFinding[] = [];
  if (Array.isArray(record.keyFindings)) {
    for (const item of record.keyFindings) {
      if (!item || typeof item !== 'object') continue;
      const finding = item as Record<string, unknown>;
      const label = advisorText(finding.label, 120);
      const details = advisorText(finding.details, 600);
      if (!label && !details) continue;
      keyFindings.push({
        label,
        status: typeof finding.status === 'string' &&
          ADVISOR_FINDING_STATUSES.has(finding.status)
          ? finding.status
          : 'warn',
        details,
      });
      if (keyFindings.length >= 8) break;
    }
  }
  const actions = Array.isArray(record.actions)
    ? record.actions.map((action) => advisorText(action, 400))
      .filter((action) => action.length > 0)
      .slice(0, 8)
    : [];
  const headline = advisorText(record.headline, 160);
  const summary = advisorText(record.summary, 1500);
  if (!headline && !summary && keyFindings.length === 0) return null;
  return {
    status: typeof record.status === 'string' && ADVISOR_STATUSES.has(record.status)
      ? record.status
      : 'attention',
    headline,
    summary,
    keyFindings,
    actions,
    recommendedTags: sanitizeRecommendedTags(record.recommendedTags),
  };
}

function utcDayKey(millis: number): string {
  return new Date(millis).toISOString().slice(0, 10);
}

/**
 * Silent PRO fair-use guard (protects the Lifetime plan margin). Counts per
 * UTC day on the same `ai_water_advisor_quota/{uid}` document.
 */
async function reserveProAdvisorUse(uid: string): Promise<string> {
  const ref = db.collection(ADVISOR_QUOTA_STORE.collection).doc(uid);
  return db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    const now = Date.now();
    const day = utcDayKey(now);
    const storedCount = Number(snapshot.get('proDayCount'));
    const count = snapshot.get('proDayKey') === day && Number.isFinite(storedCount)
      ? storedCount
      : 0;
    if (count >= PRO_ADVISOR_DAILY_LIMIT) {
      const nextDay = new Date(`${day}T00:00:00.000Z`).getTime() + 24 * 60 * 60 * 1000;
      throw new HttpsError(
        'resource-exhausted',
        'The daily fair-use limit of water analyses has been reached.',
        { reason: 'fair-use', renewsAt: nextDay },
      );
    }
    transaction.set(ref, { proDayKey: day, proDayCount: count + 1 }, { merge: true });
    return day;
  });
}

async function releaseProAdvisorUse(uid: string, day: string): Promise<void> {
  const ref = db.collection(ADVISOR_QUOTA_STORE.collection).doc(uid);
  try {
    await db.runTransaction(async (transaction) => {
      const snapshot = await transaction.get(ref);
      const count = Number(snapshot.get('proDayCount'));
      if (snapshot.get('proDayKey') !== day || !Number.isFinite(count) || count <= 0) {
        return;
      }
      transaction.set(ref, { proDayCount: count - 1 }, { merge: true });
    });
  } catch (_) {
    console.warn('analyzeWaterParameters: could not release fair-use slot.');
  }
}

/**
 * AI water parameter advisor. Free: 1 analysis per 7 days (same
 * reserve → commit / release pattern as the scanner, so AI errors never use
 * the quota). PRO: unlimited weekly, with a silent daily fair-use cap.
 */
export const analyzeWaterParameters = onCall({
  region: 'us-central1',
  secrets: [geminiApiKey],
  timeoutSeconds: 120,
  memory: '512MiB',
}, async (request) => {
  const uid = requireAuth(request);
  const data = request.data;
  if (!data || typeof data !== 'object' || Array.isArray(data)) {
    throw invalidAdvisorInput('A request payload is required.');
  }
  const payload = data as Record<string, unknown>;
  const languageCode = typeof payload.languageCode === 'string'
    ? payload.languageCode.trim().slice(0, 10)
    : 'pl';
  const tank = parseAdvisorTank(payload);
  const measurements = parseAdvisorMeasurements(payload.measurements);

  const apiKey = geminiApiKey.value().trim();
  if (!apiKey) {
    console.error('analyzeWaterParameters: GEMINI_API_KEY secret is missing.', {
      model: GEMINI_MODEL,
    });
    throw new HttpsError(
      'failed-precondition',
      'Gemini API is not configured.',
      { model: GEMINI_MODEL, secret: 'GEMINI_API_KEY' },
    );
  }

  const user = await db.collection('users').doc(uid).get();
  const isPro = hasActivePro(user.data()) || await isGlobalPromoActive();
  const fairUseDay = isPro ? await reserveProAdvisorUse(uid) : null;
  if (!isPro) await reserveFreeQuota(ADVISOR_QUOTA_STORE, uid);

  console.info('analyzeWaterParameters: Gemini request started.', {
    plan: isPro ? 'pro' : 'free',
    model: GEMINI_MODEL,
    measurements: measurements.length,
  });
  let result: AdvisorResult | null;
  try {
    result = normalizeAdvisorResult(await callGeminiJson(
      apiKey,
      waterAdvisorPrompt(tank, measurements, languageCode),
      { logLabel: 'analyzeWaterParameters', mode: 'water' },
    ));
    if (!result) {
      console.error('analyzeWaterParameters: result is missing content.', {
        model: GEMINI_MODEL,
      });
      throw new HttpsError(
        'internal',
        'Gemini returned an incomplete water analysis.',
        { model: GEMINI_MODEL },
      );
    }
  } catch (error) {
    if (fairUseDay != null) await releaseProAdvisorUse(uid, fairUseDay);
    if (!isPro) await releaseFreeQuota(ADVISOR_QUOTA_STORE, uid);
    throw error;
  }

  const renewsAt = isPro ? null : await commitFreeQuota(ADVISOR_QUOTA_STORE, uid);
  const quota: ScanQuota = {
    plan: isPro ? 'pro' : 'free',
    limit: isPro ? -1 : FREE_SCANS_PER_PERIOD,
    remaining: isPro ? -1 : 0,
    periodDays: FREE_SCAN_PERIOD_DAYS,
    renewsAt,
  };
  return { result, quota };
});

export const adminGetUserAuthProviders = onCall(async (request) => {
  await requireAdmin(request);
  const userId = requiredUserId(request.data?.userId);
  try {
    const user = await getAuth().getUser(userId);
    return {
      providers: user.providerData
        .map((provider) => provider.providerId)
        .filter((providerId) => providerId.length > 0),
    };
  } catch (error) {
    throw new HttpsError(
      'not-found',
      'The selected Firebase Authentication account was not found.',
      error,
    );
  }
});

export const adminDeleteUser = onCall(async (request) => {
  const adminId = await requireAdmin(request);
  const userId = requiredUserId(request.data?.userId);
  if (userId === adminId) {
    throw new HttpsError(
      'failed-precondition',
      'Administrators cannot delete their own account here.',
    );
  }

  const userReference = db.collection('users').doc(userId);
  const target = await userReference.get();
  const targetData = target.data();
  if (targetData?.isAdmin === true || targetData?.role === 'admin') {
    throw new HttpsError(
      'failed-precondition',
      'Administrator accounts cannot be deleted with this operation.',
    );
  }

  try {
    await getAuth().getUser(userId);
  } catch (error) {
    throw new HttpsError(
      'not-found',
      'The selected Firebase Authentication account was not found.',
      error,
    );
  }

  return {
    deleted: true,
    ...(await deleteUserDataAndAccount(userId)),
  };
});

async function deleteUserDataAndAccount(
  userId: string,
  { releasePurchaseLinks = false }: { releasePurchaseLinks?: boolean } = {},
): Promise<{ deletedFiles: number; deletedTopLevelDocuments: number }> {
  const deletedTopLevelCounts = await Promise.all([
    deleteMatchingDocuments('tickets', 'userId', userId),
    deleteMatchingDocuments('referrals', 'referrerId', userId),
    deleteMatchingDocuments('referrals', 'referredUserId', userId),
    deleteMatchingDocuments('referral_codes', 'ownerId', userId),
    deleteMatchingDocuments('used_devices', 'userId', userId),
    deleteMatchingDocuments('trial_registrations', 'uid', userId),
    // Lets the store purchase be restored on a new account later.
    ...(releasePurchaseLinks
      ? [
          deleteMatchingDocuments('play_purchases', 'uid', userId),
          deleteMatchingDocuments('app_store_purchases', 'uid', userId),
        ]
      : []),
  ]);
  const [userStorageFiles] = await storage.bucket().getFiles({
    prefix: `users/${userId}/`,
  });
  const [ticketStorageFiles] = await storage.bucket().getFiles({
    prefix: `tickets/${userId}/`,
  });
  const storageFiles = [...userStorageFiles, ...ticketStorageFiles];
  await Promise.all(storageFiles.map((file) => file.delete()));
  await db.recursiveDelete(db.collection('users').doc(userId));
  await getAuth().deleteUser(userId);

  return {
    deletedFiles: storageFiles.length,
    deletedTopLevelDocuments: deletedTopLevelCounts.reduce(
      (total, count) => total + count,
      0,
    ),
  };
}

/** Self-service account deletion (App Store Guideline 5.1.1(v)). */
export const deleteMyAccount = onCall(async (request) => {
  const uid = requireAuth(request);
  const profile = await db.collection('users').doc(uid).get();
  const profileData = profile.data();
  if (profileData?.isAdmin === true || profileData?.role === 'admin') {
    throw new HttpsError(
      'failed-precondition',
      'Administrator accounts must be removed by another administrator.',
    );
  }
  return {
    deleted: true,
    ...(await deleteUserDataAndAccount(uid, { releasePurchaseLinks: true })),
  };
});

export const ensureReferralCode = onCall(async (request) => {
  const uid = requireAuth(request);
  const userRef = db.collection('users').doc(uid);
  const current = await userRef.get();
  const existing = current.get('referralCode');
  if (typeof existing === 'string' && existing.length > 0) {
    return { referralCode: existing };
  }

  const requestedCode = normalizeCode(request.data?.fallbackCode);
  const requestedReference = requestedCode
    ? db.collection('referral_codes').doc(requestedCode)
    : null;
  const requestedExists = requestedReference
    ? (await requestedReference.get()).exists
    : true;
  const code = isValidReferralCode(requestedCode) && !requestedExists
    ? requestedCode
    : await createUniqueCode();
  await db.runTransaction(async (transaction) => {
    const freshUser = await transaction.get(userRef);
    const freshCode = freshUser.get('referralCode');
    if (typeof freshCode === 'string' && freshCode.length > 0) return;
    transaction.set(userRef, {
      referralCode: code,
      successfulReferralsCount: freshUser.get('successfulReferralsCount') ?? 0,
    }, { merge: true });
    transaction.create(db.collection('referral_codes').doc(code), {
      ownerId: uid,
      createdAt: FieldValue.serverTimestamp(),
    });
  });
  const updated = await userRef.get();
  return { referralCode: updated.get('referralCode') ?? code };
});

export const validateReferralCode = onCall(async (request) => {
  const code = normalizeCode(request.data?.code);
  if (!isValidReferralCode(code)) return { valid: false };
  const codeDocument = await db.collection('referral_codes').doc(code).get();
  if (!codeDocument.exists) return { valid: false };
  if (request.auth && codeDocument.get('ownerId') === request.auth.uid) {
    return { valid: false, reason: 'self-referral' };
  }
  return { valid: true };
});

export const applyReferralCode = onCall(async (request) => {
  const uid = requireAuth(request);
  const code = normalizeCode(request.data?.code);
  const deviceId = typeof request.data?.deviceId === 'string'
    ? request.data.deviceId.trim()
    : '';
  if (!isValidReferralCode(code) || !deviceId || deviceId.length > 512) {
    throw new HttpsError('invalid-argument', 'Invalid referral data.');
  }

  const userRef = db.collection('users').doc(uid);
  const codeRef = db.collection('referral_codes').doc(code);
  const deviceRef = db.collection('used_devices').doc(deviceId);
  const referralRef = db.collection('referrals').doc(uid);

  await db.runTransaction(async (transaction) => {
    const [user, codeDocument, device, existingReferral] = await Promise.all([
      transaction.get(userRef),
      transaction.get(codeRef),
      transaction.get(deviceRef),
      transaction.get(referralRef),
    ]);
    if (!codeDocument.exists) throw new HttpsError('not-found', 'invalid-referral-code');
    const referrerId = codeDocument.get('ownerId') as string;
    if (referrerId === uid) throw new HttpsError('failed-precondition', 'self-referral');
    if (device.exists) throw new HttpsError('already-exists', 'already-used-device');
    if (existingReferral.exists || user.get('referredBy')) {
      throw new HttpsError('already-exists', 'already-referred');
    }

    transaction.create(deviceRef, { userId: uid, usedAt: FieldValue.serverTimestamp() });
    transaction.create(referralRef, {
      referrerId,
      referredUserId: uid,
      deviceId,
      status: 'pending',
      createdAt: FieldValue.serverTimestamp(),
    });
    transaction.set(userRef, { referredBy: referrerId, referralCodeUsed: code }, { merge: true });
  });
  return { applied: true };
});

export const completeReferral = onCall(async (request) => {
  const uid = requireAuth(request);
  if (request.auth?.token.email_verified !== true) {
    throw new HttpsError('failed-precondition', 'email-not-verified');
  }

  const referredUserRef = db.collection('users').doc(uid);
  const referralRef = db.collection('referrals').doc(uid);
  await db.runTransaction(async (transaction) => {
    const referral = await transaction.get(referralRef);
    if (!referral.exists || referral.get('status') === 'completed') return;
    const referrerId = referral.get('referrerId') as string;
    const referrerRef = db.collection('users').doc(referrerId);
    const referrer = await transaction.get(referrerRef);
    const count = Math.min(
      Number(referrer.get('successfulReferralsCount') ?? 0),
      MAX_REFERRALS_PER_REWARD,
    );
    const nextCount = count + 1;
    transaction.update(referralRef, {
      status: 'completed',
      completedAt: FieldValue.serverTimestamp(),
    });
    if (nextCount >= MAX_REFERRALS_PER_REWARD) {
      const currentExpiry = (referrer.get('proUntil') ??
        referrer.get('proExpiryDate') ??
        referrer.get('proExpirationDate')) as Timestamp | undefined;
      const base = currentExpiry && currentExpiry.toDate() > new Date()
        ? currentExpiry.toDate()
        : new Date();
      base.setUTCDate(base.getUTCDate() + 30);
      transaction.update(referrerRef, {
        successfulReferralsCount: 0,
        isPro: true,
        subscriptionStatus: 'REFERRAL',
        proUntil: Timestamp.fromDate(base),
        subscriptionPlan: 'referral',
        proExpiryDate: FieldValue.delete(),
        proExpirationDate: FieldValue.delete(),
      });
    } else {
      transaction.update(referrerRef, { successfulReferralsCount: nextCount });
    }
    transaction.set(referredUserRef, { referralCompletedAt: FieldValue.serverTimestamp() }, { merge: true });
  });
  return { completed: true };
});

export const activateFreeTrial = onCall(async (request) => {
  const uid = requireAuth(request);
  if (request.auth?.token.email_verified !== true) {
    throw new HttpsError('failed-precondition', 'email-not-verified');
  }
  const email = request.auth.token.email;
  if (typeof email !== 'string' || email.trim().length === 0) {
    throw new HttpsError('failed-precondition', 'email-unavailable');
  }
  const normalizedEmail = email.trim().toLowerCase();
  const deviceId = normalizeDeviceId(request.data?.deviceId);
  const emailKey = normalizedEmail.replace(/[^a-z0-9]/g, '_');
  const now = new Date();
  const trialEndsAt = new Date(now);
  trialEndsAt.setUTCDate(trialEndsAt.getUTCDate() + 7);

  const userRef = db.collection('users').doc(uid);
  const accountRef = db.collection('trial_registrations').doc(`account_${uid}`);
  const deviceRef = db.collection('trial_registrations').doc(`device_${deviceId}`);
  const emailRef = db.collection('trial_registrations').doc(`email_${emailKey}`);

  await db.runTransaction(async (transaction) => {
    const [user, account, device, emailRegistration] = await Promise.all([
      transaction.get(userRef),
      transaction.get(accountRef),
      transaction.get(deviceRef),
      transaction.get(emailRef),
    ]);
    const userData = user.data();
    const currentUntil =
      (userData?.proUntil as Timestamp | undefined) ??
      (userData?.proExpiryDate as Timestamp | undefined);
    const hasActiveEntitlement =
      userData?.isPro === true &&
      (!currentUntil || currentUntil.toDate() > now);
    const profileUsed =
      userData?.hasUsedTrial === true ||
      userData?.has_used_trial_v1 === true ||
      userData?.trialActivatedAt != null;
    if (hasActiveEntitlement) {
      throw new HttpsError('failed-precondition', 'active-entitlement-exists');
    }
    if (profileUsed || account.exists || device.exists || emailRegistration.exists) {
      throw new HttpsError('already-exists', 'trial-already-used');
    }

    const registration = {
      uid,
      email: normalizedEmail,
      deviceId,
      registeredAt: FieldValue.serverTimestamp(),
      has_used_trial_v1: true,
      trialActivatedAt: Timestamp.fromDate(now),
      trialEndsAt: Timestamp.fromDate(trialEndsAt),
    };
    transaction.create(accountRef, registration);
    transaction.create(deviceRef, registration);
    transaction.create(emailRef, registration);
    transaction.set(userRef, {
      isPro: true,
      subscriptionStatus: 'TRIAL',
      subscriptionPlan: 'trial',
      proUntil: Timestamp.fromDate(trialEndsAt),
      hasUsedTrial: true,
      has_used_trial_v1: true,
      trialActivatedAt: Timestamp.fromDate(now),
      trialEndsAt: Timestamp.fromDate(trialEndsAt),
    }, { merge: true });
  });

  return {
    active: true,
    proUntil: trialEndsAt.toISOString(),
  };
});

export const verifyGooglePlayPurchase = onCall(async (request) => {
  const uid = requireAuth(request);
  const productId =
    typeof request.data?.productId === 'string'
      ? request.data.productId.trim()
      : '';
  const purchaseToken =
    typeof request.data?.purchaseToken === 'string'
      ? request.data.purchaseToken.trim()
      : '';
  const isLifetime = productId === PLAY_LIFETIME_PRODUCT_ID;
  if (!isLifetime && !PLAY_SUBSCRIPTION_IDS.has(productId)) {
    throw new HttpsError('invalid-argument', 'Unknown PRO product.');
  }
  if (!purchaseToken || purchaseToken.length > 4096) {
    throw new HttpsError('invalid-argument', 'A valid purchaseToken is required.');
  }

  const authClient = await google.auth.getClient({
    scopes: ['https://www.googleapis.com/auth/androidpublisher'],
  });
  const publisher = google.androidpublisher({
    version: 'v3',
    auth: authClient,
  });

  if (isLifetime) {
    let lifetimePurchase;
    try {
      const response = await publisher.purchases.products.get({
        packageName: PLAY_PACKAGE_NAME,
        productId,
        token: purchaseToken,
      });
      lifetimePurchase = response.data;
    } catch (error) {
      throw new HttpsError(
        'failed-precondition',
        'Google Play could not verify the lifetime purchase.',
        error,
      );
    }

    if (lifetimePurchase.purchaseState !== 0) {
      throw new HttpsError(
        'failed-precondition',
        'The lifetime purchase is not completed.',
      );
    }
    const externalAccountId =
      lifetimePurchase.obfuscatedExternalAccountId;
    if (externalAccountId != null && externalAccountId !== uid) {
      throw new HttpsError(
        'permission-denied',
        'The purchase is not linked to the current application account.',
      );
    }
    if (lifetimePurchase.acknowledgementState !== 1) {
      try {
        await publisher.purchases.products.acknowledge({
          packageName: PLAY_PACKAGE_NAME,
          productId,
          token: purchaseToken,
          requestBody: {
            developerPayload: JSON.stringify({ uid }),
          },
        });
      } catch (error) {
        throw new HttpsError(
          'failed-precondition',
          'The lifetime purchase could not be acknowledged.',
          error,
        );
      }
    }
    const orderId =
      typeof lifetimePurchase.orderId === 'string'
        ? lifetimePurchase.orderId
        : '';
    if (!orderId) {
      throw new HttpsError(
        'failed-precondition',
        'Google Play did not return an orderId.',
      );
    }
    const tokenHash = purchaseTokenHash(purchaseToken);
    const userRef = db.collection('users').doc(uid);
    const purchaseRef = db.collection('play_purchases').doc(tokenHash);
    const purchaseTimeMillis = Number(lifetimePurchase.purchaseTimeMillis);
    const purchasedAt = Number.isFinite(purchaseTimeMillis)
      ? Timestamp.fromMillis(purchaseTimeMillis)
      : FieldValue.serverTimestamp();

    await db.runTransaction(async (transaction) => {
      const purchase = await transaction.get(purchaseRef);
      if (purchase.exists && purchase.get('uid') !== uid) {
        throw new HttpsError(
          'already-exists',
          'The purchase token is already linked to another account.',
        );
      }
      transaction.set(purchaseRef, {
        uid,
        productId,
        packageName: PLAY_PACKAGE_NAME,
        orderId,
        verifiedAt:
          purchase.get('verifiedAt') ?? FieldValue.serverTimestamp(),
        lastVerifiedAt: FieldValue.serverTimestamp(),
        purchasedAt,
        status: 'active',
        plan: 'lifetime',
        purchaseType: 'one_time',
      }, { merge: true });
      transaction.set(userRef, {
        isPro: true,
        subscriptionStatus: 'active',
        subscriptionPlan: 'lifetime',
        basePlanId: FieldValue.delete(),
        proUntil: FieldValue.delete(),
        proExpiryDate: FieldValue.delete(),
        purchasedAt,
        lastVerifiedAt: FieldValue.serverTimestamp(),
        purchaseToken,
        orderId,
        playProductId: productId,
        purchaseVerifiedAt: FieldValue.serverTimestamp(),
      }, { merge: true });
    });
    return { active: true, lifetime: true };
  }

  let subscription;
  try {
    const response = await publisher.purchases.subscriptionsv2.get({
      packageName: PLAY_PACKAGE_NAME,
      token: purchaseToken,
    });
    subscription = response.data;
  } catch (error) {
    throw new HttpsError(
      'failed-precondition',
      'Google Play could not verify the purchase.',
      error,
    );
  }

  const lineItem = subscription.lineItems?.find(
    (item) => item.productId === productId,
  );
  const basePlanId = lineItem?.offerDetails?.basePlanId ?? null;
  const subscriptionPlan = subscriptionPlanFor(productId, basePlanId);
  const subscriptionStatus = subscriptionStatusFor(
    subscription.subscriptionState,
  );
  const expiryTimeMillis = Date.parse(lineItem?.expiryTime ?? '');
  const isActive =
    lineItem != null &&
    (
      subscription.subscriptionState === 'SUBSCRIPTION_STATE_ACTIVE' ||
      subscription.subscriptionState === 'SUBSCRIPTION_STATE_IN_GRACE_PERIOD' ||
      subscription.subscriptionState === 'SUBSCRIPTION_STATE_CANCELED'
    ) &&
    Number.isFinite(expiryTimeMillis) &&
    expiryTimeMillis > Date.now();
  const externalAccountId =
    subscription.externalAccountIdentifiers?.obfuscatedExternalAccountId;
  if (externalAccountId != null && externalAccountId !== uid) {
    throw new HttpsError(
      'permission-denied',
      'The purchase is not linked to the current application account.',
    );
  }
  const tokenHash = purchaseTokenHash(purchaseToken);
  const userRef = db.collection('users').doc(uid);
  const purchaseRef = db.collection('play_purchases').doc(tokenHash);
  const existingPurchase = await purchaseRef.get();
  if (
    existingPurchase.exists &&
    existingPurchase.get('uid') !== uid
  ) {
    throw new HttpsError(
      'already-exists',
      'The purchase token is already linked to another account.',
    );
  }

  if (
    subscription.acknowledgementState !==
    'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED'
  ) {
    try {
      await publisher.purchases.subscriptions.acknowledge({
        packageName: PLAY_PACKAGE_NAME,
        subscriptionId: productId,
        token: purchaseToken,
        requestBody: {
          developerPayload: JSON.stringify({ uid }),
        },
      });
    } catch (error) {
      throw new HttpsError(
        'failed-precondition',
        'The verified purchase could not be acknowledged.',
        error,
      );
    }
  }

  const orderId =
    typeof lineItem?.latestSuccessfulOrderId === 'string'
      ? lineItem.latestSuccessfulOrderId
      : '';
  if (!orderId) {
    throw new HttpsError(
      'failed-precondition',
      'Google Play did not return an orderId.',
    );
  }
  const proUntil = Timestamp.fromMillis(expiryTimeMillis);
  const startTime = Date.parse(subscription.startTime ?? '');
  const purchasedAt = Number.isFinite(startTime)
    ? Timestamp.fromMillis(startTime)
    : null;
  let activeAfterVerification = isActive;

  await db.runTransaction(async (transaction) => {
    const [purchase, user] = await Promise.all([
      transaction.get(purchaseRef),
      transaction.get(userRef),
    ]);
    if (purchase.exists && purchase.get('uid') !== uid) {
      throw new HttpsError(
        'already-exists',
        'The purchase token is already linked to another account.',
      );
    }
    const existingUntil =
      (user.get('proUntil') as Timestamp | undefined) ??
      (user.get('proExpiryDate') as Timestamp | undefined);
    const finalUntil =
      existingUntil && existingUntil.toMillis() > expiryTimeMillis
        ? existingUntil
        : proUntil;
    const isNewOrder = user.get('orderId') !== orderId;
    const hasLifetimeAccess =
      user.get('subscriptionPlan') === 'lifetime' &&
      user.get('isPro') === true;
    if (hasLifetimeAccess) {
      activeAfterVerification = true;
    }

    transaction.set(purchaseRef, {
      uid,
      productId,
      packageName: PLAY_PACKAGE_NAME,
      orderId,
      verifiedAt:
        purchase.get('verifiedAt') ?? FieldValue.serverTimestamp(),
      lastVerifiedAt: FieldValue.serverTimestamp(),
      purchasedAt:
        purchase.exists &&
        purchase.get('orderId') === orderId &&
        purchase.get('purchasedAt') != null
          ? purchase.get('purchasedAt')
          : purchasedAt ?? FieldValue.serverTimestamp(),
      status: subscriptionStatus,
      plan: subscriptionPlan,
      basePlanId,
      expiryTimeMillis,
    }, { merge: true });
    if (!hasLifetimeAccess) {
      transaction.set(userRef, {
        isPro: isActive,
        subscriptionStatus,
        subscriptionPlan,
        basePlanId,
        proUntil: finalUntil,
        purchasedAt: isNewOrder
          ? purchasedAt ?? FieldValue.serverTimestamp()
          : user.get('purchasedAt') ?? purchasedAt ?? FieldValue.serverTimestamp(),
        lastVerifiedAt: FieldValue.serverTimestamp(),
        purchaseToken,
        orderId,
        playProductId: productId,
        purchaseVerifiedAt: FieldValue.serverTimestamp(),
        proExpiryDate: FieldValue.delete(),
      }, { merge: true });
    }
  });

  return {
    active: activeAfterVerification,
    proUntil: new Date(expiryTimeMillis).toISOString(),
    purchasedAt: purchasedAt?.toDate().toISOString() ?? null,
    lastVerifiedAt: new Date().toISOString(),
    subscriptionPlan,
    subscriptionStatus,
    orderId,
  };
});

// ---------------------------------------------------------------------------
// App Store (iOS) purchases — App Store Server API v2.
// Writes the same subscription model on users/{uid} as verifyGooglePlayPurchase.
// ---------------------------------------------------------------------------

const APP_STORE_API_HOSTS = {
  Production: 'https://api.storekit.itunes.apple.com',
  Sandbox: 'https://api.storekit-sandbox.itunes.apple.com',
} as const;
type AppStoreEnvironment = keyof typeof APP_STORE_API_HOSTS;
const APP_STORE_ENVIRONMENTS: AppStoreEnvironment[] = ['Production', 'Sandbox'];
const APP_STORE_TIMEOUT_MS = 15_000;
// SHA-256 fingerprint of "Apple Root CA - G3", the root of every App Store JWS.
const APPLE_ROOT_CA_G3_SHA256 =
  '63:34:3A:BF:B8:9A:6A:03:EB:B5:7E:9B:3F:5F:A7:BE:7C:4F:5C:75:6F:30:17:B3:A8:C4:88:C3:65:3E:91:79';
const APP_STORE_TRANSACTION_ID_PATTERN = /^\d{1,40}$/;

type AppleSignedPayload = Record<string, unknown>;

function appStoreApiToken(): string {
  const keyId = appStoreKeyId.value().trim();
  const issuerId = appStoreIssuerId.value().trim();
  const privateKey = appStorePrivateKey.value().replace(/\\n/g, '\n').trim();
  if (!keyId || !issuerId || !privateKey) {
    throw new HttpsError(
      'failed-precondition',
      'App Store verification is not configured.',
    );
  }
  const issuedAt = Math.floor(Date.now() / 1000);
  const encode = (value: object) =>
    Buffer.from(JSON.stringify(value)).toString('base64url');
  const signingInput = `${encode({ alg: 'ES256', kid: keyId, typ: 'JWT' })}.${encode({
    iss: issuerId,
    iat: issuedAt,
    exp: issuedAt + 15 * 60,
    aud: 'appstoreconnect-v1',
    bid: APP_STORE_BUNDLE_ID,
  })}`;
  const signature = cryptoSign('sha256', Buffer.from(signingInput), {
    key: privateKey,
    dsaEncoding: 'ieee-p1363',
  });
  return `${signingInput}.${signature.toString('base64url')}`;
}

/** Verifies the x5c chain (pinned to Apple Root CA G3) and the ES256 signature. */
function decodeAppleSignedPayload(jws: string): AppleSignedPayload {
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
        leaf.verify(intermediate.publicKey) &&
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

async function appStoreGet(
  environment: AppStoreEnvironment,
  path: string,
  token: string,
): Promise<{ status: number; body: any }> {
  let response: Response;
  try {
    response = await fetch(`${APP_STORE_API_HOSTS[environment]}${path}`, {
      headers: { Authorization: `Bearer ${token}` },
      signal: AbortSignal.timeout(APP_STORE_TIMEOUT_MS),
    });
  } catch (error) {
    throw new HttpsError('unavailable', 'The App Store API is unreachable.', error);
  }
  const text = await response.text();
  let body: any = null;
  try {
    body = text ? JSON.parse(text) : null;
  } catch {
    body = null;
  }
  return { status: response.status, body };
}

function appStoreApiError(status: number): HttpsError {
  if (status === 401) {
    return new HttpsError(
      'failed-precondition',
      'App Store API credentials were rejected.',
    );
  }
  if (status === 400) {
    return new HttpsError('invalid-argument', 'Invalid App Store transaction.');
  }
  return new HttpsError('unavailable', `App Store API error (${status}).`);
}

/** Looks the transaction up in Production first, then Sandbox (TestFlight). */
async function fetchAppStoreTransaction(transactionId: string): Promise<{
  environment: AppStoreEnvironment;
  token: string;
  transaction: AppleSignedPayload;
}> {
  const token = appStoreApiToken();
  for (const environment of APP_STORE_ENVIRONMENTS) {
    const { status, body } = await appStoreGet(
      environment,
      `/inApps/v1/transactions/${encodeURIComponent(transactionId)}`,
      token,
    );
    if (status === 200 && typeof body?.signedTransactionInfo === 'string') {
      return {
        environment,
        token,
        transaction: decodeAppleSignedPayload(body.signedTransactionInfo),
      };
    }
    if (status === 404) continue;
    throw appStoreApiError(status);
  }
  throw new HttpsError('not-found', 'The App Store transaction was not found.');
}

async function fetchAppStoreSubscriptionStatus(
  environment: AppStoreEnvironment,
  token: string,
  transactionId: string,
  originalTransactionId: string,
): Promise<{
  status: number;
  transaction: AppleSignedPayload;
  renewal: AppleSignedPayload | null;
} | null> {
  const { status, body } = await appStoreGet(
    environment,
    `/inApps/v1/subscriptions/${encodeURIComponent(transactionId)}`,
    token,
  );
  if (status === 404) return null;
  if (status !== 200) throw appStoreApiError(status);
  const groups: any[] = Array.isArray(body?.data) ? body.data : [];
  for (const group of groups) {
    const items: any[] = Array.isArray(group?.lastTransactions)
      ? group.lastTransactions
      : [];
    const item = items.find(
      (entry) => String(entry?.originalTransactionId) === originalTransactionId,
    );
    if (item && typeof item.signedTransactionInfo === 'string') {
      return {
        status: Number(item.status),
        transaction: decodeAppleSignedPayload(item.signedTransactionInfo),
        renewal:
          typeof item.signedRenewalInfo === 'string'
            ? decodeAppleSignedPayload(item.signedRenewalInfo)
            : null,
      };
    }
  }
  return null;
}

function appleMillis(value: unknown): number | null {
  const millis = typeof value === 'number' ? value : Number(value);
  return Number.isFinite(millis) && millis > 0 ? millis : null;
}

/** Maps App Store status codes to the vocabulary used for Google Play. */
function appStoreSubscriptionStatusFor(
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

function requestedAppStoreTransactionId(data: any): string {
  const direct =
    typeof data?.transactionId === 'string' ? data.transactionId.trim() : '';
  if (APP_STORE_TRANSACTION_ID_PATTERN.test(direct)) return direct;
  // StoreKit 2 clients may send only the signed transaction (JWS).
  const signed =
    typeof data?.signedTransaction === 'string'
      ? data.signedTransaction.trim()
      : '';
  if (signed && signed.length <= 20_000) {
    const payload = decodeAppleSignedPayload(signed);
    const fromJws = String(payload.transactionId ?? '');
    if (APP_STORE_TRANSACTION_ID_PATTERN.test(fromJws)) return fromJws;
  }
  throw new HttpsError(
    'invalid-argument',
    'A valid App Store transactionId is required.',
  );
}

export const verifyAppStorePurchase = onCall(
  { secrets: [appStoreKeyId, appStoreIssuerId, appStorePrivateKey] },
  async (request) => {
    const uid = requireAuth(request);
    const productId =
      typeof request.data?.productId === 'string'
        ? request.data.productId.trim()
        : '';
    const isLifetime = productId === PLAY_LIFETIME_PRODUCT_ID;
    if (!isLifetime && !PLAY_SUBSCRIPTION_IDS.has(productId)) {
      throw new HttpsError('invalid-argument', 'Unknown PRO product.');
    }
    const transactionId = requestedAppStoreTransactionId(request.data);

    const { environment, token, transaction } =
      await fetchAppStoreTransaction(transactionId);
    if (transaction.bundleId !== APP_STORE_BUNDLE_ID) {
      throw new HttpsError(
        'permission-denied',
        'The transaction belongs to a different application.',
      );
    }
    if (transaction.productId !== productId) {
      throw new HttpsError(
        'invalid-argument',
        'The transaction does not match the requested product.',
      );
    }
    const originalTransactionId = String(
      transaction.originalTransactionId ?? transactionId,
    );
    const userRef = db.collection('users').doc(uid);
    const purchaseRef = db
      .collection('app_store_purchases')
      .doc(originalTransactionId);
    const existingPurchase = await purchaseRef.get();
    if (existingPurchase.exists && existingPurchase.get('uid') !== uid) {
      throw new HttpsError(
        'already-exists',
        'The purchase is already linked to another account.',
      );
    }
    const originalPurchaseMillis =
      appleMillis(transaction.originalPurchaseDate) ??
      appleMillis(transaction.purchaseDate);
    const purchasedAt = originalPurchaseMillis
      ? Timestamp.fromMillis(originalPurchaseMillis)
      : null;

    if (isLifetime) {
      if (transaction.revocationDate != null) {
        throw new HttpsError(
          'failed-precondition',
          'The lifetime purchase was refunded or revoked.',
        );
      }
      await db.runTransaction(async (tx) => {
        const purchase = await tx.get(purchaseRef);
        if (purchase.exists && purchase.get('uid') !== uid) {
          throw new HttpsError(
            'already-exists',
            'The purchase is already linked to another account.',
          );
        }
        tx.set(purchaseRef, {
          uid,
          productId,
          bundleId: APP_STORE_BUNDLE_ID,
          environment,
          transactionId,
          originalTransactionId,
          verifiedAt: purchase.get('verifiedAt') ?? FieldValue.serverTimestamp(),
          lastVerifiedAt: FieldValue.serverTimestamp(),
          purchasedAt: purchasedAt ?? FieldValue.serverTimestamp(),
          status: 'active',
          plan: 'lifetime',
          purchaseType: 'one_time',
        }, { merge: true });
        tx.set(userRef, {
          isPro: true,
          subscriptionStatus: 'active',
          subscriptionPlan: 'lifetime',
          basePlanId: FieldValue.delete(),
          proUntil: FieldValue.delete(),
          proExpiryDate: FieldValue.delete(),
          purchasedAt: purchasedAt ?? FieldValue.serverTimestamp(),
          lastVerifiedAt: FieldValue.serverTimestamp(),
          orderId: originalTransactionId,
          store: 'app_store',
          appStoreProductId: productId,
          appStoreOriginalTransactionId: originalTransactionId,
          appStoreEnvironment: environment,
          purchaseVerifiedAt: FieldValue.serverTimestamp(),
        }, { merge: true });
      });
      return { active: true, lifetime: true };
    }

    const subscriptionState = await fetchAppStoreSubscriptionStatus(
      environment,
      token,
      transactionId,
      originalTransactionId,
    );
    // Fall back to the looked-up transaction when the status call is empty.
    const latest = subscriptionState?.transaction ?? transaction;
    const latestProductId =
      typeof latest.productId === 'string' && PLAY_SUBSCRIPTION_IDS.has(latest.productId)
        ? latest.productId
        : productId;
    const renewal = subscriptionState?.renewal ?? null;
    const expiresMillis = appleMillis(latest.expiresDate);
    const graceMillis = appleMillis(renewal?.gracePeriodExpiresDate);
    const accessUntilMillis = Math.max(expiresMillis ?? 0, graceMillis ?? 0);
    const appleStatus =
      subscriptionState?.status ??
      (expiresMillis != null && expiresMillis > Date.now() ? 1 : 2);
    const subscriptionStatus = appStoreSubscriptionStatusFor(
      appleStatus,
      renewal == null || Number(renewal.autoRenewStatus) === 1,
    );
    const subscriptionPlan = subscriptionPlanFor(latestProductId);
    const isActive =
      (appleStatus === 1 || appleStatus === 4) &&
      latest.revocationDate == null &&
      accessUntilMillis > Date.now();
    if (accessUntilMillis <= 0) {
      throw new HttpsError(
        'failed-precondition',
        'The App Store did not return an expiration date.',
      );
    }
    const latestTransactionId = String(latest.transactionId ?? transactionId);
    const proUntil = Timestamp.fromMillis(accessUntilMillis);
    let activeAfterVerification = isActive;

    await db.runTransaction(async (tx) => {
      const [purchase, user] = await Promise.all([
        tx.get(purchaseRef),
        tx.get(userRef),
      ]);
      if (purchase.exists && purchase.get('uid') !== uid) {
        throw new HttpsError(
          'already-exists',
          'The purchase is already linked to another account.',
        );
      }
      const existingUntil =
        (user.get('proUntil') as Timestamp | undefined) ??
        (user.get('proExpiryDate') as Timestamp | undefined);
      const finalUntil =
        existingUntil && existingUntil.toMillis() > accessUntilMillis
          ? existingUntil
          : proUntil;
      const hasLifetimeAccess =
        user.get('subscriptionPlan') === 'lifetime' &&
        user.get('isPro') === true;
      if (hasLifetimeAccess) activeAfterVerification = true;

      tx.set(purchaseRef, {
        uid,
        productId: latestProductId,
        bundleId: APP_STORE_BUNDLE_ID,
        environment,
        transactionId: latestTransactionId,
        originalTransactionId,
        verifiedAt: purchase.get('verifiedAt') ?? FieldValue.serverTimestamp(),
        lastVerifiedAt: FieldValue.serverTimestamp(),
        purchasedAt:
          purchase.get('purchasedAt') ?? purchasedAt ?? FieldValue.serverTimestamp(),
        status: subscriptionStatus,
        plan: subscriptionPlan,
        appleStatus,
        expiryTimeMillis: accessUntilMillis,
      }, { merge: true });
      if (!hasLifetimeAccess) {
        const isNewOrder =
          user.get('appStoreOriginalTransactionId') !== originalTransactionId;
        tx.set(userRef, {
          isPro: isActive,
          subscriptionStatus,
          subscriptionPlan,
          basePlanId: FieldValue.delete(),
          proUntil: finalUntil,
          purchasedAt: isNewOrder
            ? purchasedAt ?? FieldValue.serverTimestamp()
            : user.get('purchasedAt') ?? purchasedAt ?? FieldValue.serverTimestamp(),
          lastVerifiedAt: FieldValue.serverTimestamp(),
          orderId: latestTransactionId,
          store: 'app_store',
          appStoreProductId: latestProductId,
          appStoreOriginalTransactionId: originalTransactionId,
          appStoreEnvironment: environment,
          purchaseVerifiedAt: FieldValue.serverTimestamp(),
          proExpiryDate: FieldValue.delete(),
        }, { merge: true });
      }
    });

    return {
      active: activeAfterVerification,
      proUntil: new Date(accessUntilMillis).toISOString(),
      purchasedAt: purchasedAt?.toDate().toISOString() ?? null,
      lastVerifiedAt: new Date().toISOString(),
      subscriptionPlan,
      subscriptionStatus,
      orderId: latestTransactionId,
    };
  },
);
