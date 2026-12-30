import 'package:cloud_firestore/cloud_firestore.dart';

import '../ai_scanner_service.dart';
import '../data/species_catalog.dart';
import '../data/species_catalog_en.dart';
import '../services/plan_limits.dart';
import '../utils/species_search.dart';
import 'partner_offer.dart';
import 'species_models.dart';

/// What the user wants the AI plant scanner to do with the photo.
enum PlantScanGoal {
  identify('identify'),
  diagnose('diagnose'),
  both('both');

  const PlantScanGoal(this.wireName);

  final String wireName;

  bool get wantsIdentification => this != PlantScanGoal.diagnose;
  bool get wantsDiagnosis => this != PlantScanGoal.identify;

  static PlantScanGoal fromWire(Object? value) {
    for (final goal in values) {
      if (goal.wireName == value || goal.name == value) return goal;
    }
    return PlantScanGoal.both;
  }
}

/// One candidate species returned by the model.
class PlantSpeciesMatch {
  const PlantSpeciesMatch({
    this.commonName = '',
    this.latinName = '',
    this.confidence,
  });

  final String commonName;
  final String latinName;

  /// 0-100, or null when the model did not provide it.
  final int? confidence;

  bool get isEmpty => commonName.isEmpty && latinName.isEmpty;

  /// Name for headers and history rows: common name, else the Latin name.
  String get displayName => commonName.isNotEmpty ? commonName : latinName;

  static PlantSpeciesMatch? tryParse(Object? raw) {
    if (raw is String) {
      final name = raw.trim();
      return name.isEmpty ? null : PlantSpeciesMatch(commonName: name);
    }
    if (raw is! Map) return null;
    final match = PlantSpeciesMatch(
      commonName: _text(
        raw['commonName'] ??
            raw['namePl'] ??
            raw['nazwa_polska'] ??
            raw['name'],
      ),
      latinName: _text(
        raw['latinName'] ?? raw['nameLatin'] ?? raw['nazwa_lacinska'],
      ),
      confidence: parseScanConfidence(raw['confidence']),
    );
    return match.isEmpty ? null : match;
  }

  Map<String, dynamic> toMap() => {
    'commonName': commonName,
    'latinName': latinName,
    if (confidence != null) 'confidence': confidence,
  };
}

class PlantIdentification {
  const PlantIdentification({
    required this.primary,
    this.alternatives = const [],
  });

  final PlantSpeciesMatch primary;
  final List<PlantSpeciesMatch> alternatives;

  static PlantIdentification? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final primary = PlantSpeciesMatch.tryParse(raw);
    if (primary == null) return null;
    final rawAlternatives = raw['alternatives'];
    final alternatives = <PlantSpeciesMatch>[];
    if (rawAlternatives is List) {
      for (final item in rawAlternatives) {
        final match = PlantSpeciesMatch.tryParse(item);
        if (match != null) alternatives.add(match);
      }
    }
    return PlantIdentification(
      primary: primary,
      alternatives: List.unmodifiable(alternatives.take(5)),
    );
  }

  Map<String, dynamic> toMap() => {
    ...primary.toMap(),
    'alternatives': [for (final item in alternatives) item.toMap()],
  };
}

enum PlantIssueKind {
  deficiency('deficiency'),
  algae('algae'),
  leafLoss('leaf_loss'),
  pest('pest'),
  other('other');

  const PlantIssueKind(this.wireName);

  final String wireName;

  static PlantIssueKind fromWire(Object? value) {
    final normalized = '$value'.trim().toLowerCase().replaceAll(' ', '_');
    for (final kind in values) {
      if (kind.wireName == normalized ||
          kind.name.toLowerCase() == normalized) {
        return kind;
      }
    }
    return switch (normalized) {
      'nutrient' || 'nutrient_deficiency' || 'niedobór' => deficiency,
      'leafloss' || 'leaf_drop' || 'melting' => leafLoss,
      'pests' || 'snails' => pest,
      _ => other,
    };
  }
}

class PlantIssue {
  const PlantIssue({
    required this.kind,
    required this.name,
    this.confidence,
    this.details = '',
  });

  final PlantIssueKind kind;
  final String name;
  final int? confidence;
  final String details;

  static PlantIssue? tryParse(Object? raw) {
    if (raw is String) {
      final name = raw.trim();
      return name.isEmpty
          ? null
          : PlantIssue(kind: PlantIssueKind.other, name: name);
    }
    if (raw is! Map) return null;
    final name = _text(raw['name'] ?? raw['title']);
    final details = _text(raw['details'] ?? raw['description']);
    if (name.isEmpty && details.isEmpty) return null;
    return PlantIssue(
      kind: PlantIssueKind.fromWire(raw['type'] ?? raw['kind']),
      name: name.isEmpty ? details : name,
      confidence: parseScanConfidence(raw['confidence']),
      details: name.isEmpty ? '' : details,
    );
  }

  Map<String, dynamic> toMap() => {
    'type': kind.wireName,
    'name': name,
    if (confidence != null) 'confidence': confidence,
    if (details.isNotEmpty) 'details': details,
  };
}

enum PlantCondition {
  healthy,
  minor,
  attention,
  unknown;

  static PlantCondition fromWire(Object? value) {
    final normalized = '$value'.trim().toLowerCase();
    for (final condition in values) {
      if (condition.name == normalized) return condition;
    }
    return PlantCondition.unknown;
  }
}

class PlantDiagnosis {
  const PlantDiagnosis({
    this.condition = PlantCondition.unknown,
    this.summary = '',
    this.issues = const [],
    this.actions = const [],
    this.recommendedTags = const [],
  });

  final PlantCondition condition;
  final String summary;
  final List<PlantIssue> issues;
  final List<String> actions;

  /// Partner-offer tags suggested by the AI (closed list, max 2). Absent in
  /// older scans and backend versions.
  final List<String> recommendedTags;

  bool get isEmpty =>
      summary.isEmpty && issues.isEmpty && condition == PlantCondition.unknown;

  static PlantDiagnosis? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final rawIssues = raw['issues'];
    final issues = <PlantIssue>[];
    if (rawIssues is List) {
      for (final item in rawIssues) {
        final issue = PlantIssue.tryParse(item);
        if (issue != null) issues.add(issue);
      }
    }
    final diagnosis = PlantDiagnosis(
      condition: PlantCondition.fromWire(raw['condition']),
      summary: _text(raw['summary']),
      issues: List.unmodifiable(issues),
      actions: _textList(raw['actions']),
      recommendedTags: sanitizePartnerOfferTags(raw['recommendedTags']),
    );
    return diagnosis.isEmpty ? null : diagnosis;
  }

  /// Maps the pre-plant-mode diagnosis shape (`problemName`, `category`…).
  static PlantDiagnosis? tryParseLegacy(Map<Object?, Object?> raw) {
    final name = _text(raw['problemName']);
    final summary = _text(raw['summary']);
    if (name.isEmpty && summary.isEmpty) return null;
    final category = '${raw['category']}'.toLowerCase();
    return PlantDiagnosis(
      condition: PlantCondition.attention,
      summary: summary,
      issues: [
        if (name.isNotEmpty)
          PlantIssue(
            kind: category == 'algae'
                ? PlantIssueKind.algae
                : PlantIssueKind.other,
            name: name,
            confidence: parseScanConfidence(raw['confidence']),
          ),
      ],
      actions: _textList(raw['actions']),
    );
  }

  Map<String, dynamic> toMap() => {
    'condition': condition.name,
    'summary': summary,
    'issues': [for (final issue in issues) issue.toMap()],
    'actions': actions,
    if (recommendedTags.isNotEmpty) 'recommendedTags': recommendedTags,
  };
}

/// Kind of the main object in the photo; drives result icons and actions.
enum PlantScanSubject {
  plant,
  fish,
  invertebrate,
  unknown;

  bool get isAnimal => this == fish || this == invertebrate;

  static PlantScanSubject fromWire(Object? value) {
    final normalized = '$value'.trim().toLowerCase();
    for (final subject in values) {
      if (subject.name == normalized) return subject;
    }
    return PlantScanSubject.unknown;
  }
}

/// Structured result of one AI plant scan. Identification and diagnosis are
/// kept apart so the UI can present them as separate sections.
class PlantScanResult {
  const PlantScanResult({
    required this.goal,
    this.identification,
    this.diagnosis,
    this.subject = PlantScanSubject.unknown,
    this.isMock = false,
  });

  final PlantScanGoal goal;
  final PlantIdentification? identification;
  final PlantDiagnosis? diagnosis;
  final PlantScanSubject subject;
  final bool isMock;

  /// [subject] reported by the backend, else inferred (older backend versions
  /// and history) from plant-only issue types or the bundled species catalog.
  PlantScanSubject get resolvedSubject {
    if (subject != PlantScanSubject.unknown) return subject;
    const plantOnly = {
      PlantIssueKind.deficiency,
      PlantIssueKind.algae,
      PlantIssueKind.leafLoss,
    };
    if (diagnosis?.issues.any((i) => plantOnly.contains(i.kind)) ?? false) {
      return PlantScanSubject.plant;
    }
    final match = identification?.primary;
    return match == null ? PlantScanSubject.unknown : _catalogSubject(match);
  }

  /// Parses a model answer. Accepts the structured plant shape as well as the
  /// legacy species (`namePl`, `nazwa_polska`) and diagnosis (`problemName`)
  /// shapes. Throws [AiDiagnosisException] with
  /// [AiDiagnosisFailure.invalidResponse] when the requested section is
  /// missing.
  factory PlantScanResult.fromJson(
    Map<Object?, Object?> json, {
    required PlantScanGoal goal,
  }) {
    final result = tryParse(json, goal: goal);
    final valid = switch (goal) {
      PlantScanGoal.identify => result.identification != null,
      PlantScanGoal.diagnose => result.diagnosis != null,
      PlantScanGoal.both =>
        result.identification != null || result.diagnosis != null,
    };
    if (!valid) {
      throw const AiDiagnosisException(AiDiagnosisFailure.invalidResponse);
    }
    return result;
  }

  /// Never throws; sections that cannot be read are simply null. Used for
  /// stored history documents that may be old or incomplete.
  static PlantScanResult tryParse(
    Map<Object?, Object?> json, {
    required PlantScanGoal goal,
  }) {
    var identification = PlantIdentification.tryParse(json['identification']);
    if (identification == null &&
        (json.containsKey('namePl') ||
            json.containsKey('nazwa_polska') ||
            json.containsKey('latinName'))) {
      identification = PlantIdentification.tryParse(json);
    }
    var diagnosis = PlantDiagnosis.tryParse(json['diagnosis']);
    if (diagnosis == null && json.containsKey('problemName')) {
      diagnosis = PlantDiagnosis.tryParseLegacy(json);
    }
    return PlantScanResult(
      goal: goal,
      identification: goal.wantsIdentification ? identification : null,
      diagnosis: goal.wantsDiagnosis ? diagnosis : null,
      subject: PlantScanSubject.fromWire(json['subjectType']),
      isMock: json['isMock'] == true,
    );
  }

  /// Short label for history rows.
  String get headline {
    final name = identification?.primary.displayName ?? '';
    if (name.isNotEmpty) return name;
    final diagnosis = this.diagnosis;
    if (diagnosis == null) return '';
    if (diagnosis.issues.isNotEmpty) return diagnosis.issues.first.name;
    return diagnosis.summary;
  }

  Map<String, dynamic> toMap() => {
    'goal': goal.wireName,
    if (identification != null) 'identification': identification!.toMap(),
    if (diagnosis != null) 'diagnosis': diagnosis!.toMap(),
    if (subject != PlantScanSubject.unknown) 'subjectType': subject.name,
    if (isMock) 'isMock': true,
  };

  /// Converts the diagnosis section to the per-tank [AiDiagnosisResult] used
  /// by the existing "observe + reminder" case flow. Returns null when there
  /// is nothing to monitor.
  AiDiagnosisResult? toDiagnosisResult({required String fallbackSummary}) {
    final diagnosis = this.diagnosis;
    if (diagnosis == null) return null;
    final firstIssue = diagnosis.issues.isEmpty ? null : diagnosis.issues.first;
    final species = identification?.primary.displayName ?? '';
    final name =
        firstIssue?.name ?? (species.isNotEmpty ? species : fallbackSummary);
    return AiDiagnosisResult(
      problemName: name,
      category: switch (resolvedSubject) {
        PlantScanSubject.fish => AiDiagnosisCategory.fishDisease,
        PlantScanSubject.invertebrate => AiDiagnosisCategory.other,
        _ when diagnosis.issues.any((i) => i.kind == PlantIssueKind.algae) =>
          AiDiagnosisCategory.algae,
        _ => AiDiagnosisCategory.plantIssue,
      },
      confidence:
          firstIssue?.confidence ?? identification?.primary.confidence ?? 50,
      summary: diagnosis.summary.isNotEmpty ? diagnosis.summary : name,
      actions: diagnosis.actions,
    );
  }
}

/// Matches by Latin or common name, else by a genus with a single category.
PlantScanSubject _catalogSubject(PlantSpeciesMatch match) {
  final latin = normalizeSpeciesSearch(match.latinName);
  final common = normalizeSpeciesSearch(match.commonName);
  final genus = latin.split(' ').first;
  final genusCategories = <SpeciesCategory>{};
  PlantScanSubject subjectOf(SpeciesCategory category) => switch (category) {
    SpeciesCategory.fish => PlantScanSubject.fish,
    SpeciesCategory.plant => PlantScanSubject.plant,
    SpeciesCategory.invertebrate => PlantScanSubject.invertebrate,
  };
  for (final species in speciesCatalog) {
    final catalogLatin = normalizeSpeciesSearch(species.nameLatin);
    if ((latin.isNotEmpty && catalogLatin == latin) ||
        (common.isNotEmpty &&
            (normalizeSpeciesSearch(species.namePl) == common ||
                normalizeSpeciesSearch(speciesNamesEn[species.id] ?? '') ==
                    common))) {
      return subjectOf(species.category);
    }
    if (genus.length >= 4 && catalogLatin.split(' ').first == genus) {
      genusCategories.add(species.category);
    }
  }
  return genusCategories.length == 1
      ? subjectOf(genusCategories.single)
      : PlantScanSubject.unknown;
}

/// Free/PRO scan allowance shown above the scanner.
class PlantScanQuota {
  const PlantScanQuota({
    required this.isPro,
    this.limit = freeScansPerPeriod,
    this.remaining = freeScansPerPeriod,
    this.renewsAt,
    this.periodDays = freePeriodDays,
  });

  const PlantScanQuota.pro()
    : isPro = true,
      limit = -1,
      remaining = -1,
      renewsAt = null,
      periodDays = freePeriodDays;

  static const freeScansPerPeriod = PlanLimits.freeScansPerPeriod;
  static const freePeriodDays = PlanLimits.freeScanPeriodDays;

  final bool isPro;
  final int limit;
  final int remaining;
  final DateTime? renewsAt;
  final int periodDays;

  bool get canScan => isPro || remaining > 0;

  /// Builds the Free allowance from the `ai_scan_quota/{uid}` document.
  factory PlantScanQuota.fromLastScan(DateTime? lastScanAt, DateTime now) {
    if (lastScanAt == null) return const PlantScanQuota(isPro: false);
    final renewsAt = lastScanAt.add(const Duration(days: freePeriodDays));
    if (!now.isBefore(renewsAt)) return const PlantScanQuota(isPro: false);
    return PlantScanQuota(isPro: false, remaining: 0, renewsAt: renewsAt);
  }

  /// Parses the `quota` object returned by `analyzeAquariumImage`.
  static PlantScanQuota? tryParse(Object? raw) {
    if (raw is! Map) return null;
    if (raw['plan'] == 'pro') return const PlantScanQuota.pro();
    final limit = raw['limit'];
    final remaining = raw['remaining'];
    final renewsAt = raw['renewsAt'];
    final periodDays = raw['periodDays'];
    return PlantScanQuota(
      isPro: false,
      limit: limit is num && limit > 0 ? limit.toInt() : freeScansPerPeriod,
      remaining: remaining is num ? remaining.toInt().clamp(0, 99) : 0,
      renewsAt: renewsAt is num && renewsAt > 0
          ? DateTime.fromMillisecondsSinceEpoch(renewsAt.toInt())
          : null,
      periodDays: periodDays is num && periodDays > 0
          ? periodDays.toInt()
          : freePeriodDays,
    );
  }
}

/// One saved entry of `users/{uid}/plant_scans/{id}`.
class PlantScanRecord {
  const PlantScanRecord({
    required this.id,
    required this.goal,
    required this.createdAt,
    this.result,
    this.thumbnailBase64 = '',
    this.tankId = '',
    this.tankName = '',
    this.note = '',
    this.updatedAt,
  });

  final String id;
  final PlantScanGoal goal;

  /// Null when the stored result can no longer be read.
  final PlantScanResult? result;
  final String thumbnailBase64;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String tankId;
  final String tankName;
  final String note;

  String get headline => result?.headline ?? '';

  PlantScanRecord copyWith({
    String? note,
    String? tankId,
    String? tankName,
    DateTime? updatedAt,
  }) => PlantScanRecord(
    id: id,
    goal: goal,
    createdAt: createdAt,
    result: result,
    thumbnailBase64: thumbnailBase64,
    tankId: tankId ?? this.tankId,
    tankName: tankName ?? this.tankName,
    note: note ?? this.note,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toMap() => {
    'goal': goal.wireName,
    'result': result?.toMap() ?? const <String, dynamic>{},
    'thumbnailBase64': thumbnailBase64,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt ?? createdAt),
    'tankId': tankId,
    'tankName': tankName,
    'note': note,
  };

  /// Tolerant reader: missing or malformed fields fall back to safe defaults
  /// instead of throwing, so one bad document cannot break the history list.
  factory PlantScanRecord.fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final goal = PlantScanGoal.fromWire(map['goal']);
    final rawResult = map['result'];
    PlantScanResult? result;
    if (rawResult is Map) {
      final parsed = PlantScanResult.tryParse(rawResult, goal: goal);
      if (parsed.identification != null || parsed.diagnosis != null) {
        result = parsed;
      }
    }
    return PlantScanRecord(
      id: id,
      goal: goal,
      result: result,
      thumbnailBase64: _text(map['thumbnailBase64']),
      createdAt:
          _date(map['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: _date(map['updatedAt']),
      tankId: _text(map['tankId']),
      tankName: _text(map['tankName']),
      note: _text(map['note']),
    );
  }
}

/// History presentation split: Free shows [freeFullEntries] full cards and
/// the remaining entries as compact rows that can still be opened.
({List<PlantScanRecord> full, List<PlantScanRecord> compact})
splitPlantScanHistory(List<PlantScanRecord> records, {required bool isPro}) {
  final sorted = [...records]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  if (isPro) return (full: sorted, compact: const []);
  return (
    full: sorted.take(freeFullEntries).toList(),
    compact: sorted.skip(freeFullEntries).toList(),
  );
}

const freeFullEntries = PlanLimits.freeScanHistoryFullEntries;

/// Normalizes model confidence to 0-100. Accepts numbers, numeric strings,
/// percentages ("85%") and 0-1 fractions.
int? parseScanConfidence(Object? raw) {
  num? value;
  if (raw is num) {
    value = raw;
  } else if (raw is String) {
    value = num.tryParse(raw.replaceAll('%', '').replaceAll(',', '.').trim());
  }
  if (value == null || value.isNaN) return null;
  if (value > 0 && value < 1) value = value * 100;
  return value.round().clamp(0, 100);
}

String _text(Object? value) => value is String ? value.trim() : '';

List<String> _textList(Object? value) => value is List
    ? List.unmodifiable(
        value
            .whereType<String>()
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty),
      )
    : const [];

DateTime? _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) return DateTime.tryParse(value);
  return null;
}
