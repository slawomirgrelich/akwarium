import 'package:cloud_firestore/cloud_firestore.dart';

/// Per-tank water change plan and reminder preferences.
///
/// Stored in `users/{uid}/aquariums/{tankId}/settings/care_schedule` and
/// cached locally. A tank without the document keeps the legacy behaviour
/// (water change suggested every 7 days, no water change notifications).
class TankCareSchedule {
  TankCareSchedule({
    required this.tankId,
    this.waterChangeEnabled = true,
    int intervalDays = defaultIntervalDays,
    DateTime? anchorDate,
    int waterChangeMinuteOfDay = defaultWaterChangeMinuteOfDay,
    this.fixedCycle = false,
    this.waterChangeReminders = true,
    this.fertilizerReminders = true,
    int fertilizerMinuteOfDay = defaultFertilizerMinuteOfDay,
    this.updatedAt,
  }) : intervalDays = clampInterval(intervalDays),
       anchorDate = anchorDate == null
           ? null
           : DateTime(anchorDate.year, anchorDate.month, anchorDate.day),
       waterChangeMinuteOfDay = _clampMinute(
         waterChangeMinuteOfDay,
         defaultWaterChangeMinuteOfDay,
       ),
       fertilizerMinuteOfDay = _clampMinute(
         fertilizerMinuteOfDay,
         defaultFertilizerMinuteOfDay,
       );

  static const settingsCollection = 'settings';
  static const documentId = 'care_schedule';
  static const minIntervalDays = 1;
  static const maxIntervalDays = 30;
  static const defaultIntervalDays = 7;
  static const defaultWaterChangeMinuteOfDay = 18 * 60;
  static const defaultFertilizerMinuteOfDay = 9 * 60;

  final String tankId;

  /// `false` means "Bez harmonogramu podmian": no planned dates, no water
  /// change reminders and no planned-day fertilizer skips.
  final bool waterChangeEnabled;
  final int intervalDays;

  /// Calendar day (local, midnight) chosen for the next / first change.
  final DateTime? anchorDate;
  final int waterChangeMinuteOfDay;

  /// PRO rule: keep the cycle anchored to [anchorDate] instead of counting
  /// from the last logged change.
  final bool fixedCycle;
  final bool waterChangeReminders;
  final bool fertilizerReminders;
  final int fertilizerMinuteOfDay;

  /// `null` until the user saves the schedule for the first time.
  final DateTime? updatedAt;

  bool get isConfigured => updatedAt != null;

  /// Whether this tank has a user-defined water change plan that should
  /// produce planned dates, reminders and fertilizer skips.
  bool get hasActiveWaterChangePlan => isConfigured && waterChangeEnabled;

  static int clampInterval(int value) =>
      value.clamp(minIntervalDays, maxIntervalDays).toInt();

  static int _clampMinute(int value, int fallback) =>
      value < 0 || value >= 24 * 60 ? fallback : value;

  TankCareSchedule copyWith({
    String? tankId,
    bool? waterChangeEnabled,
    int? intervalDays,
    DateTime? anchorDate,
    bool clearAnchorDate = false,
    int? waterChangeMinuteOfDay,
    bool? fixedCycle,
    bool? waterChangeReminders,
    bool? fertilizerReminders,
    int? fertilizerMinuteOfDay,
    DateTime? updatedAt,
  }) => TankCareSchedule(
    tankId: tankId ?? this.tankId,
    waterChangeEnabled: waterChangeEnabled ?? this.waterChangeEnabled,
    intervalDays: intervalDays ?? this.intervalDays,
    anchorDate: clearAnchorDate ? null : anchorDate ?? this.anchorDate,
    waterChangeMinuteOfDay:
        waterChangeMinuteOfDay ?? this.waterChangeMinuteOfDay,
    fixedCycle: fixedCycle ?? this.fixedCycle,
    waterChangeReminders: waterChangeReminders ?? this.waterChangeReminders,
    fertilizerReminders: fertilizerReminders ?? this.fertilizerReminders,
    fertilizerMinuteOfDay: fertilizerMinuteOfDay ?? this.fertilizerMinuteOfDay,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  /// Firestore representation (dates as [Timestamp]).
  Map<String, dynamic> toMap() => {
    ..._fields(),
    'anchorDate': anchorDate == null ? null : Timestamp.fromDate(anchorDate!),
    'updatedAt': Timestamp.fromDate(updatedAt ?? DateTime.now()),
  };

  /// JSON-safe representation for the local cache.
  Map<String, dynamic> toJson() => {
    ..._fields(),
    'anchorDate': anchorDate?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  Map<String, dynamic> _fields() => {
    'schemaVersion': 1,
    'tankId': tankId,
    'waterChangeEnabled': waterChangeEnabled,
    'intervalDays': intervalDays,
    'waterChangeMinuteOfDay': waterChangeMinuteOfDay,
    'fixedCycle': fixedCycle,
    'waterChangeReminders': waterChangeReminders,
    'fertilizerReminders': fertilizerReminders,
    'fertilizerMinuteOfDay': fertilizerMinuteOfDay,
  };

  /// Tolerant parser for local JSON and Firestore maps. Missing, malformed or
  /// out-of-range values fall back to defaults instead of throwing.
  factory TankCareSchedule.fromMap(
    Map<String, dynamic>? map, {
    required String tankIdFallback,
  }) {
    final data = map ?? const <String, dynamic>{};
    final tankId = data['tankId'];
    return TankCareSchedule(
      tankId: tankId is String && tankId.trim().isNotEmpty
          ? tankId
          : tankIdFallback,
      waterChangeEnabled: _bool(data['waterChangeEnabled'], true),
      intervalDays:
          _int(data['intervalDays']) ??
          _int(data['waterChangeIntervalDays']) ??
          defaultIntervalDays,
      anchorDate: _date(data['anchorDate']),
      waterChangeMinuteOfDay:
          _int(data['waterChangeMinuteOfDay']) ?? defaultWaterChangeMinuteOfDay,
      fixedCycle: _bool(data['fixedCycle'], false),
      waterChangeReminders: _bool(data['waterChangeReminders'], true),
      fertilizerReminders: _bool(data['fertilizerReminders'], true),
      fertilizerMinuteOfDay:
          _int(data['fertilizerMinuteOfDay']) ?? defaultFertilizerMinuteOfDay,
      updatedAt: _date(data['updatedAt']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TankCareSchedule &&
      other.tankId == tankId &&
      other.waterChangeEnabled == waterChangeEnabled &&
      other.intervalDays == intervalDays &&
      other.anchorDate == anchorDate &&
      other.waterChangeMinuteOfDay == waterChangeMinuteOfDay &&
      other.fixedCycle == fixedCycle &&
      other.waterChangeReminders == waterChangeReminders &&
      other.fertilizerReminders == fertilizerReminders &&
      other.fertilizerMinuteOfDay == fertilizerMinuteOfDay &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    tankId,
    waterChangeEnabled,
    intervalDays,
    anchorDate,
    waterChangeMinuteOfDay,
    fixedCycle,
    waterChangeReminders,
    fertilizerReminders,
    fertilizerMinuteOfDay,
    updatedAt,
  );
}

bool _bool(Object? value, bool fallback) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
  }
  return fallback;
}

int? _int(Object? value) {
  if (value is num && value.isFinite) return value.round();
  if (value is String) {
    final parsed = num.tryParse(value.trim().replaceAll(',', '.'));
    if (parsed != null && parsed.isFinite) return parsed.round();
  }
  return null;
}

DateTime? _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  if (value is num && value.isFinite) {
    return DateTime.fromMillisecondsSinceEpoch(value.toInt());
  }
  return null;
}
