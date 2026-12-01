import '../local_reminder_service.dart';
import '../models/aquarium_reminder.dart';

class ReminderNotificationScheduler {
  ReminderNotificationScheduler({
    Future<void> Function(int id)? cancelNotification,
    Future<void> Function(ScheduledReminder reminder)? scheduleNotification,
    Future<bool> Function()? remindersEnabled,
  }) : _cancelNotification =
           cancelNotification ?? LocalReminderService.instance.cancel,
       _scheduleNotification =
           scheduleNotification ?? LocalReminderService.instance.schedule,
       _remindersEnabled = remindersEnabled ?? (() async => true);

  final Future<void> Function(int id) _cancelNotification;
  final Future<void> Function(ScheduledReminder reminder) _scheduleNotification;
  final Future<bool> Function() _remindersEnabled;
  final Map<int, DateTime> _trackedNotifications = {};

  Future<void> sync(
    Iterable<AquariumReminder> reminders, {
    required String notificationBody,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    final enabled = await _remindersEnabled();
    final reminderList = reminders.toList(growable: false);
    final active = reminderList
        .where(
          (reminder) =>
              enabled &&
              reminder.isEnabled &&
              !reminder.isCompleted &&
              reminder.dueDate.isAfter(currentTime),
        )
        .toList(growable: false);
    for (final reminder in reminderList.where(
      (reminder) =>
          !enabled ||
          !reminder.isEnabled ||
          reminder.isCompleted ||
          !reminder.dueDate.isAfter(currentTime),
    )) {
      final id = reminder.notificationId();
      await _cancelNotification(id);
      _trackedNotifications.remove(id);
    }

    for (final reminder in active) {
      final id = reminder.notificationId();
      if (_trackedNotifications[id] == reminder.dueDate) continue;
      await _cancelNotification(id);
      await _scheduleNotification(
        ScheduledReminder(
          id: id,
          title: reminder.title,
          body: notificationBody,
          date: reminder.dueDate,
        ),
      );
      _trackedNotifications[id] = reminder.dueDate;
    }
  }
}
