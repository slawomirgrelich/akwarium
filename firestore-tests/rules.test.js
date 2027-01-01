const { readFileSync } = require('node:fs');
const path = require('node:path');
const { after, before, beforeEach, describe, test } = require('node:test');
const {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} = require('@firebase/rules-unit-testing');
const {
  Timestamp,
  arrayRemove,
  arrayUnion,
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  getDocs,
  increment,
  serverTimestamp,
  setDoc,
  updateDoc,
} = require('firebase/firestore');

let env;

const dbFor = (uid) => env.authenticatedContext(uid).firestore();
const userDoc = (uid, as = uid) => doc(dbFor(as), 'users', uid);

// Mirrors AuthService._createUserProfile.
const newProfile = (uid) => ({
  uid,
  email: `${uid}@example.com`,
  isPro: false,
  successfulReferralsCount: 0,
  subscriptionStatus: 'free',
  hasUsedTrial: false,
  has_used_trial_v1: false,
  createdAt: serverTimestamp(),
  lastActiveAt: serverTimestamp(),
});

const seed = (data) =>
  env.withSecurityRulesDisabled(async (context) => {
    for (const [documentPath, value] of Object.entries(data)) {
      await setDoc(doc(context.firestore(), documentPath), value);
    }
  });

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-akwarium',
    firestore: {
      rules: readFileSync(
        path.join(__dirname, '..', 'firestore.rules'),
        'utf8',
      ),
    },
  });
});

beforeEach(async () => {
  await env.clearFirestore();
  await seed({
    'users/owner': {
      uid: 'owner',
      email: 'owner@example.com',
      isPro: false,
      subscriptionStatus: 'free',
      fcmTokens: ['old'],
    },
    'users/admin': { uid: 'admin', isAdmin: true },
  });
});

after(() => env?.cleanup());

describe('owner: allowed writes to users/{uid}', () => {
  test('fcmTokens (save and remove, as PushMessagingService)', async () => {
    const ref = userDoc('owner');
    await assertSucceeds(updateDoc(ref, { fcmTokens: arrayRemove('old') }));
    await assertSucceeds(
      setDoc(
        ref,
        { fcmTokens: arrayUnion('new'), fcmUpdatedAt: serverTimestamp() },
        { merge: true },
      ),
    );
    await assertSucceeds(
      updateDoc(ref, {
        fcmTokens: arrayRemove('new'),
        fcmUpdatedAt: serverTimestamp(),
      }),
    );
  });

  test('profile, activity and settings fields', async () => {
    const ref = userDoc('owner');
    const writes = [
      { displayName: 'Ola', photoUrl: 'https://example.com/a.jpg' },
      { locale: 'pl' },
      { lastActiveAt: serverTimestamp() },
      {
        activeDaysCount: 1,
        lastActiveDay: '2027-01-01',
        appVersion: '1.0.7+46',
        platform: 'android',
        tanksCount: 2,
      },
      { blockedUserIds: arrayUnion('spammer') },
      {
        paywallStats: {
          lastSource: 'ai_scanner',
          lastSeenAt: serverTimestamp(),
          viewsCount: increment(1),
        },
      },
    ];
    for (const data of writes) {
      await assertSucceeds(setDoc(ref, data, { merge: true }));
    }
    await assertSucceeds(
      updateDoc(ref, {
        reviewPrompt: {
          attempts: 1,
          optedOut: false,
          lastRequestAt: Timestamp.now(),
        },
      }),
    );
    await assertSucceeds(getDoc(ref));
  });

  test('creating a new profile', async () => {
    await assertSucceeds(setDoc(userDoc('fresh'), newProfile('fresh')));
  });

  test('every subcollection the app uses', async () => {
    const tank = 'users/owner/aquariums/tank';
    const documents = [
      tank,
      ...[
        'water_parameters',
        'journal',
        'reminders',
        'water_changes',
        'stocking',
        'photos',
        'livestock',
        'ai_diagnostic_cases',
        'maintenance_tasks',
        'fertilizer_schedule',
      ].map((name) => `${tank}/${name}/item`),
      `${tank}/settings/care_schedule`,
      'users/owner/aquarium_tasks/item',
      'users/owner/water_tests/item',
      'users/owner/fertilizers/item',
      'users/owner/plant_scans/item',
    ];
    const db = dbFor('owner');
    for (const documentPath of documents) {
      const ref = doc(db, documentPath);
      await assertSucceeds(setDoc(ref, { name: 'x' }));
      await assertSucceeds(getDocs(collection(db, ref.parent.path)));
      await assertSucceeds(deleteDoc(ref));
    }
  });
});

describe('owner: forbidden writes to users/{uid}', () => {
  const protectedValues = {
    isPro: true,
    subscriptionPlan: 'lifetime',
    subscriptionStatus: 'active',
    proUntil: Timestamp.fromDate(new Date('2099-01-01')),
    orderId: 'GPA.fake',
    lastVerifiedAt: Timestamp.now(),
    purchaseToken: 'fake',
    appStoreOriginalTransactionId: '1',
    adminGrantedPro: true,
    isAdmin: true,
    role: 'admin',
    hasUsedTrial: false,
    successfulReferralsCount: 2,
  };

  for (const [field, value] of Object.entries(protectedValues)) {
    test(field, async () => {
      const ref = userDoc('owner');
      // A value that differs from the seed, otherwise nothing is affected.
      await assertFails(updateDoc(ref, { [field]: value }));
      await assertFails(
        setDoc(ref, { [field]: value, fcmTokens: ['t'] }, { merge: true }),
      );
    });
  }

  test('overwriting or deleting the whole document', async () => {
    const ref = userDoc('owner');
    await assertFails(setDoc(ref, { uid: 'owner', isPro: true }));
    await assertFails(setDoc(ref, { displayName: 'x' }));
    await assertFails(deleteDoc(ref));
  });

  test('creating a profile with entitlements', async () => {
    const ref = userDoc('fresh');
    for (const extra of [
      { isPro: true },
      { subscriptionStatus: 'active' },
      { proUntil: Timestamp.now() },
      { isAdmin: true },
    ]) {
      await assertFails(setDoc(ref, { ...newProfile('fresh'), ...extra }));
    }
  });

  test('another user cannot touch the profile or subcollections', async () => {
    await assertFails(
      updateDoc(userDoc('owner', 'stranger'), { displayName: 'x' }),
    );
    const other = doc(dbFor('stranger'), 'users/owner/aquariums/tank');
    await assertFails(getDoc(other));
    await assertFails(setDoc(other, { name: 'x' }));
  });
});

describe('app_config', () => {
  test('update documents are public, other configs are not', async () => {
    const db = env.unauthenticatedContext().firestore();
    // Reading a missing document must succeed too (ios_update is optional).
    await assertSucceeds(getDoc(doc(db, 'app_config', 'android_update')));
    await assertSucceeds(getDoc(doc(db, 'app_config', 'ios_update')));
    await assertFails(getDoc(doc(db, 'app_config', 'promo')));
    await assertFails(setDoc(doc(db, 'app_config', 'ios_update'), { a: 1 }));
  });
});

describe('admin panel', () => {
  test('grants and revokes PRO', async () => {
    const ref = userDoc('owner', 'admin');
    await assertSucceeds(
      setDoc(
        ref,
        {
          isPro: true,
          subscriptionStatus: 'pro',
          subscriptionPlan: 'manual',
          adminGrantedPro: true,
          adminGrantedBy: 'admin',
          adminGrantedAt: serverTimestamp(),
          proUntil: Timestamp.fromDate(new Date('2099-01-01')),
          proExpiryDate: deleteField(),
        },
        { merge: true },
      ),
    );
    await assertSucceeds(
      setDoc(
        ref,
        {
          isPro: false,
          subscriptionStatus: 'free',
          subscriptionPlan: deleteField(),
          proUntil: deleteField(),
          proExpiryDate: deleteField(),
          adminGrantedPro: deleteField(),
          adminGrantedBy: deleteField(),
          adminGrantedAt: deleteField(),
        },
        { merge: true },
      ),
    );
  });
});
