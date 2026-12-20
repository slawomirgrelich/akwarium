import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_model.dart';
import 'package:akwarium/models/tank_care_schedule.dart';
import 'package:akwarium/screens/water_change_simulator_screen.dart';
import 'package:akwarium/services/tank_care_schedule_service.dart';
import 'package:akwarium/services/water_change_simulator_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _MemoryCareCache implements TankCareScheduleCache {
  final data = <String, Map<String, dynamic>>{};

  @override
  Future<Map<String, dynamic>?> read(String tankId) async => data[tankId];

  @override
  Future<void> write(String tankId, Map<String, dynamic> json) async =>
      data[tankId] = json;
}

void main() {
  test('calculates liters and concentration after a partial change', () {
    final result = simulateWaterChange(
      netVolumeLiters: 120,
      changePercent: 30,
      currentConcentration: 40,
      replacementConcentration: 0,
    );

    expect(result.changeLiters, 36);
    expect(result.estimatedConcentration, closeTo(28, 0.0001));
    expect(result.guidance, WaterChangeGuidance.routine);
  });

  test('uses replacement-water concentration during dilution', () {
    final result = simulateWaterChange(
      netVolumeLiters: 120,
      changePercent: 50,
      currentConcentration: 40,
      replacementConcentration: 5,
    );

    expect(result.changeLiters, 60);
    expect(result.estimatedConcentration, closeTo(22.5, 0.0001));
    expect(result.guidance, WaterChangeGuidance.caution);
  });

  test('handles zero volume, missing measurements and extreme percentages', () {
    final missingVolume = simulateWaterChange(
      netVolumeLiters: 0,
      changePercent: 30,
      currentConcentration: 20,
    );
    expect(missingVolume.changeLiters, 0);
    expect(missingVolume.estimatedConcentration, isNull);
    expect(missingVolume.guidance, WaterChangeGuidance.missingVolume);

    final missingMeasurement = simulateWaterChange(
      netVolumeLiters: 100,
      changePercent: 30,
      currentConcentration: null,
    );
    expect(missingMeasurement.estimatedConcentration, isNull);
    expect(missingMeasurement.guidance, WaterChangeGuidance.missingMeasurement);

    final fullChange = simulateWaterChange(
      netVolumeLiters: 100,
      changePercent: 100,
      currentConcentration: 50,
    );
    expect(fullChange.changeLiters, 100);
    expect(fullChange.estimatedConcentration, 0);
    expect(fullChange.guidance, WaterChangeGuidance.large);
  });

  test('clamps percentages and avoids NaN or infinity', () {
    final tooLarge = simulateWaterChange(
      netVolumeLiters: 100,
      changePercent: 150,
      currentConcentration: 10,
    );
    expect(tooLarge.changePercent, 100);
    expect(tooLarge.changeLiters, 100);

    final invalid = simulateWaterChange(
      netVolumeLiters: double.nan,
      changePercent: double.nan,
      currentConcentration: double.infinity,
    );
    expect(invalid.changePercent, 0);
    expect(invalid.changeLiters, 0);
    expect(invalid.estimatedConcentration, isNull);
    expect(invalid.changeLiters.isNaN, isFalse);
    expect(invalid.changeLiters.isInfinite, isFalse);
  });

  testWidgets('updates the preview and saves the simulated water change', (
    tester,
  ) async {
    final provider = AquariumProvider(
      aquariums: [
        AquariumProfile(
          id: 'tank-1',
          name: 'Akwarium testowe',
          volumeNetLiters: 120,
          setupDate: DateTime(2026, 1, 1),
          type: TankType.planted,
        ),
      ],
      activeAquariumId: 'tank-1',
      waterTests: [
        WaterTest(
          id: 'test-1',
          aquariumId: 'tank-1',
          date: DateTime(2026, 12, 1),
          no3: 40,
        ),
      ],
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          locale: Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WaterChangeSimulatorScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Symulator podmiany wody'), findsOneWidget);
    expect(find.text('28 mg/l'), findsOneWidget);

    await tester.tap(find.text('50%'));
    await tester.pump();
    expect(find.text('60 l'), findsOneWidget);
    expect(find.text('20 mg/l'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('saveWaterChangeButton')),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('saveWaterChangeButton')));
    await tester.pump();

    expect(provider.waterChanges, hasLength(1));
    expect(provider.waterChanges.single.volumeLiters, 60);
    expect(provider.journalEntries.single.type, 'waterChange');
    expect(
      find.text(
        'Podmiana dodana. Historia jest synchronizowana z kontem po przywróceniu połączenia.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('schedule card re-reads the saved schedule instead of defaults', (
    tester,
  ) async {
    final cache = _MemoryCareCache();
    final store = TankCareScheduleStore(cache: cache, remote: () => null);
    // Defaults cached earlier in the session (e.g. before sign-in).
    await store.load('tank-1');
    expect(store.peek('tank-1').isConfigured, isFalse);
    cache.data['tank-1'] = TankCareSchedule(
      tankId: 'tank-1',
      intervalDays: 10,
      updatedAt: DateTime(2026, 3, 1),
    ).toJson();

    final provider = AquariumProvider(
      aquariums: [
        AquariumProfile(
          id: 'tank-1',
          name: 'Akwarium testowe',
          volumeNetLiters: 120,
          setupDate: DateTime(2026, 1, 1),
          type: TankType.planted,
        ),
      ],
      activeAquariumId: 'tank-1',
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WaterChangeSimulatorScreen(careStore: store),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = lookupAppLocalizations(const Locale('pl'));
    expect(find.text(l10n.careDefaultSchedule), findsNothing);
    expect(find.text(l10n.careIntervalDays(10)), findsOneWidget);

    await store.save(store.peek('tank-1').copyWith(waterChangeEnabled: false));
    await tester.pumpAndSettle();
    expect(find.text(l10n.careNoSchedule), findsOneWidget);
    expect(find.text(l10n.careNoScheduleHint), findsOneWidget);
  });

  testWidgets('shows a safe empty state without an aquarium provider', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WaterChangeSimulatorScreen(),
      ),
    );
    await tester.pump();

    expect(find.text('Dodaj akwarium, aby rozpocząć'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
