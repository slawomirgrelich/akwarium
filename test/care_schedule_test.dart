import 'package:akwarium/local_reminder_service.dart';
import 'package:akwarium/models/tank_care_schedule.dart';
import 'package:akwarium/models/tank_fertilizer_schedule.dart';
import 'package:akwarium/services/care_reminder_sync.dart';
import 'package:akwarium/services/care_schedule_engine.dart';
import 'package:akwarium/services/fertilizer_schedule_engine.dart';
import 'package:akwarium/services/notification_deep_link.dart';
import 'package:akwarium/services/tank_care_schedule_service.dart';
import 'package:akwarium/widgets/dashboard_water_change_tile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tank_fertilizer_schedule_test.dart' show scheduleEntry;

final now = DateTime(2026, 3, 10, 8); // Tuesday, 08:00 local.

TankCareSchedule configured({
  String tankId = 'tank-a',
  bool enabled = true,
  int interval = 7,
  DateTime? anchor,
  bool fixedCycle = false,
  bool waterReminders = true,
  bool fertilizerReminders = true,
}) => TankCareSchedule(
  tankId: tankId,
  waterChangeEnabled: enabled,
  intervalDays: interval,
  anchorDate: anchor,
  fixedCycle: fixedCycle,
  waterChangeReminders: waterReminders,
  fertilizerReminders: fertilizerReminders,
  updatedAt: DateTime(2026, 3, 1),
);

const texts = CareNotificationTexts(
  fertilizerTitle: 'Nawożenie dziś',
  waterChangeTitle: _waterTitle,
  waterChangeBody: 'Czas na podmianę wody.',
);

String _waterTitle(String tank) => 'Podmiana wody: $tank';

List<PlannedCareNotification> plan(
  List<CareTankSnapshot> tanks, {
  DateTime? at,
  Set<String>? allowed,
}) => planCareNotifications(
  tanks: tanks,
  now: at ?? now,
  allowedTankIds: allowed ?? {for (final tank in tanks) tank.tankId},
  texts: texts,
);

void main() {
  group('TankCareSchedule serialization', () {
    test('missing document keeps legacy defaults and is not configured', () {
      final schedule = TankCareSchedule.fromMap(null, tankIdFallback: 't1');
      expect(schedule.tankId, 't1');
      expect(schedule.intervalDays, 7);
      expect(schedule.waterChangeEnabled, isTrue);
      expect(schedule.isConfigured, isFalse);
      expect(schedule.hasActiveWaterChangePlan, isFalse);
    });

    test('tolerates strings, aliases, out-of-range and broken values', () {
      final schedule = TankCareSchedule.fromMap({
        'tankId': '',
        'waterChangeEnabled': 'false',
        'waterChangeIntervalDays': '45',
        'anchorDate': '2026-03-12T10:30:00',
        'fixedCycle': 1,
        'waterChangeMinuteOfDay': 'abc',
        'fertilizerMinuteOfDay': 99999,
        'fertilizerReminders': 'maybe',
        'updatedAt': 1767225600000,
      }, tankIdFallback: 't2');
      expect(schedule.tankId, 't2');
      expect(schedule.waterChangeEnabled, isFalse);
      expect(schedule.intervalDays, 30);
      expect(schedule.anchorDate, DateTime(2026, 3, 12));
      expect(schedule.fixedCycle, isTrue);
      expect(
        schedule.waterChangeMinuteOfDay,
        TankCareSchedule.defaultWaterChangeMinuteOfDay,
      );
      expect(
        schedule.fertilizerMinuteOfDay,
        TankCareSchedule.defaultFertilizerMinuteOfDay,
      );
      expect(schedule.fertilizerReminders, isTrue);
      expect(schedule.isConfigured, isTrue);
      expect(
        TankCareSchedule.fromMap({
          'intervalDays': 0,
        }, tankIdFallback: 'x').intervalDays,
        1,
      );
    });

    test('round-trips through Firestore and the local JSON cache', () {
      final original = configured(
        interval: 3,
        anchor: DateTime(2026, 3, 11),
        fixedCycle: true,
        waterReminders: false,
      );
      final map = original.toMap();
      expect(map['anchorDate'], isA<Timestamp>());
      expect(map['updatedAt'], isA<Timestamp>());
      expect(TankCareSchedule.fromMap(map, tankIdFallback: 'other'), original);
      expect(
        TankCareSchedule.fromMap(original.toJson(), tankIdFallback: 'other'),
        original,
      );
    });
  });

  group('water change dates', () {
    test('rolling plan counts from the last change', () {
      expect(
        nextWaterChangeDue(
          configured(interval: 5),
          lastChange: DateTime(2026, 3, 8, 20),
          now: now,
        ),
        DateTime(2026, 3, 13, 18),
      );
      // A chosen later day wins over the computed one.
      expect(
        nextWaterChangeDue(
          configured(interval: 5, anchor: DateTime(2026, 3, 20)),
          lastChange: DateTime(2026, 3, 8),
          now: now,
        ),
        DateTime(2026, 3, 20, 18),
      );
      // Without history: chosen day, otherwise today.
      expect(
        nextWaterChangeDue(configured(), now: now),
        DateTime(2026, 3, 10, 18),
      );
    });

    test('fixed cycle ignores early or late changes', () {
      final schedule = configured(
        anchor: DateTime(2026, 3, 1),
        fixedCycle: true,
      );
      expect(
        nextWaterChangeDue(
          schedule,
          lastChange: DateTime(2026, 3, 9),
          now: now,
        ),
        DateTime(2026, 3, 15, 18),
      );
      expect(
        nextWaterChangeDue(
          schedule,
          lastChange: DateTime(2026, 3, 7),
          now: now,
        ),
        DateTime(2026, 3, 8, 18),
      );
    });

    test('disabled schedule has no next date and no planned days', () {
      final off = configured(enabled: false);
      expect(nextWaterChangeDue(off, now: now), isNull);
      expect(plannedWaterChangeDays(off, now: now), isEmpty);
      // Not configured: legacy behaviour, no planned skips.
      expect(
        plannedWaterChangeDays(TankCareSchedule(tankId: 'a'), now: now),
        isEmpty,
      );
    });

    test('planned days repeat inside the horizon; overdue rolling stops', () {
      expect(
        plannedWaterChangeDays(
          configured(interval: 2),
          lastChange: DateTime(2026, 3, 8),
          now: now,
          horizonDays: 5,
        ),
        [DateTime(2026, 3, 10), DateTime(2026, 3, 12), DateTime(2026, 3, 14)],
      );
      expect(
        plannedWaterChangeDays(
          configured(),
          lastChange: DateTime(2026, 2, 1),
          now: now,
        ),
        isEmpty,
      );
      expect(
        plannedWaterChangeDays(
          configured(anchor: DateTime(2026, 2, 3), fixedCycle: true),
          lastChange: DateTime(2026, 2, 1),
          now: now,
        ),
        [DateTime(2026, 3, 10)],
      );
    });

    test('date helpers survive DST changes', () {
      expect(addCareDays(DateTime(2026, 3, 28), 2), DateTime(2026, 3, 30));
      expect(careDaysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 30)), 2);
    });
  });

  group('grouped notifications', () {
    final macro = scheduleEntry('m', name: 'Preparat A', dose: 5);
    final micro = scheduleEntry(
      'u',
      name: 'Preparat B',
      dose: 2.5,
      sortOrder: 1,
      skipOnWaterChangeDay: true,
    );

    CareTankSnapshot tank(
      TankCareSchedule schedule, {
      String id = 'tank-a',
      String name = 'Zbiornik',
      List<TankFertilizerScheduleEntry>? entries,
      DateTime? lastChange,
      List<DateTime> logged = const [],
    }) => CareTankSnapshot(
      tankId: id,
      tankName: name,
      schedule: schedule,
      fertilizerEntries: entries ?? [macro, micro],
      lastWaterChange: lastChange,
      loggedWaterChanges: logged,
    );

    test('one notification per tank and day with all doses', () {
      final planned = plan([
        tank(TankCareSchedule(tankId: 'tank-a')),
        tank(TankCareSchedule(tankId: 'tank-a')),
      ]);
      expect(planned, hasLength(3));
      expect(planned.map((item) => item.id).toSet(), hasLength(3));
      expect(planned.first.title, 'Nawożenie dziś');
      expect(
        planned.first.body,
        'Zbiornik: Preparat A (5 ml), Preparat B (2.5 ml)',
      );
      expect(planned.first.date, DateTime(2026, 3, 10, 9));
      expect(
        NotificationDeepLink.parse(planned.first.payload),
        const NotificationDeepLink.fertilizerSchedule('tank-a'),
      );
      // Re-planning yields the same ids, so nothing is duplicated.
      expect(
        plan([tank(TankCareSchedule(tankId: 'tank-a'))]).map((p) => p.id),
        planned.map((p) => p.id),
      );
    });

    test('skips past reminder times and same-day doses already given', () {
      final planned = plan([
        tank(TankCareSchedule(tankId: 'tank-a')),
      ], at: DateTime(2026, 3, 10, 10));
      expect(planned.map((item) => item.date.day), [11, 12]);
    });

    test('opted-in doses are skipped on planned and logged change days', () {
      final planned = plan([
        tank(
          configured(interval: 2, waterReminders: false),
          lastChange: DateTime(2026, 3, 8),
        ),
      ]);
      final bodies = {for (final p in planned) p.date.day: p.body};
      expect(bodies[10], 'Zbiornik: Preparat A (5 ml)');
      expect(bodies[11], contains('Preparat B'));
      expect(bodies[12], 'Zbiornik: Preparat A (5 ml)');

      final logged = plan([
        tank(TankCareSchedule(tankId: 'tank-a'), logged: [now]),
      ]);
      expect(logged.first.body, 'Zbiornik: Preparat A (5 ml)');
    });

    test('"no schedule" means no water reminder and no planned skips', () {
      final planned = plan([
        tank(
          configured(enabled: false, interval: 1),
          lastChange: DateTime(2026, 3, 9),
        ),
      ]);
      expect(planned, hasLength(3));
      expect(planned.every((p) => p.body.contains('Preparat B')), isTrue);
      expect(planned.any((p) => p.payload.contains('water-change')), isFalse);
    });

    test(
      'reminds about a first dose that starts after the planning window',
      () {
        final delayed = scheduleEntry(
          's',
          name: 'Start',
          cadence: FertilizerCadence.everyNDays,
          intervalDays: 3,
        ).copyWith(startDate: DateTime(2026, 3, 16));
        final weekdays = scheduleEntry(
          'w',
          name: 'Tygodniowy',
          sortOrder: 1,
          cadence: FertilizerCadence.weekdays,
          weekdays: [DateTime.friday],
        ).copyWith(startDate: DateTime(2026, 3, 21));
        final planned = plan([
          tank(
            TankCareSchedule(tankId: 'tank-a'),
            entries: [delayed, weekdays],
          ),
        ]);
        expect(planned.map((p) => p.date), [
          DateTime(2026, 3, 16, 9),
          DateTime(2026, 3, 27, 9),
        ]);
        expect(planned.first.body, 'Zbiornik: Start (2 ml)');
      },
    );

    test('adds the next water change when it is in the future', () {
      final planned = plan([
        tank(
          configured(interval: 3),
          entries: const [],
          lastChange: DateTime(2026, 3, 8),
        ),
      ]);
      final water = planned.single;
      expect(water.title, 'Podmiana wody: Zbiornik');
      expect(water.date, DateTime(2026, 3, 11, 18));
      expect(water.id, waterChangeNotificationId('tank-a'));
      expect(
        NotificationDeepLink.parse(water.payload),
        const NotificationDeepLink.waterChange('tank-a'),
      );
      // Unconfigured tanks keep the old behaviour: no water reminders.
      expect(
        plan([tank(TankCareSchedule(tankId: 'tank-a'), entries: const [])]),
        isEmpty,
      );
    });

    test('Free plan reminds only about the active tank', () {
      expect(
        careReminderTankIds(
          tankIds: ['a', 'b'],
          isPro: false,
          activeTankId: 'b',
        ),
        {'b'},
      );
      expect(careReminderTankIds(tankIds: ['a', 'b'], isPro: false), {'a'});
      expect(careReminderTankIds(tankIds: ['a', 'b'], isPro: true), {'a', 'b'});
      final planned = plan(
        [
          for (final id in ['a', 'b'])
            tank(
              TankCareSchedule(tankId: id),
              id: id,
              entries: [scheduleEntry('m-$id', tankId: id)],
            ),
        ],
        allowed: {'b'},
      );
      expect(planned.map((p) => p.tankId).toSet(), {'b'});
    });

    test('formats amounts without trailing zeros', () {
      expect(formatCareAmount(5), '5');
      expect(formatCareAmount(2.50), '2.5');
      expect(formatCareAmount(0.125), '0.13');
    });
  });

  group('FertilizerScheduleEngine.isPlannedOn', () {
    const engine = FertilizerScheduleEngine();
    final today = DateTime.utc(2026, 3, 10);

    test('overdue every-N-days rule restarts from today', () {
      final entry = scheduleEntry(
        'n',
        cadence: FertilizerCadence.everyNDays,
        intervalDays: 3,
        lastAppliedAt: DateTime(2026, 3, 1, 12),
      );
      bool planned(int day) =>
          engine.isPlannedOn(entry, DateTime.utc(2026, 3, day), today: today);
      expect(
        [for (var d = 10; d <= 16; d++) planned(d)],
        [true, false, false, true, false, false, true],
      );
    });

    test('a dose already given today is not planned again', () {
      final entry = scheduleEntry('d', lastAppliedAt: DateTime(2026, 3, 10, 7));
      expect(engine.isPlannedOn(entry, today, today: today), isFalse);
      expect(
        engine.isPlannedOn(entry, DateTime.utc(2026, 3, 11), today: today),
        isTrue,
      );
    });
  });

  group('notification deep links', () {
    test('encode and parse, including unusual tank ids', () {
      for (final link in const [
        NotificationDeepLink.fertilizerSchedule('a/b c'),
        NotificationDeepLink.fertilizingToday(),
        NotificationDeepLink.waterChange('tank-1'),
      ]) {
        expect(NotificationDeepLink.parse(link.encode()), link);
      }
    });

    test('legacy, empty and unknown payloads are ignored safely', () {
      expect(NotificationDeepLink.parse(null), isNull);
      expect(NotificationDeepLink.parse(''), isNull);
      expect(NotificationDeepLink.parse('task:123'), isNull);
      expect(NotificationDeepLink.parse('akwarium:unknown/x'), isNull);
      expect(NotificationDeepLink.parse('akwarium:water-change'), isNull);
      expect(
        NotificationDeepLink.parse('akwarium:fertilizer-schedule'),
        const NotificationDeepLink.fertilizingToday(),
      );
    });

    test('controller hands a tapped link over exactly once', () {
      final controller = NotificationDeepLinkController();
      controller.openPayload('not-ours');
      expect(controller.take(), isNull);
      controller.openPayload('akwarium:fertilizing-today');
      expect(controller.take(), const NotificationDeepLink.fertilizingToday());
      expect(controller.take(), isNull);
    });
  });

  test('ScheduledReminder JSON stays compatible with stored reminders', () {
    final legacy = ScheduledReminder.fromJson({
      'id': 7,
      'title': 'T',
      'body': 'B',
      'date': '2026-03-10T09:00:00.000',
    });
    expect(legacy.payload, isNull);
    expect(legacy.toJson().containsKey('payload'), isFalse);
    final withPayload = ScheduledReminder.fromJson({
      ...legacy.toJson(),
      'payload': 'akwarium:fertilizing-today',
    });
    expect(withPayload.payload, 'akwarium:fertilizing-today');
  });

  test('dashboard thresholds follow the tank interval', () {
    expect(
      dashboardWaterChangeState(1, intervalDays: 3),
      DashboardWaterChangeState.approaching,
    );
    expect(
      dashboardWaterChangeState(3, intervalDays: 3),
      DashboardWaterChangeState.due,
    );
    expect(
      dashboardWaterChangeState(6, intervalDays: 3),
      DashboardWaterChangeState.overdue,
    );
    expect(
      dashboardWaterChangeState(0, intervalDays: 1),
      DashboardWaterChangeState.fresh,
    );
    expect(
      dashboardWaterChangeState(9, intervalDays: 14),
      DashboardWaterChangeState.fresh,
    );
    expect(
      dashboardWaterChangeState(30, scheduleDisabled: true),
      DashboardWaterChangeState.unscheduled,
    );
  });

  group('CareReminderSync', () {
    test('schedules grouped reminders and cancels stale ones', () async {
      final ownership = _MemoryOwnership({111: 'tank-a', 222: 'tank-gone'});
      final scheduled = <ScheduledReminder>[];
      final cancelled = <int>[];
      final sync = CareReminderSync(
        loadSchedule: (tankId) async => TankCareSchedule(tankId: tankId),
        data: _FakeData({
          'tank-a': [scheduleEntry('m', name: 'A', dose: 1)],
        }),
        schedule: (reminder) async {
          scheduled.add(reminder);
          return NotificationScheduleResult.scheduled;
        },
        cancel: (id) async => cancelled.add(id),
        ownership: ownership,
        clock: () => now,
      );
      final report = await sync.sync(
        tanks: [(id: 'tank-a', name: 'Zbiornik')],
        isPro: false,
        texts: texts,
      );
      expect(report.planned, 3);
      expect(scheduled.map((r) => r.body).toSet(), {'Zbiornik: A (1 ml)'});
      expect(scheduled.every((r) => r.payload != null), isTrue);
      expect(cancelled, unorderedEquals([111, 222]));
      expect(ownership.owned.keys, scheduled.map((r) => r.id));
    });

    test('keeps existing reminders of a tank whose data is offline', () async {
      final ownership = _MemoryOwnership({5: 'tank-a'});
      final cancelled = <int>[];
      final sync = CareReminderSync(
        loadSchedule: (tankId) async => TankCareSchedule(tankId: tankId),
        data: _FakeData(const {}, failing: {'tank-a'}),
        schedule: (_) async => NotificationScheduleResult.scheduled,
        cancel: (id) async => cancelled.add(id),
        ownership: ownership,
        clock: () => now,
      );
      await sync.sync(
        tanks: [(id: 'tank-a', name: 'A')],
        isPro: true,
        texts: texts,
      );
      expect(cancelled, isEmpty);
      expect(ownership.owned, {5: 'tank-a'});
    });
  });

  group('TankCareScheduleStore', () {
    test('saves locally without an account and newer remote wins', () async {
      final cache = _MemoryCache();
      final remote = _MemoryRemote();
      var signedIn = false;
      final store = TankCareScheduleStore(
        cache: cache,
        remote: () => signedIn ? remote : null,
        clock: () => DateTime(2026, 3, 10, 12),
      );
      final offline = await store.save(configured(interval: 4));
      expect(offline.synced, isFalse);
      expect(cache.data['tank-a']?['intervalDays'], 4);

      remote.data['tank-a'] = configured(interval: 9)
          .copyWith(updatedAt: DateTime(2026, 3, 11))
          .toMap();
      signedIn = true;
      final loaded = await store.load('tank-a', refresh: true);
      expect(loaded.intervalDays, 9);
      expect(cache.data['tank-a']?['intervalDays'], 9);

      final fresh = TankCareScheduleStore(cache: cache, remote: () => null);
      expect((await fresh.load('tank-a')).intervalDays, 9);
      expect(fresh.peek('unknown').isConfigured, isFalse);
    });
  });
}

class _MemoryOwnership implements CareReminderOwnershipStore {
  _MemoryOwnership(Map<int, String> initial) : owned = {...initial};
  Map<int, String> owned;

  @override
  Future<Map<int, String>> read() async => {...owned};

  @override
  Future<void> write(Map<int, String> value) async => owned = {...value};
}

class _FakeData implements CareReminderDataSource {
  _FakeData(this.entries, {this.failing = const {}});
  final Map<String, List<TankFertilizerScheduleEntry>> entries;
  final Set<String> failing;

  @override
  Future<List<TankFertilizerScheduleEntry>> fertilizerEntries(
    String tankId,
  ) async {
    if (failing.contains(tankId)) throw StateError('offline');
    return entries[tankId] ?? const [];
  }

  @override
  Future<DateTime?> lastWaterChange(String tankId) async => null;

  @override
  Future<List<DateTime>> recentWaterChanges(
    String tankId,
    DateTime now,
  ) async => const [];
}

class _MemoryCache implements TankCareScheduleCache {
  final data = <String, Map<String, dynamic>>{};

  @override
  Future<Map<String, dynamic>?> read(String tankId) async => data[tankId];

  @override
  Future<void> write(String tankId, Map<String, dynamic> json) async =>
      data[tankId] = json;
}

class _MemoryRemote implements TankCareScheduleRemote {
  final data = <String, Map<String, dynamic>>{};

  @override
  Future<Map<String, dynamic>?> read(String tankId) async => data[tankId];

  @override
  Future<void> write(String tankId, Map<String, dynamic> map) async =>
      data[tankId] = map;
}
