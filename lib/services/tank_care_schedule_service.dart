import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/tank_care_schedule.dart';
import '../utils/firebase_runtime.dart';
import 'firestore_sync_status.dart';
import 'tank_fertilizer_schedule_service.dart' show ScheduleWriteResult;

abstract interface class TankCareScheduleCache {
  Future<Map<String, dynamic>?> read(String tankId);
  Future<void> write(String tankId, Map<String, dynamic> json);
}

abstract interface class TankCareScheduleRemote {
  Future<Map<String, dynamic>?> read(String tankId);
  Future<void> write(String tankId, Map<String, dynamic> data);
}

class SharedPreferencesCareScheduleCache implements TankCareScheduleCache {
  const SharedPreferencesCareScheduleCache();

  static String key(String tankId) => 'tank_care_schedule_v1:$tankId';

  @override
  Future<Map<String, dynamic>?> read(String tankId) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(key(tankId));
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
  }

  @override
  Future<void> write(String tankId, Map<String, dynamic> json) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(key(tankId), jsonEncode(json));
  }
}

/// `users/{uid}/aquariums/{tankId}/settings/care_schedule`.
class FirestoreCareScheduleRemote implements TankCareScheduleRemote {
  FirestoreCareScheduleRemote({required this.userId, FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final String userId;
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String tankId) => _firestore
      .collection('users')
      .doc(userId)
      .collection('aquariums')
      .doc(tankId)
      .collection(TankCareSchedule.settingsCollection)
      .doc(TankCareSchedule.documentId);

  @override
  Future<Map<String, dynamic>?> read(String tankId) async =>
      (await _doc(tankId).get()).data();

  @override
  Future<void> write(String tankId, Map<String, dynamic> data) =>
      _doc(tankId).set(data);
}

/// Offline-first store of [TankCareSchedule]s. Reads return the local copy
/// immediately and refresh from Firestore when signed in; the newer
/// `updatedAt` wins. Writes go to the local cache first and are queued by
/// Firestore when offline.
class TankCareScheduleStore extends ChangeNotifier {
  TankCareScheduleStore({
    this._cache = const SharedPreferencesCareScheduleCache(),
    TankCareScheduleRemote? Function()? remote,
    this.syncTimeout = const Duration(seconds: 4),
    DateTime Function()? clock,
  }) : _remote = remote ?? _defaultRemote,
       _clock = clock ?? DateTime.now;

  static final instance = TankCareScheduleStore();

  final TankCareScheduleCache _cache;
  final TankCareScheduleRemote? Function() _remote;
  final DateTime Function() _clock;
  final Duration syncTimeout;
  final _schedules = <String, TankCareSchedule>{};
  final _loading = <String, Future<TankCareSchedule>>{};

  static TankCareScheduleRemote? _defaultRemote() {
    final userId = safeFirebaseCurrentUser('careSchedule')?.uid;
    return userId == null ? null : FirestoreCareScheduleRemote(userId: userId);
  }

  /// Whether a schedule for [tankId] has been resolved in this session.
  bool isLoaded(String tankId) => _schedules.containsKey(tankId);

  /// Cached schedule or defaults; triggers a background load when unknown.
  TankCareSchedule peek(String tankId) {
    final cached = _schedules[tankId];
    if (cached != null) return cached;
    if (tankId.isNotEmpty) unawaited(load(tankId));
    return TankCareSchedule(tankId: tankId);
  }

  Future<TankCareSchedule> load(String tankId, {bool refresh = false}) {
    if (!refresh && _schedules.containsKey(tankId)) {
      return Future.value(_schedules[tankId]);
    }
    // Block body: returning the removed future would make whenComplete
    // wait for itself.
    return _loading[tankId] ??= _load(tankId).whenComplete(() {
      _loading.remove(tankId);
    });
  }

  Future<TankCareSchedule> _load(String tankId) async {
    var schedule = _schedules[tankId] ?? TankCareSchedule(tankId: tankId);
    try {
      final cached = await _cache.read(tankId);
      if (cached != null) {
        schedule = _newer(
          schedule,
          TankCareSchedule.fromMap(cached, tankIdFallback: tankId),
        );
      }
    } on Object catch (error) {
      debugPrint('Care schedule: local cache unavailable: $error');
    }
    try {
      final remote = _remote();
      final data = await remote?.read(tankId).timeout(syncTimeout);
      if (data != null) {
        final fromRemote = TankCareSchedule.fromMap(
          data,
          tankIdFallback: tankId,
        );
        final merged = _newer(schedule, fromRemote);
        if (identical(merged, fromRemote)) {
          unawaited(_writeCache(fromRemote));
        }
        schedule = merged;
      }
    } on Object catch (error) {
      debugPrint('Care schedule: remote read failed, using local: $error');
    }
    final current = _schedules[tankId];
    if (current != null) schedule = _newer(current, schedule);
    if (current != schedule) {
      _schedules[tankId] = schedule;
      notifyListeners();
    }
    return schedule;
  }

  TankCareSchedule _newer(TankCareSchedule current, TankCareSchedule other) {
    final currentAt = current.updatedAt;
    final otherAt = other.updatedAt;
    if (otherAt == null) return current;
    if (currentAt == null || otherAt.isAfter(currentAt)) return other;
    return current;
  }

  Future<void> _writeCache(TankCareSchedule schedule) async {
    try {
      await _cache.write(schedule.tankId, schedule.toJson());
    } on Object catch (error) {
      debugPrint('Care schedule: local cache write failed: $error');
    }
  }

  Future<ScheduleWriteResult<TankCareSchedule>> save(
    TankCareSchedule schedule,
  ) async {
    if (schedule.tankId.trim().isEmpty || schedule.tankId.contains('/')) {
      throw ArgumentError.value(schedule.tankId, 'tankId');
    }
    final saved = schedule.copyWith(updatedAt: _clock());
    _schedules[saved.tankId] = saved;
    notifyListeners();
    await _writeCache(saved);
    final remote = _remote();
    if (remote == null) return ScheduleWriteResult(saved, synced: false);
    final write = remote.write(saved.tankId, saved.toMap());
    try {
      await write.timeout(syncTimeout);
      await FirestoreSyncStatus.recordSuccessfulSync();
      return ScheduleWriteResult(saved, synced: true);
    } on TimeoutException {
      unawaited(
        write.then(
          (_) => FirestoreSyncStatus.recordSuccessfulSync(),
          onError: (Object error) =>
              debugPrint('Care schedule: queued write failed: $error'),
        ),
      );
      return ScheduleWriteResult(saved, synced: false);
    } on Object catch (error) {
      // Kept locally; the next save or refresh retries the upload.
      debugPrint('Care schedule: remote write failed: $error');
      return ScheduleWriteResult(saved, synced: false);
    }
  }

  @visibleForTesting
  void debugReset() {
    _schedules.clear();
    _loading.clear();
  }
}
