import 'package:timezone/timezone.dart' as tz;

import '../models/tank_fertilizer_schedule.dart';

enum FertilizerDoseStatus { due, skippedWaterChange }

class DueFertilizerDose {
  const DueFertilizerDose(this.entry, this.status);

  final TankFertilizerScheduleEntry entry;
  final FertilizerDoseStatus status;

  bool get isDue => status == FertilizerDoseStatus.due;
}

class TankDoseGroup {
  const TankDoseGroup(this.tankId, this.doses);

  final String tankId;
  final List<DueFertilizerDose> doses;

  List<TankFertilizerScheduleEntry> get due => [
    for (final dose in doses)
      if (dose.isDue) dose.entry,
  ];

  List<TankFertilizerScheduleEntry> get skipped => [
    for (final dose in doses)
      if (!dose.isDue) dose.entry,
  ];
}

class WeeklyDoseSummary {
  const WeeklyDoseSummary(this.entry, this.doseCount);

  final TankFertilizerScheduleEntry entry;
  final int doseCount;

  double get totalAmount => entry.dose * doseCount;
}

/// Pure scheduling logic. All "day" comparisons happen on calendar days in
/// [location] (device zone when null), so a dose given at 23:30 local time
/// still counts for that day regardless of the UTC date.
class FertilizerScheduleEngine {
  const FertilizerScheduleEngine({this.location});

  final tz.Location? location;

  /// Calendar day of [instant] encoded as a UTC midnight, which makes day
  /// arithmetic immune to DST transitions.
  DateTime calendarDay(DateTime instant) {
    final local = location == null
        ? instant.toLocal()
        : tz.TZDateTime.from(instant, location!);
    return DateTime.utc(local.year, local.month, local.day);
  }

  int _daysBetween(DateTime fromDay, DateTime toDay) =>
      toDay.difference(fromDay).inDays;

  bool wasAppliedOn(TankFertilizerScheduleEntry entry, DateTime day) =>
      entry.lastAppliedAt != null &&
      calendarDay(entry.lastAppliedAt!) == day;

  /// Whether [day] precedes the entry's start date (no dose before it).
  bool startsAfter(TankFertilizerScheduleEntry entry, DateTime day) =>
      entry.startDate != null && day.isBefore(entry.startDate!);

  /// Day of the last dose; doses from before the start date are ignored so
  /// moving the start date restarts the "every N days" cycle from it.
  DateTime? _lastDoseDay(TankFertilizerScheduleEntry entry) {
    final last = entry.lastAppliedAt;
    if (last == null) return null;
    final day = calendarDay(last);
    return startsAfter(entry, day) ? null : day;
  }

  /// Whether the cadence asks for a dose on [day] (a [calendarDay] value),
  /// ignoring the water change rule and whether it was already given.
  bool isScheduledOn(TankFertilizerScheduleEntry entry, DateTime day) {
    if (startsAfter(entry, day)) return false;
    switch (entry.cadence) {
      case FertilizerCadence.daily:
        return true;
      case FertilizerCadence.weekdays:
        return entry.weekdays.contains(day.weekday);
      case FertilizerCadence.everyNDays:
        final lastDay = _lastDoseDay(entry);
        if (lastDay == null) return true;
        return lastDay == day ||
            _daysBetween(lastDay, day) >= entry.intervalDays;
    }
  }

  /// Projection used for reminders: whether a dose is expected on [day]
  /// (a [calendarDay] value, today or later) assuming earlier doses are
  /// given on time. Unlike [isScheduledOn], an overdue "every N days" rule is
  /// due today and then every N days from today, not every day.
  bool isPlannedOn(
    TankFertilizerScheduleEntry entry,
    DateTime day, {
    required DateTime today,
  }) {
    if (day.isBefore(today) ||
        wasAppliedOn(entry, day) ||
        startsAfter(entry, day)) {
      return false;
    }
    switch (entry.cadence) {
      case FertilizerCadence.daily:
        return true;
      case FertilizerCadence.weekdays:
        return entry.weekdays.contains(day.weekday);
      case FertilizerCadence.everyNDays:
        final last = _lastDoseDay(entry);
        var first = last == null
            ? entry.startDate ?? today
            : last.add(Duration(days: entry.intervalDays));
        if (first.isBefore(today)) first = today;
        if (day.isBefore(first)) return false;
        return _daysBetween(first, day) % entry.intervalDays == 0;
    }
  }

  /// Doses expected on the calendar date of [day] (its own year/month/day,
  /// e.g. a TableCalendar day), for calendar views. Past days and doses
  /// already given that day are left out, as they appear as journal entries.
  List<TankFertilizerScheduleEntry> plannedOn(
    Iterable<TankFertilizerScheduleEntry> entries,
    DateTime day, {
    required DateTime now,
  }) {
    final target = scheduleDateOnly(day);
    final today = calendarDay(now);
    return [
      for (final entry in deduplicate(entries))
        if (entry.active &&
            entry.hasValidDose &&
            isPlannedOn(entry, target, today: today))
          entry,
    ];
  }

  /// Doses still to give today, grouped by tank. Entries already given today
  /// are left out; entries skipped because of a water change are reported
  /// with [FertilizerDoseStatus.skippedWaterChange].
  List<TankDoseGroup> dueToday({
    required Iterable<TankFertilizerScheduleEntry> entries,
    required DateTime now,
    Map<String, Iterable<DateTime>> waterChangeDates = const {},
    List<String>? tankOrder,
  }) {
    final today = calendarDay(now);
    final waterChangeTanks = <String>{
      for (final MapEntry(:key, :value) in waterChangeDates.entries)
        if (value.any((date) => calendarDay(date) == today)) key,
    };
    final byTank = <String, List<DueFertilizerDose>>{};
    for (final entry in deduplicate(entries)) {
      if (!entry.active || !entry.hasValidDose || entry.tankId.isEmpty) {
        continue;
      }
      if (wasAppliedOn(entry, today) || !isScheduledOn(entry, today)) {
        continue;
      }
      final status =
          entry.skipOnWaterChangeDay && waterChangeTanks.contains(entry.tankId)
          ? FertilizerDoseStatus.skippedWaterChange
          : FertilizerDoseStatus.due;
      byTank
          .putIfAbsent(entry.tankId, () => [])
          .add(DueFertilizerDose(entry, status));
    }
    final order = <String>[
      ...?tankOrder?.where(byTank.containsKey),
      ...(byTank.keys.where((id) => tankOrder?.contains(id) != true).toList()
        ..sort()),
    ];
    return [
      for (final tankId in order)
        TankDoseGroup(
          tankId,
          List.unmodifiable(
            byTank[tankId]!..sort((a, b) => compareEntries(a.entry, b.entry)),
          ),
        ),
    ];
  }

  /// Planned doses for the 7 days starting with [now]'s calendar day.
  /// Water change skips are not projected because future changes are unknown.
  List<WeeklyDoseSummary> weeklySummary(
    Iterable<TankFertilizerScheduleEntry> entries, {
    required DateTime now,
  }) {
    final today = calendarDay(now);
    return [
      for (final entry in deduplicate(entries))
        if (entry.active && entry.hasValidDose)
          WeeklyDoseSummary(entry, _weeklyCount(entry, today)),
    ]..sort((a, b) => compareEntries(a.entry, b.entry));
  }

  int _weeklyCount(TankFertilizerScheduleEntry entry, DateTime today) {
    final week = [
      for (var offset = 0; offset < 7; offset++)
        today.add(Duration(days: offset)),
    ].where((day) => !startsAfter(entry, day));
    switch (entry.cadence) {
      case FertilizerCadence.daily:
        return week.length;
      case FertilizerCadence.weekdays:
        return week.where((day) => entry.weekdays.contains(day.weekday)).length;
      case FertilizerCadence.everyNDays:
        final last = _lastDoseDay(entry);
        var next = last == null
            ? entry.startDate ?? today
            : last == today
            ? today
            : last.add(Duration(days: entry.intervalDays));
        if (next.isBefore(today)) next = today;
        var count = 0;
        while (_daysBetween(today, next) < 7) {
          count++;
          next = next.add(Duration(days: entry.intervalDays));
        }
        return count;
    }
  }

  /// Totals per unit, e.g. `{'ml': 14.0}`.
  static Map<String, double> totalsByUnit(Iterable<WeeklyDoseSummary> rows) {
    final totals = <String, double>{};
    for (final row in rows) {
      totals.update(
        row.entry.unit,
        (value) => value + row.totalAmount,
        ifAbsent: () => row.totalAmount,
      );
    }
    return totals;
  }

  static int compareEntries(
    TankFertilizerScheduleEntry a,
    TankFertilizerScheduleEntry b,
  ) {
    final order = a.sortOrder.compareTo(b.sortOrder);
    if (order != 0) return order;
    final name = a.displayName.toLowerCase().compareTo(
      b.displayName.toLowerCase(),
    );
    return name != 0 ? name : a.id.compareTo(b.id);
  }

  /// Removes repeated documents (same id) and repeated active rules for the
  /// same fertilizer in the same tank, keeping the first by [compareEntries].
  static List<TankFertilizerScheduleEntry> deduplicate(
    Iterable<TankFertilizerScheduleEntry> entries,
  ) {
    final byId = <String, TankFertilizerScheduleEntry>{};
    final withoutId = <TankFertilizerScheduleEntry>[];
    for (final entry in entries) {
      if (entry.id.isEmpty) {
        withoutId.add(entry);
        continue;
      }
      final existing = byId[entry.id];
      if (existing == null || entry.updatedAt.isAfter(existing.updatedAt)) {
        byId[entry.id] = entry;
      }
    }
    final sorted = [...byId.values, ...withoutId]..sort(compareEntries);
    final seenRules = <String>{};
    return [
      for (final entry in sorted)
        if (!entry.active || seenRules.add(_ruleKey(entry))) entry,
    ];
  }

  static String _ruleKey(TankFertilizerScheduleEntry entry) {
    final fertilizer = entry.fertilizerId.isNotEmpty
        ? 'id:${entry.fertilizerId}'
        : 'name:${entry.fertilizerNameSnapshot.toLowerCase()}';
    return '${entry.tankId}|$fertilizer';
  }
}
