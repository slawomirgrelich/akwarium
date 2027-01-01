import 'dart:io';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/l10n/app_localizations_pl.dart';
import 'package:akwarium/models/aquarium_firestore_model.dart';
import 'package:akwarium/models/plant_scan.dart';
import 'package:akwarium/screens/plant_scanner_screen.dart';
import 'package:akwarium/widgets/share_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

final l10n = AppLocalizationsPl();

void main() {
  setUpAll(() => initializeDateFormatting('pl'));

  test('tank card uses the newest measurement with card values', () {
    final data = TankShareCardData.fromMeasurements(
      tankName: 'Salon',
      volumeLiters: 112,
      measurements: [
        WaterParametersModel(
          id: 'old',
          aquariumId: 't',
          timestamp: DateTime(2026, 1, 1),
          ph: 7.5,
          notes: '',
        ),
        WaterParametersModel(
          id: 'co2-only',
          aquariumId: 't',
          timestamp: DateTime(2026, 3, 1),
          co2: 20,
          notes: '',
        ),
        WaterParametersModel(
          id: 'used',
          aquariumId: 't',
          timestamp: DateTime(2026, 2, 1),
          no2: 0.025,
          temp: 25,
          notes: '',
        ),
      ],
    );
    expect(data.measuredAt, DateTime(2026, 2, 1));
    expect(data.volumeText, '112 l');
    expect(
      data.toSummary(l10n).rows.map((row) => '${row.label} ${row.value}'),
      ['NO2 0.025 mg/l', 'Temp 25 °C'],
    );
  });

  test('scan card has a status only when the condition was assessed', () {
    const diagnosed = PlantScanResult(
      goal: PlantScanGoal.diagnose,
      diagnosis: PlantDiagnosis(
        condition: PlantCondition.minor,
        summary: 'Bladnięcie liści',
        issues: [PlantIssue(kind: PlantIssueKind.deficiency, name: 'Żelazo')],
        actions: ['a', 'b', 'c', 'd'],
      ),
    );
    final card = buildPlantScanShareCardData(l10n, diagnosed);
    expect(card.subject, 'Żelazo');
    expect(card.detail, 'Bladnięcie liści');
    expect(card.status, ShareCardStatus.attention);
    expect(card.keyRecommendations, ['a', 'b', 'c']);

    const identified = PlantScanResult(
      goal: PlantScanGoal.identify,
      identification: PlantIdentification(
        primary: PlantSpeciesMatch(
          commonName: 'Rotala',
          latinName: 'Rotala rotundifolia',
        ),
      ),
      diagnosis: PlantDiagnosis(condition: PlantCondition.healthy),
    );
    final speciesCard = buildPlantScanShareCardData(l10n, identified);
    expect(speciesCard.subject, 'Rotala');
    expect(speciesCard.detail, 'Rotala rotundifolia');
    expect(speciesCard.status, isNull);
  });

  testWidgets('shares the card as a 3x PNG and removes the temporary file', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('share_card_test');
    addTearDown(() => directory.deleteSync(recursive: true));
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    const share = MethodChannel('dev.fluttercommunity.plus/share');
    final messenger = tester.binding.defaultBinaryMessenger;
    // A Completer would not resolve across the fake-async and real zones.
    ({String path, int width, Map<Object?, Object?> args})? shared;
    messenger.setMockMethodCallHandler(paths, (_) async => directory.path);
    messenger.setMockMethodCallHandler(share, (call) async {
      final args = call.arguments as Map<Object?, Object?>;
      final path = (args['paths'] as List).single as String;
      // Width is stored big-endian at byte 16 of a PNG (IHDR chunk).
      final header = File(path).readAsBytesSync().buffer.asByteData();
      shared = (path: path, width: header.getUint32(16), args: args);
      return 'success';
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(paths, null);
      messenger.setMockMethodCallHandler(share, null);
    });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showShareCardPreview(
              context,
              TankShareCardData.fromMeasurements(
                tankName: 'Salon',
                volumeLiters: 112,
                measurements: [
                  WaterParametersModel(
                    id: 'm',
                    aquariumId: 't',
                    timestamp: DateTime(2026, 1, 1),
                    temp: 25,
                    notes: '',
                  ),
                ],
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('25 °C'), findsOneWidget);
    expect(find.text('Akwarysta PRO'), findsOneWidget);
    expect(find.text(l10n.shareAsImageAction), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('shareSummaryShareButton')));
      for (var i = 0; i < 500 && shared == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      final result = shared!;
      expect(result.width, ShareCardWidget.width * 3);
      expect(result.args['text'], contains('Temp: 25 °C'));
      expect(result.args['originWidth'], greaterThan(0));
      // Cleanup runs after the share sheet returns.
      for (var i = 0; i < 100 && File(result.path).existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(File(result.path).existsSync(), isFalse);
    });
    await tester.pumpAndSettle();
    expect(find.text(l10n.shareSummaryFailed), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
