import 'package:cloud_firestore/cloud_firestore.dart';

import '../ai_scanner_service.dart';

enum AiDiagnosticCaseStatus { observing, improving, resolved }

class AiDiagnosticFollowUp {
  const AiDiagnosticFollowUp({
    required this.id,
    required this.createdAt,
    required this.note,
    this.photoUrl = '',
    this.storagePath = '',
  });

  final String id;
  final DateTime createdAt;
  final String note;
  final String photoUrl;
  final String storagePath;

  Map<String, dynamic> toMap() => {
    'id': id,
    'createdAt': Timestamp.fromDate(createdAt),
    'note': note,
    'photoUrl': photoUrl,
    'storagePath': storagePath,
  };

  factory AiDiagnosticFollowUp.fromMap(Map<String, dynamic> map) =>
      AiDiagnosticFollowUp(
        id: _string(map['id']),
        createdAt: _date(map['createdAt']) ?? DateTime.now(),
        note: _string(map['note']),
        photoUrl: _string(map['photoUrl']),
        storagePath: _string(map['storagePath']),
      );
}

class AiDiagnosticCase {
  const AiDiagnosticCase({
    required this.id,
    required this.aquariumId,
    required this.problemName,
    required this.category,
    required this.confidence,
    required this.summary,
    required this.actions,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.initialPhotoUrl = '',
    this.initialStoragePath = '',
    this.nextCheckAt,
    this.reminderId = '',
    this.followUps = const [],
  });

  final String id;
  final String aquariumId;
  final String problemName;
  final String category;
  final int confidence;
  final String summary;
  final List<String> actions;
  final AiDiagnosticCaseStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String initialPhotoUrl;
  final String initialStoragePath;
  final DateTime? nextCheckAt;
  final String reminderId;
  final List<AiDiagnosticFollowUp> followUps;

  bool get hasComparison => followUps.isNotEmpty;

  AiDiagnosticCase withStatus(
    AiDiagnosticCaseStatus newStatus, {
    DateTime? updatedAt,
  }) => copyWith(
    status: newStatus,
    updatedAt: updatedAt ?? DateTime.now(),
  );

  AiDiagnosticCase copyWith({
    String? id,
    String? aquariumId,
    String? problemName,
    String? category,
    int? confidence,
    String? summary,
    List<String>? actions,
    AiDiagnosticCaseStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? initialPhotoUrl,
    String? initialStoragePath,
    DateTime? nextCheckAt,
    bool clearNextCheckAt = false,
    String? reminderId,
    List<AiDiagnosticFollowUp>? followUps,
  }) => AiDiagnosticCase(
    id: id ?? this.id,
    aquariumId: aquariumId ?? this.aquariumId,
    problemName: problemName ?? this.problemName,
    category: category ?? this.category,
    confidence: confidence ?? this.confidence,
    summary: summary ?? this.summary,
    actions: actions ?? this.actions,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    initialPhotoUrl: initialPhotoUrl ?? this.initialPhotoUrl,
    initialStoragePath: initialStoragePath ?? this.initialStoragePath,
    nextCheckAt: clearNextCheckAt ? null : nextCheckAt ?? this.nextCheckAt,
    reminderId: reminderId ?? this.reminderId,
    followUps: followUps ?? this.followUps,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'aquariumId': aquariumId,
    'problemName': problemName,
    'category': category,
    'confidence': confidence,
    'summary': summary,
    'actions': actions,
    'status': status.name,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
    'initialPhotoUrl': initialPhotoUrl,
    'initialStoragePath': initialStoragePath,
    'nextCheckAt': nextCheckAt == null ? null : Timestamp.fromDate(nextCheckAt!),
    'reminderId': reminderId,
    'followUps': followUps.map((item) => item.toMap()).toList(growable: false),
  };

  factory AiDiagnosticCase.fromMap(
    Map<String, dynamic> map, {
    String idFallback = '',
  }) => AiDiagnosticCase(
    id: _string(map['id'], idFallback),
    aquariumId: _string(map['aquariumId']),
    problemName: _string(map['problemName'], 'Ocena AI'),
    category: _string(map['category'], 'other'),
    confidence: (map['confidence'] as num?)?.toInt().clamp(0, 100) ?? 0,
    summary: _string(map['summary']),
    actions: List<String>.from(map['actions'] as List? ?? const []),
    status: AiDiagnosticCaseStatus.values.firstWhere(
      (status) => status.name == map['status'],
      orElse: () => AiDiagnosticCaseStatus.observing,
    ),
    createdAt: _date(map['createdAt']) ?? DateTime.now(),
    updatedAt: _date(map['updatedAt']) ?? DateTime.now(),
    initialPhotoUrl: _string(map['initialPhotoUrl']),
    initialStoragePath: _string(map['initialStoragePath']),
    nextCheckAt: _date(map['nextCheckAt']),
    reminderId: _string(map['reminderId']),
    followUps: (map['followUps'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => AiDiagnosticFollowUp.fromMap(Map<String, dynamic>.from(item)))
        .toList(growable: false),
  );

  factory AiDiagnosticCase.fromScan({
    required String id,
    required String aquariumId,
    required AiDiagnosisResult result,
    required DateTime createdAt,
    String initialPhotoUrl = '',
    String initialStoragePath = '',
    DateTime? nextCheckAt,
    String reminderId = '',
  }) => AiDiagnosticCase(
    id: id,
    aquariumId: aquariumId,
    problemName: result.problemName,
    category: result.category.name,
    confidence: result.confidence.clamp(0, 100),
    summary: result.summary,
    actions: List<String>.of(result.actions),
    status: AiDiagnosticCaseStatus.observing,
    createdAt: createdAt,
    updatedAt: createdAt,
    initialPhotoUrl: initialPhotoUrl,
    initialStoragePath: initialStoragePath,
    nextCheckAt: nextCheckAt,
    reminderId: reminderId,
  );

  factory AiDiagnosticCase.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) => AiDiagnosticCase.fromMap(
    snapshot.data() ?? const {},
    idFallback: snapshot.id,
  );
}

String _string(Object? value, [String fallback = '']) =>
    value is String && value.trim().isNotEmpty ? value : fallback;

DateTime? _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}
