import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../models/admin_insights.dart';

const int kActivityMetaMaxVersionLength = 40;
const int kActivityMetaMaxPlatformLength = 20;
const int kActivityMaxTanksCount = 1000;

/// Activity fields written next to `lastActiveAt` (which stays a server
/// timestamp). Only changed values are returned, so repeated writes are cheap.
/// Older documents without `activeDaysCount` start from the distinct days of
/// `createdAt`, `lastActiveAt` and today.
Map<String, Object> buildUserActivityUpdate(
  Map<String, dynamic>? existing,
  DateTime now, {
  String? appVersion,
  String? platform,
  int? tanksCount,
}) {
  final data = existing ?? const <String, dynamic>{};
  final today = activityDayKey(now);
  final update = <String, Object>{};

  final lastDay = data['lastActiveDay'];
  final storedCount = data['activeDaysCount'];
  if (storedCount is num && storedCount >= 0) {
    if (lastDay != today) update['activeDaysCount'] = storedCount.toInt() + 1;
  } else {
    update['activeDaysCount'] = <String>{
      today,
      for (final key in const ['createdAt', 'lastActiveAt'])
        if (_activityDate(data[key]) case final date?) activityDayKey(date),
    }.length;
  }
  if (lastDay != today) update['lastActiveDay'] = today;

  final version = _clip(appVersion, kActivityMetaMaxVersionLength);
  if (version.isNotEmpty && data['appVersion'] != version) {
    update['appVersion'] = version;
  }
  final platformName = _clip(platform, kActivityMetaMaxPlatformLength);
  if (platformName.isNotEmpty && data['platform'] != platformName) {
    update['platform'] = platformName;
  }
  if (tanksCount != null &&
      tanksCount >= 0 &&
      tanksCount <= kActivityMaxTanksCount &&
      data['tanksCount'] != tanksCount) {
    update['tanksCount'] = tanksCount;
  }
  return update;
}

DateTime? _activityDate(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}

String _clip(String? value, int maxLength) {
  final trimmed = value?.trim() ?? '';
  return trimmed.length <= maxLength
      ? trimmed
      : trimmed.substring(0, maxLength);
}

class UserActivityService with WidgetsBindingObserver {
  UserActivityService._();

  static final UserActivityService instance = UserActivityService._();

  bool _initialized = false;
  bool _isActive = true;
  DateTime? _lastWrite;
  String? _appVersion;
  StreamSubscription<User?>? _authSubscription;
  Timer? _timer;

  void initialize() {
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        unawaited(recordActivity(force: true));
      }
    });
    _timer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => unawaited(recordActivity()),
    );
    unawaited(recordActivity(force: true));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isActive = state == AppLifecycleState.resumed;
    if (_isActive) {
      unawaited(recordActivity(force: true));
    }
  }

  Future<void> recordActivity({bool force = false}) async {
    if (!_isActive) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final now = DateTime.now();
    if (!force &&
        _lastWrite != null &&
        now.difference(_lastWrite!) < const Duration(minutes: 5)) {
      return;
    }
    try {
      final firestore = FirebaseFirestore.instance;
      final reference = firestore.collection('users').doc(user.uid);
      final appVersion = await _loadAppVersion();
      final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
      final tanksCount = force ? await _countTanks(reference) : null;
      await firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(reference);
        if (!snapshot.exists) {
          transaction.set(reference, {
            'uid': user.uid,
            if (user.email != null) 'email': user.email,
            'isPro': false,
            'successfulReferralsCount': 0,
            'subscriptionStatus': 'free',
            'hasUsedTrial': false,
            'has_used_trial_v1': false,
            'createdAt': FieldValue.serverTimestamp(),
            'lastActiveAt': FieldValue.serverTimestamp(),
            ...buildUserActivityUpdate(
              null,
              now,
              appVersion: appVersion,
              platform: platform,
              tanksCount: tanksCount,
            ),
          });
          return;
        }
        transaction.update(reference, {
          'lastActiveAt': FieldValue.serverTimestamp(),
          ...buildUserActivityUpdate(
            snapshot.data(),
            now,
            appVersion: appVersion,
            platform: platform,
            tanksCount: tanksCount,
          ),
        });
      });
      _lastWrite = now;
    } on Object catch (error, stackTrace) {
      debugPrint('Last activity update failed: $error\n$stackTrace');
    }
  }

  Future<String?> _loadAppVersion() async {
    if (_appVersion != null) return _appVersion;
    try {
      final info = await PackageInfo.fromPlatform();
      _appVersion = info.buildNumber.isEmpty
          ? info.version
          : '${info.version}+${info.buildNumber}';
    } on Object catch (_) {
      return null;
    }
    return _appVersion;
  }

  Future<int?> _countTanks(DocumentReference<Map<String, dynamic>> user) async {
    try {
      final result = await user.collection('aquariums').count().get();
      return result.count;
    } on Object catch (_) {
      return null;
    }
  }

  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    await _authSubscription?.cancel();
  }
}
