import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewPromptService {
  ReviewPromptService({
    this.preferences,
    DateTime Function()? now,
    Future<bool> Function()? isAvailable,
    Future<void> Function()? requestReview,
  })  : _now = now ?? DateTime.now,
        _isAvailable = isAvailable ?? InAppReview.instance.isAvailable,
        _requestReview = requestReview ?? InAppReview.instance.requestReview;

  static final ReviewPromptService instance = ReviewPromptService();
  static const firstUseKey = 'review_first_use_at';
  static const actionCountKey = 'review_positive_action_count';
  static const lastRequestKey = 'review_last_request_at';
  static const minimumActions = 5;
  static const minimumAge = Duration(days: 3);
  static const cooldown = Duration(days: 60);

  final SharedPreferences? preferences;
  final DateTime Function() _now;
  final Future<bool> Function() _isAvailable;
  final Future<void> Function() _requestReview;
  bool _criticalFailureThisSession = false;
  bool _requestInFlight = false;

  void markCriticalFailure() {
    _criticalFailureThisSession = true;
  }

  static bool shouldRequestReview({
    required int positiveActions,
    required DateTime firstUseAt,
    required DateTime now,
    required DateTime? lastRequestAt,
    required bool criticalFailure,
  }) {
    if (criticalFailure || positiveActions < minimumActions) return false;
    if (now.difference(firstUseAt) < minimumAge) return false;
    return lastRequestAt == null || now.difference(lastRequestAt) >= cooldown;
  }

  Future<void> initialize() async {
    try {
      final prefs = preferences ?? await SharedPreferences.getInstance();
      if (!prefs.containsKey(firstUseKey)) {
        await prefs.setInt(
          firstUseKey,
          _now().millisecondsSinceEpoch,
        );
      }
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Initializing in-app review preferences failed safely: '
        '$error\n$stackTrace',
      );
    }
  }

  Future<void> recordPositiveAction() async {
    if (_requestInFlight) return;
    try {
      final prefs = preferences ?? await SharedPreferences.getInstance();
      final now = _now();
      final firstUseMilliseconds = prefs.getInt(firstUseKey);
      final firstUseAt = firstUseMilliseconds == null
          ? now
          : DateTime.fromMillisecondsSinceEpoch(firstUseMilliseconds);
      if (firstUseMilliseconds == null) {
        await prefs.setInt(firstUseKey, now.millisecondsSinceEpoch);
      }
      final actions = (prefs.getInt(actionCountKey) ?? 0) + 1;
      await prefs.setInt(actionCountKey, actions);
      final lastRequestMilliseconds = prefs.getInt(lastRequestKey);
      final lastRequestAt = lastRequestMilliseconds == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(lastRequestMilliseconds);
      if (!shouldRequestReview(
        positiveActions: actions,
        firstUseAt: firstUseAt,
        now: now,
        lastRequestAt: lastRequestAt,
        criticalFailure: _criticalFailureThisSession,
      )) {
        return;
      }

      _requestInFlight = true;
      await prefs.setInt(lastRequestKey, now.millisecondsSinceEpoch);
      if (!await _isAvailable()) return;
      await _requestReview();
    } on Object catch (error, stackTrace) {
      debugPrint('In-app review request failed safely: $error\n$stackTrace');
    } finally {
      _requestInFlight = false;
    }
  }
}
