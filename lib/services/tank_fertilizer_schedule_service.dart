import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/journal_preparation.dart';
import '../models/tank_care_schedule.dart';
import '../models/tank_fertilizer_schedule.dart';
import 'aquarium_journal_service.dart';
import 'care_schedule_engine.dart';
import 'fertilizer_schedule_engine.dart';
import 'firestore_sync_status.dart';

const fertilizerScheduleCollection = 'fertilizer_schedule';
const fertilizerScheduleJournalTag = 'harmonogram';

/// Newest `water_changes` document date; tolerates Timestamp and ISO dates.
Future<DateTime?> latestWaterChangeDate(
  DocumentReference<Map<String, dynamic>> tank,
) async {
  final snapshot = await tank
      .collection('water_changes')
      .orderBy('date', descending: true)
      .limit(1)
      .get();
  if (snapshot.docs.isEmpty) return null;
  final value = snapshot.docs.first.data()['date'];
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.tryParse(value);
  return null;
}

class TankFertilizerScheduleException implements Exception {
  const TankFertilizerScheduleException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Outcome of a write. `synced == false` means Firestore accepted the write
/// into its offline cache and will upload it once the device is online.
class ScheduleWriteResult<T> {
  const ScheduleWriteResult(this.value, {required this.synced});
  final T value;
  final bool synced;
}

abstract interface class TankFertilizerScheduleRepository {
  Stream<List<TankFertilizerScheduleEntry>> watch(String tankId);

  /// Instants that make a calendar day a "water change day" for [tankId]:
  /// logged water changes and planned water change tasks.
  Future<List<DateTime>> waterChangeDates(String tankId, {required DateTime now});

  Future<ScheduleWriteResult<TankFertilizerScheduleEntry>> save(
    TankFertilizerScheduleEntry entry,
  );

  Future<ScheduleWriteResult<void>> delete(TankFertilizerScheduleEntry entry);

  Future<ScheduleWriteResult<JournalEntryModel>> recordApplication({
    required String tankId,
    required List<TankFertilizerScheduleEntry> entries,
    required DateTime appliedAt,
    required String title,
  });

  Future<ScheduleWriteResult<int>> copySchedule({
    required String fromTankId,
    required String toTankId,
  });
}

/// Deterministic per tank + day + set of rules, so retrying "Zapisz podanie"
/// overwrites the same journal document instead of creating a duplicate.
String fertilizingJournalEntryId(
  String tankId,
  DateTime calendarDay,
  Iterable<String> entryIds,
) {
  final ids = entryIds.toList()..sort();
  var hash = 0x811c9dc5;
  for (final unit in '$tankId|${ids.join(',')}'.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  final day =
      '${calendarDay.year.toString().padLeft(4, '0')}'
      '${calendarDay.month.toString().padLeft(2, '0')}'
      '${calendarDay.day.toString().padLeft(2, '0')}';
  return 'fertilizing_schedule_${day}_${hash.toRadixString(16).padLeft(8, '0')}';
}

/// Builds a journal entry using the existing `journal` document schema
/// (`entryType: fertilizing`, legacy single-preparation fields and
/// `preparations`), so older app versions read it as a regular entry.
JournalEntryModel buildFertilizingJournalEntry({
  required String tankId,
  required List<TankFertilizerScheduleEntry> entries,
  required DateTime appliedAt,
  required String title,
  required DateTime calendarDay,
}) {
  final sorted = [...entries]..sort(FertilizerScheduleEngine.compareEntries);
  final preparations = [
    for (final entry in sorted)
      JournalPreparation(
        name: entry.displayName,
        dose: entry.dose,
        unit: entry.unit,
      ),
  ];
  final single = preparations.length == 1 ? preparations.single : null;
  return JournalEntryModel(
    id: fertilizingJournalEntryId(
      tankId,
      calendarDay,
      sorted.map((entry) => entry.id),
    ),
    aquariumId: tankId,
    timestamp: appliedAt,
    entryType: JournalEntryType.fertilizing,
    title: title,
    notes: preparations
        .map((item) => '${item.name}: ${_formatDose(item.dose!)} ${item.unit}')
        .join('\n'),
    tags: const [fertilizerScheduleJournalTag],
    fertilizerName: single?.name,
    fertilizerDose: single?.dose,
    fertilizerUnit: single?.unit,
    preparations: preparations,
  );
}

String _formatDose(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');

/// Returns copies of [source] rules that are missing in [target]; rules for a
/// fertilizer that the target tank already has are not duplicated.
List<TankFertilizerScheduleEntry> planScheduleCopy({
  required Iterable<TankFertilizerScheduleEntry> source,
  required Iterable<TankFertilizerScheduleEntry> target,
  required String toTankId,
  required String Function() newId,
  required DateTime now,
}) {
  String key(TankFertilizerScheduleEntry entry) => entry.fertilizerId.isNotEmpty
      ? 'id:${entry.fertilizerId}'
      : 'name:${entry.fertilizerNameSnapshot.toLowerCase()}';
  final existing = target.map(key).toSet();
  var nextOrder = target.fold<int>(
    -1,
    (maxOrder, entry) => entry.sortOrder > maxOrder ? entry.sortOrder : maxOrder,
  );
  final result = <TankFertilizerScheduleEntry>[];
  for (final entry in FertilizerScheduleEngine.deduplicate(source)) {
    if (!entry.hasValidDose || !existing.add(key(entry))) continue;
    result.add(
      entry.copyWith(
        id: newId(),
        tankId: toTankId,
        sortOrder: ++nextOrder,
        clearLastAppliedAt: true,
        updatedAt: now,
      ),
    );
  }
  return result;
}

class FirestoreTankFertilizerScheduleRepository
    implements TankFertilizerScheduleRepository {
  FirestoreTankFertilizerScheduleRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    FertilizerScheduleEngine engine = const FertilizerScheduleEngine(),
    this.syncTimeout = const Duration(seconds: 4),
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance,
       _engine = engine;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FertilizerScheduleEngine _engine;
  final Duration syncTimeout;

  DocumentReference<Map<String, dynamic>> _tank(String tankId) {
    final userId = _auth.currentUser?.uid;
    if (userId == null || userId.isEmpty) {
      throw const TankFertilizerScheduleException(
        'Zaloguj się, aby korzystać z harmonogramu nawożenia.',
      );
    }
    _requireId(tankId);
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('aquariums')
        .doc(tankId);
  }

  CollectionReference<Map<String, dynamic>> _schedule(String tankId) =>
      _tank(tankId).collection(fertilizerScheduleCollection);

  @override
  Stream<List<TankFertilizerScheduleEntry>> watch(String tankId) {
    try {
      return _schedule(tankId).snapshots().map((snapshot) {
        final entries = snapshot.docs
            .map(
              (doc) => TankFertilizerScheduleEntry.fromFirestore(
                doc,
                tankIdFallback: tankId,
              ),
            )
            .toList()
          ..sort(FertilizerScheduleEngine.compareEntries);
        return entries;
      }).handleError((Object error) {
        throw TankFertilizerScheduleException(_message(error));
      });
    } on Object catch (error) {
      return Stream.error(TankFertilizerScheduleException(_message(error)));
    }
  }

  @override
  Future<List<DateTime>> waterChangeDates(
    String tankId, {
    required DateTime now,
  }) async {
    try {
      final tank = _tank(tankId);
      final since = now.subtract(const Duration(days: 2));
      final until = now.add(const Duration(days: 2));
      final results = await Future.wait([
        tank
            .collection('journal')
            .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
            .get(),
        tank.collection('maintenance_tasks').get(),
        tank.collection('reminders').get(),
      ]);
      final dates = <DateTime>[];
      for (final doc in results[0].docs) {
        final data = doc.data();
        if (data['entryType'] == JournalEntryType.waterChange.name &&
            data['timestamp'] is Timestamp) {
          dates.add((data['timestamp'] as Timestamp).toDate());
        }
      }
      for (final doc in [...results[1].docs, ...results[2].docs]) {
        final data = doc.data();
        final due = data['nextDueDate'];
        if (data['taskType'] == 'waterChange' &&
            data['isEnabled'] != false &&
            data['isCompleted'] != true &&
            due is Timestamp &&
            due.toDate().isAfter(since) &&
            due.toDate().isBefore(until)) {
          dates.add(due.toDate());
        }
      }
      dates.addAll(await _plannedWaterChangeDays(tank, now));
      return dates;
    } on Object catch (error) {
      // The skip rule is an optimisation; schedules still work without it.
      debugPrint('Fertilizer schedule: water change lookup failed: $error');
      return const [];
    }
  }

  /// Days planned by the user-defined care schedule (if any) near [now].
  Future<List<DateTime>> _plannedWaterChangeDays(
    DocumentReference<Map<String, dynamic>> tank,
    DateTime now,
  ) async {
    try {
      final document = await tank
          .collection(TankCareSchedule.settingsCollection)
          .doc(TankCareSchedule.documentId)
          .get();
      final data = document.data();
      if (data == null) return const [];
      final schedule = TankCareSchedule.fromMap(data, tankIdFallback: tank.id);
      if (!schedule.hasActiveWaterChangePlan) return const [];
      final lastChange = await latestWaterChangeDate(tank);
      return plannedWaterChangeDays(
        schedule,
        lastChange: lastChange,
        now: now,
        horizonDays: 3,
      );
    } on Object catch (error) {
      debugPrint('Fertilizer schedule: care plan lookup failed: $error');
      return const [];
    }
  }

  @override
  Future<ScheduleWriteResult<TankFertilizerScheduleEntry>> save(
    TankFertilizerScheduleEntry entry,
  ) async {
    try {
      final collection = _schedule(entry.tankId);
      final reference = entry.id.isEmpty
          ? collection.doc()
          : collection.doc(entry.id);
      final saved = entry.copyWith(id: reference.id, updatedAt: DateTime.now());
      final synced = await _commit(reference.set(saved.toMap()));
      return ScheduleWriteResult(saved, synced: synced);
    } on Object catch (error) {
      throw TankFertilizerScheduleException(_message(error));
    }
  }

  @override
  Future<ScheduleWriteResult<void>> delete(
    TankFertilizerScheduleEntry entry,
  ) async {
    try {
      _requireId(entry.id);
      final synced = await _commit(
        _schedule(entry.tankId).doc(entry.id).delete(),
      );
      return ScheduleWriteResult(null, synced: synced);
    } on Object catch (error) {
      throw TankFertilizerScheduleException(_message(error));
    }
  }

  @override
  Future<ScheduleWriteResult<JournalEntryModel>> recordApplication({
    required String tankId,
    required List<TankFertilizerScheduleEntry> entries,
    required DateTime appliedAt,
    required String title,
  }) async {
    if (entries.isEmpty) {
      throw const TankFertilizerScheduleException('Brak dawek do zapisania.');
    }
    try {
      final journal = buildFertilizingJournalEntry(
        tankId: tankId,
        entries: entries,
        appliedAt: appliedAt,
        title: title,
        calendarDay: _engine.calendarDay(appliedAt),
      );
      final tank = _tank(tankId);
      final batch = _firestore.batch();
      batch.set(
        tank.collection('journal').doc(journal.id),
        journal.toMap(),
      );
      final stamp = Timestamp.fromDate(appliedAt);
      for (final entry in entries) {
        _requireId(entry.id);
        batch.set(
          tank.collection(fertilizerScheduleCollection).doc(entry.id),
          {'lastAppliedAt': stamp, 'updatedAt': Timestamp.now()},
          SetOptions(merge: true),
        );
      }
      final synced = await _commit(batch.commit());
      return ScheduleWriteResult(journal, synced: synced);
    } on Object catch (error) {
      throw TankFertilizerScheduleException(_message(error));
    }
  }

  @override
  Future<ScheduleWriteResult<int>> copySchedule({
    required String fromTankId,
    required String toTankId,
  }) async {
    if (fromTankId == toTankId) {
      return const ScheduleWriteResult(0, synced: true);
    }
    try {
      final source = _schedule(fromTankId);
      final target = _schedule(toTankId);
      final snapshots = await Future.wait([source.get(), target.get()]);
      List<TankFertilizerScheduleEntry> parse(
        QuerySnapshot<Map<String, dynamic>> snapshot,
        String tankId,
      ) => snapshot.docs
          .map(
            (doc) => TankFertilizerScheduleEntry.fromFirestore(
              doc,
              tankIdFallback: tankId,
            ),
          )
          .toList();
      final copies = planScheduleCopy(
        source: parse(snapshots[0], fromTankId),
        target: parse(snapshots[1], toTankId),
        toTankId: toTankId,
        newId: () => target.doc().id,
        now: DateTime.now(),
      );
      if (copies.isEmpty) return const ScheduleWriteResult(0, synced: true);
      final batch = _firestore.batch();
      for (final copy in copies) {
        batch.set(target.doc(copy.id), copy.toMap());
      }
      final synced = await _commit(batch.commit());
      return ScheduleWriteResult(copies.length, synced: synced);
    } on Object catch (error) {
      throw TankFertilizerScheduleException(_message(error));
    }
  }

  /// Firestore applies writes to its local cache immediately and only
  /// completes the future after the server acknowledges them. Offline, that
  /// never happens, so the UI stops waiting after [syncTimeout] while the
  /// write stays queued.
  Future<bool> _commit(Future<void> write) async {
    var timedOut = false;
    try {
      await write.timeout(syncTimeout);
    } on TimeoutException {
      timedOut = true;
      unawaited(
        write.then(
          (_) => FirestoreSyncStatus.recordSuccessfulSync(),
          onError: (Object error) =>
              debugPrint('Fertilizer schedule: queued write failed: $error'),
        ),
      );
    }
    if (!timedOut) await FirestoreSyncStatus.recordSuccessfulSync();
    return !timedOut;
  }

  void _requireId(String id) {
    if (id.trim().isEmpty || id.contains('/')) {
      throw const TankFertilizerScheduleException(
        'Nieprawidłowy identyfikator dokumentu.',
      );
    }
  }

  String _message(Object error) {
    if (error is TankFertilizerScheduleException) return error.message;
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Brak uprawnień do harmonogramu nawożenia.';
        case 'unavailable':
          return 'Baza danych jest chwilowo niedostępna.';
      }
    }
    return 'Nie udało się zapisać harmonogramu nawożenia.';
  }
}
