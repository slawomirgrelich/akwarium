import 'dart:convert';
import 'dart:typed_data';

import 'package:akwarium/ai_scanner_service.dart';
import 'package:akwarium/models/plant_scan.dart';
import 'package:akwarium/services/plant_scan_service.dart';
import 'package:akwarium/utils/scan_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

Uint8List pngBytes() =>
    Uint8List.fromList(img.encodePng(img.Image(width: 4, height: 4)));

Map<String, dynamic> structuredResponse() => {
  'identification': {
    'commonName': 'Żabienica',
    'latinName': 'Echinodorus grisebachii',
    'confidence': 0.86,
    'alternatives': [
      {'commonName': '', 'latinName': 'Echinodorus bleheri', 'confidence': 9},
      {'commonName': '', 'latinName': ''},
      'Cryptocoryne wendtii',
    ],
  },
  'diagnosis': {
    'condition': 'attention',
    'summary': 'Starsze liście żółkną.',
    'issues': [
      {'type': 'deficiency', 'name': 'Niedobór potasu', 'confidence': 150},
      {'type': 'leaf_loss', 'name': 'Topnienie liści', 'confidence': '40%'},
      {'type': 'algae', 'name': 'Okrzemki'},
      {'type': 'something-new', 'name': 'Nieznane'},
    ],
    'actions': ['Zwiększ dawkę K', '  ', 3],
  },
};

void main() {
  group('PlantScanResult parsing', () {
    test(
      'reads both sections with alternatives, kinds and clamped confidence',
      () {
        final result = PlantScanResult.fromJson(
          structuredResponse(),
          goal: PlantScanGoal.both,
        );

        final identification = result.identification!;
        expect(identification.primary.displayName, 'Żabienica');
        expect(identification.primary.confidence, 86);
        expect(identification.alternatives.map((a) => a.displayName), [
          'Echinodorus bleheri',
          'Cryptocoryne wendtii',
        ]);

        final diagnosis = result.diagnosis!;
        expect(diagnosis.condition, PlantCondition.attention);
        expect(diagnosis.issues.map((i) => i.kind), [
          PlantIssueKind.deficiency,
          PlantIssueKind.leafLoss,
          PlantIssueKind.algae,
          PlantIssueKind.other,
        ]);
        expect(diagnosis.issues.map((i) => i.confidence), [
          100,
          40,
          null,
          null,
        ]);
        expect(diagnosis.actions, ['Zwiększ dawkę K']);
      },
    );

    test('keeps only the sections requested by the goal', () {
      final identify = PlantScanResult.fromJson(
        structuredResponse(),
        goal: PlantScanGoal.identify,
      );
      expect(identify.identification, isNotNull);
      expect(identify.diagnosis, isNull);

      final diagnose = PlantScanResult.fromJson(
        structuredResponse(),
        goal: PlantScanGoal.diagnose,
      );
      expect(diagnose.identification, isNull);
      expect(diagnose.diagnosis, isNotNull);
    });

    test('throws invalidResponse when the requested section is missing', () {
      final onlySpecies = {
        'identification': structuredResponse()['identification'],
      };
      expect(
        () =>
            PlantScanResult.fromJson(onlySpecies, goal: PlantScanGoal.diagnose),
        throwsA(
          isA<AiDiagnosisException>().having(
            (e) => e.failure,
            'failure',
            AiDiagnosisFailure.invalidResponse,
          ),
        ),
      );
      expect(
        () => PlantScanResult.fromJson({
          'identification': {'commonName': ' '},
          'diagnosis': {},
        }, goal: PlantScanGoal.both),
        throwsA(isA<AiDiagnosisException>()),
      );
      // "Both" accepts a single usable section.
      expect(
        PlantScanResult.fromJson(
          onlySpecies,
          goal: PlantScanGoal.both,
        ).identification,
        isNotNull,
      );
    });

    test('accepts legacy species and diagnosis response shapes', () {
      final species = PlantScanResult.fromJson({
        'namePl': 'Anubias',
        'nameLatin': 'Anubias barteri',
        'category': 'Roślina',
      }, goal: PlantScanGoal.identify);
      expect(species.identification!.primary.commonName, 'Anubias');
      expect(species.identification!.primary.latinName, 'Anubias barteri');

      final diagnosis = PlantScanResult.fromJson({
        'problemName': 'Glony nitkowate',
        'category': 'algae',
        'confidence': 70,
        'summary': 'Nadmiar światła.',
        'actions': ['Skróć fotoperiod'],
      }, goal: PlantScanGoal.diagnose);
      expect(diagnosis.diagnosis!.issues.single.kind, PlantIssueKind.algae);
      expect(diagnosis.diagnosis!.issues.single.confidence, 70);
      expect(diagnosis.diagnosis!.actions, ['Skróć fotoperiod']);
    });

    test('parseScanConfidence normalizes and clamps values', () {
      expect(parseScanConfidence(0.5), 50);
      expect(parseScanConfidence('85%'), 85);
      expect(parseScanConfidence('72,4'), 72);
      expect(parseScanConfidence(-4), 0);
      expect(parseScanConfidence(250), 100);
      expect(parseScanConfidence('n/a'), isNull);
      expect(parseScanConfidence(null), isNull);
    });

    test('subject comes from the backend, else issue types or the catalog', () {
      PlantScanSubject subjectOf(Map<String, Object?> json) =>
          PlantScanResult.fromJson(
            json,
            goal: PlantScanGoal.both,
          ).resolvedSubject;
      Map<String, Object?> species(String latinName) => {
        'identification': {'latinName': latinName},
      };

      expect(subjectOf(species('Paracheirodon innesi')), PlantScanSubject.fish);
      expect(
        subjectOf(species('Neocaridina davidi')),
        PlantScanSubject.invertebrate,
      );
      expect(subjectOf(species('Ignotus ignotus')), PlantScanSubject.unknown);
      expect(
        subjectOf({...species('Ignotus ignotus'), 'subjectType': 'fish'}),
        PlantScanSubject.fish,
      );
      expect(
        subjectOf({
          'diagnosis': {
            'condition': 'minor',
            'issues': [
              {'type': 'leaf_loss', 'name': 'Opadanie liści'},
            ],
          },
        }),
        PlantScanSubject.plant,
      );
      final fishCase = PlantScanResult.fromJson({
        'subjectType': 'fish',
        'diagnosis': {'condition': 'attention', 'summary': 'Ospa'},
      }, goal: PlantScanGoal.diagnose);
      expect(
        fishCase.toDiagnosisResult(fallbackSummary: 'x')!.category,
        AiDiagnosisCategory.fishDisease,
      );
      expect(fishCase.toMap()['subjectType'], 'fish');
    });

    test('diagnosis converts to an AI case result for monitoring', () {
      final result = PlantScanResult.fromJson(
        structuredResponse(),
        goal: PlantScanGoal.both,
      );
      final converted = result.toDiagnosisResult(fallbackSummary: 'x')!;
      expect(converted.problemName, 'Niedobór potasu');
      expect(converted.category, AiDiagnosisCategory.algae);
      expect(converted.confidence, 100);
      expect(converted.summary, 'Starsze liście żółkną.');
      expect(
        PlantScanResult.fromJson(
          structuredResponse(),
          goal: PlantScanGoal.identify,
        ).toDiagnosisResult(fallbackSummary: 'x'),
        isNull,
      );
    });
  });

  group('PlantScanService', () {
    test(
      'sends plant mode with the selected goal and parses the quota',
      () async {
        Map<String, Object?>? sent;
        final service = PlantScanService(
          useMock: false,
          backendCall: (payload) async {
            sent = payload;
            return {
              'goal': 'diagnose',
              'result': structuredResponse(),
              'quota': {
                'plan': 'free',
                'limit': 1,
                'remaining': 0,
                'renewsAt': DateTime.utc(2025, 3, 17).millisecondsSinceEpoch,
                'periodDays': 7,
              },
            };
          },
        );

        final outcome = await service.scan(
          imageBytes: pngBytes(),
          mimeType: 'image/png',
          languageCode: 'pl',
          goal: PlantScanGoal.diagnose,
        );

        expect(sent!['mode'], 'plant');
        expect(sent!['goal'], 'diagnose');
        expect(sent!['mimeType'], 'image/png');
        expect(outcome.result.identification, isNull);
        expect(outcome.result.diagnosis, isNotNull);
        expect(outcome.quota!.canScan, isFalse);
        expect(outcome.quota!.renewsAt, DateTime.utc(2025, 3, 17).toLocal());
      },
    );

    test('accepts a bare result map from older backends', () {
      final outcome = PlantScanService.parseResponse(
        structuredResponse(),
        PlantScanGoal.both,
      );
      expect(outcome.result.identification, isNotNull);
      expect(outcome.quota, isNull);
    });

    test('maps the Free weekly limit with its renewal date', () async {
      final renewsAt = DateTime.utc(2025, 3, 20, 8);
      final service = PlantScanService(
        useMock: false,
        backendCall: (_) => throw FirebaseFunctionsException(
          code: 'permission-denied',
          message: 'The weekly Free scan has already been used.',
          details: {
            'reason': 'free-quota',
            'renewsAt': renewsAt.millisecondsSinceEpoch,
          },
        ),
      );

      final error = await service
          .scan(
            imageBytes: pngBytes(),
            mimeType: 'image/png',
            languageCode: 'pl',
            goal: PlantScanGoal.both,
          )
          .then<AiDiagnosisException?>((_) => null)
          .catchError((Object e) => e as AiDiagnosisException);

      expect(error!.failure, AiDiagnosisFailure.freeLimitReached);
      expect(error.renewsAt, renewsAt.toLocal());
    });

    test(
      'permission-denied without a quota reason still means PRO required',
      () {
        expect(
          AiScannerService.failureForFunctionsError('permission-denied', null),
          AiDiagnosisFailure.proRequired,
        );
        expect(
          AiScannerService.failureForFunctionsError('permission-denied', const {
            'reason': 'free-quota-busy',
          }),
          AiDiagnosisFailure.freeLimitReached,
        );
      },
    );

    test('internal errors are told apart by their reason', () {
      AiDiagnosisFailure failure(Object? details) =>
          AiScannerService.failureForFunctionsError('internal', details);
      expect(failure(null), AiDiagnosisFailure.serverError);
      expect(
        failure(const {'model': 'gemini'}),
        AiDiagnosisFailure.invalidResponse,
      );
      expect(PlantScanService.mapFunctionsError('internal', null).code, 'internal');
    });

    test('oversized photos are downscaled before upload', () async {
      // A valid PNG padded past the upload limit.
      final oversized = Uint8List(maxScanImageBytes + 1)
        ..setAll(0, pngBytes());
      Map<String, Object?>? sent;
      final service = PlantScanService(
        useMock: false,
        backendCall: (payload) async {
          sent = payload;
          return {'result': structuredResponse()};
        },
      );
      await service.scan(
        imageBytes: oversized,
        mimeType: 'image/png',
        languageCode: 'pl',
        goal: PlantScanGoal.both,
      );
      expect(sent!['mimeType'], 'image/jpeg');
      expect(
        base64Decode(sent!['imageBase64']! as String).length,
        lessThan(maxScanImageBytes),
      );
    });

    test('debug details never carry provider bodies or messages', () {
      final error = PlantScanService.mapFunctionsError('internal', const {
        'providerStatus': 500,
        'providerError': 'user@example.com secret body',
      });
      expect(error.failure, AiDiagnosisFailure.requestFailed);
      expect(error.debugDetails, contains('providerStatus=500'));
      expect(error.debugDetails, isNot(contains('user@example.com')));
    });

    test('unexpected errors keep only the error type', () async {
      final service = PlantScanService(
        useMock: false,
        backendCall: (_) => throw StateError('token=abc123'),
      );
      await expectLater(
        service.scan(
          imageBytes: pngBytes(),
          mimeType: 'image/png',
          languageCode: 'pl',
          goal: PlantScanGoal.both,
        ),
        throwsA(
          isA<AiDiagnosisException>()
              .having(
                (e) => e.failure,
                'failure',
                AiDiagnosisFailure.unavailable,
              )
              .having(
                (e) => e.debugDetails,
                'details',
                isNot(contains('abc123')),
              ),
        ),
      );
    });

    test('rejects images whose bytes do not match the MIME type', () async {
      var called = false;
      final service = PlantScanService(
        useMock: false,
        backendCall: (_) async {
          called = true;
          return {};
        },
      );
      await expectLater(
        service.scan(
          imageBytes: pngBytes(),
          mimeType: 'image/jpeg',
          languageCode: 'pl',
          goal: PlantScanGoal.both,
        ),
        throwsA(isA<AiDiagnosisException>()),
      );
      expect(called, isFalse);
    });

    test('mock mode respects the goal and is marked as demo', () async {
      final outcome = await PlantScanService(useMock: true).scan(
        imageBytes: Uint8List(0),
        mimeType: 'image/png',
        languageCode: 'pl',
        goal: PlantScanGoal.identify,
      );
      expect(outcome.result.isMock, isTrue);
      expect(outcome.result.identification, isNotNull);
      expect(outcome.result.diagnosis, isNull);
    });
  });

  group('PlantScanQuota', () {
    final now = DateTime(2025, 3, 10, 12);

    test('derives Free availability from the last scan', () {
      expect(PlantScanQuota.fromLastScan(null, now).canScan, isTrue);
      final recent = PlantScanQuota.fromLastScan(
        now.subtract(const Duration(days: 3)),
        now,
      );
      expect(recent.canScan, isFalse);
      expect(recent.renewsAt, DateTime(2025, 3, 14, 12));
      expect(
        PlantScanQuota.fromLastScan(
          now.subtract(const Duration(days: 7)),
          now,
        ).canScan,
        isTrue,
      );
      expect(const PlantScanQuota.pro().canScan, isTrue);
    });

    test('tryParse tolerates missing fields', () {
      expect(PlantScanQuota.tryParse('nope'), isNull);
      expect(PlantScanQuota.tryParse({'plan': 'pro'})!.isPro, isTrue);
      final free = PlantScanQuota.tryParse({'plan': 'free'})!;
      expect(free.limit, 1);
      expect(free.remaining, 0);
      expect(free.renewsAt, isNull);
    });
  });

  group('PlantScanRecord', () {
    test('round-trips through toMap/fromMap', () {
      final record = PlantScanRecord(
        id: 'a',
        goal: PlantScanGoal.both,
        result: PlantScanResult.fromJson(
          structuredResponse(),
          goal: PlantScanGoal.both,
        ),
        thumbnailBase64: 'AAAA',
        createdAt: DateTime(2025, 3, 1, 9),
        tankId: 't1',
        tankName: 'Roślinniak',
        note: 'Po przycięciu',
      );

      final restored = PlantScanRecord.fromMap(record.toMap(), id: 'a');

      expect(restored.goal, PlantScanGoal.both);
      expect(restored.createdAt, DateTime(2025, 3, 1, 9));
      expect(restored.tankName, 'Roślinniak');
      expect(restored.note, 'Po przycięciu');
      expect(restored.result!.identification!.alternatives, hasLength(2));
      expect(
        restored.result!.diagnosis!.issues.map((i) => i.kind),
        contains(PlantIssueKind.leafLoss),
      );
    });

    test('falls back safely for old or malformed documents', () {
      final broken = PlantScanRecord.fromMap({
        'goal': 42,
        'result': 'not a map',
        'createdAt': 'garbage',
        'note': 7,
      }, id: 'x');
      expect(broken.goal, PlantScanGoal.both);
      expect(broken.result, isNull);
      expect(broken.note, '');
      expect(broken.createdAt, DateTime.fromMillisecondsSinceEpoch(0));

      final legacy = PlantScanRecord.fromMap({
        'goal': 'diagnose',
        'createdAt': Timestamp.fromDate(DateTime(2024, 1, 2)),
        'result': {
          'problemName': 'Okrzemki',
          'category': 'algae',
          'summary': 'Brązowy nalot.',
        },
      }, id: 'y');
      expect(legacy.result!.diagnosis!.issues.single.name, 'Okrzemki');
      expect(legacy.headline, 'Okrzemki');
    });

    test('Free history shows the 2 newest entries in full', () {
      final records = [
        for (var day = 1; day <= 5; day++)
          PlantScanRecord(
            id: 'd$day',
            goal: PlantScanGoal.both,
            createdAt: DateTime(2025, 3, day),
          ),
      ];
      final free = splitPlantScanHistory(records, isPro: false);
      expect(free.full.map((r) => r.id), ['d5', 'd4']);
      expect(free.compact.map((r) => r.id), ['d3', 'd2', 'd1']);

      final pro = splitPlantScanHistory(records, isPro: true);
      expect(pro.full, hasLength(5));
      expect(pro.compact, isEmpty);
    });
  });

  test('thumbnail encoder produces a small JPEG', () {
    final source = Uint8List.fromList(
      img.encodePng(img.Image(width: 640, height: 480)),
    );
    final thumbnail = encodePlantScanThumbnail(source);
    final decoded = img.decodeJpg(
      Uint8List.fromList(
        Uri.parse('data:;base64,$thumbnail').data!.contentAsBytes(),
      ),
    )!;
    expect(decoded.width, 160);
    expect(encodePlantScanThumbnail(Uint8List.fromList([1, 2, 3])), '');
  });
}
