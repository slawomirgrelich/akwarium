import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// Bridge to the Android provider and the iOS WidgetKit extension.
class FertilizerWidgetService {
  FertilizerWidgetService({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static final instance = FertilizerWidgetService();

  static const androidProvider =
      'com.slawek.grelich.akwarium.FertilizerWidgetProvider';
  static const dataKey = 'fertilizer_widget';
  static const iosGroup = 'group.com.slawek.grelich.akwarium';
  static const iosKind = 'FertilizerWidget';
  static const _rolloverDays = 14;

  final DateTime Function() _clock;
  Future<void> _queue = Future.value();
  String? _lastPublished;
  StreamSubscription<User?>? _authSubscription;
  bool _initialLaunchRead = false;

  bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;
  bool get isSupported =>
      !kIsWeb && (_isIOS || defaultTargetPlatform == TargetPlatform.android);

  Future<void> _write(String? json) async {
    await HomeWidget.saveWidgetData<String>(
      dataKey,
      json,
      appGroupId: _isIOS ? iosGroup : null,
      deleteFile: false,
    );
    await HomeWidget.updateWidget(
      qualifiedAndroidName: androidProvider,
      iOSName: iosKind,
    );
  }

  /// Removes tank data from the home screen once nobody is signed in
  /// (sign-out, account deletion).
  Future<void> clearWhenSignedOut(Stream<User?> authStateChanges) async {
    if (!isSupported) return;
    await _authSubscription?.cancel();
    _authSubscription = authStateChanges.listen((user) {
      if (user == null) unawaited(clear());
    });
  }

  Future<void> publish(Map<String, Object?> snapshot) => _enqueue(() async {
    final json = jsonEncode(snapshot);
    final now = _clock();
    // The day is part of the key so the midnight alarms are re-armed daily.
    final key = '${now.year}-${now.month}-${now.day}|$json';
    if (key == _lastPublished) return;
    await _write(json);
    if (!_isIOS) {
      await HomeWidget.scheduleWidgetUpdates([
        for (var day = 1; day <= _rolloverDays; day++)
          DateTime(now.year, now.month, now.day + day, 0, 0, 10),
      ], qualifiedAndroidName: androidProvider);
    }
    _lastPublished = key;
  });

  Future<void> clear() => _enqueue(() async {
    _lastPublished = null;
    await _write(null);
    if (_isIOS) return;
    await HomeWidget.cancelScheduledWidgetUpdates(
      qualifiedAndroidName: androidProvider,
    );
  });

  /// URI of the widget tap that started the app; delivered only once.
  Future<Uri?> takeInitialLaunch() async {
    if (!isSupported || _initialLaunchRead) return null;
    _initialLaunchRead = true;
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } on Object catch (error) {
      debugPrint('Fertilizer widget: launch details unavailable: $error');
      return null;
    }
  }

  /// Widget taps while the app is already running.
  Stream<Uri?> get clicks =>
      isSupported ? HomeWidget.widgetClicked : const Stream.empty();

  /// Keeps platform writes ordered, so a late publish cannot undo a clear.
  Future<void> _enqueue(Future<void> Function() action) {
    if (!isSupported) return Future.value();
    return _queue = _queue.then((_) async {
      try {
        await action();
      } on Object catch (error) {
        debugPrint('Fertilizer widget: update failed: $error');
      }
    });
  }
}
