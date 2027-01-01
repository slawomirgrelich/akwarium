import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/local_reminder_service.dart';
import 'package:akwarium/screens/notification_settings_screen.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:akwarium/services/push_messaging_service.dart';
import 'package:akwarium/services/reactivation_reminder_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const notificationsChannel = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );
  final original = ReactivationReminderService.instance;

  setUpAll(() {
    // The diagnostics card talks to the notifications plugin; give it a
    // host-side Android implementation with an inert method channel.
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notificationsChannel, (call) async {
          switch (call.method) {
            case 'initialize':
              return true;
            case 'pendingNotificationRequests':
            case 'getActiveNotifications':
              return <Object?>[];
            default:
              return null;
          }
        });
  });

  tearDownAll(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notificationsChannel, null),
  );

  tearDown(() => ReactivationReminderService.instance = original);

  Future<SharedPreferences> pumpScreen(
    WidgetTester tester, {
    Map<String, Object> initial = const {},
    Locale locale = const Locale('pl'),
  }) async {
    SharedPreferences.setMockInitialValues(initial);
    final preferences = await SharedPreferences.getInstance();
    ReactivationReminderService.instance = ReactivationReminderService(
      preferences: preferences,
      schedule: (_) async => NotificationScheduleResult.scheduled,
      cancel: (_) async {},
    );
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ChangeNotifierProvider<ProAccessService>(
        create: (_) => ProAccessService(),
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const NotificationSettingsScreen(),
        ),
      ),
    );
    // Lets the plugin-backed diagnostics settle (their timeouts are ≤ 3 s).
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    return preferences;
  }

  Finder reactivationSwitch() =>
      find.byKey(const Key('reactivationReminderSwitch'));

  bool switchValue(WidgetTester tester) =>
      tester.widget<SwitchListTile>(reactivationSwitch()).value;

  testWidgets('reactivation switch is on by default for Free users', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.scrollUntilVisible(reactivationSwitch(), 200);
    expect(reactivationSwitch(), findsOneWidget);
    expect(switchValue(tester), isTrue);
    expect(find.text('Przypomnienie po dłuższej przerwie'), findsOneWidget);
  });

  testWidgets('toggling the switch persists the setting both ways', (
    tester,
  ) async {
    final preferences = await pumpScreen(tester);

    await tester.scrollUntilVisible(reactivationSwitch(), 200);
    await tester.tap(reactivationSwitch());
    await tester.pumpAndSettle();
    expect(switchValue(tester), isFalse);
    expect(
      preferences.getBool(ReactivationReminderService.enabledKey),
      isFalse,
    );

    await tester.tap(reactivationSwitch());
    await tester.pumpAndSettle();
    expect(switchValue(tester), isTrue);
    expect(preferences.getBool(ReactivationReminderService.enabledKey), isTrue);
  });

  testWidgets('promo switch is off by default and persists the opt-in', (
    tester,
  ) async {
    final preferences = await pumpScreen(tester);
    final promoSwitch = find.byKey(const Key('promoPushSwitch'));

    await tester.scrollUntilVisible(promoSwitch, 200);
    expect(tester.widget<SwitchListTile>(promoSwitch).value, isFalse);
    expect(find.text('Nowości i promocje'), findsOneWidget);

    await tester.tap(promoSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(promoSwitch).value, isTrue);
    expect(preferences.getBool(kPromoPushConsentKey), isTrue);
  });

  testWidgets('restores a previously disabled switch (EN)', (tester) async {
    await pumpScreen(
      tester,
      initial: {ReactivationReminderService.enabledKey: false},
      locale: const Locale('en'),
    );

    await tester.scrollUntilVisible(reactivationSwitch(), 200);
    expect(switchValue(tester), isFalse);
    expect(find.text('Reminder after a longer break'), findsOneWidget);
  });
}
