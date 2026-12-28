import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import '../ai_scanner_service.dart';
import '../models/aquarium_firestore_model.dart';
import '../models/water_advisor.dart';
import '../utils/firebase_runtime.dart';

typedef WaterAdvisorBackendCall =
    Future<Map<String, dynamic>> Function(Map<String, Object?> payload);

/// Advisor-specific failure details on top of the shared AI failure codes.
enum WaterAdvisorErrorReason { generic, fairUse, invalidInput }

class WaterAdvisorException extends AiDiagnosisException {
  const WaterAdvisorException(
    super.failure, {
    super.debugDetails,
    super.renewsAt,
    this.reason = WaterAdvisorErrorReason.generic,
  });

  final WaterAdvisorErrorReason reason;
}

class WaterAdvisorOutcome {
  const WaterAdvisorOutcome({required this.result, this.quota});

  final WaterAdvisorResult result;
  final WaterAdvisorQuota? quota;
}

/// Runs the AI water-parameter analysis through the `analyzeWaterParameters`
/// callable. Limits (Free: 1 per 7 days) are enforced by the backend only.
class WaterAdvisorService {
  WaterAdvisorService({this._backendCall, this._functions});

  static const functionName = 'analyzeWaterParameters';

  final WaterAdvisorBackendCall? _backendCall;
  final FirebaseFunctions? _functions;

  Future<WaterAdvisorOutcome> analyze({
    required AquariumModel aquarium,
    required List<WaterParametersModel> measurements,
    required String languageCode,
  }) async {
    final payload = buildWaterAdvisorPayload(
      aquarium: aquarium,
      measurements: measurements,
      languageCode: languageCode,
    );
    if ((payload['measurements'] as List).isEmpty) {
      throw const WaterAdvisorException(
        AiDiagnosisFailure.requestFailed,
        reason: WaterAdvisorErrorReason.invalidInput,
      );
    }
    final Map<String, dynamic> response;
    try {
      response = await _call(payload);
    } on AiDiagnosisException {
      rethrow;
    } on FirebaseFunctionsException catch (error) {
      throw mapFunctionsError(error.code, error.details);
    } on TimeoutException {
      throw const WaterAdvisorException(AiDiagnosisFailure.timeout);
    } on Object catch (error) {
      throw WaterAdvisorException(
        AiDiagnosisFailure.unavailable,
        debugDetails: 'function=$functionName, error=${error.runtimeType}',
      );
    }
    return parseResponse(response);
  }

  static WaterAdvisorException mapFunctionsError(String code, Object? details) {
    final reason = details is Map ? details['reason'] : null;
    final debug = 'function=$functionName, code=$code';
    if (code == 'resource-exhausted' && reason == 'fair-use') {
      return WaterAdvisorException(
        AiDiagnosisFailure.overloaded,
        debugDetails: debug,
        renewsAt: AiScannerService.freeQuotaRenewsAt(details),
        reason: WaterAdvisorErrorReason.fairUse,
      );
    }
    if (code == 'invalid-argument') {
      return WaterAdvisorException(
        AiDiagnosisFailure.requestFailed,
        debugDetails: debug,
        reason: WaterAdvisorErrorReason.invalidInput,
      );
    }
    final failure = AiScannerService.failureForFunctionsError(code, details);
    return WaterAdvisorException(
      failure,
      debugDetails: debug,
      renewsAt: failure == AiDiagnosisFailure.freeLimitReached
          ? AiScannerService.freeQuotaRenewsAt(details)
          : null,
    );
  }

  static WaterAdvisorOutcome parseResponse(Map<Object?, Object?> response) {
    final rawResult = response['result'];
    final result = WaterAdvisorResult.tryParse(
      rawResult is Map ? rawResult : response,
    );
    if (result == null) {
      throw const WaterAdvisorException(AiDiagnosisFailure.invalidResponse);
    }
    return WaterAdvisorOutcome(
      result: result,
      quota: WaterAdvisorQuota.tryParse(response['quota']),
    );
  }

  Future<Map<String, dynamic>> _call(Map<String, Object?> payload) async {
    final call = _backendCall;
    if (call != null) return call(payload);
    final functions = _functions ?? _tryFunctions();
    if (functions == null) {
      throw const WaterAdvisorException(AiDiagnosisFailure.unavailable);
    }
    final result = await functions
        .httpsCallable(
          functionName,
          options: HttpsCallableOptions(timeout: const Duration(seconds: 100)),
        )
        .call<Object?>(payload);
    final data = result.data;
    if (data is! Map) {
      throw const WaterAdvisorException(AiDiagnosisFailure.invalidResponse);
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

abstract interface class WaterAdvisorQuotaSource {
  Future<WaterAdvisorQuota?> load({required bool isPro});
}

/// Reads `ai_water_advisor_quota/{uid}.lastAnalysisAt` (owner read-only).
class FirestoreWaterAdvisorQuotaSource implements WaterAdvisorQuotaSource {
  FirestoreWaterAdvisorQuotaSource({this._firestore, this.clock});

  final FirebaseFirestore? _firestore;
  final DateTime Function()? clock;

  @override
  Future<WaterAdvisorQuota?> load({required bool isPro}) async {
    if (isPro) return const WaterAdvisorQuota.pro();
    final user = safeFirebaseCurrentUser('WaterAdvisorQuota');
    if (user == null) return null;
    try {
      final snapshot = await (_firestore ?? FirebaseFirestore.instance)
          .collection('ai_water_advisor_quota')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 8));
      final lastAt = snapshot.data()?['lastAnalysisAt'];
      return WaterAdvisorQuota.fromLastScan(
        lastAt is Timestamp ? lastAt.toDate() : null,
        (clock ?? DateTime.now)(),
      );
    } on Object catch (error) {
      if (kDebugMode) {
        debugPrint('Water advisor quota unavailable: ${error.runtimeType}');
      }
      return null;
    }
  }
}
