import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

typedef CrashSink =
    Future<void> Function(
      Object error,
      StackTrace? stack, {
      required bool fatal,
      String? reason,
    });

/// Forwards errors to Firebase Crashlytics in release builds. Errors raised
/// before Firebase is ready are kept and sent once [start] succeeds.
class CrashReporting {
  CrashReporting();

  static final instance = CrashReporting();
  static const maxPending = 10;

  CrashSink? _sink;
  final _pending = <(Object, StackTrace?, bool, String?)>[];

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  /// Call after `Firebase.initializeApp`. Never throws.
  Future<void> start() async {
    if (!isSupported) return;
    try {
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.setCrashlyticsCollectionEnabled(kReleaseMode);
      if (!kReleaseMode) return;
      attach(
        (error, stack, {required fatal, reason}) => crashlytics.recordError(
          error,
          stack,
          fatal: fatal,
          reason: reason,
          printDetails: false,
        ),
      );
    } on Object catch (error) {
      debugPrint('Crashlytics initialization failed: $error');
    }
  }

  void attach(CrashSink sink) {
    _sink = sink;
    final pending = [..._pending];
    _pending.clear();
    for (final (error, stack, fatal, reason) in pending) {
      record(error, stack, fatal: fatal, reason: reason);
    }
  }

  void record(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  }) {
    final sink = _sink;
    if (sink == null) {
      if (_pending.length < maxPending) {
        _pending.add((error, stack, fatal, reason));
      }
      return;
    }
    // Reporting must never raise a new error from the error handlers.
    unawaited(
      Future.sync(
        () => sink(error, stack, fatal: fatal, reason: reason),
      ).catchError((Object failure) {
        debugPrint('Crash report failed: ${failure.runtimeType}');
      }),
    );
  }

  /// `FlutterError.onError` hook; framework errors do not kill the process.
  void recordFlutterError(FlutterErrorDetails details) {
    if (details.silent) return;
    record(
      details.exception,
      details.stack,
      reason: details.context?.toDescription(),
    );
  }

  /// `PlatformDispatcher.instance.onError` hook for uncaught async errors.
  bool recordUncaughtError(Object error, StackTrace stack) {
    debugPrint('[UNCAUGHT] $error\n$stack');
    record(error, stack, fatal: true);
    return true;
  }
}
