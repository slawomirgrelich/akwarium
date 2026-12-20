/// Pure rules for the gentle, local-only reactivation reminder: a care
/// oriented nudge after a long break, never about purchases.
library;

enum ReactivationOutcome {
  scheduled,
  disabled,
  noTank,
  blockedByPaywall,
  blockedByError,
  attemptsExhausted,
}

/// Session conditions during which nothing is planned.
enum ReactivationBlocker { paywallDismissed, openError }

typedef ReactivationTank = ({String id, String name, DateTime? lastWaterChange});

class ReactivationAttempt {
  const ReactivationAttempt({required this.index, required this.fireAt});

  final int index;
  final DateTime fireAt;
}

abstract final class ReactivationPolicy {
  /// Break after which the first reminder fires (within the 14-21 day range).
  static const inactivity = Duration(days: 18);

  /// Hard minimum gap between two reactivation reminders.
  static const minimumGap = Duration(days: 30);

  /// Reminders in a row without the app being opened; then it goes quiet
  /// until the next open.
  static const maxIgnoredAttempts = 2;

  /// Local time of delivery (early evening, a typical tank-care moment).
  static const deliveryHour = 18;

  /// Plans the chain of reminders after the user leaves the app at [now].
  /// The anchor is the most recent activity (app use or a care log synced
  /// from another device); [lastSentAt] enforces the gap across sessions.
  static List<ReactivationAttempt> plan({
    required DateTime now,
    DateTime? lastCareActivityAt,
    DateTime? lastSentAt,
  }) {
    final anchor = lastCareActivityAt != null && lastCareActivityAt.isAfter(now)
        ? lastCareActivityAt
        : now;
    var fireAt = atOrAfterDeliveryHour(anchor.add(inactivity));
    if (lastSentAt != null) {
      final earliest = atOrAfterDeliveryHour(lastSentAt.add(minimumGap));
      if (earliest.isAfter(fireAt)) fireAt = earliest;
    }
    final attempts = <ReactivationAttempt>[];
    for (var index = 0; index < maxIgnoredAttempts; index++) {
      attempts.add(ReactivationAttempt(index: index, fireAt: fireAt));
      fireAt = atOrAfterDeliveryHour(fireAt.add(minimumGap));
    }
    return attempts;
  }

  /// [moment] moved forward to the next [deliveryHour] (same day if possible).
  static DateTime atOrAfterDeliveryHour(DateTime moment) {
    final sameDay = DateTime(
      moment.year,
      moment.month,
      moment.day,
      deliveryHour,
    );
    if (!sameDay.isBefore(moment)) return sameDay;
    return DateTime(moment.year, moment.month, moment.day + 1, deliveryHour);
  }

  /// Tank the reminder is about: the active one, otherwise the first.
  static ReactivationTank? pickTank(
    List<ReactivationTank> tanks, {
    String? activeTankId,
  }) {
    if (tanks.isEmpty) return null;
    for (final tank in tanks) {
      if (tank.id == activeTankId) return tank;
    }
    return tanks.first;
  }
}
