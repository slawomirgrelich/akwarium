import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_model.dart';
import 'package:akwarium/models/tank_care_schedule.dart';
import 'package:akwarium/screens/water_change_simulator_screen.dart';
import 'package:akwarium/services/tank_care_schedule_service.dart';
import 'package:akwarium/widgets/dashboard_water_change_tile.dart';
import 'package:akwarium/widgets/tank_care_schedule_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tank_fertilizer_schedule_test.dart' show scheduleEntry;
import 'tank_fertilizer_schedule_widget_test.dart'
    show MemoryScheduleRepository, app;

final saveTime = DateTime(2026, 3, 10, 12);

TankCareScheduleStore storeWith(TankCareSchedule? schedule) {
  final cache = _MemoryCache();
  if (schedule != null) cache.data[schedule.tankId] = schedule.toJson();
  return TankCareScheduleStore(
    cache: cache,
    remote: () => null,
    clock: () => saveTime,
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('TankCareScheduleForm', () {
    Future<List<TankCareSchedule>> pumpForm(
      WidgetTester tester, {
      bool pro = false,
      TankCareSchedule? initial,
    }) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final submitted = <TankCareSchedule>[];
      await tester.pumpWidget(
        app(
          Scaffold(
            body: TankCareScheduleForm(
              initial: initial ?? TankCareSchedule(tankId: 'tank-a'),
              isPro: pro,
              onSubmit: submitted.add,
              clock: () => saveTime,
            ),
          ),
          pro: pro,
        ),
      );
      await tester.pump();
      return submitted;
    }

    Future<void> save(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(const Key('care-save')));
      await tester.tap(find.byKey(const Key('care-save')));
      await tester.pump();
    }

    testWidgets('rejects intervals outside 1-30 days', (tester) async {
      final submitted = await pumpForm(tester);
      for (final value in ['0', '31', 'abc']) {
        await tester.enterText(
          find.byKey(const Key('care-interval-field')),
          value,
        );
        await save(tester);
        expect(find.text('Podaj liczbę dni od 1 do 30'), findsOneWidget);
      }
      expect(submitted, isEmpty);

      await tester.enterText(
        find.byKey(const Key('care-interval-field')),
        '10',
      );
      await save(tester);
      expect(submitted.single.intervalDays, 10);
      expect(submitted.single.waterChangeEnabled, isTrue);
    });

    testWidgets('"no schedule" saves without validating the interval', (
      tester,
    ) async {
      final submitted = await pumpForm(
        tester,
        initial: TankCareSchedule(tankId: 'tank-a', intervalDays: 5),
      );
      await tester.enterText(find.byKey(const Key('care-interval-field')), '0');
      await tester.tap(find.byKey(const Key('care-no-schedule')));
      await tester.pump();
      await save(tester);
      expect(submitted.single.waterChangeEnabled, isFalse);
      expect(submitted.single.intervalDays, 5);
    });

    testWidgets('interval chips fill the field', (tester) async {
      final submitted = await pumpForm(tester);
      await tester.tap(find.byKey(const Key('care-interval-3')));
      await tester.pump();
      await save(tester);
      expect(submitted.single.intervalDays, 3);
    });

    testWidgets('Free note is shown only without PRO', (tester) async {
      await pumpForm(tester);
      expect(find.byKey(const Key('care-free-note')), findsOneWidget);
      await pumpForm(tester, pro: true);
      expect(find.byKey(const Key('care-free-note')), findsNothing);
    });
  });

  group('Water change simulator schedule', () {
    Future<AquariumProvider> pumpSimulator(
      WidgetTester tester, {
      required TankCareScheduleStore store,
      MemoryScheduleRepository? repository,
    }) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final provider = AquariumProvider(
        aquariums: [
          AquariumProfile(
            id: 'tank-a',
            name: 'Akwarium testowe',
            volumeNetLiters: 100,
            setupDate: DateTime(2026, 1, 1),
            type: TankType.planted,
          ),
        ],
        activeAquariumId: 'tank-a',
      );
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: app(
            WaterChangeSimulatorScreen(
              careStore: store,
              fertilizerRepository: repository ?? MemoryScheduleRepository(),
              clock: () => saveTime,
            ),
          ),
        ),
      );
      await tester.pump();
      return provider;
    }

    Future<void> saveChange(WidgetTester tester) async {
      final button = find.byKey(const Key('saveWaterChangeButton'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump();
      await tester.pump();
    }

    testWidgets('recalculates the next date from the saved change', (
      tester,
    ) async {
      final store = storeWith(
        TankCareSchedule(
          tankId: 'tank-a',
          intervalDays: 5,
          updatedAt: DateTime(2026, 3, 1),
        ),
      );
      final provider = await pumpSimulator(tester, store: store);
      await saveChange(tester);

      expect(provider.waterChanges, hasLength(1));
      expect(find.byKey(const Key('waterChangeSaveOutcome')), findsOneWidget);
      // 10.03 + 5 days at the default 18:00.
      expect(find.textContaining('Kolejna podmiana:'), findsOneWidget);
      expect(find.textContaining('15 mar'), findsWidgets);
      expect(find.textContaining('18:00'), findsWidgets);
    });

    testWidgets('a tank without a schedule gets no next date', (tester) async {
      final store = storeWith(
        TankCareSchedule(
          tankId: 'tank-a',
          waterChangeEnabled: false,
          updatedAt: DateTime(2026, 3, 1),
        ),
      );
      await pumpSimulator(tester, store: store);
      await saveChange(tester);

      expect(
        find.text(
          'Zbiornik bez harmonogramu podmian – nie planujemy kolejnego terminu.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Kolejna podmiana:'), findsNothing);
    });

    testWidgets('lists doses skipped because of the water change', (
      tester,
    ) async {
      final repository = MemoryScheduleRepository([
        scheduleEntry('a', name: 'Makro', skipOnWaterChangeDay: true),
        scheduleEntry('b', name: 'Mikro', sortOrder: 1),
      ]);
      await pumpSimulator(
        tester,
        store: storeWith(null),
        repository: repository,
      );
      await saveChange(tester);

      expect(
        find.text('Pominięte dziś (dzień podmiany): Makro'),
        findsOneWidget,
      );
    });
  });

  group('DashboardWaterChangeTile', () {
    Future<void> pumpTile(
      WidgetTester tester, {
      required int days,
      int interval = 7,
      bool disabled = false,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: DashboardWaterChangeTile(
              daysSinceChange: days,
              intervalDays: interval,
              scheduleDisabled: disabled,
            ),
          ),
        ),
      );
    }

    testWidgets('uses the tank interval for "tomorrow"', (tester) async {
      await pumpTile(tester, days: 2, interval: 3);
      expect(find.text('Planowana podmiana jutro.'), findsOneWidget);
    });

    testWidgets('shows "no schedule" instead of a warning', (tester) async {
      await pumpTile(tester, days: 40, disabled: true);
      expect(find.text('Bez harmonogramu podmian'), findsOneWidget);
    });
  });
}

class _MemoryCache implements TankCareScheduleCache {
  final data = <String, Map<String, dynamic>>{};

  @override
  Future<Map<String, dynamic>?> read(String tankId) async => data[tankId];

  @override
  Future<void> write(String tankId, Map<String, dynamic> json) async =>
      data[tankId] = json;
}
