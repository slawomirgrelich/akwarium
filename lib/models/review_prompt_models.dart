/// Pure rules for the in-app review prompt. The prompt only ever launches the
/// native store review card (no custom "do you like the app?" question, no
/// star pre-selection, no filtering of negative ratings).
library;

import 'package:cloud_firestore/cloud_firestore.dart';

enum ReviewPromptDecision {
  eligible,
  optedOut,
  alreadyRated,
  attemptsExhausted,
  blocked,
  tooFewActions,
  tooEarly,
  coolingDown,

  /// Eligible, but the native review flow is not available on this device.
  unavailable,
}

/// Session conditions that must never coincide with a review prompt.
enum ReviewPromptBlocker {
  criticalFailure,
  paywallShown,
  formEditing,
  textInput,
  appInBackground,
  requestInFlight,
}

abstract final class ReviewPromptPolicy {
  /// Successful actions (saved entry, water change, scan...) since the last
  /// prompt.
  static const minimumActions = 5;
  static const minimumAge = Duration(days: 3);

  /// Hard minimum gap between two prompts.
  static const cooldown = Duration(days: 90);

  /// Lifetime cap of automatic prompts.
  static const maxAttempts = 3;

  /// Grace period after a success before showing the card; blockers are
  /// checked again afterwards.
  static const promptDelay = Duration(seconds: 2);

  static ReviewPromptDecision evaluate(
    ReviewPromptState state, {
    required DateTime now,
    Set<ReviewPromptBlocker> blockers = const {},
  }) {
    if (state.optedOut) return ReviewPromptDecision.optedOut;
    if (state.ratedAt != null) return ReviewPromptDecision.alreadyRated;
    if (state.attempts >= maxAttempts) {
      return ReviewPromptDecision.attemptsExhausted;
    }
    if (blockers.isNotEmpty) return ReviewPromptDecision.blocked;
    if (state.positiveActions < minimumActions) {
      return ReviewPromptDecision.tooFewActions;
    }
    final firstUse = state.firstUseAt;
    if (firstUse == null || now.difference(firstUse) < minimumAge) {
      return ReviewPromptDecision.tooEarly;
    }
    final last = state.lastRequestAt;
    // A last request "in the future" (clock change) also counts as cooling.
    if (last != null && now.difference(last) < cooldown) {
      return ReviewPromptDecision.coolingDown;
    }
    return ReviewPromptDecision.eligible;
  }
}

class ReviewPromptState {
  const ReviewPromptState({
    this.firstUseAt,
    this.positiveActions = 0,
    this.lastRequestAt,
    this.attempts = 0,
    this.optedOut = false,
    this.ratedAt,
  });

  final DateTime? firstUseAt;
  final int positiveActions;
  final DateTime? lastRequestAt;
  final int attempts;

  /// "Don't ask again".
  final bool optedOut;

  /// When the user opened the store rating page themselves.
  final DateTime? ratedAt;

  /// Combines local and profile state conservatively: the stricter value wins
  /// (muted, rated, more attempts, later request).
  ReviewPromptState mergeWith(ReviewPromptState other) => ReviewPromptState(
    firstUseAt: _earliest(firstUseAt, other.firstUseAt),
    positiveActions: positiveActions,
    lastRequestAt: _latest(lastRequestAt, other.lastRequestAt),
    attempts: attempts > other.attempts ? attempts : other.attempts,
    optedOut: optedOut || other.optedOut,
    ratedAt: _latest(ratedAt, other.ratedAt),
  );

  /// Optional `users/{uid}.reviewPrompt` summary (no action counts).
  Map<String, Object> toProfileMap() => {
    'attempts': attempts,
    'optedOut': optedOut,
    'lastRequestAt': ?lastRequestAt,
    'ratedAt': ?ratedAt,
  };

  /// Tolerates missing, legacy or malformed profile data.
  factory ReviewPromptState.fromProfileMap(Object? raw) {
    if (raw is! Map) return const ReviewPromptState();
    final attempts = raw['attempts'];
    return ReviewPromptState(
      lastRequestAt: _date(raw['lastRequestAt']),
      attempts: attempts is num && attempts > 0 ? attempts.toInt() : 0,
      optedOut: raw['optedOut'] == true,
      ratedAt: _date(raw['ratedAt']),
    );
  }
}

DateTime? _date(Object? value) => switch (value) {
  Timestamp() => value.toDate(),
  DateTime() => value,
  int() when value > 0 => DateTime.fromMillisecondsSinceEpoch(value),
  String() => DateTime.tryParse(value),
  _ => null,
};

DateTime? _latest(DateTime? a, DateTime? b) =>
    a == null ? b : (b == null || a.isAfter(b) ? a : b);

DateTime? _earliest(DateTime? a, DateTime? b) =>
    a == null ? b : (b == null || a.isBefore(b) ? a : b);
