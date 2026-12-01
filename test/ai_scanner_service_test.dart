import 'dart:convert';
import 'dart:typed_data';

import 'package:akwarium/ai_scanner_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _jpegImage() =>
    Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]);

Uint8List _pngImage() =>
    Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00]);

void main() {
  test(
    'uses the supported Gemini model without saving a user key',
    () async {
      SharedPreferences.setMockInitialValues({});
      final requestedModels = <String>[];
      final client = MockClient((request) async {
        requestedModels.add(request.url.path);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {
                        'text': jsonEncode({
                          'namePl': 'Neon Innesa',
                          'nameLatin': 'Paracheirodon innesi',
                          'category': 'Ryba',
                          'tempRange': '20-26',
                          'phRange': '5.0-7.5',
                          'minTankVolume': 60,
                          'difficulty': 'Łatwa',
                          'description': 'Ryba stadna.',
                        }),
                      },
                    ],
                  },
                },
              ],
            }),
          ),
          200,
        );
      });

      final result = await AiScannerService(
        client: client,
        apiKey: 'manual-test-key',
      ).analyze(_jpegImage(), 'image/jpeg');
      final preferences = await SharedPreferences.getInstance();

      expect(requestedModels, hasLength(1));
      expect(requestedModels.single, contains('gemini-3.8-flash'));
      expect(result.polishName, 'Neon Innesa');
      expect(preferences.getString('gemini_api_key'), isNull);
      client.close();
    },
    skip: AiScannerService.defaultApiKey.isNotEmpty
        ? 'Uses an environment key instead of the stored key.'
        : false,
  );

  test('Gemini key validation uses the supported model', () async {
    final requestedModels = <String>[];
    final client = MockClient((request) async {
      requestedModels.add(request.url.path);
      return http.Response('{}', 200);
    });

    await AiScannerService(client: client).testApiKey('manual-test-key');

    expect(requestedModels, hasLength(1));
    expect(requestedModels.single, contains('gemini-3.8-flash'));
    client.close();
  });

  test(
    'missing app configuration is reported as scanner unavailable',
    () async {
      SharedPreferences.setMockInitialValues({});
      final service = AiScannerService(
        client: MockClient((_) async => http.Response('', 500)),
      );

      await expectLater(
        service.diagnose(
          imageBytes: _jpegImage(),
          mimeType: 'image/jpeg',
          languageCode: 'pl',
        ),
        throwsA(
          isA<AiDiagnosisException>().having(
            (error) => error.failure,
            'failure',
            AiDiagnosisFailure.missingApiKey,
          ),
        ),
      );
      service.close();
    },
  );

  test('diagnosis uses the authenticated backend when configured', () async {
    Map<String, Object?>? payload;
    final service = AiScannerService(
      useMock: false,
      backendCall:
          ({
            required String imageBase64,
            required String mimeType,
            required String languageCode,
            required String mode,
          }) async {
            payload = {
              'imageBase64': imageBase64,
              'mimeType': mimeType,
              'languageCode': languageCode,
              'mode': mode,
            };
            return {
              'problemName': 'Test diagnosis',
              'category': 'other',
              'confidence': 80,
              'summary': 'Backend result',
              'actions': ['Check parameters'],
            };
          },
    );

    final result = await service.diagnose(
      imageBytes: _pngImage(),
      mimeType: 'image/png',
      languageCode: 'pl',
    );

    expect(result.problemName, 'Test diagnosis');
    expect(payload?['mimeType'], 'image/png');
    expect(payload?['languageCode'], 'pl');
    expect(payload?['mode'], 'diagnosis');
    expect(payload?['imageBase64'], isNotEmpty);
    service.close();
  });

  test('callable model overload is not reported as an internet failure', () {
    expect(
      AiScannerService.failureForFunctionsError('resource-exhausted', const {
        'providerStatus': 503,
      }),
      AiDiagnosisFailure.overloaded,
    );
    expect(
      AiScannerService.failureForFunctionsError('unavailable', const {
        'providerStatus': 500,
      }),
      AiDiagnosisFailure.serviceUnavailable,
    );
    expect(
      AiScannerService.failureForFunctionsError('unavailable', null),
      AiDiagnosisFailure.network,
    );
  });

  test('classifies backend configuration and provider errors precisely', () {
    expect(
      AiScannerService.failureForFunctionsError('failed-precondition', const {
        'secret': 'GEMINI_API_KEY',
      }),
      AiDiagnosisFailure.backendConfiguration,
    );
    expect(
      AiScannerService.failureForFunctionsError('invalid-argument', const {
        'providerStatus': 400,
      }),
      AiDiagnosisFailure.requestFailed,
    );
    expect(
      AiScannerService.failureForFunctionsError('invalid-argument', const {
        'detectedMimeType': 'image/png',
      }),
      AiDiagnosisFailure.invalidImage,
    );
    expect(
      AiScannerService.failureForFunctionsError('unavailable', null),
      AiDiagnosisFailure.network,
    );
    expect(
      AiScannerService.failureForFunctionsError('deadline-exceeded', null),
      AiDiagnosisFailure.timeout,
    );
  });

  test(
    'diagnosis request parses confidence and next steps from Gemini JSON',
    () async {
      SharedPreferences.setMockInitialValues({});
      final client = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final contents = body['contents'] as List<dynamic>;
        final parts =
            (contents.single as Map<String, dynamic>)['parts'] as List<dynamic>;
        expect(
          (parts.first as Map<String, dynamic>)['text'],
          contains('English'),
        );
        expect(
          (parts[1] as Map<String, dynamic>)['inline_data']['mime_type'],
          'image/png',
        );
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'problemName': 'Possible ich',
                        'category': 'fish_disease',
                        'confidence': 91,
                        'summary': 'Several small white spots are visible.',
                        'actions': [
                          'Check ammonia and nitrite.',
                          'Observe the other fish.',
                        ],
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          200,
        );
      });
      final service = AiScannerService(client: client, apiKey: 'test-key');

      final result = await service.diagnose(
        imageBytes: _pngImage(),
        mimeType: 'image/png',
        languageCode: 'en',
      );

      expect(result.problemName, 'Possible ich');
      expect(result.category, AiDiagnosisCategory.fishDisease);
      expect(result.confidence, 91);
      expect(result.actions, hasLength(2));
      service.close();
    },
  );

  test('diagnosis mock mode returns a localized safe demo result', () async {
    final client = MockClient((_) async => http.Response('', 500));
    final service = AiScannerService(client: client, useMock: true);

    final result = await service.diagnose(
      imageBytes: Uint8List.fromList([1]),
      mimeType: 'image/jpeg',
      languageCode: 'pl',
    );

    expect(result.confidence, inInclusiveRange(0, 100));
    expect(result.summary, contains('demonstracyjny'));
    expect(result.actions, isNotEmpty);
    service.close();
  });

  test(
    'diagnosis parses structured result and forwards image MIME and locale',
    () async {
      final client = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final contents = body['contents'] as List<dynamic>;
        final parts = (contents.first as Map<String, dynamic>)['parts'] as List;
        expect((parts.first as Map)['text'], contains('English'));
        expect((parts[1] as Map)['inline_data']['mime_type'], 'image/png');
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'problemName': 'Possible ich',
                        'category': 'fish_disease',
                        'confidence': 91,
                        'summary': 'Several small white spots are visible.',
                        'actions': [
                          'Check ammonia and nitrite.',
                          'Observe the other fish.',
                        ],
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          200,
        );
      });
      final service = AiScannerService(client: client, apiKey: 'test-key');

      final result = await service.diagnose(
        imageBytes: _pngImage(),
        mimeType: 'image/png',
        languageCode: 'en',
      );

      expect(result.problemName, 'Possible ich');
      expect(result.category, AiDiagnosisCategory.fishDisease);
      expect(result.confidence, 91);
      expect(result.actions, hasLength(2));
      service.close();
    },
  );

  test(
    'diagnosis mock mode returns a localized safe result without network',
    () async {
      final client = MockClient((_) async => http.Response('', 500));
      final service = AiScannerService(client: client, useMock: true);

      final result = await service.diagnose(
        imageBytes: Uint8List.fromList([1]),
        mimeType: 'image/jpeg',
        languageCode: 'pl',
      );

      expect(result.confidence, inInclusiveRange(0, 100));
      expect(result.summary, contains('demonstracyjny'));
      expect(result.actions, isNotEmpty);
      service.close();
    },
  );

  test('detects supported image MIME types from image signatures', () {
    expect(AiScannerService.detectImageMimeType(_jpegImage()), 'image/jpeg');
    expect(AiScannerService.detectImageMimeType(_pngImage()), 'image/png');
    expect(
      AiScannerService.detectImageMimeType(
        Uint8List.fromList([
          0x52,
          0x49,
          0x46,
          0x46,
          0x00,
          0x00,
          0x00,
          0x00,
          0x57,
          0x45,
          0x42,
          0x50,
        ]),
      ),
      'image/webp',
    );
  });

  test('reports unsupported image data with diagnostic details', () async {
    final service = AiScannerService(
      client: MockClient((_) async => http.Response('', 500)),
      apiKey: 'test-key',
    );

    await expectLater(
      service.diagnose(
        imageBytes: Uint8List.fromList([1, 2, 3]),
        mimeType: 'image/jpeg',
        languageCode: 'pl',
      ),
      throwsA(
        isA<AiDiagnosisException>()
            .having(
              (error) => error.failure,
              'failure',
              AiDiagnosisFailure.unsupportedImage,
            )
            .having(
              (error) => error.debugDetails,
              'debug details',
              contains('image signature'),
            ),
      ),
    );
    service.close();
  });

  test('rejects a MIME type that does not match image bytes', () async {
    final service = AiScannerService(
      client: MockClient((_) async => http.Response('', 500)),
      apiKey: 'test-key',
    );

    await expectLater(
      service.diagnose(
        imageBytes: _jpegImage(),
        mimeType: 'image/png',
        languageCode: 'pl',
      ),
      throwsA(
        isA<AiDiagnosisException>()
            .having(
              (error) => error.failure,
              'failure',
              AiDiagnosisFailure.invalidImage,
            )
            .having(
              (error) => error.debugDetails,
              'debug details',
              contains('declared=image/png'),
            ),
      ),
    );
    service.close();
  });
}
