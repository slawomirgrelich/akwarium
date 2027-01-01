import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../local_reminder_service.dart';
import '../models/tank_care_schedule.dart';
import '../models/tank_fertilizer_schedule.dart';
import 'care_schedule_engine.dart';
import 'tank_fertilizer_schedule_service.dart';

typedef CareTankRef = ({String id, String name});

abstract interface class CareReminderDataSource {
  Future<List<TankFertilizerScheduleEntry>> fertilizerEntries(String tankId);
  Future<DateTime?> lastWaterChange(String tankId);

  /// Water change instants near [now] that already make a day a water
  /// change day (logged changes, legacy maintenance tasks).
  Future<List<DateTime>> recentWaterChanges(String tankId, DateTime now);
}

/// Persists which notification ids this feature owns (id -> tank id), so
/// stale ones can be cancelled without touching other reminders.
abstract interface class CareReminderOwnershipStore {
  Future<Map<int, String>> read();
  Future<void> write(Map<int, String> owned);
}

class SharedPreferencesCareReminderOwnership
    implements CareReminderOwnershipStore {
  const SharedPreferencesCareReminderOwnership();

  static const key = 'care_reminder_ids_v1';

  @override
  Future<Map<int, String>> read() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final MapEntry(:key, :value) in decoded.entries)
          ?int.tryParse('$key'): '$value',
      };
    } on FormatException {
      return {};
    }
  }

  @override
  Future<void> write(Map<int, String> owned) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      key,
      jsonEncode({for (final e in owned.entries) '${e.key}': e.value}),
    );
  }
}

class CareReminderSyncReport {
  const CareReminderSyncReport({
    this.planned = 0,
    this.scheduled = 0,
    this.cancelled = 0,
  });

  final int planned;
  final int scheduled;
  final int cancelled;
}

/// Turns schedules into grouped local notifications and removes stale ones.
class CareReminderSync {
  CareReminderSync({
    required this._loadSchedule,
    required this._data,
    Future<NotificationScheduleResult> Function(ScheduledReminder reminder)?
    schedule,
    Future<void> Function(int id)? cancel,
    this._ownership =
        const SharedPreferencesCareReminderOwnership(),
    DateTime Function()? clock,
    this.horizonDays = 3,
  }) : _schedule = schedule ?? LocalReminderService.instance.schedule,
       _cancel = cancel ?? LocalReminderService.instance.cancel,
       _clock = clock ?? DateTime.now;

  final Future<TankCareSchedule> Function(String tankId) _loadSchedule;
  final CareReminderDataSource _data;
  final Future<NotificationScheduleResult> Function(ScheduledReminder) _schedule;
  final Future<void> Function(int id) _cancel;
  final CareReminderOwnershipStore _ownership;
  final DateTime Function() _clock;
  final int horizonDays;
  Future<CareReminderSyncReport>? _running;

  /// Runs one sync at a time; concurrent calls wait for the next run.
  Future<CareReminderSyncReport> sync({
    required List<CareTankRef> tanks,
    required bool isPro,
    required CareNotificationTexts texts,
    String? activeTankId,
  }) async {
    while (_running != null) {
      await _running!.catchError((_) => const CareReminderSyncReport());
    }
    final run = _sync(
      tanks: tanks,
      isPro: isPro,
      texts: texts,
      activeTankId: activeTankId,
    );
    _running = run;
    try {
      return await run;
    } finally {
      if (identical(_running, run)) _running = null;
    }
  }

  Future<CareReminderSyncReport> _sync({
    required List<CareTankRef> tanks,
    required bool isPro,
    required CareNotificationTexts texts,
    String? activeTankId,
  }) async {
    final now = _clock();
    final allowed = careReminderTankIds(
      tankIds: tanks.map((tank) => tank.id),
      isPro: isPro,
      activeTankId: activeTankId,
    );
    final snapshots = <CareTankSnapshot>[];
    final unavailableTanks = <String>{};
    for (final tank in tanks.where((tank) => allowed.contains(tank.id))) {
      try {
        final results = await Future.wait<Object?>([
          _loadSchedule(tank.id),
          _data.fertilizerEntries(tank.id),
          _data.lastWaterChange(tank.id),
          _data.recentWaterChanges(tank.id, now),
        ]);
        snapshots.add(
          CareTankSnapshot(
            tankId: tank.id,
            tankName: tank.name,
            schedule: results[0]! as TankCareSchedule,
            fertilizerEntries:
                results[1]! as List<TankFertilizerScheduleEntry>,
            lastWaterChange: results[2] as DateTime?,
            loggedWaterChanges: results[3]! as List<DateTime>,
          ),
        );
      } on Object catch (error) {
        // Offline or signed out: keep what is already scheduled for the tank.
        debugPrint('Care reminders: data for ${tank.id} unavailable: $error');
        unavailableTanks.add(tank.id);
      }
    }
    final planned = planCareNotifications(
      tanks: snapshots,
      now: now,
      allowedTankIds: allowed,
      texts: texts,
      horizonDays: horizonDays,
    );
    final tankOfPlanned = <int, String>{
      for (final item in planned) item.id: item.tankId,
    };

    Map<int, String> owned;
    try {
      owned = await _ownership.read();
    } on Object catch (error) {
      debugPrint('Care reminders: ownership store unavailable: $error');
      owned = {};
    }
    final kept = <int, String>{
      for (final MapEntry(:key, :value) in owned.entries)
        if (unavailableTanks.contains(value)) key: value,
    };
    var cancelled = 0;
    for (final id in owned.keys) {
      if (tankOfPlanned.containsKey(id) || kept.containsKey(id)) continue;
      await _cancel(id);
      cancelled++;
    }
    var scheduled = 0;
    for (final item in planned) {
      final result = await _schedule(
        ScheduledReminder(
          id: item.id,
          title: item.title,
          body: item.body,
          date: item.date,
          payload: item.payload,
        ),
      );
      if (result == NotificationScheduleResult.scheduled) scheduled++;
    }
    try {
      await _ownership.write({...kept, ...tankOfPlanned});
    } on Object catch (error) {
      debugPrint('Care reminders: could not persist ownership: $error');
    }
    return CareReminderSyncReport(
      planned: planned.length,
      scheduled: scheduled,
      cancelled: cancelled,
    );
  }
}

/// Production data source backed by Firestore with a local fallback for the
/// last water change (e.g. a change saved while offline).
class FirestoreCareReminderDataSource implements CareReminderDataSource {
  FirestoreCareReminderDataSource({
    required this.userId,
    TankFertilizerScheduleRepository? fertilizer,
    FirebaseFirestore? firestore,
    this.localLastWaterChange,
    this.timeout = const Duration(seconds: 6),
  }) : _fertilizer = fertilizer ?? FirestoreTankFertilizerScheduleRepository(),
       _firestore = firestore ?? FirebaseFirestore.instance;

  final String userId;
  final TankFertilizerScheduleRepository _fertilizer;
  final FirebaseFirestore _firestore;
  final DateTime? Function(String tankId)? localLastWaterChange;
  final Duration timeout;

  @override
  Future<List<TankFertilizerScheduleEntry>> fertilizerEntries(String tankId) =>
      _fertilizer.watch(tankId).first.timeout(timeout);

  @override
  Future<DateTime?> lastWaterChange(String tankId) async {
    final local = localLastWaterChange?.call(tankId);
    DateTime? remote;
    try {
      remote = await latestWaterChangeDate(
        _firestore
            .collection('users')
            .doc(userId)
            .collection('aquariums')
            .doc(tankId),
      ).timeout(timeout);
    } on Object catch (error) {
      if (local == null) rethrow;
      debugPrint('Care reminders: remote water change lookup failed: $error');
    }
    if (local == null) return remote;
    if (remote == null) return local;
    return local.isAfter(remote) ? local : remote;
  }

  @override
  Future<List<DateTime>> recentWaterChanges(String tankId, DateTime now) =>
      _fertilizer.waterChangeDates(tankId, now: now);
}

/// Debounced entry point used by screens after edits. The host widget that
/// knows the current user, tanks and plan attaches the real runner.
class CareReminderCoordinator {
  CareReminderCoordinator();

  static final instance = CareReminderCoordinator();

  /// Bumped on every [requestSync], even without a runner, for other
  /// consumers of care data such as the home screen widget.
  final revision = ValueNotifier<int>(0);

  Future<void> Function()? _runner;
  Timer? _debounce;

  bool get isAttached => _runner != null;

  void attach(Future<void> Function() runner) => _runner = runner;

  void detach(Future<void> Function() runner) {
    if (!identical(_runner, runner)) return;
    _runner = null;
    _debounce?.cancel();
    _debounce = null;
  }

  void requestSync({Duration delay = const Duration(milliseconds: 800)}) {
    revision.value++;
    final runner = _runner;
    if (runner == null) return;
    _debounce?.cancel();
    _debounce = Timer(delay, () {
      _debounce = null;
      unawaited(
        runner().catchError((Object error, StackTrace stackTrace) {
          debugPrint('Care reminders: sync failed: $error');
          debugPrintStack(stackTrace: stackTrace);
        }),
      );
    });
  }
}
