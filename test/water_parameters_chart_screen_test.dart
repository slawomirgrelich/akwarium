import 'dart:async';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_firestore_model.dart';
import 'package:akwarium/screens/water_parameters_chart_screen.dart';
import 'package:akwarium/services/experience_mode_controller.dart';
import 'package:akwarium/services/firestore_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:akwarium/models/water_parameter_config.dart';

void main() {
  testWidgets('Firestore history chart plots recorded CO2 values', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: WaterParametersChartScreen(
          aquarium: AquariumModel(
            id: 'tank-1',
            name: 'Test aquarium',
            type: 'freshwater',
          ),
          service: _TestFirestoreService([
            _measurement(
              'older',
              DateTime.now().subtract(const Duration(days: 1)),
              20,
              no2: 0.05,
              nh3Nh4: 0.2,
              tds: 175,
              chlorine: 0,
            ),
            _measurement(
              'newer',
              DateTime.now().subtract(const Duration(hours: 1)),
              25,
              no2: 0.1,
              nh3Nh4: 0.3,
              tds: 185,
              chlorine: 0.02,
            ),
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'CO2'));
    await tester.pumpAndSettle();

    final chart = tester.widget<LineChart>(
      find.byKey(const Key('visibleWaterChart')),
    );
    expect(chart.data.lineBarsData.single.spots.map((spot) => spot.y), [
      20,
      25,
    ]);

    await tester.tap(find.widgetWithText(ChoiceChip, 'NO2'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<LineChart>(find.byKey(const Key('visibleWaterChart')))
          .data
          .lineBarsData
          .single
          .spots
          .map((spot) => spot.y),
      [0.05, 0.1],
    );
    expect(find.text('Target: undetectable (0 mg/L)'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'NH4 (NH3/NH4)'));
    await tester.pumpAndSettle();
    expect(find.text('Target: undetectable (0 mg/L)'), findsOneWidget);
    expect(
      tester
          .widget<LineChart>(find.byKey(const Key('visibleWaterChart')))
          .data
          .lineBarsData
          .single
          .spots
          .map((spot) => spot.y),
      [0.2, 0.3],
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'TDS'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'TDS has no universal target; compare it with your livestock and source water.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<LineChart>(find.byKey(const Key('visibleWaterChart')))
          .data
          .lineBarsData
          .single
          .spots
          .map((spot) => spot.y),
      [175, 185],
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Chlor'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<LineChart>(find.byKey(const Key('visibleWaterChart')))
          .data
          .lineBarsData
          .single
          .spots
          .map((spot) => spot.y),
      [0, 0.02],
    );
    expect(
      find.text(
        'Chlorine in aquarium replacement water should be non-detectable.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('missing NO2 values show no data instead of throwing', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: WaterParametersChartScreen(
          aquarium: AquariumModel(
            id: 'tank-1',
            name: 'Test aquarium',
            type: 'freshwater',
          ),
          service: _TestFirestoreService([
            _measurement('newer', DateTime(2026, 1, 2), 25),
            _measurement('older', DateTime(2026, 1, 1), 20),
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'NO2'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('visibleWaterChart')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chart uses the same 7 14 30 day ranges as PDF reports', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pl'),
        home: WaterParametersChartScreen(
          aquarium: AquariumModel(
            id: 'tank-1',
            name: 'Test aquarium',
            type: 'freshwater',
          ),
          service: _TestFirestoreService([
            _measurement('m', DateTime.now(), 20),
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ostatnie 7 dni'), findsOneWidget);
    expect(find.text('Ostatnie 14 dni'), findsOneWidget);
    expect(find.text('Ostatnie 30 dni'), findsOneWidget);
    expect(find.text('90 dni'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chart hides disabled parameter chips', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: WaterParametersChartScreen(
          aquarium: AquariumModel(
            id: 'tank-1',
            name: 'Test aquarium',
            type: 'freshwater',
            waterParameterConfig: const WaterParameterConfig(
              enabled: {
                TrackedWaterParameter.ph,
                TrackedWaterParameter.temperature,
              },
            ),
          ),
          service: _TestFirestoreService([
            _measurement('m', DateTime(2026, 1, 2), 20, no2: 0.1),
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ChoiceChip, 'pH'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'NO2'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'CO2'), findsNothing);
  });

  testWidgets('comparison uses an independent right axis and skips nulls', (
    tester,
  ) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: WaterParametersChartScreen(
          aquarium: AquariumModel(
            id: 'tank-1',
            name: 'Test aquarium',
            type: 'freshwater',
          ),
          service: _TestFirestoreService([
            WaterParametersModel(
              id: 'one',
              aquariumId: 'tank-1',
              timestamp: now.subtract(const Duration(days: 2)),
              ph: 6.8,
              kh: 3,
              notes: '',
            ),
            WaterParametersModel(
              id: 'two',
              aquariumId: 'tank-1',
              timestamp: now.subtract(const Duration(days: 1)),
              ph: 7,
              kh: 8,
              notes: '',
            ),
            WaterParametersModel(
              id: 'three',
              aquariumId: 'tank-1',
              timestamp: now,
              ph: 7.2,
              notes: '',
            ),
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _selectComparison(tester, 'kh');

    final chart = tester.widget<LineChart>(
      find.byKey(const Key('visibleWaterChart')),
    );
    expect(chart.data.lineBarsData, hasLength(2));
    expect(chart.data.titlesData.rightTitles.sideTitles.showTitles, isTrue);
    expect(chart.data.lineBarsData.first.spots.map((spot) => spot.y), [
      6.8,
      7,
      7.2,
    ]);
    expect(chart.data.lineBarsData[1].spots.map((spot) => spot.x), [0, 1]);
    expect(chart.data.lineBarsData[1].spots[0].y, closeTo(6, 0.001));
    expect(chart.data.lineBarsData[1].spots[1].y, closeTo(7.6667, 0.001));
    expect(find.byKey(const Key('legend_ph')), findsOneWidget);
    expect(find.byKey(const Key('legend_kh')), findsOneWidget);

    final tooltipItems = chart.data.lineTouchData.touchTooltipData
        .getTooltipItems([
          LineBarSpot(
            chart.data.lineBarsData[1],
            1,
            chart.data.lineBarsData[1].spots.first,
          ),
        ]);
    final tooltipItem = tooltipItems.single;
    expect(tooltipItem, isNotNull);
    expect(tooltipItem!.text, contains('KH: 3 dKH'));
    expect(
      tooltipItem.text,
      contains(now.subtract(const Duration(days: 2)).year.toString()),
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'KH'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<LineChart>(find.byKey(const Key('visibleWaterChart')))
          .data
          .lineBarsData,
      hasLength(1),
    );
    expect(find.text('Compare with…'), findsOneWidget);
  });

  testWidgets('comparison reports missing second-series measurements', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: WaterParametersChartScreen(
          aquarium: AquariumModel(
            id: 'tank-1',
            name: 'Test aquarium',
            type: 'freshwater',
          ),
          service: _TestFirestoreService([
            WaterParametersModel(
              id: 'ph',
              aquariumId: 'tank-1',
              timestamp: DateTime.now(),
              ph: 7,
              notes: '',
            ),
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _selectComparison(tester, 'kh');

    expect(
      tester
          .widget<LineChart>(find.byKey(const Key('visibleWaterChart')))
          .data
          .lineBarsData,
      hasLength(1),
    );
    expect(
      find.text('No measurements for the compared parameter in this period.'),
      findsOneWidget,
    );
  });

  testWidgets('share action explains when there is no selected chart data', (
    tester,
  ) async {
    var shareCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: WaterParametersChartScreen(
          aquarium: AquariumModel(
            id: 'tank-1',
            name: 'Test aquarium',
            type: 'freshwater',
          ),
          service: _TestFirestoreService([
            _measurement('co2-only', DateTime.now(), 20),
          ]),
          shareHandler:
              ({
                required boundaryKey,
                required fileName,
                required subject,
                required text,
              }) async {
                shareCalls++;
              },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('shareWaterChartButton')));
    await tester.pump();

    expect(
      find.text(
        'Add at least one measurement for the selected parameter first.',
      ),
      findsOneWidget,
    );
    expect(shareCalls, 0);
    expect(find.byKey(const Key('waterChartExportCard')), findsNothing);
  });

  testWidgets('share action prepares a clean off-screen chart card', (
    tester,
  ) async {
    final shareCompleted = Completer<void>();
    var sharedFileName = '';
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: WaterParametersChartScreen(
          aquarium: AquariumModel(
            id: 'tank-1',
            name: 'Community tank',
            capacityLiters: 230,
            type: 'freshwater',
          ),
          service: _TestFirestoreService([
            WaterParametersModel(
              id: 'older',
              aquariumId: 'tank-1',
              timestamp: DateTime.now().subtract(const Duration(days: 2)),
              ph: 6.9,
              kh: 3,
              notes: '',
            ),
            WaterParametersModel(
              id: 'latest',
              aquariumId: 'tank-1',
              timestamp: DateTime.now().subtract(const Duration(hours: 1)),
              ph: 7.1,
              kh: 8,
              notes: '',
            ),
          ]),
          shareHandler:
              ({
                required boundaryKey,
                required fileName,
                required subject,
                required text,
              }) async {
                final boundary =
                    boundaryKey.currentContext!.findRenderObject()
                        as RenderRepaintBoundary;
                expect(boundary.attached, isTrue);
                expect(boundary.debugNeedsPaint, isFalse);
                expect(fileName, endsWith('.png'));
                expect(subject, 'Water parameter chart');
                expect(text, contains('pH + KH'));
                sharedFileName = fileName;
                await shareCompleted.future;
              },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _selectComparison(tester, 'kh');

    await tester.tap(find.byKey(const Key('shareWaterChartButton')));
    await tester.pump();

    expect(find.byKey(const Key('shareWaterChartLoading')), findsOneWidget);
    final exportCard = find.byKey(const Key('waterChartExportCard'));
    expect(exportCard, findsOneWidget);
    expect(
      find.descendant(
        of: exportCard,
        matching: find.byKey(const Key('exportWaterChart')),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<LineChart>(
            find.descendant(
              of: exportCard,
              matching: find.byKey(const Key('exportWaterChart')),
            ),
          )
          .data
          .lineBarsData,
      hasLength(2),
    );
    expect(
      find.descendant(of: exportCard, matching: find.byType(ChoiceChip)),
      findsNothing,
    );
    expect(
      find.descendant(
        of: exportCard,
        matching: find.byIcon(Icons.ios_share_outlined),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: exportCard,
        matching: find.byKey(const Key('legend_ph')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: exportCard,
        matching: find.byKey(const Key('legend_kh')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: exportCard, matching: find.text('Akwarysta PRO')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: exportCard, matching: find.text('Minimum')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: exportCard, matching: find.text('Maximum')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: exportCard, matching: find.text('Latest')),
      findsOneWidget,
    );
    expect(waterChartExportPixelRatio, greaterThanOrEqualTo(3.0));
    for (var frame = 0; frame < 10 && sharedFileName.isEmpty; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(sharedFileName, isNotEmpty);

    shareCompleted.complete();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(sharedFileName, startsWith('akwarysta-pro-ph-vs-kh-'));
    expect(find.byKey(const Key('shareWaterChartLoading')), findsNothing);
    expect(find.byKey(const Key('waterChartExportCard')), findsNothing);
  });

  testWidgets('share failures are visible and reset the loading state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: WaterParametersChartScreen(
          aquarium: AquariumModel(
            id: 'tank-1',
            name: 'Community tank',
            type: 'freshwater',
          ),
          service: _TestFirestoreService([
            WaterParametersModel(
              id: 'ph',
              aquariumId: 'tank-1',
              timestamp: DateTime.now(),
              ph: 7,
              notes: '',
            ),
          ]),
          shareHandler: ({
            required boundaryKey,
            required fileName,
            required subject,
            required text,
          }) async => throw StateError('share failed'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('shareWaterChartButton')));
    await tester.pumpAndSettle();

    expect(find.text('Could not prepare or share the chart.'), findsOneWidget);
    expect(find.byKey(const Key('shareWaterChartLoading')), findsNothing);
    expect(find.byKey(const Key('waterChartExportCard')), findsNothing);
  });

  testWidgets('Firestore measurement form saves combined ammonia and TDS', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(560, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = _TestFirestoreService();
    final experience = ExperienceModeController()
      ..setMode(ExperienceMode.advanced);
    final now = DateTime(2026, 12, 18, 21, 18);
    final measurementAt = DateTime(2026, 12, 16, 8, 45);
    await tester.pumpWidget(
      ChangeNotifierProvider<ExperienceModeController>.value(
        value: experience,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: FirestoreWaterParametersFormScreen(
            aquarium: AquariumModel(
              id: 'tank-1',
              name: 'Test aquarium',
              type: 'freshwater',
            ),
            service: service,
            initialMeasurementAt: measurementAt,
            now: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('16.12.2026, 08:45'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'NO2'), '0.05');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ammonia (NH3/NH4)'),
      '0.2',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'TDS'), '185');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Chlorine'),
      '0.05',
    );
    final saveButton = find.byType(FilledButton);
    await tester.scrollUntilVisible(
      saveButton,
      500,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first,
    );
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(service.savedMeasurement?.nh3Nh4, 0.2);
    expect(service.savedMeasurement?.no2, 0.05);
    expect(service.savedMeasurement?.tds, 185);
    expect(service.savedMeasurement?.chlorine, 0.05);
    expect(service.savedMeasurement?.timestamp, measurementAt);
    expect(tester.takeException(), isNull);
  });

  testWidgets('measurement picker cancels without changing the selected date', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 18, 21, 18);
    final measurementAt = DateTime(2026, 12, 16, 8, 45);
    await tester.pumpWidget(
      ChangeNotifierProvider<ExperienceModeController>.value(
        value: ExperienceModeController(),
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: FirestoreWaterParametersFormScreen(
            aquarium: AquariumModel(
              id: 'tank-1',
              name: 'Test aquarium',
              type: 'freshwater',
            ),
            service: _TestFirestoreService(),
            initialMeasurementAt: measurementAt,
            now: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('measurementDateTimeField')));
    await tester.pumpAndSettle();

    final dialog = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(dialog.firstDate, DateTime(2021, 12, 18));
    expect(dialog.lastDate, DateTime(2026, 12, 18));

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('16.12.2026, 08:45'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _selectComparison(
  WidgetTester tester,
  String parameterName,
) async {
  await tester.tap(find.byKey(const Key('comparisonParameterPicker')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('comparisonOption_$parameterName')));
  await tester.pumpAndSettle();
}

WaterParametersModel _measurement(
  String id,
  DateTime timestamp,
  double co2, {
  double? no2,
  double? nh3Nh4,
  double? tds,
  double? chlorine,
}) => WaterParametersModel(
  id: id,
  aquariumId: 'tank-1',
  timestamp: timestamp,
  co2: co2,
  no2: no2,
  nh3Nh4: nh3Nh4,
  tds: tds,
  chlorine: chlorine,
  notes: '',
);

class _TestFirestoreService extends Fake implements FirestoreService {
  _TestFirestoreService([this.measurements = const []]);

  final List<WaterParametersModel> measurements;
  WaterParametersModel? savedMeasurement;

  @override
  Stream<List<WaterParametersModel>> getWaterParameters(String aquariumId) =>
      Stream.value(measurements);

  @override
  Future<void> addWaterParameters(WaterParametersModel params) async {
    savedMeasurement = params;
  }
}
