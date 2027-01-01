import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akwarium/services/push_messaging_service.dart';

class _Settings implements NotificationSettings {
  _Settings(this.authorizationStatus);

  @override
  final AuthorizationStatus authorizationStatus;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Messaging implements FirebaseMessaging {
  _Messaging(this.status);

  final AuthorizationStatus status;
  final refresh = StreamController<String>();
  final topics = <String>[];
  final promoCalls = <String>[];
  var permissionRequests = 0;

  @override
  Stream<String> get onTokenRefresh => refresh.stream;

  @override
  Future<String?> getToken({
    String? vapidKey,
    String? serviceWorkerScriptPath,
  }) async => 'token-1';

  @override
  Future<void> subscribeToTopic(String topic) async {
    topics.add(topic);
    if (topic == kPushPromosTopic) promoCalls.add('subscribe');
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) async {
    expect(topic, kPushPromosTopic);
    promoCalls.add('unsubscribe');
  }

  @override
  Future<NotificationSettings> getNotificationSettings() async =>
      _Settings(status);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #requestPermission) {
      permissionRequests++;
      return Future<NotificationSettings>.value(_Settings(status));
    }
    return super.noSuchMethod(invocation);
  }
}

class _Store implements PushTokenStore {
  final log = <String>[];

  @override
  Future<void> save(
    String userId,
    String token, {
    String? previousToken,
  }) async => log.add('save $userId $token ${previousToken ?? '-'}');

  @override
  Future<void> remove(String userId, String token) async =>
      log.add('remove $userId $token');
}

void main() {
  late _Store store;
  late StreamController<String?> users;
  late StreamController<RemoteMessage> messages;
  late List<String> shown;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = _Store();
    users = StreamController<String?>();
    messages = StreamController<RemoteMessage>();
    shown = [];
  });

  PushMessagingService service(_Messaging messaging) => PushMessagingService(
    messaging: messaging,
    tokenStore: store,
    userIdChanges: () => users.stream,
    foregroundMessages: messages.stream,
    awaitPermissionPrompt: () async {},
    showForeground: (_, title, body) async => shown.add('$title|$body'),
    isSupported: () => true,
  );

  test('token follows sign-in, refresh and sign-out', () async {
    final messaging = _Messaging(AuthorizationStatus.authorized);
    final push = service(messaging);
    await push.initialize();
    expect(store.log, isEmpty, reason: 'nobody is signed in yet');
    expect(messaging.topics, [kPushGeneralTopic]);

    users.add('ola');
    await pumpEventQueue();
    messaging.refresh.add('token-2');
    await pumpEventQueue();
    await push.unregisterDevice();

    expect(store.log, [
      'save ola token-1 -',
      'save ola token-2 token-1',
      'remove ola token-2',
    ]);
    expect(messaging.permissionRequests, 0);
  });

  test('promos topic is off until the user opts in, and can be left', () async {
    final messaging = _Messaging(AuthorizationStatus.authorized);
    final push = service(messaging);
    await push.initialize();
    expect(await push.promoConsent(), isFalse);
    expect(messaging.topics, [kPushGeneralTopic]);

    await push.setPromoConsent(true);
    await pumpEventQueue();
    await push.setPromoConsent(false);
    await pumpEventQueue();

    expect(messaging.promoCalls, ['unsubscribe', 'subscribe', 'unsubscribe']);
    expect(await push.promoConsent(), isFalse);
  });

  test('a stored promo consent is applied once the token arrives', () async {
    SharedPreferences.setMockInitialValues({kPromoPushConsentKey: true});
    final messaging = _Messaging(AuthorizationStatus.authorized);
    await service(messaging).initialize();
    expect(messaging.topics, [kPushGeneralTopic, kPushPromosTopic]);
  });

  test('signing out withdraws the promo consent', () async {
    SharedPreferences.setMockInitialValues({kPromoPushConsentKey: true});
    final messaging = _Messaging(AuthorizationStatus.authorized);
    final push = service(messaging);
    await push.initialize();
    await push.unregisterDevice();
    await pumpEventQueue();

    expect(messaging.promoCalls, ['subscribe', 'unsubscribe']);
    expect(await push.promoConsent(), isFalse);
  });

  test('asks for permission only while undetermined', () async {
    final messaging = _Messaging(AuthorizationStatus.notDetermined);
    await service(messaging).initialize();
    expect(messaging.permissionRequests, 1);
  });

  test('shows a foreground message with title and body', () async {
    await service(_Messaging(AuthorizationStatus.authorized)).initialize();
    messages
      ..add(const RemoteMessage(data: {'silent': '1'}))
      ..add(
        const RemoteMessage(
          notification: RemoteNotification(title: 'Nowość', body: 'Treść'),
        ),
      );
    await pumpEventQueue();
    expect(shown, ['Nowość|Treść']);
  }, skip: defaultTargetPlatform != TargetPlatform.android);

  test('does nothing without Firebase', () async {
    final push = PushMessagingService();
    await push.initialize();
    await push.unregisterDevice();
  });

  test('drops the replaced and the oldest tokens', () {
    final stored = [for (var i = 0; i < kMaxFcmTokensPerUser; i++) 't$i'];
    expect(staleFcmTokens(stored, token: 'new'), ['t0']);
    expect(staleFcmTokens(['a', 'old'], token: 'new', previousToken: 'old'), [
      'old',
    ]);
    expect(staleFcmTokens(null, token: 'new'), isEmpty);
  });
}
