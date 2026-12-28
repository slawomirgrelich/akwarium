import 'aquarium_firestore_model.dart';
import 'partner_offer.dart';
import 'plant_scan.dart';

/// Free allowance of the water advisor has the same shape as the scanner one
/// (1 analysis per 7 days, unlimited in PRO).
typedef WaterAdvisorQuota = PlantScanQuota;

/// Backend accepts at most this many measurements per analysis.
const kWaterAdvisorMaxMeasurements = 6;

enum WaterAdvisorStatus {
  optimal,
  attention,
  critical;

  static WaterAdvisorStatus fromWire(Object? value) {
    final normalized = '$value'.trim().toLowerCase();
    for (final status in values) {
      if (status.name == normalized) return status;
    }
    return WaterAdvisorStatus.attention;
  }
}

enum WaterFindingStatus {
  ok,
  warn,
  danger;

  static WaterFindingStatus fromWire(Object? value) {
    final normalized = '$value'.trim().toLowerCase();
    for (final status in values) {
      if (status.name == normalized) return status;
    }
    return WaterFindingStatus.warn;
  }
}

class WaterAdvisorFinding {
  const WaterAdvisorFinding({
    required this.parameter,
    required this.message,
    this.status = WaterFindingStatus.warn,
  });

  final String parameter;
  final WaterFindingStatus status;
  final String message;

  static WaterAdvisorFinding? tryParse(Object? raw) {
    if (raw is String) {
      final message = raw.trim();
      return message.isEmpty
          ? null
          : WaterAdvisorFinding(parameter: '', message: message);
    }
    if (raw is! Map) return null;
    final parameter = _text(raw['parameter'] ?? raw['name']);
    final message = _text(raw['message'] ?? raw['details']);
    if (parameter.isEmpty && message.isEmpty) return null;
    return WaterAdvisorFinding(
      parameter: parameter,
      status: WaterFindingStatus.fromWire(raw['status']),
      message: message,
    );
  }
}

class WaterAdvisorResult {
  const WaterAdvisorResult({
    required this.status,
    required this.headline,
    this.summary = '',
    this.keyFindings = const [],
    this.actions = const [],
    this.recommendedTags = const [],
  });

  final WaterAdvisorStatus status;
  final String headline;
  final String summary;
  final List<WaterAdvisorFinding> keyFindings;
  final List<String> actions;
  final List<String> recommendedTags;

  /// Returns null when the payload has no usable text at all.
  static WaterAdvisorResult? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final findings = <WaterAdvisorFinding>[];
    final rawFindings = raw['keyFindings'];
    if (rawFindings is List) {
      for (final item in rawFindings) {
        final finding = WaterAdvisorFinding.tryParse(item);
        if (finding != null) findings.add(finding);
      }
    }
    final actions = <String>[];
    final rawActions = raw['actions'];
    if (rawActions is List) {
      for (final item in rawActions) {
        final action = _text(item);
        if (action.isNotEmpty) actions.add(action);
      }
    }
    final headline = _text(raw['headline']);
    final summary = _text(raw['summary']);
    if (headline.isEmpty &&
        summary.isEmpty &&
        findings.isEmpty &&
        actions.isEmpty) {
      return null;
    }
    return WaterAdvisorResult(
      status: WaterAdvisorStatus.fromWire(raw['status']),
      headline: headline,
      summary: summary,
      keyFindings: List.unmodifiable(findings.take(8)),
      actions: List.unmodifiable(actions.take(8)),
      recommendedTags: sanitizePartnerOfferTags(raw['recommendedTags']),
    );
  }
}

/// Builds the `analyzeWaterParameters` payload from the tank and its latest
/// measurements. Measurements without any value are skipped; the newest
/// [kWaterAdvisorMaxMeasurements] are sent in chronological order.
Map<String, Object?> buildWaterAdvisorPayload({
  required AquariumModel aquarium,
  required List<WaterParametersModel> measurements,
  required String languageCode,
}) {
  final usable =
      measurements.where((m) => waterAdvisorMeasurementMap(m) != null).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  final latest = usable.take(kWaterAdvisorMaxMeasurements).toList().reversed;
  final co2System = aquarium.equipment?.co2System?.trim() ?? '';
  final hasPlants = _hasPlants(aquarium.type);
  return {
    'languageCode': languageCode,
    'tankName': _limit(aquarium.name.trim(), 80),
    if (aquarium.capacityLiters > 0) 'volumeLiters': aquarium.capacityLiters,
    if (aquarium.type.trim().isNotEmpty)
      'tankType': _limit(aquarium.type.trim(), 40),
    'hasCo2': co2System.isNotEmpty,
    if (hasPlants != null) 'hasPlants': hasPlants,
    'measurements': [
      for (final measurement in latest) waterAdvisorMeasurementMap(measurement),
    ],
  };
}

/// Maps the app model to backend field names; null when nothing was measured.
Map<String, Object?>? waterAdvisorMeasurementMap(WaterParametersModel m) {
  final values = <String, double?>{
    'ph': m.ph,
    'kh': m.kh,
    'gh': m.gh,
    'no2': m.no2,
    'no3': m.no3,
    'po4': m.po4,
    'nh3': m.nh3Nh4,
    'temperature': m.temp,
    'fe': m.fe,
    'k': m.k,
    'mg': m.mg,
    'co2': m.co2,
    'tds': m.tds,
    'chlorine': m.chlorine,
  }..removeWhere((_, value) => value == null || !value.isFinite || value < 0);
  if (values.isEmpty) return null;
  return {'measuredAt': m.timestamp.toUtc().toIso8601String(), ...values};
}

bool hasWaterAdvisorData(List<WaterParametersModel> measurements) =>
    measurements.any((m) => waterAdvisorMeasurementMap(m) != null);

bool? _hasPlants(String type) {
  final normalized = type.toLowerCase();
  const plantedHints = ['roś', 'plant', 'holend', 'dutch'];
  return plantedHints.any(normalized.contains) ? true : null;
}

String _limit(String value, int max) =>
    value.length <= max ? value : value.substring(0, max);

String _text(Object? value) => value is String ? value.trim() : '';
