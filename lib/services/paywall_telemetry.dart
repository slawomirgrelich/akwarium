import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/paywall_telemetry_models.dart';

typedef PaywallTelemetryWriter =
    Future<void> Function(PaywallSource source, PaywallEvent event, DateTime at);

/// Fire-and-forget paywall counters. Recording never throws, never awaits the
/// network on the caller side and never blocks the UI or a purchase. Offline
/// writes are queued by Firestore persistence; any other failure is dropped.
class PaywallTelemetry {
  PaywallTelemetry({
    PaywallTelemetryWriter? writer,
    DateTime Function()? clock,
    PaywallEventDebouncer? debouncer,
    this.trackUserSummary = true,
  }) : _clock = clock ?? DateTime.now,
       _debouncer = debouncer ?? PaywallEventDebouncer() {
    _writer = writer ?? _writeToFirestore;
  }

  /// Shared instance; tests may replace it.
  static PaywallTelemetry instance = PaywallTelemetry();

  /// Also update `users/{uid}.paywallStats` (lightweight per-user summary).
  final bool trackUserSummary;
  final DateTime Function() _clock;
  final PaywallEventDebouncer _debouncer;
  late final PaywallTelemetryWriter _writer;

  void recordView(PaywallSource source) =>
      unawaited(record(source, PaywallEvent.view));

  void recordClick(PaywallSource source) =>
      unawaited(record(source, PaywallEvent.click));

  /// Returns false when the event was debounced or could not be written.
  Future<bool> record(PaywallSource source, PaywallEvent event) async {
    final now = _clock();
    if (!_debouncer.shouldRecord(source, event, now)) return false;
    try {
      await _writer(source, event, now);
      return true;
    } on Object catch (error) {
      debugPrint('Paywall telemetry skipped: ${error.runtimeType}');
      return false;
    }
  }

  Future<void> _writeToFirestore(
    PaywallSource source,
    PaywallEvent event,
    DateTime at,
  ) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    // Rules accept counters only from signed-in users.
    if (userId == null) return;
    final firestore = FirebaseFirestore.instance;
    final increment = FieldValue.increment(1);
    final serverNow = FieldValue.serverTimestamp();
    final day = paywallDayKey(at);
    final writes = <Future<void>>[
      firestore
          .collection(kPaywallDailyCollection)
          .doc(day)
          .set(
            buildPaywallDailyPayload(
              source: source,
              event: event,
              dayKey: day,
              increment: increment,
              serverNow: serverNow,
            ),
            SetOptions(merge: true),
          ),
      if (trackUserSummary)
        firestore
            .collection('users')
            .doc(userId)
            .set(
              buildPaywallUserPayload(
                source: source,
                event: event,
                increment: increment,
                serverNow: serverNow,
              ),
              SetOptions(merge: true),
            ),
    ];
    // Independent writes: a rejected user summary must not drop the aggregate.
    final results = await Future.wait(
      writes.map(
        (write) => write.then<Object?>((_) => null, onError: (Object e) => e),
      ),
    );
    final failure = results.whereType<Object>().firstOrNull;
    if (failure != null) throw failure;
  }
}
