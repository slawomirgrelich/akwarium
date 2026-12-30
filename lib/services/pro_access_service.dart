import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/global_promo_config.dart';
import '../models/user_data_model.dart';
import 'global_promo_service.dart';
import 'plan_limits.dart';
import 'referral_service.dart';
import 'subscription_sync_service.dart';

enum TrialActivationResult {
  activated,
  alreadyUsed,
  emailNotVerified,
  temporaryEmail,
  unavailable,
}

class ProAccessService extends ChangeNotifier {
  ProAccessService({
    UserDataModel? user,
    this.preferences,
    this.firebaseAuth,
    this.firestore,
    this.functions,
    this.promoStream,
    DateTime Function()? clock,
  }) : _user = user ?? const UserDataModel(uid: ''),
       _clock = clock ?? DateTime.now;

  static const proStatusKey = 'is_pro_active';
  static const _hasUsedTrialKey = 'has_used_trial';
  static const _hasUsedTrialFirestoreKey = 'has_used_trial_v1';
  static const _deviceIdKey = 'trial_device_id';
  static const freeAquariumLimit = PlanLimits.freeAquariums;
  static const freeTankPhotoLimit = PlanLimits.freeTankPhotos;
  static const freeFertilizerLimit = PlanLimits.freeFertilizerActiveItems;
  static const _temporaryEmailDomains = <String>{
    '10minutemail.com',
    '10minutemail.net',
    'dispostable.com',
    'guerrillamail.com',
    'maildrop.cc',
    'mailinator.com',
    'inboxkitten.com',
    'sharklasers.com',
    'temp-mail.org',
    'tempmail.com',
    'tempmail.dev',
    'yopmail.com',
  };

  UserDataModel _user;
  SharedPreferences? preferences;
  final FirebaseAuth? firebaseAuth;
  final FirebaseFirestore? firestore;
  final FirebaseFunctions? functions;

  /// Source of `app_config/promo`; defaults to Firestore for signed-in users.
  final Stream<GlobalPromoConfig> Function()? promoStream;
  final DateTime Function() _clock;
  SharedPreferences? _loadedPreferences;
  late final SubscriptionSyncService _subscriptionSync =
      SubscriptionSyncService(
        verifyPurchase: _verifyRestoredPurchase,
        clock: _clock,
      );
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _userDocumentSubscription;
  Timer? _proExpiryTimer;
  bool _trialExpired = false;
  String? _lastTrialError;
  GlobalPromoConfig _promo = GlobalPromoConfig.disabled;
  StreamSubscription<GlobalPromoConfig>? _promoSubscription;
  Timer? _promoTimer;

  /// PRO features are unlocked by a paid/trial plan or a global promotion.
  bool get isProUser => hasPaidPro || isGlobalPromoActive;

  /// PRO from the user's own subscription, trial or grant (no promotion).
  bool get hasPaidPro => _user.isProUser;

  bool get isGlobalPromoActive => _promo.isActiveAt(_clock());
  GlobalPromoConfig get globalPromo => _promo;
  UserDataModel get user => _user;
  bool get trialExpired => _trialExpired;
  String? get lastTrialError => _lastTrialError;

  bool consumeTrialExpired() {
    if (!_trialExpired) return false;
    _trialExpired = false;
    return true;
  }

  Future<void> init() async {
    final storedPreferences = await _getPreferences();
    final auth = _tryGetAuth();
    if (auth == null) {
      if (promoStream != null) _listenToPromo();
      await _applyStatus(uid: '', isPro: false, preferences: storedPreferences);
      return;
    }

    await _authSubscription?.cancel();
    _authSubscription = auth.authStateChanges().listen(_syncUser);
    await _syncUser(auth.currentUser);
  }

  Future<TrialActivationResult> startFreeTrial() async {
    _lastTrialError = null;
    final auth = _tryGetAuth();
    var currentUser = auth?.currentUser;
    if (currentUser == null) return TrialActivationResult.unavailable;

    try {
      await currentUser.reload();
      currentUser = auth?.currentUser;
    } on FirebaseAuthException catch (error) {
      _lastTrialError = _messageForFirebaseError(error);
      debugPrint(
        'Firebase Auth trial user refresh failed: code=${error.code}, '
        'message=${error.message}',
      );
      return TrialActivationResult.unavailable;
    }

    if (currentUser == null) {
      _lastTrialError = 'Sesja wygasła. Zaloguj się ponownie.';
      return TrialActivationResult.unavailable;
    }
    if (!currentUser.emailVerified) {
      _lastTrialError = 'Potwierdź adres e-mail, a następnie odśwież konto i spróbuj ponownie.';
      return TrialActivationResult.emailNotVerified;
    }

    final email = currentUser.email?.trim().toLowerCase() ?? '';
    if (_isTemporaryEmail(email)) {
      return TrialActivationResult.temporaryEmail;
    }

    final functions = _tryGetFunctions();
    if (functions == null) {
      _lastTrialError = 'Firebase Functions nie są dostępne.';
      return TrialActivationResult.unavailable;
    }

    try {
      final storedPreferences = await _getPreferences();
      if (storedPreferences.getBool(_hasUsedTrialKey) ?? false) {
        return TrialActivationResult.alreadyUsed;
      }

      final deviceId = await _getDeviceId();
      final result = await functions.httpsCallable('activateFreeTrial').call({
        'deviceId': deviceId,
      });
      final data = result.data;
      if (data is! Map || data['active'] != true) {
        throw StateError('Trial activation was not confirmed by the backend.');
      }
      _trialExpired = false;
      await storedPreferences.setBool(_hasUsedTrialKey, true);
      await _applyStatus(
        uid: currentUser.uid,
        isPro: true,
        preferences: await _getPreferences(),
      );
      await _completeReferralAfterActivation();
      return TrialActivationResult.activated;
    } on FirebaseFunctionsException catch (error) {
      if (error.code != 'already-exists') {
        _lastTrialError = _messageForFirebaseError(error);
        debugPrint(
          'Free PRO trial activation failed: code=${error.code}, '
          'message=${error.message}',
        );
        return TrialActivationResult.unavailable;
      }
      return TrialActivationResult.alreadyUsed;
    } catch (error) {
      _lastTrialError = _messageForFirebaseError(error);
      debugPrint('Free PRO trial activation failed: $error');
      return TrialActivationResult.unavailable;
    }
  }

  Future<void> verifyGooglePlayPurchase({
    required String productId,
    required String purchaseToken,
  }) async {
    final currentUser = _tryGetAuth()?.currentUser;
    final functions = _tryGetFunctions();
    if (currentUser == null || functions == null) {
      throw StateError('Zaloguj się ponownie, aby zweryfikować zakup.');
    }
    if (productId.trim().isEmpty || purchaseToken.trim().isEmpty) {
      throw ArgumentError('Brakuje identyfikatora produktu lub tokenu zakupu.');
    }
    final result = await functions
        .httpsCallable('verifyGooglePlayPurchase')
        .call({
          'productId': productId.trim(),
          'purchaseToken': purchaseToken.trim(),
        });
    final data = result.data;
    if (data is! Map || data['active'] != true) {
      throw StateError('Google Play nie potwierdził aktywnego zakupu PRO.');
    }
    await _applyStatus(
      uid: currentUser.uid,
      isPro: true,
      preferences: await _getPreferences(),
    );
    if (productId.trim() == 'akwarysta_pro_lifetime') {
      _proExpiryTimer?.cancel();
      _proExpiryTimer = null;
      _trialExpired = false;
    }
    await _completeReferralAfterActivation();
  }

  Future<void> verifyAppStorePurchase({
    required String productId,
    String? transactionId,
    String? signedTransaction,
  }) async {
    final currentUser = _tryGetAuth()?.currentUser;
    final functions = _tryGetFunctions();
    if (currentUser == null || functions == null) {
      throw StateError('Zaloguj się ponownie, aby zweryfikować zakup.');
    }
    final normalizedProductId = productId.trim();
    final normalizedTransactionId = transactionId?.trim() ?? '';
    final normalizedSignedTransaction = signedTransaction?.trim() ?? '';
    final hasTransactionId = RegExp(r'^\d+$').hasMatch(normalizedTransactionId);
    // StoreKit 2 passes a JWS; StoreKit 1 passes a receipt the backend ignores.
    final hasSignedTransaction =
        normalizedSignedTransaction.split('.').length == 3;
    if (normalizedProductId.isEmpty ||
        (!hasTransactionId && !hasSignedTransaction)) {
      throw ArgumentError('Brakuje identyfikatora produktu lub transakcji.');
    }
    final result = await functions.httpsCallable('verifyAppStorePurchase').call(
      {
        'productId': normalizedProductId,
        if (hasTransactionId) 'transactionId': normalizedTransactionId,
        if (hasSignedTransaction)
          'signedTransaction': normalizedSignedTransaction,
      },
    );
    final data = result.data;
    if (data is! Map || data['active'] != true) {
      throw StateError('App Store nie potwierdził aktywnego zakupu PRO.');
    }
    await _applyStatus(
      uid: currentUser.uid,
      isPro: true,
      preferences: await _getPreferences(),
    );
    if (normalizedProductId == 'akwarysta_pro_lifetime') {
      _proExpiryTimer?.cancel();
      _proExpiryTimer = null;
      _trialExpired = false;
    }
    await _completeReferralAfterActivation();
  }

  Future<void> _verifyRestoredPurchase(
    String uid,
    PurchaseDetails purchase,
  ) async {
    // The account may have changed while the store was restoring.
    if (_tryGetAuth()?.currentUser?.uid != uid) return;
    final token = purchase.verificationData.serverVerificationData;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await verifyAppStorePurchase(
        productId: purchase.productID,
        transactionId: purchase.purchaseID,
        signedTransaction: token,
      );
    } else {
      await verifyGooglePlayPurchase(
        productId: purchase.productID,
        purchaseToken: token,
      );
    }
  }

  Future<void> activateFreeTrial() async {
    await startFreeTrial();
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel());
    unawaited(_userDocumentSubscription?.cancel());
    unawaited(_promoSubscription?.cancel());
    _proExpiryTimer?.cancel();
    _promoTimer?.cancel();
    super.dispose();
  }

  Future<void> _syncUser(User? firebaseUser) async {
    _proExpiryTimer?.cancel();
    await _userDocumentSubscription?.cancel();
    _userDocumentSubscription = null;
    final storedPreferences = await _getPreferences();
    if (firebaseUser == null) {
      await _stopPromo();
      await _applyStatus(uid: '', isPro: false, preferences: storedPreferences);
      return;
    }
    _listenToPromo();

    final uid = firebaseUser.uid;
    var isPro = false;
    var expiredTrial = false;
    DateTime? proExpiryDate;
    Map<String, dynamic>? userData;
    final firestore = _tryGetFirestore();
    DocumentReference<Map<String, dynamic>>? userReference;
    if (firestore != null) {
      try {
        userReference = firestore.collection('users').doc(uid);
        final document = await userReference.get();
        if (!document.exists) {
          await userReference.set({
            'uid': uid,
            'email': firebaseUser.email,
            'isPro': false,
            'successfulReferralsCount': 0,
            'subscriptionStatus': 'free',
            'hasUsedTrial': false,
            _hasUsedTrialFirestoreKey: false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        } else {
          final data = document.data() ?? const <String, dynamic>{};
          userData = data;
          final access = proAccessStateFromUserData(data);
          proExpiryDate = access.proExpiryDate;
          isPro = access.isPro;
          expiredTrial = access.expiredTrial;
        }
      } catch (error) {
        debugPrint('Firestore PRO status sync failed for $uid: $error');
      }
    }

    if (_tryGetAuth()?.currentUser?.uid != uid) return;
    _trialExpired = expiredTrial;
    _scheduleProExpiry(uid, proExpiryDate);
    await _applyStatus(uid: uid, isPro: isPro, preferences: storedPreferences);
    if (userReference != null) {
      _listenToUserDocument(uid, userReference);
    }
    if (userData != null) {
      unawaited(
        _subscriptionSync.syncIfNeeded(
          uid: uid,
          userData: userData,
          preferences: storedPreferences,
        ),
      );
    }
  }

  void _listenToUserDocument(
    String uid,
    DocumentReference<Map<String, dynamic>> reference,
  ) {
    _userDocumentSubscription?.cancel();
    _userDocumentSubscription = reference.snapshots().listen(
      (snapshot) {
        if (_tryGetAuth()?.currentUser?.uid != uid) return;
        final data = snapshot.data() ?? const <String, dynamic>{};
        final access = proAccessStateFromUserData(data);
        _scheduleProExpiry(uid, access.proExpiryDate);
        final isPro = access.isPro;
        _trialExpired = access.expiredTrial;
        unawaited(
          _applyStatus(
            uid: uid,
            isPro: isPro,
            preferences: _loadedPreferences ?? preferences!,
          ),
        );
      },
      onError: (Object error) =>
          debugPrint('Firestore PRO status listener failed: $error'),
    );
  }

  void _listenToPromo() {
    if (_promoSubscription != null) return;
    Stream<GlobalPromoConfig>? stream;
    try {
      stream = promoStream?.call();
      if (stream == null) {
        final firestore = _tryGetFirestore();
        if (firestore != null) {
          stream = GlobalPromoService(firestore: firestore).watch();
        }
      }
    } catch (error) {
      debugPrint('Global promo is unavailable: $error');
    }
    if (stream == null) return;
    _promoSubscription = stream.listen(
      _applyPromo,
      onError: (Object error) =>
          debugPrint('Global promo listener failed: $error'),
    );
  }

  Future<void> _stopPromo() async {
    final subscription = _promoSubscription;
    _promoSubscription = null;
    await subscription?.cancel();
    _applyPromo(GlobalPromoConfig.disabled);
  }

  void _applyPromo(GlobalPromoConfig config) {
    final changed = config != _promo;
    _promo = config;
    _schedulePromoTransition();
    if (changed) notifyListeners();
  }

  /// Re-notifies listeners when the promotion starts or ends so gates update
  /// without an app restart.
  void _schedulePromoTransition() {
    _promoTimer?.cancel();
    _promoTimer = null;
    final now = _clock();
    final next = _promo.nextTransitionAfter(now);
    if (next == null) return;
    var delay = next.difference(now);
    if (delay.isNegative) delay = Duration.zero;
    if (delay > const Duration(days: 1)) delay = const Duration(days: 1);
    _promoTimer = Timer(delay, () {
      _schedulePromoTransition();
      notifyListeners();
    });
  }

  void _scheduleProExpiry(String uid, DateTime? expiresAt) {
    _proExpiryTimer?.cancel();
    if (expiresAt == null || !expiresAt.isAfter(DateTime.now().toUtc())) return;
    _proExpiryTimer = Timer(expiresAt.difference(DateTime.now().toUtc()), () {
      if (_tryGetAuth()?.currentUser?.uid != uid) return;
      unawaited(
        _getPreferences().then(
          (storedPreferences) => _applyStatus(
            uid: uid,
            isPro: false,
            preferences: storedPreferences,
          ),
        ),
      );
    });
  }

  bool _isTemporaryEmail(String email) {
    final atIndex = email.lastIndexOf('@');
    if (atIndex == -1) return true;
    return _temporaryEmailDomains.contains(email.substring(atIndex + 1));
  }

  String _messageForFirebaseError(Object error) {
    if (error is FirebaseFunctionsException) {
      return switch (error.code) {
        'unauthenticated' => 'Sesja wygasła. Zaloguj się ponownie.',
        'failed-precondition' =>
          error.message ?? 'Operacja nie jest dostępna w obecnym stanie konta.',
        'already-exists' => 'Ta opcja została już wykorzystana.',
        'permission-denied' => 'Brak uprawnień do wykonania operacji.',
        'unavailable' => 'Usługa jest chwilowo niedostępna. Spróbuj ponownie.',
        _ => error.message ?? 'Nie udało się potwierdzić statusu PRO.',
      };
    }
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-token-expired':
        case 'requires-recent-login':
          return 'Sesja wygasła. Zaloguj się ponownie i spróbuj jeszcze raz.';
        case 'network-request-failed':
          return 'Brak połączenia z internetem. Spróbuj ponownie.';
        default:
          return error.message ?? 'Nie udało się odświeżyć danych konta.';
      }
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Brak uprawnień do zapisu trialu w Firestore. Sprawdź reguły bezpieczeństwa.';
        case 'unauthenticated':
          return 'Sesja wygasła. Zaloguj się ponownie.';
        case 'unavailable':
          return 'Firestore jest chwilowo niedostępny. Spróbuj ponownie.';
        case 'network-request-failed':
          return 'Brak połączenia z internetem. Spróbuj ponownie.';
        default:
          return 'Firestore zwrócił błąd: ${error.code}.';
      }
    }
    return 'Nie udało się zapisać aktywacji trialu: $error';
  }

  Future<String> _getDeviceId() async {
    final storedPreferences = await _getPreferences();
    final existing = storedPreferences.getString(_deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final deviceId = List<String>.generate(
      32,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
    await storedPreferences.setString(_deviceIdKey, deviceId);
    return deviceId;
  }

  static ({bool isPro, DateTime? proExpiryDate, bool expiredTrial})
  proAccessStateFromUserData(Map<String, dynamic> data, {DateTime? now}) {
    final currentTime = (now ?? DateTime.now()).toUtc();
    final plan =
        data['subscriptionPlan']?.toString().toLowerCase().trim() ?? '';
    final isLifetime = plan == 'lifetime' && data['isPro'] == true;
    if (isLifetime) {
      return (isPro: true, proExpiryDate: null, expiredTrial: false);
    }

    DateTime? readDate(Object? value) {
      if (value is Timestamp) return value.toDate().toUtc();
      if (value is DateTime) return value.toUtc();
      return null;
    }

    final status = data['subscriptionStatus']?.toString().toLowerCase() ?? '';
    final trialEndsAt = readDate(data['trialEndsAt']);
    final proExpiryDate =
        readDate(data['proUntil']) ?? readDate(data['proExpiryDate']);
    final trialActive = trialEndsAt != null && trialEndsAt.isAfter(currentTime);
    final proGrantActive =
        proExpiryDate == null || proExpiryDate.isAfter(currentTime);
    final explicitlyPro =
        data['isPro'] == true || status == 'active' || status == 'pro';
    return (
      isPro:
          proGrantActive &&
          (trialActive || (status != 'trial' && explicitlyPro)),
      proExpiryDate: proExpiryDate,
      expiredTrial: status == 'trial' && trialEndsAt != null && !trialActive,
    );
  }

  Future<void> _completeReferralAfterActivation() async {
    if (_tryGetAuth()?.currentUser == null) return;
    try {
      await ReferralService().completeReferral();
    } on Object catch (error) {
      debugPrint('Referral completion failed: $error');
    }
  }

  Future<void> _applyStatus({
    required String uid,
    required bool isPro,
    required SharedPreferences preferences,
  }) async {
    await preferences.setBool(proStatusKey, isPro);
    if (_user.uid == uid && _user.isProUser == isPro) return;
    _user = _user.copyWith(uid: uid, isProUser: isPro);
    notifyListeners();
  }

  Future<SharedPreferences> _getPreferences() async {
    return _loadedPreferences ??=
        preferences ?? await SharedPreferences.getInstance();
  }

  FirebaseAuth? _tryGetAuth() {
    try {
      if (firebaseAuth == null && Firebase.apps.isEmpty) return null;
      return firebaseAuth ?? FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore? _tryGetFirestore() {
    try {
      return firestore ?? FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseFunctions? _tryGetFunctions() {
    try {
      return functions ?? FirebaseFunctions.instance;
    } catch (_) {
      return null;
    }
  }
}
