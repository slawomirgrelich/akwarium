import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../ai_scanner_service.dart';
import '../models/plant_scan.dart';
import '../utils/firebase_runtime.dart';
import '../utils/scan_image.dart';

/// Sends the callable payload and returns the raw response map.
typedef PlantScanBackendCall = Future<Map<String, dynamic>> Function(
  Map<String, Object?> payload,
);

class PlantScanOutcome {
  const PlantScanOutcome({required this.result, this.quota});

  final PlantScanResult result;

  /// Allowance after this scan, when the backend reported it.
  final PlantScanQuota? quota;
}

/// Runs AI plant scans through the `analyzeAquariumImage` callable
/// (`mode: 'plant'`). There is intentionally no direct-Gemini path, so the
/// Free weekly limit enforced by the backend cannot be bypassed.
class PlantScanService {
  PlantScanService({this._backendCall, this._functions, bool? useMock})
    : useMock =
          useMock ??
          (kDebugMode &&
              const bool.fromEnvironment(
                'AI_SCANNER_MOCK',
                defaultValue: false,
              ));

  static const functionName = 'analyzeAquariumImage';

  final PlantScanBackendCall? _backendCall;
  final FirebaseFunctions? _functions;
  final bool useMock;

  Future<PlantScanOutcome> scan({
    required Uint8List imageBytes,
    required String mimeType,
    required String languageCode,
    required PlantScanGoal goal,
  }) async {
    if (useMock) {
      return PlantScanOutcome(result: mockPlantScan(goal, languageCode));
    }
    var validatedMimeType = AiScannerService.validateImageInput(
      imageBytes,
      mimeType,
    );
    var upload = imageBytes;
    if (upload.length > maxScanImageBytes) {
      upload = await _downscale(upload);
      validatedMimeType = 'image/jpeg';
    }
    final Map<String, dynamic> response;
    try {
      response = await _call({
        'imageBase64': base64Encode(upload),
        'mimeType': validatedMimeType,
        'languageCode': languageCode,
        'mode': 'plant',
        'goal': goal.wireName,
      }).timeout(const Duration(seconds: 110));
    } on AiDiagnosisException {
      rethrow;
    } on FirebaseFunctionsException catch (error) {
      throw mapFunctionsError(error.code, error.details);
    } on TimeoutException {
      throw const AiDiagnosisException(
        AiDiagnosisFailure.timeout,
        code: 'timeout',
      );
    } on Object catch (error) {
      // Only the error type is kept: messages can include request payloads.
      throw AiDiagnosisException(
        AiDiagnosisFailure.unavailable,
        debugDetails: 'function=$functionName, error=${error.runtimeType}',
        code: '${error.runtimeType}',
      );
    }
    return parseResponse(response, goal);
  }

  static Future<Uint8List> _downscale(Uint8List bytes) async {
    Uint8List? resized;
    try {
      resized = await compute(downscaleScanImage, bytes);
    } on Object catch (error) {
      if (kDebugMode) {
        debugPrint('Scan image downscale failed: ${error.runtimeType}');
      }
    }
    if (resized == null || resized.length > maxScanImageBytes) {
      throw const AiDiagnosisException(AiDiagnosisFailure.imageTooLarge);
    }
    return resized;
  }

  /// Maps a callable error to a user-safe failure. Debug details contain the
  /// error code and provider status only, never user data or response bodies.
  static AiDiagnosisException mapFunctionsError(String code, Object? details) {
    final failure = AiScannerService.failureForFunctionsError(code, details);
    final providerStatus = details is Map ? details['providerStatus'] : null;
    return AiDiagnosisException(
      failure,
      debugDetails:
          'function=$functionName, code=$code'
          '${providerStatus is num ? ', providerStatus=$providerStatus' : ''}',
      renewsAt: failure == AiDiagnosisFailure.freeLimitReached
          ? AiScannerService.freeQuotaRenewsAt(details)
          : null,
      code: providerStatus is num ? '$code/$providerStatus' : code,
    );
  }

  /// Accepts `{result, quota}` as well as a bare result map from older
  /// backend versions.
  static PlantScanOutcome parseResponse(
    Map<Object?, Object?> response,
    PlantScanGoal goal,
  ) {
    final rawResult = response['result'];
    final resultMap = rawResult is Map ? rawResult : response;
    return PlantScanOutcome(
      result: PlantScanResult.fromJson(resultMap, goal: goal),
      quota: PlantScanQuota.tryParse(response['quota']),
    );
  }

  Future<Map<String, dynamic>> _call(Map<String, Object?> payload) async {
    final call = _backendCall;
    if (call != null) return call(payload);
    final functions = _functions ?? _tryFunctions();
    if (functions == null) {
      throw const AiDiagnosisException(AiDiagnosisFailure.unavailable);
    }
    final result = await functions
        .httpsCallable(
          functionName,
          options: HttpsCallableOptions(timeout: const Duration(seconds: 100)),
        )
        .call<Object?>(payload);
    final data = result.data;
    if (data is! Map) {
      throw const AiDiagnosisException(AiDiagnosisFailure.invalidResponse);
    }
    return Map<String, dynamic>.from(data);
  }

  static FirebaseFunctions? _tryFunctions() {
    try {
      return FirebaseFunctions.instanceFor(
        region: AiScannerService.functionsRegion,
      );
    } on Object {
      return null;
    }
  }
}

PlantScanResult mockPlantScan(PlantScanGoal goal, String languageCode) {
  final pl = languageCode == 'pl';
  final de = languageCode == 'de';
  return PlantScanResult(
    goal: goal,
    subject: PlantScanSubject.plant,
    isMock: true,
    identification: goal.wantsIdentification
        ? PlantIdentification(
            primary: PlantSpeciesMatch(
              commonName: pl
                  ? 'Żabienica amazońska'
                  : de
                  ? 'Amazonasschwertpflanze'
                  : 'Amazon sword',
              latinName: 'Echinodorus grisebachii',
              confidence: 82,
            ),
            alternatives: const [
              PlantSpeciesMatch(
                latinName: 'Echinodorus bleheri',
                confidence: 11,
              ),
            ],
          )
        : null,
    diagnosis: goal.wantsDiagnosis
        ? PlantDiagnosis(
            condition: PlantCondition.minor,
            summary: pl
                ? 'To demonstracyjny wynik. Starsze liście bledną – możliwy niedobór.'
                : de
                ? 'Dies ist ein Demoergebnis. Ältere Blätter werden blasser – möglicher Nährstoffmangel.'
                : 'This is a demo result. Older leaves are fading – possible deficiency.',
            issues: [
              PlantIssue(
                kind: PlantIssueKind.deficiency,
                name: pl
                    ? 'Niedobór potasu'
                    : de
                    ? 'Kaliummangel'
                    : 'Potassium deficiency',
                confidence: 64,
              ),
            ],
            actions: [
              pl
                  ? 'Sprawdź dawkowanie nawozu makro (K).'
                  : de
                  ? 'Prüfe die Dosierung des Makronährstoffdüngers (K).'
                  : 'Check your macro (K) fertilizer dosing.',
            ],
          )
        : null,
  );
}

/// Reads the Free allowance. PRO users are never limited.
abstract interface class PlantScanQuotaSource {
  Future<PlantScanQuota?> load({required bool isPro});
}

class FirestorePlantScanQuotaSource implements PlantScanQuotaSource {
  FirestorePlantScanQuotaSource({this._firestore, this.clock});

  final FirebaseFirestore? _firestore;
  final DateTime Function()? clock;

  @override
  Future<PlantScanQuota?> load({required bool isPro}) async {
    if (isPro) return const PlantScanQuota.pro();
    final user = safeFirebaseCurrentUser('PlantScanQuota');
    if (user == null) return null;
    try {
      final snapshot = await (_firestore ?? FirebaseFirestore.instance)
          .collection('ai_scan_quota')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 8));
      final lastScanAt = snapshot.data()?['lastScanAt'];
      return PlantScanQuota.fromLastScan(
        lastScanAt is Timestamp ? lastScanAt.toDate() : null,
        (clock ?? DateTime.now)(),
      );
    } on Object catch (error) {
      if (kDebugMode) {
        debugPrint('Plant scan quota unavailable: ${error.runtimeType}');
      }
      return null;
    }
  }
}

abstract interface class PlantScanHistoryRepository {
  Future<List<PlantScanRecord>> load();
  Future<PlantScanRecord> add(PlantScanRecord record);
  Future<void> update(PlantScanRecord record);
}

class InMemoryPlantScanHistoryRepository implements PlantScanHistoryRepository {
  InMemoryPlantScanHistoryRepository([List<PlantScanRecord> initial = const []])
    : records = [...initial];

  final List<PlantScanRecord> records;
  var _nextId = 0;

  @override
  Future<List<PlantScanRecord>> load() async => List.unmodifiable(records);

  @override
  Future<PlantScanRecord> add(PlantScanRecord record) async {
    final saved = PlantScanRecord(
      id: record.id.isEmpty ? 'scan-${_nextId++}' : record.id,
      goal: record.goal,
      createdAt: record.createdAt,
      result: record.result,
      thumbnailBase64: record.thumbnailBase64,
      tankId: record.tankId,
      tankName: record.tankName,
      note: record.note,
      updatedAt: record.updatedAt,
    );
    records.add(saved);
    return saved;
  }

  @override
  Future<void> update(PlantScanRecord record) async {
    final index = records.indexWhere((item) => item.id == record.id);
    if (index >= 0) records[index] = record;
  }
}

/// `users/{uid}/plant_scans/{id}`. Writes are not awaited against the server
/// so saving works offline; Firestore syncs them once the device reconnects.
class FirestorePlantScanHistoryRepository
    implements PlantScanHistoryRepository {
  FirestorePlantScanHistoryRepository({
    required this.userId,
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  static const maxEntries = 100;

  final String userId;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('users').doc(userId).collection('plant_scans');

  @override
  Future<List<PlantScanRecord>> load() async {
    final snapshot = await _collection
        .orderBy('createdAt', descending: true)
        .limit(maxEntries)
        .get();
    return [
      for (final doc in snapshot.docs)
        PlantScanRecord.fromMap(doc.data(), id: doc.id),
    ];
  }

  @override
  Future<PlantScanRecord> add(PlantScanRecord record) async {
    final reference = record.id.isEmpty
        ? _collection.doc()
        : _collection.doc(record.id);
    final saved = PlantScanRecord(
      id: reference.id,
      goal: record.goal,
      createdAt: record.createdAt,
      result: record.result,
      thumbnailBase64: record.thumbnailBase64,
      tankId: record.tankId,
      tankName: record.tankName,
      note: record.note,
      updatedAt: record.updatedAt,
    );
    _write(reference.set(saved.toMap()));
    return saved;
  }

  @override
  Future<void> update(PlantScanRecord record) async {
    _write(
      _collection.doc(record.id).set({
        'note': record.note,
        'tankId': record.tankId,
        'tankName': record.tankName,
        'updatedAt': Timestamp.fromDate(record.updatedAt ?? DateTime.now()),
      }, SetOptions(merge: true)),
    );
  }

  void _write(Future<void> pending) {
    unawaited(
      pending.catchError((Object error) {
        if (kDebugMode) {
          debugPrint('Plant scan history sync failed: ${error.runtimeType}');
        }
      }),
    );
  }
}

/// Small JPEG preview stored with history entries (~160 px wide).
Future<String> buildPlantScanThumbnail(Uint8List imageBytes) async {
  try {
    return await compute(encodePlantScanThumbnail, imageBytes);
  } on Object {
    return '';
  }
}

String encodePlantScanThumbnail(Uint8List imageBytes) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(imageBytes);
  } on Object {
    // Some decoders throw on truncated/garbage input instead of returning null.
    return '';
  }
  if (decoded == null) return '';
  final resized = decoded.width > 160
      ? img.copyResize(decoded, width: 160)
      : decoded;
  return base64Encode(img.encodeJpg(resized, quality: 70));
}
