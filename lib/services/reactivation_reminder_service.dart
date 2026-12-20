import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../local_reminder_service.dart';
import '../models/reactivation_models.dart';
import '../models/review_prompt_models.dart';
import '../utils/reminder_notifications.dart';
import 'notification_deep_link.dart';
import 'review_prompt_service.dart';

/// Localized texts; built by the UI so the service stays l10n-free.
class ReactivationTexts {
  const ReactivationTexts({
    required this.title,
    required this.bodyWithWaterChange,
    required this.bodyGeneric,
  });

  final String Function(String tankName) title;
  final String Function(int daysSinceWaterChange) bodyWithWaterChange;
  final String bodyGeneric;
}

typedef PendingReactivation = ({int id, DateTime fireAt});

int reactivationNotificationId(int attempt) =>
    stableNotificationId('reactivation', 'attempt-$attempt');

/// Local reactivation reminder: cancelled whenever the app is opened and
/// planned again when the user leaves it.
class ReactivationReminderService {
  ReactivationReminderService({
    this.preferences,
    DateTime Function()? now,
    Future<NotificationScheduleResult> Function(ScheduledReminder reminder)?
    schedule,
    Future<void> Function(int id)? cancel,
    Set<ReactivationBlocker> Function()? sessionBlockers,
  }) : _now = now ?? DateTime.now,
       _schedule =
           schedule ??
           ((reminder) => LocalReminderService.instance.schedule(
             reminder,
             // Own switch and own bookkeeping; not part of task reconcile.
             ignoreReminderPreference: true,
           )),
       _cancel = cancel ?? LocalReminderService.instance.cancel,
       _sessionBlockers = sessionBlockers ?? _reviewSessionBlockers;

  static ReactivationReminderService instance = ReactivationReminderService();

  static const enabledKey = 'notifications_reactivation_enabled';
  static const lastOpenKey = 'reactivation_last_open_at';
  static const lastSentKey = 'reactivation_last_sent_at';
  static const pendingKey = 'reactivation_pending_v1';
  static const ignoredKey = 'reactivation_ignored_streak';

  final SharedPreferences? preferences;
  final DateTime Function() _now;
  final Future<NotificationScheduleResult> Function(ScheduledReminder)
  _schedule;
  final Future<void> Function(int id) _cancel;
  final Set<ReactivationBlocker> Function() _sessionBlockers;
  Future<void> _queue = Future.value();

  Future<bool> isEnabled() async {
    try {
      return (await _prefs()).getBool(enabledKey) ?? true;
    } on Object {
      return true;
    }
  }

  /// Settings switch; turning it off cancels anything already planned.
  Future<void> setEnabled(bool enabled) => _serial(() async {
    final prefs = await _prefs();
    await prefs.setBool(enabledKey, enabled);
    if (!enabled) await _cancelPending(prefs);
  });

  Future<DateTime?> lastSentAt() async {
    try {
      return _date((await _prefs()).getInt(lastSentKey));
    } on Object {
      return null;
    }
  }

  /// Reminders delivered without the app being opened since.
  Future<int> ignoredStreak() async {
    try {
      return (await _prefs()).getInt(ignoredKey) ?? 0;
    } on Object {
      return 0;
    }
  }

  Future<List<PendingReactivation>> pending() async {
    try {
      return _readPending(await _prefs());
    } on Object {
      return const [];
    }
  }

  /// App opened or resumed: resets the ignored streak and removes pending
  /// reminders (no duplicates, nothing stale in the tray).
  Future<void> recordAppOpen() => _serial(() async {
    final prefs = await _prefs();
    final now = _now();
    await prefs.setInt(lastOpenKey, now.millisecondsSinceEpoch);
    await _cancelPending(prefs, now: now);
    await prefs.setInt(ignoredKey, 0);
  });

  /// User leaves the app: plans the reminder chain unless a safeguard
  /// applies. Never throws.
  Future<ReactivationOutcome> planOnLeave({
    required List<ReactivationTank> tanks,
    required ReactivationTexts texts,
    String? activeTankId,
    DateTime? lastCareActivityAt,
  }) async {
    var outcome = ReactivationOutcome.disabled;
    await _serial(() async {
      outcome = await _plan(
        tanks: tanks,
        texts: texts,
        activeTankId: activeTankId,
        lastCareActivityAt: lastCareActivityAt,
      );
    });
    return outcome;
  }

  Future<ReactivationOutcome> _plan({
    required List<ReactivationTank> tanks,
    required ReactivationTexts texts,
    String? activeTankId,
    DateTime? lastCareActivityAt,
  }) async {
    final prefs = await _prefs();
    final now = _now();
    // Reminders delivered since the last open count as ignored.
    final ignored =
        (prefs.getInt(ignoredKey) ?? 0) + await _cancelPending(prefs, now: now);
    await prefs.setInt(ignoredKey, ignored);

    if (!(prefs.getBool(enabledKey) ?? true)) {
      return ReactivationOutcome.disabled;
    }
    final tank = ReactivationPolicy.pickTank(tanks, activeTankId: activeTankId);
    if (tank == null) return ReactivationOutcome.noTank;
    final blockers = _safeBlockers();
    if (blockers.contains(ReactivationBlocker.openError)) {
      return ReactivationOutcome.blockedByError;
    }
    if (blockers.contains(ReactivationBlocker.paywallDismissed)) {
      return ReactivationOutcome.blockedByPaywall;
    }
    if (ignored >= ReactivationPolicy.maxIgnoredAttempts) {
      return ReactivationOutcome.attemptsExhausted;
    }

    final attempts = ReactivationPolicy.plan(
      now: now,
      lastCareActivityAt: lastCareActivityAt,
      lastSentAt: _date(prefs.getInt(lastSentKey)),
    ).skip(ignored).toList();
    // Recorded before scheduling so an interrupted run is still cancelled.
    await _writePending(prefs, [
      for (final attempt in attempts)
        (
          id: reactivationNotificationId(attempt.index),
          fireAt: attempt.fireAt,
        ),
    ]);
    final scheduled = <PendingReactivation>[];
    for (final attempt in attempts) {
      final id = reactivationNotificationId(attempt.index);
      final lastChange = tank.lastWaterChange;
      final body = lastChange == null || lastChange.isAfter(attempt.fireAt)
          ? texts.bodyGeneric
          : texts.bodyWithWaterChange(
              attempt.fireAt.difference(lastChange).inDays,
            );
      final result = await _schedule(
        ScheduledReminder(
          id: id,
          title: texts.title(tank.name),
          body: body,
          date: attempt.fireAt,
          payload: NotificationDeepLink.waterChange(tank.id).encode(),
        ),
      );
      if (result == NotificationScheduleResult.scheduled) {
        scheduled.add((id: id, fireAt: attempt.fireAt));
      }
    }
    await _writePending(prefs, scheduled);
    return ReactivationOutcome.scheduled;
  }

  /// Cancels planned reminders; returns how many were already delivered.
  Future<int> _cancelPending(SharedPreferences prefs, {DateTime? now}) async {
    final pending = _readPending(prefs);
    final at = now ?? _now();
    DateTime? delivered = _date(prefs.getInt(lastSentKey));
    var deliveredCount = 0;
    for (final item in pending) {
      if (item.fireAt.isAfter(at)) continue;
      deliveredCount++;
      if (delivered == null || item.fireAt.isAfter(delivered)) {
        delivered = item.fireAt;
      }
    }
    if (delivered != null) {
      await prefs.setInt(lastSentKey, delivered.millisecondsSinceEpoch);
    }
    // Nothing was ever planned: do not touch the notification plugin.
    if (!prefs.containsKey(pendingKey)) return deliveredCount;
    // Every attempt id, also ones with unreadable bookkeeping.
    for (
      var index = 0;
      index < ReactivationPolicy.maxIgnoredAttempts;
      index++
    ) {
      try {
        await _cancel(reactivationNotificationId(index));
      } on Object catch (error) {
        debugPrint('Reactivation cancel failed: ${error.runtimeType}');
      }
    }
    await prefs.remove(pendingKey);
    return deliveredCount;
  }

  List<PendingReactivation> _readPending(SharedPreferences prefs) {
    final raw = prefs.getString(pendingKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item case {'id': final int id, 'fireAt': final int fireAt})
            (id: id, fireAt: DateTime.fromMillisecondsSinceEpoch(fireAt)),
      ];
    } on FormatException {
      return const [];
    }
  }

  Future<void> _writePending(
    SharedPreferences prefs,
    List<PendingReactivation> items,
  ) async {
    if (items.isEmpty) {
      await prefs.remove(pendingKey);
      return;
    }
    await prefs.setString(
      pendingKey,
      jsonEncode([
        for (final item in items)
          {'id': item.id, 'fireAt': item.fireAt.millisecondsSinceEpoch},
      ]),
    );
  }

  Set<ReactivationBlocker> _safeBlockers() {
    try {
      return _sessionBlockers();
    } on Object {
      // Unknown state: rather skip one plan than nag.
      return {ReactivationBlocker.openError};
    }
  }

  /// Runs operations one at a time (resume and pause can overlap).
  Future<void> _serial(Future<void> Function() action) {
    final run = _queue.then((_) => action()).catchError((Object error) {
      debugPrint('Reactivation reminder skipped: ${error.runtimeType}');
    });
    _queue = run;
    return run;
  }

  Future<SharedPreferences> _prefs() async =>
      preferences ?? await SharedPreferences.getInstance();

  static DateTime? _date(int? millis) =>
      millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);

  /// Reuses the session signals already raised for the review prompt
  /// (paywall shown or closed, critical error).
  static Set<ReactivationBlocker> _reviewSessionBlockers() {
    final review = ReviewPromptService.instance.currentBlockers(
      sessionOnly: true,
    );
    return {
      if (review.contains(ReviewPromptBlocker.paywallShown))
        ReactivationBlocker.paywallDismissed,
      if (review.contains(ReviewPromptBlocker.criticalFailure))
        ReactivationBlocker.openError,
    };
  }
}
