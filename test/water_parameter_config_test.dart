import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_firestore_model.dart';
import 'package:akwarium/models/aquarium_model.dart' as local;
import 'package:akwarium/models/water_parameter_config.dart';
import 'package:akwarium/models/water_standards.dart';
import 'package:akwarium/widgets/water_parameter_config_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('presets support basic, full and no-tests modes', () {
    expect(WaterParameterConfig.basic().isEnabled(TrackedWaterParameter.ph), isTrue);
    expect(
      WaterParameterConfig.basic().isEnabled(TrackedWaterParameter.chlorine),
      isFalse,
    );
    expect(
      WaterParameterConfig.full().enabled,
      containsAll(TrackedWaterParameter.values),
    );
    expect(const WaterParameterConfig.none().testsDisabled, isTrue);
  });

  test('missing legacy config remains full while an empty list is persisted', () {
    final legacy = AquariumModel.fromMap({
      'id': 'tank',
      'name': 'Legacy',
      'capacityLiters': 100,
      'type': 'freshwater',
    });
    expect(legacy.waterParameterConfig, isNull);

    final noTests = AquariumModel.fromMap({
      'id': 'tank',
      'name': 'No tests',
      'capacityLiters': 100,
      'type': 'freshwater',
      'trackedWaterParameters': const <String>[],
    });
    expect(noTests.waterParameterConfig!.testsDisabled, isTrue);
    expect(noTests.toMap()['trackedWaterParameters'], isEmpty);
  });

  test('local aquarium profile round-trips tracked water parameters', () {
    final profile = local.AquariumProfile(
      id: 'tank',
      name: 'Tank',
      volumeNetLiters: 100,
      setupDate: DateTime(2026),
      type: local.TankType.freshwater,
      waterParameterConfig: WaterParameterConfig.basic(),
    );
    final restored = local.AquariumProfile.fromJson(profile.toJson());

    expect(restored.waterParameterConfig, isNotNull);
    expect(
      restored.waterParameterConfig!.enabled,
      WaterParameterConfig.basic().enabled,
    );
  });

  test('assessments and redfield warnings ignore disabled parameters', () {
    final test = local.WaterTest(
      id: 'test',
      aquariumId: 'tank',
      date: DateTime(2026),
      no3: 80,
      po4: 0.1,
      chlorine: 1,
    );
    final onlyPh = {
      TrackedWaterParameter.ph,
    };

    expect(
      latestWaterAlerts(test, enabled: onlyPh),
      isEmpty,
    );
    expect(
      latestWaterAlerts(test, enabled: const {}),
      isEmpty,
    );
    expect(latestWaterAlerts(test), isNotEmpty);
  });

  testWidgets('configuration dialog switches to no-tests preset', (
    tester,
  ) async {
    WaterParameterConfig? saved;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () async {
                saved = await showDialog<WaterParameterConfig>(
                  context: context,
                  builder: (_) => WaterParameterConfigDialog(
                    initial: WaterParameterConfig.basic(),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bez testów'));
    await tester.pump();
    expect(
      find.text(
        'Testy wody są wyłączone dla tego zbiornika. Pulpit pozostaje skupiony na podmianach, zadaniach i preparatach.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Zapisz'));
    await tester.pumpAndSettle();

    expect(saved!.testsDisabled, isTrue);
  });

  testWidgets('basic preset label stays intact on compact width', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 650));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WaterParameterConfigDialog(initial: null),
      ),
    );
    await tester.pump();

    expect(find.text('Podstawowy'), findsOneWidget);
    expect(find.text('Pełny'), findsOneWidget);
    expect(find.text('Bez testów'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
