import 'package:akwarium/local_reminder_service.dart';
import 'package:akwarium/models/reactivation_models.dart';
import 'package:akwarium/services/notification_deep_link.dart';
import 'package:akwarium/services/reactivation_reminder_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _texts = ReactivationTexts(
  title: _title,
  bodyWithWaterChange: _bodyDays,
  bodyGeneric: 'generic',
);
String _title(String tank) => 'check $tank';
String _bodyDays(int days) => 'water change $days days ago';

const _tank = (id: 'tank-1', name: 'Shrimp', lastWaterChange: null);

class _Harness {
  _Harness(this.preferences);

  final SharedPreferences preferences;
  DateTime now = DateTime(2026, 12, 20, 14);
  final scheduled = <int, ScheduledReminder>{};
  final cancelled = <int>[];
  var result = NotificationScheduleResult.scheduled;
  Set<ReactivationBlocker> blockers = {};

  late final service = ReactivationReminderService(
    preferences: preferences,
    now: () => now,
    schedule: (reminder) async {
      if (result == NotificationScheduleResult.scheduled) {
        scheduled[reminder.id] = reminder;
      }
      return result;
    },
    cancel: (id) async {
      cancelled.add(id);
      scheduled.remove(id);
    },
    sessionBlockers: () => blockers,
  );

  Future<ReactivationOutcome> leave({
    List<ReactivationTank> tanks = const [_tank],
    String? activeTankId,
    DateTime? lastCareActivityAt,
  }) => service.planOnLeave(
    tanks: tanks,
    texts: _texts,
    activeTankId: activeTankId,
    lastCareActivityAt: lastCareActivityAt,
  );
}

Future<_Harness> _harness([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return _Harness(await SharedPreferences.getInstance());
}

void main() {
  group('ReactivationPolicy', () {
    final now = DateTime(2026, 12, 20, 14);

    test('first reminder after 18 days at 18:00, then 30 days apart', () {
      final plan = ReactivationPolicy.plan(now: now);
      expect(plan, hasLength(ReactivationPolicy.maxIgnoredAttempts));
      expect(plan[0].fireAt, DateTime(2027, 1, 7, 18));
      expect(plan[1].fireAt, DateTime(2027, 2, 6, 18));
      expect(
        plan[1].fireAt.difference(plan[0].fireAt),
        greaterThanOrEqualTo(ReactivationPolicy.minimumGap),
      );
    });

    test('respects the 30-day gap after the last delivered reminder', () {
      final plan = ReactivationPolicy.plan(
        now: now,
        lastSentAt: DateTime(2026, 12, 15, 18),
      );
      expect(plan.first.fireAt, DateTime(2027, 1, 14, 18));

      final longAgo = ReactivationPolicy.plan(
        now: now,
        lastSentAt: DateTime(2026, 6, 1, 18),
      );
      expect(longAgo.first.fireAt, DateTime(2027, 1, 7, 18));
    });

    test('a care log synced from the future moves the anchor', () {
      final plan = ReactivationPolicy.plan(
        now: now,
        lastCareActivityAt: DateTime(2026, 12, 22, 9),
      );
      expect(plan.first.fireAt, DateTime(2027, 1, 9, 18));
      final older = ReactivationPolicy.plan(
        now: now,
        lastCareActivityAt: DateTime(2026, 12, 1),
      );
      expect(older.first.fireAt, DateTime(2027, 1, 7, 18));
    });

    test('delivery hour rounding', () {
      expect(
        ReactivationPolicy.atOrAfterDeliveryHour(DateTime(2027, 1, 1, 18)),
        DateTime(2027, 1, 1, 18),
      );
      expect(
        ReactivationPolicy.atOrAfterDeliveryHour(DateTime(2027, 1, 1, 18, 1)),
        DateTime(2027, 1, 2, 18),
      );
      expect(
        ReactivationPolicy.atOrAfterDeliveryHour(DateTime(2027, 12, 31, 20)),
        DateTime(2028, 1, 1, 18),
      );
    });

    test('picks the active tank, otherwise the first one', () {
      const other = (id: 'tank-2', name: 'Big', lastWaterChange: null);
      expect(ReactivationPolicy.pickTank(const []), isNull);
      expect(
        ReactivationPolicy.pickTank(const [_tank, other], activeTankId: 'x'),
        _tank,
      );
      expect(
        ReactivationPolicy.pickTank(const [
          _tank,
          other,
        ], activeTankId: 'tank-2'),
        other,
      );
    });
  });

  group('ReactivationReminderService', () {
    test('legacy installs are enabled and get a care-oriented chain', () async {
      final h = await _harness({'notifications_reminders_enabled': false});
      expect(await h.service.isEnabled(), isTrue);

      final outcome = await h.leave(
        tanks: [
          (
            id: 'tank-1',
            name: 'Shrimp',
            lastWaterChange: DateTime(2026, 12, 10, 18),
          ),
        ],
      );

      expect(outcome, ReactivationOutcome.scheduled);
      expect(h.scheduled, hasLength(2));
      final first = h.scheduled[reactivationNotificationId(0)]!;
      expect(first.title, 'check Shrimp');
      expect(first.body, 'water change 28 days ago');
      expect(first.date, DateTime(2027, 1, 7, 18));
      expect(
        NotificationDeepLink.parse(first.payload),
        const NotificationDeepLink.waterChange('tank-1'),
      );
      expect((await h.service.pending()).length, 2);
    });

    test('generic text without a known water change', () async {
      final h = await _harness();
      await h.leave();
      expect(h.scheduled.values.map((r) => r.body).toSet(), {'generic'});
    });

    test('nothing without a tank', () async {
      final h = await _harness();
      expect(await h.leave(tanks: const []), ReactivationOutcome.noTank);
      expect(h.scheduled, isEmpty);
    });

    test('switch off cancels pending and stops planning', () async {
      final h = await _harness();
      await h.leave();
      await h.service.setEnabled(false);
      expect(h.scheduled, isEmpty);
      expect(await h.service.pending(), isEmpty);
      expect(await h.leave(), ReactivationOutcome.disabled);
      expect(h.scheduled, isEmpty);

      await h.service.setEnabled(true);
      expect(await h.leave(), ReactivationOutcome.scheduled);
    });

    test('paywall or open error in the session block planning', () async {
      final h = await _harness();
      await h.leave();
      h.blockers = {ReactivationBlocker.paywallDismissed};
      expect(await h.leave(), ReactivationOutcome.blockedByPaywall);
      expect(h.scheduled, isEmpty);

      h.blockers = {ReactivationBlocker.openError};
      expect(await h.leave(), ReactivationOutcome.blockedByError);
      expect(h.scheduled, isEmpty);
      expect(await h.service.pending(), isEmpty);
    });

    test('repeated planning never duplicates reminders', () async {
      final h = await _harness();
      for (var i = 0; i < 5; i++) {
        await h.leave();
      }
      expect(h.scheduled.keys.toSet(), {
        reactivationNotificationId(0),
        reactivationNotificationId(1),
      });
      expect((await h.service.pending()).length, 2);
    });

    test('opening with nothing planned does not touch notifications', () async {
      final h = await _harness();
      await h.service.recordAppOpen();
      expect(h.cancelled, isEmpty);
    });

    test('opening the app cancels pending reminders and resets', () async {
      final h = await _harness();
      await h.leave();
      h.now = h.now.add(const Duration(days: 3));
      await h.service.recordAppOpen();
      expect(h.scheduled, isEmpty);
      expect(await h.service.pending(), isEmpty);
      expect(await h.service.ignoredStreak(), 0);
      expect(await h.service.lastSentAt(), isNull);
      expect(
        h.preferences.getInt(ReactivationReminderService.lastOpenKey),
        h.now.millisecondsSinceEpoch,
      );
    });

    test('stops after the ignored attempts until the next open', () async {
      final h = await _harness();
      await h.leave();
      final lastFire = (await h.service.pending()).last.fireAt;

      // Both reminders were delivered and the app was never opened.
      h.now = lastFire.add(const Duration(days: 1));
      expect(await h.leave(), ReactivationOutcome.attemptsExhausted);
      expect(h.scheduled, isEmpty);
      expect(
        await h.service.ignoredStreak(),
        ReactivationPolicy.maxIgnoredAttempts,
      );
      expect(await h.service.lastSentAt(), lastFire);
      expect(await h.leave(), ReactivationOutcome.attemptsExhausted);

      await h.service.recordAppOpen();
      expect(await h.service.ignoredStreak(), 0);
      expect(await h.leave(), ReactivationOutcome.scheduled);
      expect(h.scheduled, hasLength(2));
    });

    test('one ignored reminder leaves only one more attempt', () async {
      final h = await _harness();
      await h.leave();
      final first = (await h.service.pending()).first.fireAt;
      h.now = first.add(const Duration(hours: 2));
      expect(await h.leave(), ReactivationOutcome.scheduled);
      expect(h.scheduled, hasLength(1));
      expect(await h.service.ignoredStreak(), 1);
    });

    test('max one reminder per 30 days across opens', () async {
      final h = await _harness();
      await h.leave();
      final delivered = (await h.service.pending()).first.fireAt;

      // Opened the day after the reminder, then left again.
      h.now = delivered.add(const Duration(days: 1));
      await h.service.recordAppOpen();
      expect(await h.service.lastSentAt(), delivered);
      await h.leave();
      final next = (await h.service.pending()).first.fireAt;
      expect(
        next.difference(delivered),
        greaterThanOrEqualTo(ReactivationPolicy.minimumGap),
      );
    });

    test('unscheduled reminders (no permission) are not tracked', () async {
      final h = await _harness();
      h.result = NotificationScheduleResult.permissionDenied;
      await h.leave();
      expect(await h.service.pending(), isEmpty);
      h.now = h.now.add(const Duration(days: 100));
      await h.leave();
      expect(await h.service.ignoredStreak(), 0);
      expect(await h.service.lastSentAt(), isNull);
    });

    test('malformed stored state is tolerated', () async {
      final h = await _harness({
        ReactivationReminderService.pendingKey: '{not json',
      });
      expect(await h.service.pending(), isEmpty);
      expect(await h.leave(), ReactivationOutcome.scheduled);

      final h2 = await _harness({
        ReactivationReminderService.pendingKey: '[{"id":"x"},42]',
      });
      expect(await h2.service.pending(), isEmpty);
      await h2.service.recordAppOpen();
      expect(h2.cancelled, contains(reactivationNotificationId(0)));
    });
  });
}
