import '../models/tank_care_schedule.dart';
import '../models/tank_fertilizer_schedule.dart';
import '../utils/reminder_notifications.dart';
import 'fertilizer_schedule_engine.dart';
import 'notification_deep_link.dart';

/// Local calendar day (midnight) of [instant].
DateTime careDay(DateTime instant) {
  final local = instant.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Adds calendar days; immune to DST because it works on date components.
DateTime addCareDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

int careDaysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

DateTime _at(DateTime day, int minuteOfDay) =>
    DateTime(day.year, day.month, day.day, minuteOfDay ~/ 60, minuteOfDay % 60);

/// First day of the fixed cycle (`anchor + k * interval`) on or after
/// [target].
DateTime _cycleOnOrAfter(DateTime anchor, int interval, DateTime target) {
  final diff = careDaysBetween(anchor, target);
  if (diff <= 0) return anchor;
  final steps = (diff + interval - 1) ~/ interval;
  return addCareDays(anchor, steps * interval);
}

/// Next planned water change (local date and time) or `null` when the tank
/// has no water change schedule. The result may be in the past (overdue).
///
/// * Rolling (default): last logged change + interval. A chosen day later
///   than the last change wins, so users can move the next change manually.
/// * Fixed cycle (PRO): first `anchor + k * interval` after the last change,
///   so early or late changes do not shift the cycle.
DateTime? nextWaterChangeDue(
  TankCareSchedule schedule, {
  DateTime? lastChange,
  required DateTime now,
}) {
  if (!schedule.waterChangeEnabled) return null;
  final interval = schedule.intervalDays;
  final anchor = schedule.anchorDate;
  final lastDay = lastChange == null ? null : careDay(lastChange);
  final today = careDay(now);
  DateTime day;
  if (schedule.fixedCycle && anchor != null) {
    day = _cycleOnOrAfter(
      anchor,
      interval,
      lastDay == null ? today : addCareDays(lastDay, 1),
    );
  } else if (lastDay == null) {
    day = anchor ?? today;
  } else if (anchor != null && anchor.isAfter(lastDay)) {
    day = anchor;
  } else {
    day = addCareDays(lastDay, interval);
  }
  return _at(day, schedule.waterChangeMinuteOfDay);
}

/// Planned water change days in `[today, today + horizonDays)`, assuming
/// each planned change happens on time. Only user-defined plans count.
List<DateTime> plannedWaterChangeDays(
  TankCareSchedule schedule, {
  DateTime? lastChange,
  required DateTime now,
  int horizonDays = 7,
}) {
  if (!schedule.hasActiveWaterChangePlan) return const [];
  final next = nextWaterChangeDue(schedule, lastChange: lastChange, now: now);
  if (next == null) return const [];
  final today = careDay(now);
  final end = addCareDays(today, horizonDays);
  var day = careDay(next);
  if (day.isBefore(today)) {
    // An overdue rolling plan resumes once the change is logged; a fixed
    // cycle simply continues.
    if (!schedule.fixedCycle || schedule.anchorDate == null) return const [];
    day = _cycleOnOrAfter(day, schedule.intervalDays, today);
  }
  final days = <DateTime>[];
  while (day.isBefore(end)) {
    days.add(day);
    day = addCareDays(day, schedule.intervalDays);
  }
  return days;
}

String formatCareAmount(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  var text = value.toStringAsFixed(2);
  while (text.endsWith('0')) {
    text = text.substring(0, text.length - 1);
  }
  return text;
}

/// "Tank: Preparat A (5 ml), Preparat B (2.5 ml)".
String formatFertilizerNotificationBody(
  String tankName,
  Iterable<TankFertilizerScheduleEntry> doses,
) {
  final sorted = [...doses]..sort(FertilizerScheduleEngine.compareEntries);
  final items = sorted
      .map(
        (entry) =>
            '${entry.displayName} (${formatCareAmount(entry.dose)} ${entry.unit})',
      )
      .join(', ');
  return '$tankName: $items';
}

String _dayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}'
    '${day.month.toString().padLeft(2, '0')}'
    '${day.day.toString().padLeft(2, '0')}';

/// One id per tank and day, so re-planning replaces instead of duplicating.
int fertilizerDayNotificationId(String tankId, DateTime day) =>
    stableNotificationId('fertilizer-day', '$tankId:${_dayKey(day)}');

/// One id per tank: only the next water change is scheduled.
int waterChangeNotificationId(String tankId) =>
    stableNotificationId('water-change', tankId);

/// Free plan: reminders for the active tank only. PRO: every tank.
/// Editing schedules of other tanks is never restricted.
Set<String> careReminderTankIds({
  required Iterable<String> tankIds,
  required bool isPro,
  String? activeTankId,
}) {
  final ids = tankIds.where((id) => id.isNotEmpty).toList();
  if (isPro || ids.isEmpty) return ids.toSet();
  if (activeTankId != null && ids.contains(activeTankId)) return {activeTankId};
  return {ids.first};
}

class CareTankSnapshot {
  const CareTankSnapshot({
    required this.tankId,
    required this.tankName,
    required this.schedule,
    this.fertilizerEntries = const [],
    this.lastWaterChange,
    this.loggedWaterChanges = const [],
  });

  final String tankId;
  final String tankName;
  final TankCareSchedule schedule;
  final List<TankFertilizerScheduleEntry> fertilizerEntries;
  final DateTime? lastWaterChange;

  /// Logged water changes near "now" (e.g. today's change).
  final List<DateTime> loggedWaterChanges;
}

class CareNotificationTexts {
  const CareNotificationTexts({
    required this.fertilizerTitle,
    required this.waterChangeTitle,
    required this.waterChangeBody,
  });

  final String fertilizerTitle;
  final String Function(String tankName) waterChangeTitle;
  final String waterChangeBody;
}

class PlannedCareNotification {
  const PlannedCareNotification({
    required this.id,
    required this.tankId,
    required this.title,
    required this.body,
    required this.date,
    required this.payload,
  });

  final int id;
  final String tankId;
  final String title;
  final String body;
  final DateTime date;
  final String payload;
}

/// Day offsets from [today] of first doses that start later than the planning
/// window, so a postponed start is reminded even if the app stays closed.
Set<int> _upcomingStartOffsets(
  Iterable<TankFertilizerScheduleEntry> entries,
  FertilizerScheduleEngine engine, {
  required DateTime today,
  required DateTime engineToday,
}) {
  final offsets = <int>{};
  for (final entry in entries) {
    final start = entry.startDate;
    if (start == null || !start.isAfter(engineToday)) continue;
    // A week always contains the first day of a weekday rule.
    for (var i = 0; i < 7; i++) {
      final day = start.add(Duration(days: i));
      if (engine.isPlannedOn(entry, day, today: engineToday)) {
        offsets.add(careDaysBetween(today, day));
        break;
      }
    }
  }
  return offsets;
}

/// Plans grouped notifications: at most one fertilizer notification per tank
/// and day plus the next water change per tank. Fertilizers cover the next
/// [horizonDays] days and the first dose of rules that start later. Past times,
/// tanks outside [allowedTankIds] and fertilizers skipped on water change days
/// are left out; the result is sorted and capped at [maxNotifications] (iOS
/// keeps at most 64 pending notifications per app).
List<PlannedCareNotification> planCareNotifications({
  required Iterable<CareTankSnapshot> tanks,
  required DateTime now,
  required Set<String> allowedTankIds,
  required CareNotificationTexts texts,
  int horizonDays = 3,
  int maxNotifications = 48,
  FertilizerScheduleEngine engine = const FertilizerScheduleEngine(),
}) {
  final planned = <int, PlannedCareNotification>{};
  final seenTanks = <String>{};
  final today = careDay(now);
  for (final tank in tanks) {
    if (tank.tankId.isEmpty ||
        !allowedTankIds.contains(tank.tankId) ||
        !seenTanks.add(tank.tankId)) {
      continue;
    }
    final schedule = tank.schedule;

    if (schedule.fertilizerReminders) {
      final entries = FertilizerScheduleEngine.deduplicate(
        tank.fertilizerEntries.where(
          (entry) =>
              entry.active && entry.hasValidDose && entry.tankId == tank.tankId,
        ),
      );
      final engineToday = engine.calendarDay(now);
      final offsets = <int>{
        for (var offset = 0; offset < horizonDays; offset++) offset,
        ..._upcomingStartOffsets(
          entries,
          engine,
          today: today,
          engineToday: engineToday,
        ),
      };
      final waterDays = <DateTime>{
        for (final day in plannedWaterChangeDays(
          schedule,
          lastChange: tank.lastWaterChange,
          now: now,
          horizonDays: offsets.fold(horizonDays, (a, b) => b >= a ? b + 1 : a),
        ))
          day,
        for (final date in tank.loggedWaterChanges) careDay(date),
      };
      for (final offset in offsets) {
        final day = addCareDays(today, offset);
        final date = _at(day, schedule.fertilizerMinuteOfDay);
        if (!date.isAfter(now)) continue;
        final engineDay = DateTime.utc(day.year, day.month, day.day);
        final isWaterDay = waterDays.contains(day);
        final doses = [
          for (final entry in entries)
            if (engine.isPlannedOn(entry, engineDay, today: engineToday) &&
                !(entry.skipOnWaterChangeDay && isWaterDay))
              entry,
        ];
        if (doses.isEmpty) continue;
        final id = fertilizerDayNotificationId(tank.tankId, day);
        planned[id] = PlannedCareNotification(
          id: id,
          tankId: tank.tankId,
          title: texts.fertilizerTitle,
          body: formatFertilizerNotificationBody(tank.tankName, doses),
          date: date,
          payload: NotificationDeepLink.fertilizerSchedule(tank.tankId)
              .encode(),
        );
      }
    }

    if (schedule.hasActiveWaterChangePlan && schedule.waterChangeReminders) {
      final next = nextWaterChangeDue(
        schedule,
        lastChange: tank.lastWaterChange,
        now: now,
      );
      if (next != null && next.isAfter(now)) {
        final id = waterChangeNotificationId(tank.tankId);
        planned[id] = PlannedCareNotification(
          id: id,
          tankId: tank.tankId,
          title: texts.waterChangeTitle(tank.tankName),
          body: texts.waterChangeBody,
          date: next,
          payload: NotificationDeepLink.waterChange(tank.tankId).encode(),
        );
      }
    }
  }
  final result = planned.values.toList()
    ..sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
  return result.length > maxNotifications
      ? result.sublist(0, maxNotifications)
      : result;
}
