import 'package:akwarium/local_reminder_service.dart';
import 'package:akwarium/models/aquarium_reminder.dart';
import 'package:akwarium/screens/journal_and_reminders_screen.dart';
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

    test('legacy false flag does not erase a stored recurrence interval', () {
      final reminder = AquariumReminder.fromMap({
        'id': 'legacy-biopad',
        'tankId': 'tank-1',
        'title': 'BioPad',
        'taskType': ReminderTaskType.filterClean.name,
        'dueDate': DateTime(2026, 11, 30, 10).toIso8601String(),
        'isRecurring': false,
        'repeatIntervalDays': 7,
        'intervalCount': 1,
        'intervalUnit': RecurrenceUnit.weeks.name,
      });

      expect(reminder.isRecurring, isTrue);
      expect(
        reminder.completed(DateTime(2026, 11, 30, 9)).dueDate,
        DateTime(2026, 12, 7, 10),
      );
    });

    test('completed event carries the next scheduled date for calendar UI', () {
      final completedAt = DateTime(2026, 11, 30, 9);
      final reminder = ReminderModel(
        id: 'weekly',
        aquariumId: 'tank-1',
        title: 'Nawozy',
        intervalDays: 7,
        intervalCount: 1,
        intervalUnit: RecurrenceUnit.weeks,
        nextDueDate: DateTime(2026, 11, 30, 10),
        isRecurring: true,
        isCompleted: false,
        isProFeature: true,
        taskType: ReminderTaskType.fertilizer.name,
      ).completed(completedAt);
      final entry = JournalEntryModel.fromMap({
        'id': 'completion',
        'aquariumId': 'tank-1',
        'timestamp': completedAt.toIso8601String(),
        'entryType': 'fertilizing',
        'title': 'Nawozy',
        'notes': 'Zadanie wykonane',
        'taskCompleted': true,
        'scheduledDate': DateTime(2026, 11, 30, 10).toIso8601String(),
        'nextDueDate': reminder.nextDueDate.toIso8601String(),
      });

      expect(entry.taskCompleted, isTrue);
      expect(entry.nextScheduledDate, DateTime(2026, 12, 7, 10));
    });

    test('calendar hides completed occurrences without hiding active ones', () {
      expect(
        calendarReminderOccurrenceVisible(
          isCompleted: true,
          occurrenceExists: true,
        ),
        isFalse,
      );
      expect(
        calendarReminderOccurrenceVisible(
          isCompleted: false,
          occurrenceExists: true,
        ),
        isTrue,
      );
    });
  });

  group('notification scheduling', () {
    test('scheduled reminder payload round-trips for reconciliation', () {
      final reminder = ScheduledReminder(
        id: 42,
        title: 'Podmiana wody',
        body: 'Zaplanowane zadanie',
        date: DateTime(2026, 12, 8, 9, 30),
      );

      final restored = ScheduledReminder.fromJson(reminder.toJson());

      expect(restored.id, reminder.id);
      expect(restored.title, reminder.title);
      expect(restored.body, reminder.body);
      expect(restored.date, reminder.date);
    });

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
          scheduleNotification: (reminder) async {
            scheduled.add(reminder);
            return NotificationScheduleResult.scheduled;
          },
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

    test('scheduler retries a reminder when scheduling did not succeed', () async {
      var attempts = 0;
      final scheduler = ReminderNotificationScheduler(
        cancelNotification: (id) async {},
        scheduleNotification: (reminder) async {
          attempts++;
          return NotificationScheduleResult.failed;
        },
      );
      final reminder = AquariumReminder(
        id: 'retry',
        tankId: 'tank-1',
        title: 'Water test',
        taskType: ReminderTaskType.waterTest,
        dueDate: DateTime(2026, 12, 8, 10),
      );
      final now = DateTime(2026, 12, 7, 8);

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

      expect(attempts, 2);
    });

    test('disabled reminders are remembered for later reconciliation', () async {
      var attempts = 0;
      final scheduler = ReminderNotificationScheduler(
        remindersEnabled: () async => false,
        cancelNotification: (id) async {},
        scheduleNotification: (reminder) async {
          attempts++;
          return NotificationScheduleResult.disabled;
        },
      );
      final reminder = AquariumReminder(
        id: 'disabled',
        tankId: 'tank-1',
        title: 'Filter',
        taskType: ReminderTaskType.filterClean,
        dueDate: DateTime(2026, 12, 8, 10),
      );

      await scheduler.sync(
        [reminder],
        notificationBody: 'Termin zadania',
        now: DateTime(2026, 12, 7, 8),
      );

      expect(attempts, 1);
    });
  });
}
