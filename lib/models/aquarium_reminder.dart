import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/recurrence_interval.dart';
import '../utils/reminder_notifications.dart';

enum ReminderTaskType {
  waterChange,
  filterClean,
  waterTest,
  fertilizer,
  custom,
}

class AquariumReminder {
  const AquariumReminder({
    required this.id,
    required this.tankId,
    required this.title,
    required this.taskType,
    required this.dueDate,
    this.repeatIntervalDays,
    this.isCompleted = false,
    this.lastCompletedAt,
    this.isEnabled = true,
    this.intervalCount,
    this.intervalUnit = RecurrenceUnit.days,
  });

  final String id;
  final String tankId;
  final String title;
  final ReminderTaskType taskType;
  final DateTime dueDate;
  final int? repeatIntervalDays;
  final bool isCompleted;
  final DateTime? lastCompletedAt;
  final bool isEnabled;
  final int? intervalCount;
  final RecurrenceUnit intervalUnit;

  int? get repeatCount =>
      repeatIntervalDays == null ? null : intervalCount ?? repeatIntervalDays;

  bool get isRecurring => repeatCount != null;

  bool get isOverdue => isOverdueAt(DateTime.now());

  bool isOverdueAt(DateTime now) => !isCompleted && dueDate.isBefore(now);

  AquariumReminder copyWith({
    String? id,
    String? tankId,
    String? title,
    ReminderTaskType? taskType,
    DateTime? dueDate,
    int? repeatIntervalDays,
    bool? isCompleted,
    DateTime? lastCompletedAt,
    bool? isEnabled,
    int? intervalCount,
    RecurrenceUnit? intervalUnit,
  }) {
    return AquariumReminder(
      id: id ?? this.id,
      tankId: tankId ?? this.tankId,
      title: title ?? this.title,
      taskType: taskType ?? this.taskType,
      dueDate: dueDate ?? this.dueDate,
      repeatIntervalDays: repeatIntervalDays ?? this.repeatIntervalDays,
      isCompleted: isCompleted ?? this.isCompleted,
      lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
      isEnabled: isEnabled ?? this.isEnabled,
      intervalCount: intervalCount ?? this.intervalCount,
      intervalUnit: intervalUnit ?? this.intervalUnit,
    );
  }

  AquariumReminder completed(DateTime completedAt) {
    if (isCompleted) return this;
    return copyWith(
      dueDate: isRecurring
          ? nextRecurrenceAfterCompletion(
              completedAt,
              dueDate,
              repeatCount!,
              intervalUnit,
            )
          : dueDate,
      isCompleted: !isRecurring,
      lastCompletedAt: completedAt,
    );
  }

  int notificationId() =>
      stableNotificationId('aquarium-reminder', '$tankId:$id');

  Map<String, dynamic> toFirestore() => {
    'id': id,
    'tankId': tankId,
    'title': title,
    'taskType': taskType.name,
    'dueDate': Timestamp.fromDate(dueDate),
    'nextDueDate': Timestamp.fromDate(dueDate),
    'aquariumId': tankId,
    'repeatIntervalDays': repeatIntervalDays,
    'intervalCount': repeatCount,
    'intervalUnit': intervalUnit.name,
    'isCompleted': isCompleted,
    'isRecurring': isRecurring,
    'lastCompletedAt': lastCompletedAt == null
        ? null
        : Timestamp.fromDate(lastCompletedAt!),
    'isEnabled': isEnabled,
  };

  factory AquariumReminder.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) => AquariumReminder.fromMap(
    snapshot.data(),
    idFallback: snapshot.id,
  );

  factory AquariumReminder.fromMap(
    Map<String, dynamic>? map, {
    String idFallback = '',
  }) {
    final data = map ?? const <String, dynamic>{};
    final storedRepeatDays =
        (data['repeatIntervalDays'] as num?)?.toInt();
    final storedLegacyDays = (data['intervalDays'] as num?)?.toInt();
    final storedIntervalDays = storedRepeatDays ?? storedLegacyDays;
    final explicitRecurring = data['isRecurring'];
    final isRecurring = explicitRecurring is bool
        ? explicitRecurring || storedRepeatDays != null
        : storedIntervalDays != null;
    final legacyInterval = recurrenceFromLegacyDays(
      storedIntervalDays ?? 1,
    );
    final intervalCount = isRecurring
        ? (data['intervalCount'] as num?)?.toInt() ?? legacyInterval.count
        : null;
    final intervalUnit = data['intervalUnit'] == null
        ? legacyInterval.unit
        : recurrenceUnitFromName(data['intervalUnit']);
    return AquariumReminder(
      id: _string(data['id'], idFallback),
      title: _string(data['title']),
      taskType: ReminderTaskType.values.firstWhere(
        (type) => type.name == data['taskType'],
        orElse: () => ReminderTaskType.custom,
      ),
      tankId: _string(data['tankId'], _string(data['aquariumId'])),
      dueDate:
          _date(data['dueDate']) ??
          _date(data['nextDueDate']) ??
          DateTime.now(),
      repeatIntervalDays: isRecurring
          ? recurrenceIntervalDays(intervalCount!, intervalUnit)
          : null,
      intervalCount: intervalCount,
      intervalUnit: intervalUnit,
      isCompleted: data['isCompleted'] as bool? ?? false,
      lastCompletedAt: _date(data['lastCompletedAt']),
      isEnabled: data['isEnabled'] as bool? ?? true,
    );
  }
}

({
  List<AquariumReminder> overdue,
  List<AquariumReminder> upcoming,
  List<AquariumReminder> completed,
})
classifyDashboardReminders(
  Iterable<AquariumReminder> reminders, {
  required DateTime now,
}) {
  final overdue = <AquariumReminder>[];
  final upcoming = <AquariumReminder>[];
  final completed = <AquariumReminder>[];
  for (final reminder in reminders) {
    if (!reminder.isEnabled) continue;
    if (reminder.isCompleted) {
      completed.add(reminder);
    } else if (reminder.isOverdueAt(now)) {
      overdue.add(reminder);
    } else {
      upcoming.add(reminder);
    }
  }
  overdue.sort((a, b) => a.dueDate.compareTo(b.dueDate));
  upcoming.sort((a, b) => a.dueDate.compareTo(b.dueDate));
  completed.sort((a, b) => b.dueDate.compareTo(a.dueDate));
  return (overdue: overdue, upcoming: upcoming, completed: completed);
}

String _string(Object? value, [String fallback = '']) =>
    value is String && value.trim().isNotEmpty ? value : fallback;

DateTime? _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}
