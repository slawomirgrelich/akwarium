import '../local_reminder_service.dart';
import '../models/aquarium_reminder.dart';

class ReminderNotificationScheduler {
  ReminderNotificationScheduler({
    Future<void> Function(int id)? cancelNotification,
    Future<NotificationScheduleResult> Function(ScheduledReminder reminder)?
    scheduleNotification,
    Future<bool> Function()? remindersEnabled,
  }) : _cancelNotification =
           cancelNotification ?? LocalReminderService.instance.cancel,
       _scheduleNotification =
           scheduleNotification ?? LocalReminderService.instance.schedule,
       _remindersEnabled = remindersEnabled ?? (() async => true);

  final Future<void> Function(int id) _cancelNotification;
  final Future<NotificationScheduleResult> Function(ScheduledReminder reminder)
  _scheduleNotification;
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
    final currentIds = reminderList
        .map((reminder) => reminder.notificationId())
        .toSet();
    for (final id in _trackedNotifications.keys
        .where((id) => !currentIds.contains(id))
        .toList(growable: false)) {
      await _cancelNotification(id);
      _trackedNotifications.remove(id);
    }

    final activeCandidates = reminderList
        .where(
          (reminder) =>
              reminder.isEnabled &&
              !reminder.isCompleted &&
              reminder.dueDate.isAfter(currentTime),
        )
        .toList(growable: false);
    for (final reminder in reminderList.where(
      (reminder) =>
          !reminder.isEnabled ||
          reminder.isCompleted ||
          !reminder.dueDate.isAfter(currentTime),
    )) {
      final id = reminder.notificationId();
      await _cancelNotification(id);
      _trackedNotifications.remove(id);
    }

    if (!enabled) {
      _trackedNotifications.clear();
      for (final reminder in activeCandidates) {
        await _scheduleNotification(
          ScheduledReminder(
            id: reminder.notificationId(),
            title: reminder.title,
            body: notificationBody,
            date: reminder.dueDate,
          ),
        );
      }
      return;
    }

    for (final reminder in activeCandidates) {
      final id = reminder.notificationId();
      if (_trackedNotifications[id] == reminder.dueDate) continue;
      await _cancelNotification(id);
      final result = await _scheduleNotification(
        ScheduledReminder(
          id: id,
          title: reminder.title,
          body: notificationBody,
          date: reminder.dueDate,
        ),
      );
      if (result == NotificationScheduleResult.scheduled) {
        _trackedNotifications[id] = reminder.dueDate;
      } else {
        _trackedNotifications.remove(id);
      }
    }
  }
}
