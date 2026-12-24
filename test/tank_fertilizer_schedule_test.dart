import 'package:akwarium/models/tank_fertilizer_schedule.dart';
import 'package:akwarium/services/aquarium_journal_service.dart';
import 'package:akwarium/services/fertilizer_schedule_engine.dart';
import 'package:akwarium/services/tank_fertilizer_schedule_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

TankFertilizerScheduleEntry scheduleEntry(
  String id, {
  String tankId = 'tank-a',
  String? fertilizerId,
  String? name,
  double dose = 2,
  String unit = 'ml',
  FertilizerCadence cadence = FertilizerCadence.daily,
  int intervalDays = 1,
  List<int> weekdays = const [],
  bool skipOnWaterChangeDay = false,
  bool active = true,
  int sortOrder = 0,
  DateTime? lastAppliedAt,
  DateTime? updatedAt,
}) => TankFertilizerScheduleEntry(
  id: id,
  tankId: tankId,
  fertilizerId: fertilizerId ?? 'fert-$id',
  fertilizerNameSnapshot: name ?? 'Nawóz $id',
  dose: dose,
  unit: unit,
  unitSnapshot: unit,
  cadence: cadence,
  intervalDays: intervalDays,
  weekdays: weekdays,
  skipOnWaterChangeDay: skipOnWaterChangeDay,
  active: active,
  sortOrder: sortOrder,
  lastAppliedAt: lastAppliedAt,
  updatedAt: updatedAt ?? DateTime.utc(2025, 3, 1),
);

void main() {
  late tz.Location warsaw;
  late FertilizerScheduleEngine engine;
  setUpAll(() {
    tz_data.initializeTimeZones();
    warsaw = tz.getLocation('Europe/Warsaw');
    engine = FertilizerScheduleEngine(location: warsaw);
  });
  // Monday 2025-03-10, 12:00 in Warsaw (UTC+1).
  final monday = DateTime.utc(2025, 3, 10, 11);

  group('TankFertilizerScheduleEntry.fromMap', () {
    test('empty and null documents fall back to safe defaults', () {
      for (final map in [null, <String, dynamic>{}]) {
        final entry = TankFertilizerScheduleEntry.fromMap(
          map,
          documentId: 'doc',
          tankIdFallback: 'tank-x',
        );
        expect(entry.id, 'doc');
        expect(entry.tankId, 'tank-x');
        expect(entry.dose, 0);
        expect(entry.hasValidDose, isFalse);
        expect(entry.unit, 'ml');
        expect(entry.cadence, FertilizerCadence.daily);
        expect(entry.intervalDays, 1);
        expect(entry.active, isTrue);
        expect(entry.lastAppliedAt, isNull);
        expect(entry.updatedAt, DateTime.fromMillisecondsSinceEpoch(0, isUtc: true));
      }
    });

    test('reads legacy aliases, string numbers and mixed date formats', () {
      final entry = TankFertilizerScheduleEntry.fromMap({
        'aquariumId': 'tank-old',
        'fertilizerName': ' Mikro ',
        'dose': '2,5',
        'unit': 'ml',
        'everyNDays': '3',
        'sortOrder': 4.0,
        'active': 'yes',
        'lastAppliedAt': '2025-03-08T20:00:00Z',
        'createdAt': 1741000000000,
      });
      expect(entry.tankId, 'tank-old');
      expect(entry.displayName, 'Mikro');
      expect(entry.dose, 2.5);
      expect(entry.cadence, FertilizerCadence.everyNDays);
      expect(entry.intervalDays, 3);
      expect(entry.sortOrder, 4);
      expect(entry.active, isTrue);
      expect(entry.lastAppliedAt, DateTime.utc(2025, 3, 8, 20));
      expect(
        entry.updatedAt,
        DateTime.fromMillisecondsSinceEpoch(1741000000000),
      );
    });

    test('repairs unknown cadence, empty weekdays and out of range values', () {
      final inferred = TankFertilizerScheduleEntry.fromMap({
        'cadence': 'monthly',
        'weekdays': [0, 3, '5', 9, 3],
        'dose': -4,
      });
      expect(inferred.cadence, FertilizerCadence.weekdays);
      expect(inferred.weekdays, [3, 5]);
      expect(inferred.dose, 0);

      final weekdaysWithoutDays = TankFertilizerScheduleEntry.fromMap({
        'cadence': 'weekdays',
        'weekdays': 'mon',
        'dose': 1,
      });
      expect(weekdaysWithoutDays.cadence, FertilizerCadence.daily);

      final huge = TankFertilizerScheduleEntry.fromMap({
        'cadence': 'every_n_days',
        'intervalDays': 9999,
        'dose': double.nan,
      });
      expect(huge.intervalDays, TankFertilizerScheduleEntry.maxIntervalDays);
      expect(huge.dose, 0);
    });

    test('toMap round-trips through fromMap with Timestamps', () {
      final original = scheduleEntry(
        'e1',
        dose: 1.25,
        cadence: FertilizerCadence.weekdays,
        weekdays: [5, 1, 1],
        skipOnWaterChangeDay: true,
        active: false,
        sortOrder: 3,
        lastAppliedAt: DateTime.utc(2025, 3, 9, 18),
      );
      final map = original.toMap();
      expect(map['cadence'], 'weekdays');
      expect(map['weekdays'], [1, 5]);
      expect(map['lastAppliedAt'], isA<Timestamp>());
      final restored = TankFertilizerScheduleEntry.fromMap(map, documentId: 'e1');
      expect(restored.toMap(), map);
    });
  });

  group('FertilizerScheduleEngine', () {
    test('daily dose is due once and disappears after applying today', () {
      final entry = scheduleEntry('a');
      expect(engine.dueToday(entries: [entry], now: monday).single.due, [entry]);
      final applied = entry.copyWith(
        lastAppliedAt: DateTime.utc(2025, 3, 10, 7),
      );
      expect(engine.dueToday(entries: [applied], now: monday), isEmpty);
    });

    test('calendar days follow the configured time zone', () {
      // 23:30 in Warsaw on Monday, while UTC is still 22:30 on Monday.
      final lateEvening = DateTime.utc(2025, 3, 10, 22, 30);
      // 00:30 in Warsaw on Tuesday, still Monday in UTC.
      final afterMidnight = DateTime.utc(2025, 3, 10, 23, 30);
      final entry = scheduleEntry('a', lastAppliedAt: lateEvening);
      expect(
        engine.dueToday(entries: [entry], now: afterMidnight).single.due,
        [entry],
      );
      final utcEngine = FertilizerScheduleEngine(location: tz.UTC);
      expect(utcEngine.dueToday(entries: [entry], now: afterMidnight), isEmpty);
    });

    test('every N days counts calendar days since the last dose', () {
      final never = scheduleEntry(
        'n',
        cadence: FertilizerCadence.everyNDays,
        intervalDays: 3,
      );
      expect(engine.isScheduledOn(never, engine.calendarDay(monday)), isTrue);
      final twoDaysAgo = never.copyWith(
        lastAppliedAt: DateTime.utc(2025, 3, 8, 20),
      );
      expect(engine.dueToday(entries: [twoDaysAgo], now: monday), isEmpty);
      final threeDaysAgo = never.copyWith(
        lastAppliedAt: DateTime.utc(2025, 3, 7, 22, 30),
      );
      expect(engine.dueToday(entries: [threeDaysAgo], now: monday), hasLength(1));
    });

    test('weekday cadence uses ISO weekdays in the local zone', () {
      final entry = scheduleEntry(
        'w',
        cadence: FertilizerCadence.weekdays,
        weekdays: [1, 4],
      );
      expect(engine.dueToday(entries: [entry], now: monday), hasLength(1));
      final tuesday = monday.add(const Duration(days: 1));
      expect(engine.dueToday(entries: [entry], now: tuesday), isEmpty);
      // Sunday 23:30 UTC is already Monday in Warsaw.
      expect(
        engine.dueToday(entries: [entry], now: DateTime.utc(2025, 3, 9, 23, 30)),
        hasLength(1),
      );
    });

    test('water change day marks only opted-in entries as skipped', () {
      final skip = scheduleEntry('s', skipOnWaterChangeDay: true);
      final keep = scheduleEntry('k', sortOrder: 1);
      final group = engine
          .dueToday(
            entries: [skip, keep],
            now: monday,
            waterChangeDates: {
              'tank-a': [DateTime.utc(2025, 3, 10, 6)],
              'tank-b': [monday],
            },
          )
          .single;
      expect(group.skipped, [skip]);
      expect(group.due, [keep]);

      final yesterdayChange = engine.dueToday(
        entries: [skip],
        now: monday,
        waterChangeDates: {
          'tank-a': [DateTime.utc(2025, 3, 9, 12)],
        },
      );
      expect(yesterdayChange.single.due, [skip]);
    });

    test('ignores inactive, invalid and duplicated entries', () {
      final older = scheduleEntry('dup', dose: 1);
      final newer = scheduleEntry(
        'dup',
        dose: 3,
        updatedAt: DateTime.utc(2025, 3, 5),
      );
      final sameFertilizer = scheduleEntry(
        'other',
        fertilizerId: 'fert-dup',
        sortOrder: 5,
      );
      final groups = engine.dueToday(
        entries: [
          older,
          newer,
          sameFertilizer,
          scheduleEntry('off', active: false),
          scheduleEntry('zero', dose: 0),
          scheduleEntry('orphan', tankId: ''),
        ],
        now: monday,
      );
      expect(groups.single.due.single.dose, 3);
    });

    test('groups by tank honouring the requested order', () {
      final groups = engine.dueToday(
        entries: [
          scheduleEntry('1', tankId: 'tank-c'),
          scheduleEntry('2', tankId: 'tank-a', sortOrder: 2),
          scheduleEntry('3', tankId: 'tank-a', sortOrder: 1),
          scheduleEntry('4', tankId: 'tank-b'),
        ],
        now: monday,
        tankOrder: ['tank-b', 'tank-a'],
      );
      expect(groups.map((group) => group.tankId), ['tank-b', 'tank-a', 'tank-c']);
      expect(groups[1].due.map((entry) => entry.id), ['3', '2']);
    });

    test('weekly summary counts planned doses and totals per unit', () {
      final rows = engine.weeklySummary([
        scheduleEntry('d', dose: 2),
        scheduleEntry(
          'w',
          dose: 1.5,
          cadence: FertilizerCadence.weekdays,
          weekdays: [1, 3, 5],
        ),
        scheduleEntry(
          'n',
          dose: 4,
          cadence: FertilizerCadence.everyNDays,
          intervalDays: 3,
          lastAppliedAt: DateTime.utc(2025, 3, 9, 12),
        ),
        scheduleEntry('g', dose: 5, unit: 'g', active: false),
      ], now: monday);
      final counts = {for (final row in rows) row.entry.id: row.doseCount};
      // Every 3 days after Sunday: Wednesday and Saturday.
      expect(counts, {'d': 7, 'w': 3, 'n': 2});
      expect(FertilizerScheduleEngine.totalsByUnit(rows), {'ml': 26.5});
    });
  });

  group('journal integration', () {
    test('builds a fertilizing entry readable with the existing schema', () {
      final entries = [
        scheduleEntry('b', name: 'Makro', dose: 5, sortOrder: 1),
        scheduleEntry('a', name: 'Mikro', dose: 1.5),
      ];
      final appliedAt = DateTime.utc(2025, 3, 10, 22, 30);
      final journal = buildFertilizingJournalEntry(
        tankId: 'tank-a',
        entries: entries,
        appliedAt: appliedAt,
        title: 'Nawożenie',
        calendarDay: engine.calendarDay(appliedAt),
      );
      final restored = JournalEntryModel.fromMap(journal.toMap());
      expect(restored.entryType, JournalEntryType.fertilizing);
      expect(restored.aquariumId, 'tank-a');
      expect(restored.tags, [fertilizerScheduleJournalTag]);
      expect(restored.preparations.map((item) => item.name), ['Mikro', 'Makro']);
      expect(restored.notes, 'Mikro: 1.5 ml\nMakro: 5 ml');
      expect(restored.fertilizerName, isNull);
      expect(journal.id, startsWith('fertilizing_schedule_20250310_'));

      final retried = buildFertilizingJournalEntry(
        tankId: 'tank-a',
        entries: entries.reversed.toList(),
        appliedAt: appliedAt.add(const Duration(minutes: 5)),
        title: 'Nawożenie',
        calendarDay: engine.calendarDay(appliedAt),
      );
      expect(retried.id, journal.id);
    });

    test('single dose also fills legacy fertilizer fields', () {
      final journal = buildFertilizingJournalEntry(
        tankId: 'tank-a',
        entries: [scheduleEntry('a', name: 'Fe', dose: 0.5)],
        appliedAt: monday,
        title: 'Nawożenie',
        calendarDay: engine.calendarDay(monday),
      );
      final map = journal.toMap();
      expect(map['fertilizerName'], 'Fe');
      expect(map['fertilizerDose'], 0.5);
      expect(map['fertilizerUnit'], 'ml');
    });

    test('schedule copy skips fertilizers already in the target tank', () {
      var counter = 0;
      final copies = planScheduleCopy(
        source: [
          scheduleEntry('a', lastAppliedAt: monday),
          scheduleEntry('b', fertilizerId: '', name: 'Węgiel'),
          scheduleEntry('c', fertilizerId: 'kept'),
          scheduleEntry('d', dose: 0),
        ],
        target: [
          scheduleEntry('x', tankId: 'tank-b', fertilizerId: 'kept', sortOrder: 4),
        ],
        toTankId: 'tank-b',
        newId: () => 'new-${counter++}',
        now: monday,
      );
      expect(copies.map((entry) => entry.id), ['new-0', 'new-1']);
      expect(copies.map((entry) => entry.tankId).toSet(), {'tank-b'});
      expect(copies.map((entry) => entry.sortOrder), [5, 6]);
      expect(copies.every((entry) => entry.lastAppliedAt == null), isTrue);
      expect(copies.map((entry) => entry.displayName), ['Nawóz a', 'Węgiel']);
    });
  });

  group('start date', () {
    // Wednesday 2025-03-12.
    final wednesday = DateTime.utc(2025, 3, 12);

    test('is stored as a calendar day and missing in older documents', () {
      final legacy = TankFertilizerScheduleEntry.fromMap({'dose': 1});
      expect(legacy.startDate, isNull);
      expect(legacy.toMap().containsKey('startDate'), isFalse);

      final entry = scheduleEntry('s').copyWith(
        startDate: DateTime(2025, 3, 12, 18, 45),
      );
      expect(entry.startDate, wednesday);
      expect(entry.toMap()['startDate'], '2025-03-12');
      final restored = TankFertilizerScheduleEntry.fromMap(entry.toMap());
      expect(restored.startDate, wednesday);
      expect(
        TankFertilizerScheduleEntry.fromMap({'startDate': '2025-02-31'})
            .startDate,
        isNull,
      );
      expect(
        TankFertilizerScheduleEntry.fromMap({'startDate': 'soon'}).startDate,
        isNull,
      );
    });

    test('no dose is due or planned before the chosen day', () {
      final daily = scheduleEntry('d').copyWith(startDate: wednesday);
      final today = engine.calendarDay(monday);
      expect(engine.dueToday(entries: [daily], now: monday), isEmpty);
      expect(
        engine.isPlannedOn(daily, DateTime.utc(2025, 3, 11), today: today),
        isFalse,
      );
      expect(engine.isPlannedOn(daily, wednesday, today: today), isTrue);
      expect(engine.weeklySummary([daily], now: monday).single.doseCount, 5);
      expect(
        engine.dueToday(
          entries: [daily],
          now: DateTime.utc(2025, 3, 12, 8),
        ).single.due,
        [daily],
      );
    });

    test('every N days counts from the start date, not from today', () {
      final entry = scheduleEntry(
        'n',
        cadence: FertilizerCadence.everyNDays,
        intervalDays: 3,
        // A dose given before the (moved) start date does not shift it.
        lastAppliedAt: DateTime.utc(2025, 3, 8, 9),
      ).copyWith(startDate: wednesday);
      final today = engine.calendarDay(monday);
      final planned = [
        for (var day = 10; day <= 16; day++)
          if (engine.isPlannedOn(
            entry,
            DateTime.utc(2025, 3, day),
            today: today,
          ))
            day,
      ];
      expect(planned, [12, 15]);
      expect(engine.weeklySummary([entry], now: monday).single.doseCount, 2);
    });

    test('calendar shows planned doses only from the start date on', () {
      final everyTwo = scheduleEntry(
        'e',
        cadence: FertilizerCadence.everyNDays,
        intervalDays: 2,
      ).copyWith(startDate: wednesday);
      final paused = scheduleEntry('p', active: false);
      List<int> daysWithDose(DateTime Function(int day) dayOf) => [
        for (var day = 9; day <= 18; day++)
          if (engine
              .plannedOn([everyTwo, paused], dayOf(day), now: monday)
              .isNotEmpty)
            day,
      ];

      // TableCalendar passes UTC midnights; local dates must match too.
      expect(daysWithDose((day) => DateTime.utc(2025, 3, day)), [
        12,
        14,
        16,
        18,
      ]);
      expect(daysWithDose((day) => DateTime(2025, 3, day)), [12, 14, 16, 18]);
      expect(
        engine.plannedOn([everyTwo], wednesday, now: monday).single,
        everyTwo,
      );

      // Without a start date the plan begins today (Monday 10th).
      final legacy = scheduleEntry(
        'l',
        cadence: FertilizerCadence.everyNDays,
        intervalDays: 2,
      );
      expect(
        [
          for (var day = 9; day <= 14; day++)
            if (engine
                .plannedOn([legacy], DateTime.utc(2025, 3, day), now: monday)
                .isNotEmpty)
              day,
        ],
        [10, 12, 14],
      );
    });
  });
}
