import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_options.dart';
import '../local_reminder_service.dart';

/// Topic every installation subscribes to (app-wide announcements).
const kPushGeneralTopic = 'all_users';

/// Marketing topic, only for users who opted in (App Store Guideline 4.5.4).
/// Promotional pushes must be sent here and never to [kPushGeneralTopic].
const kPushPromosTopic = 'promos';

/// `SharedPreferences` key of the marketing opt-in; absent means no consent.
const kPromoPushConsentKey = 'notifications_promos_enabled';

/// Devices remembered per user; keep below the limit in firestore.rules.
const kMaxFcmTokensPerUser = 10;

bool get _isMobile =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Runs in a separate isolate. The OS already displays `notification`
/// payloads, so nothing else is needed here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// Tokens to drop from `users/{uid}.fcmTokens` before adding [token].
List<String> staleFcmTokens(
  Object? stored, {
  required String token,
  String? previousToken,
}) {
  final others = [
    if (stored is List)
      for (final value in stored)
        if (value is String && value != token && value != previousToken) value,
  ];
  final overflow = others.length - (kMaxFcmTokensPerUser - 1);
  return [
    if (previousToken != null && previousToken != token) previousToken,
    if (overflow > 0) ...others.take(overflow),
  ];
}

abstract interface class PushTokenStore {
  Future<void> save(String userId, String token, {String? previousToken});

  Future<void> remove(String userId, String token);
}

class FirestorePushTokenStore implements PushTokenStore {
  const FirestorePushTokenStore();

  DocumentReference<Map<String, dynamic>> _user(String userId) =>
      FirebaseFirestore.instance.collection('users').doc(userId);

  @override
  Future<void> save(
    String userId,
    String token, {
    String? previousToken,
  }) async {
    final user = _user(userId);
    // The profile is created by AuthService / UserActivityService; creating it
    // here first would leave it without its required fields.
    final profile = await user
        .snapshots()
        .where((snapshot) => snapshot.exists)
        .timeout(const Duration(seconds: 30))
        .first;
    final stale = staleFcmTokens(
      profile.data()?['fcmTokens'],
      token: token,
      previousToken: previousToken,
    );
    if (stale.isNotEmpty) {
      await user.update({'fcmTokens': FieldValue.arrayRemove(stale)});
    }
    await user.set({
      'fcmTokens': FieldValue.arrayUnion([token]),
      'fcmUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> remove(String userId, String token) => _user(userId).update({
    'fcmTokens': FieldValue.arrayRemove([token]),
    'fcmUpdatedAt': FieldValue.serverTimestamp(),
  });
}

/// Firebase Cloud Messaging for Android and iOS. Every step is best effort:
/// a failure is logged and never reaches the caller.
class PushMessagingService {
  PushMessagingService({
    FirebaseMessaging? messaging,
    this._tokenStore = const FirestorePushTokenStore(),
    Stream<String?> Function()? userIdChanges,
    this._foregroundMessages,
    Future<void> Function()? awaitPermissionPrompt,
    Future<void> Function(int id, String? title, String? body)? showForeground,
    bool Function()? isSupported,
  }) : _injectedMessaging = messaging,
       _userIdChanges = userIdChanges ?? _firebaseUserIds,
       _awaitPermissionPrompt =
           awaitPermissionPrompt ?? _awaitLocalPermissionPrompt,
       _showForeground = showForeground ?? _showLocalNotification,
       _isSupported = isSupported ?? _firebaseAvailable;

  static final instance = PushMessagingService();

  final FirebaseMessaging? _injectedMessaging;
  final PushTokenStore _tokenStore;
  final Stream<String?> Function() _userIdChanges;
  final Stream<RemoteMessage>? _foregroundMessages;
  final Future<void> Function() _awaitPermissionPrompt;
  final Future<void> Function(int, String?, String?) _showForeground;
  final bool Function() _isSupported;

  FirebaseMessaging get _messaging =>
      _injectedMessaging ?? FirebaseMessaging.instance;

  Future<void>? _initialization;
  String? _userId;
  String? _token;

  static bool _firebaseAvailable() => _isMobile && Firebase.apps.isNotEmpty;

  static Stream<String?> _firebaseUserIds() =>
      FirebaseAuth.instance.authStateChanges().map((user) => user?.uid);

  static Future<void> _awaitLocalPermissionPrompt() =>
      LocalReminderService.instance.permissionPromptSettled;

  static Future<void> _showLocalNotification(
    int id,
    String? title,
    String? body,
  ) => LocalReminderService.instance.showPushMessage(
    id: id,
    title: title,
    body: body,
  );

  /// Must be called from `main`, before any message can arrive.
  static void registerBackgroundHandler() {
    if (!_isMobile) return;
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } on Object catch (error, stackTrace) {
      debugPrint('FCM background handler failed: $error\n$stackTrace');
    }
  }

  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    try {
      if (!_isSupported()) return;
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        // iOS presents foreground pushes itself. These options also apply to
        // local reminders: without them firebase_messaging would silence them.
        await _bestEffort(
          'presentation options',
          () => _messaging.setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          ),
        );
      }
      (_foregroundMessages ?? FirebaseMessaging.onMessage).listen(
        (message) => unawaited(_handleForegroundMessage(message)),
      );
      _messaging.onTokenRefresh.listen(
        (token) => unawaited(_useToken(token)),
        onError: (Object error) => debugPrint('FCM token refresh: $error'),
      );
      _userIdChanges().listen((userId) {
        _userId = userId;
        unawaited(_saveToken());
      });
      // Independent: an offline token request must not delay the prompt.
      await Future.wait([
        _bestEffort('token', _fetchToken),
        _bestEffort('permission', _requestPermission),
      ]);
    } on Object catch (error, stackTrace) {
      debugPrint('FCM initialization failed: $error\n$stackTrace');
    }
  }

  Future<bool> promoConsent() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(kPromoPushConsentKey) ?? false;
  }

  /// Stores the choice on this device and applies it to [kPushPromosTopic].
  /// Does not wait for FCM, so the switch also works offline.
  Future<void> setPromoConsent(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(kPromoPushConsentKey, enabled);
    // Without a token yet, _useToken applies the choice once it arrives.
    if (_token != null) unawaited(_syncPromoTopic());
  }

  /// The settings switch is only reachable while signed in, so the consent must
  /// not outlive the session.
  Future<void> revokePromoConsent() =>
      _bestEffort('promo consent removal', () => setPromoConsent(false));

  /// Detaches this device from the signed-in account; call before sign-out.
  Future<void> unregisterDevice() async {
    await revokePromoConsent();
    final userId = _userId;
    final token = _token;
    _userId = null;
    if (userId == null || token == null) return;
    await _bestEffort(
      'token removal',
      () =>
          _tokenStore.remove(userId, token).timeout(const Duration(seconds: 3)),
    );
  }

  Future<void> _fetchToken() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // getToken() throws until APNs has delivered the device token. If it
      // arrives even later, onTokenRefresh picks it up.
      for (
        var attempt = 0;
        await _messaging.getAPNSToken() == null;
        attempt++
      ) {
        if (attempt == 5) return;
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
    final token = await _messaging.getToken();
    if (token != null) await _useToken(token);
  }

  Future<void> _useToken(String token) async {
    final previousToken = _token;
    _token = token;
    await Future.wait([
      _saveToken(previousToken: previousToken),
      _bestEffort(
        'topic subscription',
        () => _messaging.subscribeToTopic(kPushGeneralTopic),
      ),
      _syncPromoTopic(),
    ]);
  }

  /// Unsubscribing without consent also repairs an opt-out that failed earlier.
  Future<void> _syncPromoTopic() => _bestEffort('promo topic', () async {
    if (await promoConsent()) {
      await _messaging.subscribeToTopic(kPushPromosTopic);
    } else {
      await _messaging.unsubscribeFromTopic(kPushPromosTopic);
    }
  });

  Future<void> _saveToken({String? previousToken}) async {
    final userId = _userId;
    final token = _token;
    if (userId == null || token == null) return;
    await _bestEffort(
      'token save',
      () => _tokenStore.save(userId, token, previousToken: previousToken),
    );
  }

  Future<void> _requestPermission() async {
    // flutter_local_notifications asks at startup; wait for that answer so the
    // user never gets a second dialog.
    await _awaitPermissionPrompt();
    final settings = await _messaging.getNotificationSettings();
    if (settings.authorizationStatus == AuthorizationStatus.notDetermined) {
      await _messaging.requestPermission();
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final notification = message.notification;
    if (notification == null) return;
    await _bestEffort(
      'foreground notification',
      () => _showForeground(
        (message.messageId ?? notification.title).hashCode & 0x7fffffff,
        notification.title,
        notification.body,
      ),
    );
  }

  Future<void> _bestEffort(String step, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error, stackTrace) {
      debugPrint('FCM $step failed: $error\n$stackTrace');
    }
  }
}
