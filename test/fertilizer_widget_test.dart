import 'dart:convert';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_model.dart';
import 'package:akwarium/screens/fertilizing_today_screen.dart';
import 'package:akwarium/screens/tank_fertilizer_schedule_screen.dart';
import 'package:akwarium/services/care_reminder_sync.dart';
import 'package:akwarium/services/fertilizer_widget_service.dart';
import 'package:akwarium/services/fertilizer_widget_snapshot.dart';
import 'package:akwarium/services/notification_deep_link.dart';
import 'package:akwarium/widgets/care_reminder_host.dart';
import 'package:akwarium/widgets/fertilizer_widget_host.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tank_fertilizer_schedule_test.dart' show scheduleEntry;
import 'tank_fertilizer_schedule_widget_test.dart'
    show MemoryScheduleRepository;

const _channel = MethodChannel('home_widget');
const _tank = (id: 'tank-a', name: 'Roślinniak');

/// Records home_widget calls; [launchUri] simulates a cold start from a tap.
List<MethodCall> _mockHomeWidget({String? launchUri}) {
  final calls = <MethodCall>[];
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_channel, (call) async {
    calls.add(call);
    return call.method == 'initiallyLaunchedFromHomeWidget' ? launchUri : true;
  });
  messenger.setMockStreamHandler(
    const EventChannel('home_widget/updates'),
    MockStreamHandler.inline(onListen: (_, _) {}),
  );
  addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  return calls;
}

Map<String, dynamic> _lastPublished(List<MethodCall> calls) {
  final save = calls.lastWhere((call) => call.method == 'saveWidgetData');
  final data = (save.arguments as Map)['data'] as String;
  return jsonDecode(data) as Map<String, dynamic>;
}

void main() {
  final pl = lookupAppLocalizations(const Locale('pl'));
  // Monday, local time.
  final now = DateTime(2025, 3, 10, 12);

  setUpAll(() => initializeDateFormatting('pl'));

  List<Map<String, dynamic>> days(Map<String, Object?> snapshot) =>
      (jsonDecode(jsonEncode(snapshot))['days'] as List)
          .cast<Map<String, dynamic>>();

  group('buildFertilizerWidgetSnapshot', () {
    test('lists due doses of the active tank only', () {
      final snapshot = buildFertilizerWidgetSnapshot(
        tank: _tank,
        entries: [
          scheduleEntry('a', name: 'Potas', dose: 5),
          scheduleEntry('b', name: 'Fosfor', dose: 1.5, sortOrder: 1),
          scheduleEntry('x', tankId: 'tank-b', name: 'Obcy'),
        ],
        waterChangeDates: const [],
        now: now,
        l10n: pl,
      );

      final today = days(snapshot).first;
      expect(
        fertilizerWidgetLink(Uri.parse(snapshot['scheduleUri'] as String)),
        NotificationDeepLink.fertilizerSchedule(_tank.id),
      );
      expect(days(snapshot), hasLength(fertilizerWidgetDays));
      expect(today['date'], '2025-03-10');
      expect(today['status'], 'due');
      expect(today['statusText'], 'Do podania dziś: 2');
      expect(today['lines'], ['Potas — 5 ml', 'Fosfor — 1.5 ml']);
    });

    test('reports all given and the next dose after recording', () {
      final snapshot = buildFertilizerWidgetSnapshot(
        tank: _tank,
        entries: [scheduleEntry('a', name: 'Potas', lastAppliedAt: now)],
        waterChangeDates: const [],
        now: now,
        l10n: pl,
      );

      final [today, tomorrow, ...] = days(snapshot);
      expect(today['status'], 'done');
      expect(today['statusText'], 'Wszystko podane');
      expect(today['heading'], 'Najbliższe: jutro');
      expect(today['lines'], ['Potas — 2 ml']);
      // Rolled over natively at midnight without opening the app.
      expect(tomorrow['status'], 'due');
    });

    test('covers water change skips and truncates long lists', () {
      final skipped = days(
        buildFertilizerWidgetSnapshot(
          tank: _tank,
          entries: [scheduleEntry('a', skipOnWaterChangeDay: true)],
          waterChangeDates: [now],
          now: now,
          l10n: pl,
        ),
      ).first;
      final many = days(
        buildFertilizerWidgetSnapshot(
          tank: _tank,
          entries: [for (var i = 0; i < 5; i++) scheduleEntry('$i')],
          waterChangeDates: const [],
          now: now,
          l10n: pl,
        ),
      ).first;

      expect(skipped['status'], 'skipped');
      expect(skipped['heading'], 'Najbliższe: jutro');
      expect(many['lines'], hasLength(3));
      expect((many['lines'] as List).last, '+3 więcej');
    });

    test('explains a missing tank or schedule', () {
      Map<String, Object?> build(CareTankRef? tank) =>
          buildFertilizerWidgetSnapshot(
            tank: tank,
            entries: const [],
            waterChangeDates: const [],
            now: now,
            l10n: pl,
          );

      expect(build(null)['message'], 'Dodaj akwarium w aplikacji');
      expect(days(build(_tank)).first['status'], 'noSchedule');
    });
  });

  test('widget URI round-trips the deep link', () {
    const link = NotificationDeepLink(
      NotificationDeepLinkKind.fertilizingToday,
      'tank a/1',
    );
    final uri = Uri.parse(fertilizerWidgetUri(link).toString());

    expect(uri.queryParameters, contains('homeWidget'));
    expect(fertilizerWidgetLink(uri), link);
    expect(fertilizerWidgetLink(Uri.parse('https://example.com')), isNull);
  });

  test('widget deep link lists its tank first', () {
    final screen = resolveCareDeepLink(
      const NotificationDeepLink(
        NotificationDeepLinkKind.fertilizingToday,
        'b',
      ),
      const [ScheduleTankRef('a', 'A'), ScheduleTankRef('b', 'B')],
    );

    expect(
      (screen! as FertilizingTodayScreen).tanks.map((tank) => tank.id),
      ['b', 'a'],
    );
  });

  testWidgets(
    'host publishes on start and after recording, and opens the tapped link',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final link = NotificationDeepLink(
        NotificationDeepLinkKind.fertilizingToday,
        _tank.id,
      );
      final calls = _mockHomeWidget(
        launchUri: fertilizerWidgetUri(link).toString(),
      );
      final repository = MemoryScheduleRepository([scheduleEntry('a')]);
      final deepLinks = NotificationDeepLinkController();
      final provider = AquariumProvider(
        aquariums: [
          AquariumProfile(
            id: _tank.id,
            name: _tank.name,
            volumeNetLiters: 60,
            setupDate: DateTime(2024),
            type: TankType.planted,
          ),
        ],
      );

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(
            locale: const Locale('pl'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: FertilizerWidgetHost(
              service: FertilizerWidgetService(clock: () => now),
              repository: repository,
              deepLinks: deepLinks,
              isSignedIn: () => true,
              clock: () => now,
              child: const SizedBox(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(deepLinks.pending.value, link);
      expect(_lastPublished(calls)['tankName'], _tank.name);
      expect((_lastPublished(calls)['days'] as List).first['status'], 'due');
      expect(calls.map((call) => call.method), contains('updateWidget'));

      await repository.recordApplication(
        tankId: _tank.id,
        entries: repository.entries(_tank.id),
        appliedAt: now,
        title: 'Nawożenie',
      );
      await tester.pump(const Duration(seconds: 1));

      expect((_lastPublished(calls)['days'] as List).first['status'], 'done');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'signing out removes tank data from the widget',
    (tester) async {
      final calls = _mockHomeWidget();
      final service = FertilizerWidgetService(clock: () => now);

      await service.clearWhenSignedOut(Stream.value(null));
      await tester.pump();

      final save = calls.firstWhere((call) => call.method == 'saveWidgetData');
      expect((save.arguments as Map)['data'], isNull);
      expect(calls.map((call) => call.method), contains('updateWidget'));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'iOS publishes and clears shared data without Android alarms',
    (tester) async {
      final calls = _mockHomeWidget();
      final service = FertilizerWidgetService();
      await service.publish({'tankName': _tank.name});
      expect(_lastPublished(calls)['tankName'], _tank.name);
      await service.clear();

      expect(calls.map((call) => call.method), [
        'saveWidgetData',
        'updateWidget',
        'saveWidgetData',
        'updateWidget',
      ]);
      for (final call in calls) {
        final args = call.arguments as Map;
        if (call.method == 'saveWidgetData') {
          expect(args['appGroupId'], 'group.com.slawek.grelich.akwarium');
          expect(args['id'], 'fertilizer_widget');
        } else {
          expect(args['ios'], 'FertilizerWidget');
        }
      }
      expect((calls[2].arguments as Map)['data'], isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
