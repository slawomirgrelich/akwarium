import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

enum FertilizerCadence {
  daily('daily'),
  everyNDays('every_n_days'),
  weekdays('weekdays');

  const FertilizerCadence(this.storageValue);

  final String storageValue;

  static FertilizerCadence? tryParse(Object? raw) {
    if (raw is! String) return null;
    final normalized = raw.trim().toLowerCase();
    for (final value in values) {
      if (value.storageValue == normalized ||
          value.name.toLowerCase() == normalized) {
        return value;
      }
    }
    return null;
  }
}

/// One dosing rule of a fertilizer in a single tank.
///
/// Stored in `users/{uid}/aquariums/{tankId}/fertilizer_schedule/{id}`.
/// Name and unit snapshots keep the schedule readable after the catalog item
/// is renamed, archived or removed.
class TankFertilizerScheduleEntry {
  TankFertilizerScheduleEntry({
    required this.id,
    required this.tankId,
    required this.fertilizerId,
    required this.fertilizerNameSnapshot,
    required this.dose,
    required this.updatedAt,
    this.unitSnapshot = 'ml',
    String? unit,
    this.cadence = FertilizerCadence.daily,
    int intervalDays = 1,
    Iterable<int> weekdays = const [],
    this.skipOnWaterChangeDay = false,
    this.active = true,
    this.sortOrder = 0,
    this.lastAppliedAt,
    DateTime? startDate,
  }) : startDate = startDate == null ? null : scheduleDateOnly(startDate),
       unit = unit ?? unitSnapshot,
       intervalDays = intervalDays < 1 ? 1 : intervalDays,
       weekdays = List.unmodifiable(
         (weekdays.where((day) => day >= 1 && day <= 7).toSet().toList()
           ..sort()),
       );

  static const maxIntervalDays = 365;

  final String id;
  final String tankId;
  final String fertilizerId;
  final String fertilizerNameSnapshot;
  final String unitSnapshot;
  final double dose;
  final String unit;
  final FertilizerCadence cadence;

  /// Used by [FertilizerCadence.everyNDays]; always >= 1.
  final int intervalDays;

  /// ISO weekdays (1 = Monday … 7 = Sunday) for [FertilizerCadence.weekdays].
  final List<int> weekdays;
  final bool skipOnWaterChangeDay;
  final bool active;
  final int sortOrder;
  final DateTime? lastAppliedAt;

  /// First calendar day of dosing, as a UTC midnight. Null for documents
  /// written before the field existed (the rule is treated as already
  /// started). Stored as `yyyy-MM-dd` so it does not shift across time zones.
  final DateTime? startDate;
  final DateTime updatedAt;

  String get displayName => fertilizerNameSnapshot.isEmpty
      ? fertilizerId
      : fertilizerNameSnapshot;

  bool get hasValidDose => dose.isFinite && dose > 0;

  TankFertilizerScheduleEntry copyWith({
    String? id,
    String? tankId,
    String? fertilizerId,
    String? fertilizerNameSnapshot,
    String? unitSnapshot,
    double? dose,
    String? unit,
    FertilizerCadence? cadence,
    int? intervalDays,
    Iterable<int>? weekdays,
    bool? skipOnWaterChangeDay,
    bool? active,
    int? sortOrder,
    DateTime? lastAppliedAt,
    bool clearLastAppliedAt = false,
    DateTime? startDate,
    bool clearStartDate = false,
    DateTime? updatedAt,
  }) => TankFertilizerScheduleEntry(
    id: id ?? this.id,
    tankId: tankId ?? this.tankId,
    fertilizerId: fertilizerId ?? this.fertilizerId,
    fertilizerNameSnapshot:
        fertilizerNameSnapshot ?? this.fertilizerNameSnapshot,
    unitSnapshot: unitSnapshot ?? this.unitSnapshot,
    dose: dose ?? this.dose,
    unit: unit ?? this.unit,
    cadence: cadence ?? this.cadence,
    intervalDays: intervalDays ?? this.intervalDays,
    weekdays: weekdays ?? this.weekdays,
    skipOnWaterChangeDay: skipOnWaterChangeDay ?? this.skipOnWaterChangeDay,
    active: active ?? this.active,
    sortOrder: sortOrder ?? this.sortOrder,
    lastAppliedAt: clearLastAppliedAt
        ? null
        : lastAppliedAt ?? this.lastAppliedAt,
    startDate: clearStartDate ? null : startDate ?? this.startDate,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'tankId': tankId,
    'fertilizerId': fertilizerId,
    'fertilizerNameSnapshot': fertilizerNameSnapshot,
    'unitSnapshot': unitSnapshot,
    'dose': dose,
    'unit': unit,
    'cadence': cadence.storageValue,
    'intervalDays': intervalDays,
    'weekdays': weekdays,
    'skipOnWaterChangeDay': skipOnWaterChangeDay,
    'active': active,
    'sortOrder': sortOrder,
    'lastAppliedAt': lastAppliedAt == null
        ? null
        : Timestamp.fromDate(lastAppliedAt!),
    if (startDate != null) 'startDate': formatScheduleDateKey(startDate!),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory TankFertilizerScheduleEntry.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot, {
    String? tankIdFallback,
  }) => TankFertilizerScheduleEntry.fromMap(
    snapshot.data(),
    documentId: snapshot.id,
    tankIdFallback: tankIdFallback,
  );

  /// Never throws: missing or malformed fields fall back to safe defaults so
  /// older or partially written documents still render.
  factory TankFertilizerScheduleEntry.fromMap(
    Map<String, dynamic>? map, {
    String? documentId,
    String? tankIdFallback,
  }) {
    final data = map ?? const <String, dynamic>{};
    final unitSnapshot = _text(data['unitSnapshot']) ??
        _text(data['unit']) ??
        'ml';
    final weekdays = _weekdays(data['weekdays']);
    var cadence = FertilizerCadence.tryParse(data['cadence']);
    final interval = _int(data['intervalDays'] ?? data['everyNDays']);
    if (cadence == null) {
      if (data['cadence'] != null) {
        debugPrint('TankFertilizerScheduleEntry: unknown cadence; using daily.');
      }
      cadence = weekdays.isNotEmpty
          ? FertilizerCadence.weekdays
          : interval != null && interval > 1
          ? FertilizerCadence.everyNDays
          : FertilizerCadence.daily;
    }
    // A weekday rule without valid days would never fire; dosing daily is
    // the more visible failure mode for a damaged document.
    if (cadence == FertilizerCadence.weekdays && weekdays.isEmpty) {
      cadence = FertilizerCadence.daily;
    }
    final updatedAt = _date(data['updatedAt']) ??
        _date(data['createdAt']) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return TankFertilizerScheduleEntry(
      id: _text(documentId) ?? _text(data['id']) ?? '',
      tankId: _text(data['tankId']) ??
          _text(data['aquariumId']) ??
          _text(tankIdFallback) ??
          '',
      fertilizerId: _text(data['fertilizerId']) ?? '',
      fertilizerNameSnapshot: _text(data['fertilizerNameSnapshot']) ??
          _text(data['fertilizerName']) ??
          _text(data['name']) ??
          '',
      unitSnapshot: unitSnapshot,
      dose: _double(data['dose']) ?? 0,
      unit: _text(data['unit']) ?? unitSnapshot,
      cadence: cadence,
      intervalDays: (interval ?? 1).clamp(1, maxIntervalDays),
      weekdays: weekdays,
      skipOnWaterChangeDay: data['skipOnWaterChangeDay'] == true,
      active: data['active'] is bool ? data['active'] as bool : true,
      sortOrder: _int(data['sortOrder']) ?? 0,
      lastAppliedAt: _date(data['lastAppliedAt']),
      startDate: _startDate(data['startDate']),
      updatedAt: updatedAt,
    );
  }
}

/// Calendar day of [value] (its own year/month/day) as a UTC midnight.
DateTime scheduleDateOnly(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

String formatScheduleDateKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

DateTime? _startDate(Object? value) {
  if (value is String) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(value.trim());
    if (match == null) return null;
    final day = DateTime.utc(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
    // Rejects overflowing values such as 2026-02-31.
    return formatScheduleDateKey(day) == match.group(0) ? day : null;
  }
  final date = _date(value);
  return date == null ? null : scheduleDateOnly(date.toLocal());
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

double? _double(Object? value) {
  final parsed = value is num
      ? value.toDouble()
      : value is String
      ? double.tryParse(value.trim().replaceAll(',', '.'))
      : null;
  return parsed != null && parsed.isFinite && parsed >= 0 ? parsed : null;
}

int? _int(Object? value) {
  if (value is int) return value;
  if (value is num && value.isFinite) return value.round();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

List<int> _weekdays(Object? value) {
  if (value is! List) return const [];
  return value.map(_int).whereType<int>().where((day) => day >= 1 && day <= 7)
      .toSet().toList()
    ..sort();
}

DateTime? _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) return DateTime.tryParse(value);
  return null;
}
