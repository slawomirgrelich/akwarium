import 'package:akwarium/local_reminder_service.dart';
import 'package:akwarium/models/aquarium_reminder.dart';
import 'package:akwarium/services/aquarium_journal_service.dart';
import 'package:akwarium/services/reminder_notification_scheduler.dart';
import 'package:akwarium/utils/recurrence_interval.dart';
import 'package:akwarium/utils/reminder_notifications.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('recurring reminder completion', () {
    test('advances weekly task and preserves the scheduled time', () {
      final reminder = AquariumReminder(
        id: 'biopad',
        tankId: 'tank-1',
        title: 'BioPad',
        taskType: ReminderTaskType.filterClean,
        dueDate: DateTime(2026, 11, 30, 10),
        repeatIntervalDays: 7,
        intervalCount: 1,
        intervalUnit: RecurrenceUnit.weeks,
      );

      final completed = reminder.completed(DateTime(2026, 11, 30, 8, 45));

      expect(completed.id, reminder.id);
      expect(completed.isRecurring, isTrue);
      expect(completed.isCompleted, isFalse);
      expect(completed.dueDate, DateTime(2026, 12, 7, 10));
      expect(completed.lastCompletedAt, DateTime(2026, 11, 30, 8, 45));
    });

    test('one-time task is completed without moving its due date', () {
      final reminder = AquariumReminder(
        id: 'single',
        tankId: 'tank-1',
        title: 'Clean glass',
        taskType: ReminderTaskType.custom,
        dueDate: DateTime(2026, 11, 30, 10),
      );

      final completed = reminder.completed(DateTime(2026, 11, 30, 10));

      expect(completed.isRecurring, isFalse);
      expect(completed.isCompleted, isTrue);
      expect(completed.dueDate, reminder.dueDate);
    });

    test('journal and dashboard models complete to the same next date', () {
      final journalReminder = ReminderModel(
        id: 'biopad',
        aquariumId: 'tank-1',
        title: 'BioPad',
        intervalDays: 7,
        intervalCount: 1,
        intervalUnit: RecurrenceUnit.weeks,
        nextDueDate: DateTime(2026, 11, 30, 10),
        isRecurring: true,
        isCompleted: false,
        isProFeature: true,
        taskType: ReminderTaskType.filterClean.name,
      );
      final dashboardReminder = AquariumReminder(
        id: journalReminder.id,
        tankId: journalReminder.aquariumId,
        title: journalReminder.title,
        taskType: ReminderTaskType.filterClean,
        dueDate: journalReminder.nextDueDate,
        repeatIntervalDays: 7,
        intervalCount: 1,
        intervalUnit: RecurrenceUnit.weeks,
      );
      final completedAt = DateTime(2026, 11, 30, 9);

      expect(
        journalReminder.completed(completedAt).nextDueDate,
        dashboardReminder.completed(completedAt).dueDate,
      );
      expect(
        reminderCompletionId(journalReminder.id, journalReminder.nextDueDate),
        reminderCompletionId(dashboardReminder.id, dashboardReminder.dueDate),
      );
    });

    test('both reminder readers preserve recurring and one-time semantics', () {
      final journalMap = ReminderModel(
        id: 'cyclic',
        aquariumId: 'tank-1',
        title: 'BioPad',
        intervalDays: 7,
        intervalCount: 1,
        intervalUnit: RecurrenceUnit.weeks,
        nextDueDate: DateTime(2026, 11, 30, 10),
        isRecurring: true,
        isCompleted: false,
        isProFeature: true,
        taskType: ReminderTaskType.filterClean.name,
      ).toMap();
      final dashboardReader = AquariumReminder.fromMap(journalMap);
      final journalReader = ReminderModel.fromMap(journalMap);

      expect(dashboardReader.isRecurring, isTrue);
      expect(dashboardReader.repeatCount, 1);
      expect(dashboardReader.intervalUnit, RecurrenceUnit.weeks);
      expect(journalReader.isRecurring, isTrue);

      final oneTimeMap = ReminderModel(
        id: 'one-time',
        aquariumId: 'tank-1',
        title: 'Szkło',
        intervalDays: 1,
        nextDueDate: DateTime(2026, 11, 30, 10),
        isRecurring: false,
        isCompleted: false,
        isProFeature: false,
      ).toMap();
      expect(AquariumReminder.fromMap(oneTimeMap).isRecurring, isFalse);
    });
  });

  group('notification scheduling', () {
    test('selects exact while idle only when permission is available', () {
      expect(
        selectAndroidScheduleMode(exactAllowed: true),
        AndroidScheduleMode.exactAllowWhileIdle,
      );
      expect(
        selectAndroidScheduleMode(exactAllowed: false),
        AndroidScheduleMode.inexactAllowWhileIdle,
      );
    });

    test('IDs are stable and scoped across aquariums and task types', () {
      final first = stableNotificationId('aquarium-reminder', 'tank-1:biopad');
      expect(first, stableNotificationId('aquarium-reminder', 'tank-1:biopad'));
      expect(
        first,
        isNot(stableNotificationId('aquarium-reminder', 'tank-2:biopad')),
      );
      expect(
        first,
        isNot(stableNotificationId('maintenance-task', 'tank-1:biopad')),
      );
    });

    test(
      'scheduler reuses IDs and cancels completed or removed reminders',
      () async {
        final cancelled = <int>[];
        final scheduled = <ScheduledReminder>[];
        final scheduler = ReminderNotificationScheduler(
          cancelNotification: (id) async => cancelled.add(id),
          scheduleNotification: (reminder) async => scheduled.add(reminder),
        );
        final now = DateTime(2026, 11, 30, 8);
        final reminder = AquariumReminder(
          id: 'weekly',
          tankId: 'tank-1',
          title: 'BioPad',
          taskType: ReminderTaskType.filterClean,
          dueDate: DateTime(2026, 12, 7, 10),
          repeatIntervalDays: 7,
          intervalCount: 1,
          intervalUnit: RecurrenceUnit.weeks,
        );

        await scheduler.sync(
          [reminder],
          notificationBody: 'Termin zadania',
          now: now,
        );
        await scheduler.sync(
          [reminder],
          notificationBody: 'Termin zadania',
          now: now,
        );
        await scheduler.sync(
          [reminder.copyWith(isCompleted: true)],
          notificationBody: 'Termin zadania',
          now: now,
        );

        expect(scheduled, hasLength(1));
        expect(scheduled.single.id, reminder.notificationId());
        expect(scheduled.single.date, reminder.dueDate);
        expect(cancelled, [
          reminder.notificationId(),
          reminder.notificationId(),
        ]);
      },
    );
  });
}
