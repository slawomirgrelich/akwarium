import '../local_reminder_service.dart';
import 'aquarium_journal_service.dart';
import '../utils/reminder_notifications.dart';
import '../utils/recurrence_interval.dart';

class MaintenanceReminderScheduler {
  MaintenanceReminderScheduler({
    Future<void> Function(int id)? cancelNotification,
    Future<NotificationScheduleResult> Function(ScheduledReminder reminder)?
    scheduleNotification,
  }) : _cancelNotification =
           cancelNotification ?? LocalReminderService.instance.cancel,
       _scheduleNotification =
           scheduleNotification ?? LocalReminderService.instance.schedule;

  final Future<void> Function(int id) _cancelNotification;
  final Future<NotificationScheduleResult> Function(ScheduledReminder reminder)
  _scheduleNotification;
  final Map<String, MaintenanceTaskModel> _trackedTasks = {};

  Future<void> syncTasks(
    List<MaintenanceTaskModel> tasks, {
    required String notificationBody,
    DateTime? now,
  }) async {
    final activeKeys = tasks.map(_taskKey).toSet();
    final removedKeys = _trackedTasks.keys
        .where((key) => !activeKeys.contains(key))
        .toList(growable: false);
    for (final key in removedKeys) {
      final removed = _trackedTasks.remove(key)!;
      await _cancelNotification(maintenanceTaskNotificationId(removed));
    }
    for (final task in tasks) {
      await scheduleTask(task, notificationBody: notificationBody, now: now);
    }
  }

  Future<NotificationScheduleResult> scheduleTask(
    MaintenanceTaskModel task, {
    required String notificationBody,
    DateTime? now,
  }) async {
    if (task.id.isEmpty) return NotificationScheduleResult.failed;
    final key = _taskKey(task);
    final previous = _trackedTasks[key];
    if (previous != null &&
        previous.title == task.title &&
        previous.nextDueDate == task.nextDueDate) {
      return NotificationScheduleResult.scheduled;
    }

    final notificationId = maintenanceTaskNotificationId(task);
    await _cancelNotification(notificationId);

    final currentTime = now ?? DateTime.now();
    final scheduledDate = _scheduledDate(task.nextDueDate, currentTime);
    if (scheduledDate == null) {
      _trackedTasks.remove(key);
      return NotificationScheduleResult.pastDate;
    }

    final result = await _scheduleNotification(
      ScheduledReminder(
        id: notificationId,
        title: task.title,
        body: notificationBody,
        date: scheduledDate,
      ),
    );
    if (result == NotificationScheduleResult.scheduled) {
      _trackedTasks[key] = task;
    } else {
      _trackedTasks.remove(key);
    }
    return result;
  }

  Future<void> cancelTask(MaintenanceTaskModel task) async {
    _trackedTasks.remove(_taskKey(task));
    if (task.id.isNotEmpty) {
      await _cancelNotification(maintenanceTaskNotificationId(task));
    }
  }
}

DateTime? _scheduledDate(DateTime dueDate, DateTime now) {
  if (dueDate.isAfter(now)) return dueDate;
  return null;
}

String _taskKey(MaintenanceTaskModel task) => '${task.aquariumId}:${task.id}';

int maintenanceTaskNotificationId(MaintenanceTaskModel task) {
  return stableNotificationId('maintenance-task', _taskKey(task));
}

DateTime? maintenanceTaskOccurrenceOnDay(
  MaintenanceTaskModel task,
  DateTime day,
) => recurrenceOccurrenceOnDay(
  firstDueDate: task.nextDueDate,
  day: day,
  intervalCount: task.repeatCount,
  unit: task.intervalUnit,
);
