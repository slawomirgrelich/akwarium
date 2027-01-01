import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:http/http.dart' as http;

class AiScanResult {
  const AiScanResult({
    required this.polishName,
    required this.latinName,
    required this.type,
    required this.temperature,
    required this.ph,
    required this.minimumVolume,
    required this.difficulty,
    required this.description,
    required this.compatibility,
    this.isMock = false,
  });

  final String polishName;
  final String latinName;
  final String type;
  final String temperature;
  final String ph;
  final int minimumVolume;
  final String difficulty;
  final String description;
  final String compatibility;
  final bool isMock;

  factory AiScanResult.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('namePl')) {
      return AiScanResult(
        polishName: _requiredText(json['namePl'], 'namePl'),
        latinName: _requiredText(json['nameLatin'], 'nameLatin'),
        type: _requiredText(json['category'], 'category'),
        temperature: _rangeText(
          json['tempRange'] ?? json['temp'],
          fallback: '22 - 26',
        ),
        ph: _rangeText(json['phRange'] ?? json['ph'], fallback: '6.5 - 7.5'),
        minimumVolume: _numberOrDefault(
          json['minTankVolume'] ?? json['tankSize'],
        ),
        difficulty: _textOrFallback(json['difficulty'], 'Łatwy'),
        description: _requiredText(json['description'], 'description'),
        compatibility: 'Wynik wygenerowany przez Gemini Vision.',
      );
    }
    final requirements = _asMap(json['wymagania']);
    return AiScanResult(
      polishName: _requiredText(json['nazwa_polska'], 'nazwa_polska'),
      latinName: _requiredText(json['nazwa_lacinska'], 'nazwa_lacinska'),
      type: _requiredText(json['typ'], 'typ'),
      temperature: _rangeText(requirements['temperatura'], fallback: '22 - 26'),
      ph: _rangeText(
        requirements['pH'] ?? requirements['ph'],
        fallback: '6.5 - 7.5',
      ),
      minimumVolume: _numberOrDefault(requirements['min_pojemnosc_akwarium']),
      difficulty: _textOrFallback(requirements['poziom_trudnosci'], 'Łatwy'),
      description: _requiredText(json['opis'], 'opis'),
      compatibility: _requiredText(json['zgodnosc'], 'zgodnosc'),
    );
  }
}

enum AiDiagnosisCategory { fishDisease, plantIssue, algae, other }

class AiDiagnosisResult {
  const AiDiagnosisResult({
    required this.problemName,
    required this.category,
    required this.confidence,
    required this.summary,
    required this.actions,
  });

  final String problemName;
  final AiDiagnosisCategory category;
  final int confidence;
  final String summary;
  final List<String> actions;

  factory AiDiagnosisResult.fromJson(Map<String, dynamic> json) {
    final name = json['problemName']?.toString().trim() ?? '';
    final summary = json['summary']?.toString().trim() ?? '';
    final rawActions = json['actions'];
    final actions = rawActions is List
        ? rawActions
              .whereType<String>()
              .map((action) => action.trim())
              .where((action) => action.isNotEmpty)
              .toList(growable: false)
        : const <String>[];
    final rawConfidence = json['confidence'];
    final confidence = rawConfidence is num
        ? rawConfidence.round()
        : int.tryParse('$rawConfidence');
    if (name.isEmpty ||
        summary.isEmpty ||
        actions.isEmpty ||
        confidence == null ||
        confidence < 0 ||
        confidence > 100) {
      throw const AiDiagnosisException(AiDiagnosisFailure.invalidResponse);
    }

    return AiDiagnosisResult(
      problemName: name,
      category: switch (json['category']?.toString().toLowerCase()) {
        'fish_disease' || 'fish disease' => AiDiagnosisCategory.fishDisease,
        'plant_issue' || 'plant problem' => AiDiagnosisCategory.plantIssue,
        'algae' => AiDiagnosisCategory.algae,
        _ => AiDiagnosisCategory.other,
      },
      confidence: confidence,
      summary: summary,
      actions: actions,
    );
  }
}

enum AiDiagnosisFailure {
  missingApiKey,
  invalidApiKey,
  authenticationRequired,
  proRequired,
  freeLimitReached,
  backendConfiguration,
  network,
  timeout,
  overloaded,
  serviceUnavailable,
  invalidResponse,
  requestFailed,
  invalidImage,
  unsupportedImage,
  imageTooLarge,
  cameraPermissionDenied,
  cameraUnavailable,
  galleryPermissionDenied,
  imagePicker,
  serverError,
  unavailable,
}

class AiDiagnosisException implements Exception {
  const AiDiagnosisException(
    this.failure, {
    this.debugDetails,
    this.renewsAt,
    this.code,
  });

  final AiDiagnosisFailure failure;
  final String? debugDetails;

  /// Short error code (no user data) that is safe to show for support.
  final String? code;

  /// Set for [AiDiagnosisFailure.freeLimitReached]: when the Free scan renews.
  final DateTime? renewsAt;

  @override
  String toString() {
    final details = debugDetails;
    return details == null
        ? 'AiDiagnosisException(${failure.name})'
        : 'AiDiagnosisException(${failure.name}): $details';
  }
}

typedef AiBackendCall = Future<Map<String, dynamic>> Function({
  required String imageBase64,
  required String mimeType,
  required String languageCode,
  required String mode,
});

class AiScannerService {
  AiScannerService({
    http.Client? client,
    String? apiKey,
    bool? useMock,
    FirebaseFunctions? functions,
    AiBackendCall? backendCall,
  }) : _client = client ?? http.Client(),
       apiKeyOverride = apiKey,
       _functions = functions ?? (backendCall == null ? _tryFunctions() : null),
       _backendCall = backendCall,
       useMock =
           useMock ??
           (kDebugMode &&
               const bool.fromEnvironment(
                 'AI_SCANNER_MOCK',
                 defaultValue: false,
               ));

  static const defaultApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _models = ['gemini-3.8-flash'];
  static const functionsRegion = 'us-central1';
  final http.Client _client;
  final String? apiKeyOverride;
  final bool useMock;
  final FirebaseFunctions? _functions;
  final AiBackendCall? _backendCall;

  void close() => _client.close();

  Future<AiDiagnosisResult> diagnose({
    required Uint8List imageBytes,
    required String mimeType,
    required String languageCode,
  }) async {
    if (useMock) return _mockDiagnosis(languageCode);
    final validatedMimeType = _validateImageInput(imageBytes, mimeType);
    final useBackend =
        _backendCall != null || (apiKeyOverride == null && _functions != null);
    if (useBackend) {
      try {
        final json = await _callBackend(
          imageBytes: imageBytes,
          mimeType: validatedMimeType,
          languageCode: languageCode,
          mode: 'diagnosis',
        );
        return AiDiagnosisResult.fromJson(json);
      } on AiDiagnosisException catch (error, stackTrace) {
        if (kDebugMode) {
          debugPrint('AI diagnosis validation failed: $error\n$stackTrace');
        }
        rethrow;
      } on FirebaseFunctionsException catch (error) {
        final details = _functionsDebugDetails(error);
        if (kDebugMode) {
          debugPrint('analyzeAquariumImage failed: $details');
        }
        throw AiDiagnosisException(
          failureForFunctionsError(error.code, error.details),
          debugDetails: details,
        );
      } on Object catch (error, stackTrace) {
        if (kDebugMode) {
          debugPrint('AI backend request failed: $error\n$stackTrace');
        }
        throw AiDiagnosisException(
          AiDiagnosisFailure.unavailable,
          debugDetails: '$error',
        );
      }
    }

    final apiKey = await _effectiveApiKey();
    if (apiKey.isEmpty) {
      throw const AiDiagnosisException(AiDiagnosisFailure.missingApiKey);
    }

    for (var index = 0; index < _models.length; index++) {
      http.Response response;
      try {
        response = await _client
            .post(
              Uri.https(
                'generativelanguage.googleapis.com',
                '/v1beta/models/${_models[index]}:generateContent',
                {'key': apiKey},
              ),
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({
                'contents': [
                  {
                    'parts': [
                      {'text': _diagnosisPrompt(languageCode)},
                      {
                        'inline_data': {
                          'mime_type': mimeType,
                          'data': base64Encode(imageBytes),
                        },
                      },
                    ],
                  },
                ],
                'generationConfig': {
                  'response_mime_type': 'application/json',
                  'temperature': 0.2,
                },
              }),
            )
            .timeout(const Duration(seconds: 45));
      } on TimeoutException {
        throw const AiDiagnosisException(AiDiagnosisFailure.timeout);
      } on http.ClientException {
        throw const AiDiagnosisException(AiDiagnosisFailure.network);
      } on Object {
        throw const AiDiagnosisException(AiDiagnosisFailure.unavailable);
      }

      if (response.statusCode == 404 && index < _models.length - 1) continue;
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw const AiDiagnosisException(AiDiagnosisFailure.invalidApiKey);
      }
      if (response.statusCode == 429 || response.statusCode == 503) {
        throw const AiDiagnosisException(AiDiagnosisFailure.overloaded);
      }
      if (response.statusCode != 200) {
        throw const AiDiagnosisException(AiDiagnosisFailure.requestFailed);
      }

      try {
        final payload = Map<String, dynamic>.from(
          jsonDecode(response.body) as Map,
        );
        final candidates = payload['candidates'];
        if (candidates is! List || candidates.isEmpty) {
          throw const AiDiagnosisException(AiDiagnosisFailure.invalidResponse);
        }
        final candidate = Map<String, dynamic>.from(candidates.first as Map);
        final content = Map<String, dynamic>.from(candidate['content'] as Map);
        final parts = content['parts'];
        if (parts is! List || parts.isEmpty) {
          throw const AiDiagnosisException(AiDiagnosisFailure.invalidResponse);
        }
        final text = (parts.first as Map)['text']?.toString() ?? '';
        final cleaned = text.replaceAll(RegExp(r'```(?:json)?|```'), '').trim();
        if (cleaned.isEmpty) {
          throw const AiDiagnosisException(AiDiagnosisFailure.invalidResponse);
        }
        return AiDiagnosisResult.fromJson(
          Map<String, dynamic>.from(jsonDecode(cleaned) as Map),
        );
      } on AiDiagnosisException {
        rethrow;
      } on Object {
        throw const AiDiagnosisException(AiDiagnosisFailure.invalidResponse);
      }
    }

    throw const AiDiagnosisException(AiDiagnosisFailure.requestFailed);
  }

  Future<String> _effectiveApiKey() async {
    final environmentApiKey = defaultApiKey.trim();
    if (environmentApiKey.isNotEmpty) return environmentApiKey;
    final overrideKey = apiKeyOverride?.trim() ?? '';
    if (overrideKey.isNotEmpty) return overrideKey;
    return '';
  }

  String _diagnosisPrompt(String languageCode) {
    final language = switch (languageCode) {
      'de' => 'German',
      'pl' => 'Polish',
      _ => 'English',
    };
    return '''
You are a cautious aquarium health assistant. Analyze the attached aquarium photo for visible fish disease, plant problems, or algae. Do not claim a definite veterinary diagnosis; describe the most likely visible issue and recommend safe, observable next steps. Do not prescribe medication doses.
Respond only with valid JSON, written in $language, with this exact shape:
{"problemName":"short issue name","category":"fish_disease|plant_issue|algae|other","confidence":0,"summary":"brief explanation","actions":["specific safe step 1","specific safe step 2"]}
Confidence must be an integer from 0 to 100. If the photo does not show a recognizable issue, say so clearly, lower confidence, and recommend checking water parameters or taking a clearer photo.
''';
  }

  AiDiagnosisResult _mockDiagnosis(String languageCode) {
    final isPolish = languageCode == 'pl';
    final isGerman = languageCode == 'de';
    return AiDiagnosisResult(
      problemName: isPolish
          ? 'Możliwy problem zdrowotny'
          : isGerman
          ? 'Mögliches Gesundheitsproblem'
          : 'Possible health issue',
      category: AiDiagnosisCategory.fishDisease,
      confidence: 72,
      summary: isPolish
          ? 'To demonstracyjny wynik. Obejrzyj rybę w dobrym świetle i porównaj objawy z pozostałymi mieszkańcami.'
          : isGerman
          ? 'Dies ist ein Demoergebnis. Beobachte den Fisch bei gutem Licht und vergleiche die Symptome mit den anderen Beckenbewohnern.'
          : 'This is a demo result. Observe the fish in good light and compare its symptoms with other tank inhabitants.',
      actions: isPolish
          ? const [
              'Sprawdź pH, temperaturę, amoniak i azotyny.',
              'Odizoluj rybę tylko wtedy, gdy objawy są widoczne lub stan się pogarsza.',
              'Skonsultuj leczenie z doświadczonym akwarystą przed użyciem preparatów.',
            ]
          : isGerman
          ? const [
              'Prüfe pH-Wert, Temperatur, Ammoniak und Nitrit.',
              'Isoliere den Fisch nur, wenn Symptome sichtbar sind oder sich sein Zustand verschlechtert.',
              'Sprich vor Behandlungen mit einer erfahrenen Aquaristik-Fachkraft.',
            ]
          : const [
              'Check pH, temperature, ammonia and nitrite.',
              'Isolate the fish only if symptoms are visible or its condition worsens.',
              'Consult an experienced aquarist before using treatments.',
            ],
    );
  }

  Future<void> testApiKey(String apiKey) async {
    final key = apiKey.trim();
    if (key.isEmpty) {
      throw const AiDiagnosisException(AiDiagnosisFailure.missingApiKey);
    }

    try {
      for (var index = 0; index < _models.length; index++) {
        final response = await _client
            .post(
              Uri.parse(
                'https://generativelanguage.googleapis.com/v1beta/models/'
                '${_models[index]}:generateContent?key=$key',
              ),
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({
                'contents': [
                  {
                    'parts': [
                      {'text': 'Odpowiedz jednym słowem: OK'},
                    ],
                  },
                ],
                'generationConfig': {'maxOutputTokens': 8},
              }),
            )
            .timeout(const Duration(seconds: 20));
        if (response.statusCode == 404 && index < _models.length - 1) {
          continue;
        }
        if (response.statusCode != 200) {
          if (response.statusCode == 401 || response.statusCode == 403) {
            throw const AiDiagnosisException(AiDiagnosisFailure.invalidApiKey);
          }
          if (response.statusCode == 429 || response.statusCode == 503) {
            throw const AiDiagnosisException(AiDiagnosisFailure.overloaded);
          }
          throw const AiDiagnosisException(AiDiagnosisFailure.requestFailed);
        }
        return;
      }
    } on TimeoutException {
      throw const AiDiagnosisException(AiDiagnosisFailure.timeout);
    } on http.ClientException {
      throw const AiDiagnosisException(AiDiagnosisFailure.network);
    }
  }

  Future<AiScanResult> analyze(Uint8List imageBytes, String mimeType) async {
    final validatedMimeType = _validateImageInput(imageBytes, mimeType);
    if (apiKeyOverride == null &&
        (_functions != null || _backendCall != null)) {
      try {
        final json = await _callBackend(
          imageBytes: imageBytes,
          mimeType: validatedMimeType,
          languageCode: 'pl',
          mode: 'species',
        );
        return AiScanResult.fromJson(json);
      } on FirebaseFunctionsException catch (error) {
        throw AiScannerException(
          _messageForFunctionsCode(error.code, error.message),
        );
      } on Object {
        throw const AiScannerException(
          'Skaner AI jest chwilowo niedostępny. Spróbuj ponownie później.',
        );
      }
    }
    return _analyzeWithGemini(imageBytes, validatedMimeType);
  }

  Future<Map<String, dynamic>> _callBackend({
    required Uint8List imageBytes,
    required String mimeType,
    required String languageCode,
    required String mode,
  }) async {
    final call = _backendCall;
    if (call != null) {
      return call(
        imageBase64: base64Encode(imageBytes),
        mimeType: mimeType,
        languageCode: languageCode,
        mode: mode,
      );
    }
    final functions = _functions;
    if (functions == null) {
      throw const AiDiagnosisException(AiDiagnosisFailure.unavailable);
    }
    final result = await functions
        .httpsCallable(
          'analyzeAquariumImage',
          options: HttpsCallableOptions(timeout: const Duration(seconds: 100)),
        )
        .call({
          'imageBase64': base64Encode(imageBytes),
          'mimeType': mimeType,
          'languageCode': languageCode,
          'mode': mode,
        });
    if (result.data is! Map) {
      throw const AiDiagnosisException(AiDiagnosisFailure.invalidResponse);
    }
    return Map<String, dynamic>.from(result.data as Map);
  }

  static FirebaseFunctions? _tryFunctions() {
    try {
      return FirebaseFunctions.instanceFor(region: functionsRegion);
    } on Object {
      return null;
    }
  }

  static AiDiagnosisFailure failureForFunctionsError(
    String code,
    Object? details,
  ) {
    final detailMap = details is Map ? details : const <Object?, Object?>{};
    final providerStatus = detailMap['providerStatus'];
    if (code == 'invalid-argument' && providerStatus is num) {
      return AiDiagnosisFailure.requestFailed;
    }
    final reason = detailMap['reason'];
    if (code == 'permission-denied' &&
        reason is String &&
        reason.startsWith('free-quota')) {
      return AiDiagnosisFailure.freeLimitReached;
    }
    return switch (code) {
      'permission-denied' => AiDiagnosisFailure.proRequired,
      'unauthenticated' => AiDiagnosisFailure.authenticationRequired,
      'failed-precondition' => AiDiagnosisFailure.backendConfiguration,
      'resource-exhausted' => AiDiagnosisFailure.overloaded,
      'invalid-argument' => AiDiagnosisFailure.invalidImage,
      // The function reports unusable model answers as `internal` + model.
      'internal' =>
        providerStatus is num
            ? AiDiagnosisFailure.requestFailed
            : detailMap['model'] != null
            ? AiDiagnosisFailure.invalidResponse
            : AiDiagnosisFailure.serverError,
      'not-found' => AiDiagnosisFailure.backendConfiguration,
      'deadline-exceeded' => AiDiagnosisFailure.timeout,
      'unavailable' =>
        providerStatus is num
            ? AiDiagnosisFailure.serviceUnavailable
            : AiDiagnosisFailure.network,
      _ => AiDiagnosisFailure.requestFailed,
    };
  }

  static String _messageForFunctionsCode(String code, String? message) =>
      switch (code) {
        'resource-exhausted' =>
          'Usługa AI jest chwilowo zajęta. Spróbuj ponownie.',
        'permission-denied' => 'Funkcja AI wymaga aktywnego planu PRO.',
        'unauthenticated' => 'Sesja logowania wygasła. Zaloguj się ponownie.',
        'failed-precondition' => 'Usługa AI nie jest obecnie poprawnie skonfigurowana. Spróbuj ponownie później.',
        'invalid-argument' =>
          'Wybierz prawidłowe zdjęcie w formacie JPEG, PNG, WebP lub GIF.',
        _ =>
          message ??
              'Skaner AI jest chwilowo niedostępny. Spróbuj ponownie później.',
      };

  static String? detectImageMimeType(Uint8List imageBytes) {
    if (imageBytes.length >= 3 &&
        imageBytes[0] == 0xFF &&
        imageBytes[1] == 0xD8 &&
        imageBytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    const pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
    if (imageBytes.length >= pngSignature.length &&
        _startsWith(imageBytes, pngSignature)) {
      return 'image/png';
    }
    if (imageBytes.length >= 6 &&
        (String.fromCharCodes(imageBytes.take(6)) == 'GIF87a' ||
            String.fromCharCodes(imageBytes.take(6)) == 'GIF89a')) {
      return 'image/gif';
    }
    if (imageBytes.length >= 12 &&
        String.fromCharCodes(imageBytes.take(4)) == 'RIFF' &&
        String.fromCharCodes(imageBytes.skip(8).take(4)) == 'WEBP') {
      return 'image/webp';
    }
    return null;
  }

  static bool _startsWith(Uint8List bytes, List<int> signature) {
    for (var index = 0; index < signature.length; index++) {
      if (bytes[index] != signature[index]) return false;
    }
    return true;
  }

  /// Renewal time of the weekly Free scan carried by a `free-quota` error.
  static DateTime? freeQuotaRenewsAt(Object? details) {
    if (details is! Map) return null;
    final value = details['renewsAt'];
    if (value is! num || value <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(value.toInt());
  }

  /// Validates picked image bytes and returns the detected MIME type.
  static String validateImageInput(Uint8List imageBytes, String mimeType) =>
      _validateImageInput(imageBytes, mimeType);

  static String _validateImageInput(Uint8List imageBytes, String mimeType) {
    if (imageBytes.isEmpty) {
      throw const AiDiagnosisException(AiDiagnosisFailure.invalidImage);
    }
    final detectedMimeType = detectImageMimeType(imageBytes);
    if (detectedMimeType == null) {
      throw AiDiagnosisException(
        AiDiagnosisFailure.unsupportedImage,
        debugDetails:
            'Unsupported image signature; bytes=${imageBytes.length}.',
      );
    }
    final declaredMimeType = mimeType.trim().toLowerCase().split(';').first;
    if (declaredMimeType != detectedMimeType) {
      throw AiDiagnosisException(
        AiDiagnosisFailure.invalidImage,
        debugDetails:
            'Image MIME mismatch: declared=$declaredMimeType, '
            'detected=$detectedMimeType, bytes=${imageBytes.length}.',
      );
    }
    return detectedMimeType;
  }

  static String _functionsDebugDetails(FirebaseFunctionsException error) {
    final details = error.details;
    return 'function=analyzeAquariumImage, code=${error.code}, '
        'message=${error.message ?? 'Brak komunikatu'}, details=$details';
  }

  Future<AiScanResult> _analyzeWithGemini(
    Uint8List imageBytes,
    String mimeType,
  ) async {
    final apiKey = await _effectiveApiKey();
    if (apiKey.trim().isEmpty) {
      throw const AiScannerException(
        'Skaner AI jest chwilowo niedostępny. Spróbuj ponownie później.',
      );
    }
    var overloadFailures = 0;
    for (var index = 0; index < _models.length; index++) {
      try {
        final requestUrl =
            'https://generativelanguage.googleapis.com/v1beta/models/'
            '${_models[index]}:generateContent?key=$apiKey';
        if (kDebugMode) {
          debugPrint('Requesting Gemini model ${_models[index]}.');
        }
        final response = await _client
            .post(
              Uri.parse(requestUrl),
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({
                'contents': [
                  {
                    'parts': [
                      {'text': _geminiPrompt},
                      {
                        'inline_data': {
                          'mime_type': mimeType,
                          'data': base64Encode(imageBytes),
                        },
                      },
                    ],
                  },
                ],
                'generationConfig': {'response_mime_type': 'application/json'},
              }),
            )
            .timeout(const Duration(seconds: 45));
        if (response.statusCode != 200) {
          if (response.statusCode == 503 || response.statusCode == 429) {
            overloadFailures++;
            if (index < _models.length - 1) {
              await Future<void>.delayed(const Duration(milliseconds: 1500));
              continue;
            }
            throw const AiScannerException(
              'Serwery AI są obecnie przeciążone. Spróbuj ponownie za chwilę.',
            );
          }
          if (response.statusCode == 404 && index < _models.length - 1) {
            debugPrint(
              'Gemini model ${_models[index]} is unavailable; trying fallback.',
            );
            continue;
          }
          // The provider body may echo request data, so it is never surfaced.
          throw AiScannerException(
            'Analiza AI nie powiodła się (HTTP ${response.statusCode}). '
            'Spróbuj ponownie później.',
          );
        }
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List<dynamic>? ?? const [];
        final candidate = candidates.isEmpty
            ? const <String, dynamic>{}
            : Map<String, dynamic>.from(candidates.first as Map);
        final content = Map<String, dynamic>.from(
          candidate['content'] as Map? ?? const {},
        );
        final parts = content['parts'] as List<dynamic>? ?? const [];
        final text = parts.isEmpty
            ? ''
            : (parts.first as Map)['text']?.toString().trim() ?? '';
        if (text.isEmpty) {
          throw const AiScannerException('Gemini nie zwróciło wyniku analizy.');
        }
        final cleanedText = text.replaceAll(RegExp(r'```json|```'), '').trim();
        return AiScanResult.fromJson(
          Map<String, dynamic>.from(jsonDecode(cleanedText) as Map),
        );
      } on TimeoutException {
        throw const AiScannerException('Analiza Gemini trwała zbyt długo.');
      } on http.ClientException {
        // ClientException messages can contain the request URL with the key.
        throw const AiScannerException(
          'Brak połączenia z usługą AI. Sprawdź internet i spróbuj ponownie.',
        );
      } on FormatException {
        throw const AiScannerException(
          'Gemini zwróciło nieprawidłowy format JSON.',
        );
      }
    }
    if (overloadFailures == _models.length) {
      throw const AiScannerException(
        'Serwery AI są obecnie przeciążone. Spróbuj ponownie za chwilę.',
      );
    }
    throw const AiScannerException('Gemini nie zwróciło wyniku analizy.');
  }

  static const _geminiPrompt = '''Przeanalizuj to zdjęcie akwarystyczne. Zwróć WYŁĄCZNIE poprawny JSON bez żadnego dodatkowego tekstu ani znaczników markdown codeblock.
Wymagane pola w JSON:
- namePl (String, nazwa polska)
- nameLatin (String, nazwa łacińska)
- category (String, np. Ryba, Roślina, Bezkręgowiec)
- description (String, krótki opis)
- phRange (String, np. '6.0 - 7.5')
- tempRange (String, np. '22 - 28')
- difficulty (String, np. Łatwy, Średni, Trudny)
- minTankVolume (int lub String, np. 50)''';
}

class MockAiScannerService {
  static const result = AiScanResult(
    polishName: 'Neonek Innesa',
    latinName: 'Paracheirodon innesi',
    type: 'ryba',
    temperature: '20-26',
    ph: '5.0-7.5',
    minimumVolume: 60,
    difficulty: 'Łatwy',
    description: 'Spokojna ryba ławicowa, która najlepiej prezentuje się w grupie. Preferuje zacienione miejsca i roślinne akwaria.',
    compatibility: 'Trzymaj minimum 6 sztuk. Unikaj dużych, drapieżnych ryb i zapewnij spokojnych współmieszkańców.',
    isMock: true,
  );
}

class AiScannerException implements Exception {
  const AiScannerException(this.message);

  final String message;

  @override
  String toString() => message;
}

Map<String, dynamic> _asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

String _requiredText(dynamic value, String field) {
  final text = value?.toString().trim() ?? '';
  if (text.isEmpty) {
    throw AiScannerException('Brak pola $field w odpowiedzi AI.');
  }
  return text;
}

String _rangeText(dynamic value, {String fallback = 'Brak danych'}) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  final range = _asMap(value);
  if (range.isEmpty) return fallback;
  return '${range['min'] ?? '?'} - ${range['max'] ?? '?'}';
}

String _textOrFallback(Object? value, String fallback) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? fallback : text;
}

int _numberOrDefault(Object? value) {
  final parsed = value is num ? value.toInt() : int.tryParse('$value') ?? 0;
  return parsed > 0 ? parsed : 50;
}
