import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/review_prompt_models.dart';
import 'app_update_service.dart';

/// Optional sync of the prompt state with the user profile, so "don't ask
/// again" and the cooldown survive a reinstall.
abstract interface class ReviewPromptProfileStore {
  Future<ReviewPromptState?> load();
  Future<void> save(ReviewPromptState state);
}

class FirestoreReviewPromptProfileStore implements ReviewPromptProfileStore {
  const FirestoreReviewPromptProfileStore();

  @override
  Future<ReviewPromptState?> load() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return null;
    final document = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .get();
    return ReviewPromptState.fromProfileMap(document.data()?['reviewPrompt']);
  }

  @override
  Future<void> save(ReviewPromptState state) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    // update() never creates a partial user document.
    await FirebaseFirestore.instance.collection('users').doc(userId).update({
      'reviewPrompt': state.toProfileMap(),
    });
  }
}

/// Asks for a store review after real successes, at most
/// [ReviewPromptPolicy.maxAttempts] times, never more often than
/// [ReviewPromptPolicy.cooldown], and never during errors, after a paywall,
/// while a form is open or while the user types.
class ReviewPromptService {
  ReviewPromptService({
    this.preferences,
    DateTime Function()? now,
    Future<bool> Function()? isAvailable,
    Future<void> Function()? requestReview,
    Future<void> Function()? openStoreListing,
    Future<bool> Function(Uri uri)? launchStoreUrl,
    ReviewPromptProfileStore? profileStore,
    Future<void> Function(Duration delay)? wait,
    this.promptDelay = ReviewPromptPolicy.promptDelay,
    bool Function()? isForeground,
    bool Function()? isTextInputFocused,
  }) : _now = now ?? DateTime.now,
       _isAvailable = isAvailable ?? InAppReview.instance.isAvailable,
       _requestReview = requestReview ?? InAppReview.instance.requestReview,
       _openStoreListing =
           openStoreListing ?? (() => InAppReview.instance.openStoreListing()),
       _launchStoreUrl =
           launchStoreUrl ??
           ((uri) => launchUrl(uri, mode: LaunchMode.externalApplication)),
       _profileStore = profileStore ?? const FirestoreReviewPromptProfileStore(),
       _wait = wait ?? Future<void>.delayed,
       _isForeground = isForeground ?? _defaultIsForeground,
       _isTextInputFocused = isTextInputFocused ?? _defaultTextInputFocused;

  /// Shared instance; tests may replace it.
  static ReviewPromptService instance = ReviewPromptService();

  static const firstUseKey = 'review_first_use_at';
  static const actionCountKey = 'review_positive_action_count';
  static const lastRequestKey = 'review_last_request_at';
  static const attemptsKey = 'review_request_attempts';
  static const optedOutKey = 'review_opted_out';
  static const ratedAtKey = 'review_store_opened_at';

  static final storeUri = Uri.parse(
    'https://play.google.com/store/apps/details'
    '?id=${AppUpdateService.appPackageName}',
  );

  final SharedPreferences? preferences;
  final Duration promptDelay;
  final DateTime Function() _now;
  final Future<bool> Function() _isAvailable;
  final Future<void> Function() _requestReview;
  final Future<void> Function() _openStoreListing;
  final Future<bool> Function(Uri uri) _launchStoreUrl;
  final ReviewPromptProfileStore _profileStore;
  final Future<void> Function(Duration delay) _wait;
  final bool Function() _isForeground;
  final bool Function() _isTextInputFocused;

  bool _criticalFailureThisSession = false;
  bool _paywallShownThisSession = false;
  int _openForms = 0;
  bool _requestInFlight = false;
  bool _profileMerged = false;

  /// Blocks prompting for the rest of the session.
  void markCriticalFailure() => _criticalFailureThisSession = true;

  /// Blocks prompting for the rest of the session (paywall or limit hit).
  void markPaywallShown() => _paywallShownThisSession = true;

  void beginFormEditing() => _openForms++;

  void endFormEditing() {
    if (_openForms > 0) _openForms--;
  }

  /// Session-wide blockers plus, unless [sessionOnly], transient UI state.
  Set<ReviewPromptBlocker> currentBlockers({bool sessionOnly = false}) => {
    if (_criticalFailureThisSession) ReviewPromptBlocker.criticalFailure,
    if (_paywallShownThisSession) ReviewPromptBlocker.paywallShown,
    if (!sessionOnly) ..._uiBlockers(),
  };

  Set<ReviewPromptBlocker> _uiBlockers() => {
    if (_openForms > 0) ReviewPromptBlocker.formEditing,
    if (_safe(_isTextInputFocused, false)) ReviewPromptBlocker.textInput,
    if (!_safe(_isForeground, true)) ReviewPromptBlocker.appInBackground,
  };

  Future<void> initialize() async {
    try {
      final prefs = await _prefs();
      if (!prefs.containsKey(firstUseKey)) {
        await prefs.setInt(firstUseKey, _now().millisecondsSinceEpoch);
      }
    } on Object catch (error) {
      debugPrint('Review prompt init skipped: ${error.runtimeType}');
    }
  }

  Future<ReviewPromptState> loadState() async {
    try {
      return _read(await _prefs());
    } on Object {
      return const ReviewPromptState();
    }
  }

  /// Call after a real user success. Never throws; the returned decision is
  /// informational.
  Future<ReviewPromptDecision> recordPositiveAction() async {
    if (_requestInFlight) return ReviewPromptDecision.blocked;
    _requestInFlight = true;
    try {
      final prefs = await _prefs();
      final now = _now();
      if (!prefs.containsKey(firstUseKey)) {
        await prefs.setInt(firstUseKey, now.millisecondsSinceEpoch);
      }
      await prefs.setInt(
        actionCountKey,
        (prefs.getInt(actionCountKey) ?? 0) + 1,
      );

      // The success often happens inside a closing form; transient UI
      // blockers are checked after the grace delay.
      var decision = ReviewPromptPolicy.evaluate(
        _read(prefs),
        now: now,
        blockers: currentBlockers(sessionOnly: true),
      );
      if (decision != ReviewPromptDecision.eligible) return decision;

      await _mergeProfileOnce(prefs);
      await _wait(promptDelay);
      final at = _now();
      final state = _read(prefs);
      decision = ReviewPromptPolicy.evaluate(
        state,
        now: at,
        blockers: currentBlockers(),
      );
      if (decision != ReviewPromptDecision.eligible) return decision;

      // The cooldown starts even when the native flow is unavailable, so the
      // check is not repeated after every success.
      await prefs.setInt(lastRequestKey, at.millisecondsSinceEpoch);
      // Explicit counter, so the legacy fallback never inflates attempts.
      await prefs.setInt(attemptsKey, state.attempts);
      if (!await _isAvailable()) return ReviewPromptDecision.unavailable;
      await prefs.setInt(attemptsKey, state.attempts + 1);
      await prefs.setInt(actionCountKey, 0);
      _saveProfile(prefs);
      await _requestReview();
      return ReviewPromptDecision.eligible;
    } on Object catch (error) {
      debugPrint('In-app review skipped safely: ${error.runtimeType}');
      return ReviewPromptDecision.unavailable;
    } finally {
      _requestInFlight = false;
    }
  }

  /// "Don't ask again" switch (Profile). Never throws.
  Future<void> setOptedOut(bool optedOut) async {
    try {
      final prefs = await _prefs();
      await prefs.setBool(optedOutKey, optedOut);
      _saveProfile(prefs);
    } on Object catch (error) {
      debugPrint('Saving review preference failed: ${error.runtimeType}');
    }
  }

  /// User-initiated rating from Profile: opens the store page (the native
  /// card must not be bound to a button because of store quotas), falling
  /// back to the Play Store URL. Returns false when nothing could be opened.
  Future<bool> openStoreForRating() async {
    var opened = false;
    try {
      await _openStoreListing();
      opened = true;
    } on Object catch (error) {
      debugPrint('Store listing unavailable: ${error.runtimeType}');
    }
    if (!opened) {
      try {
        opened = await _launchStoreUrl(storeUri);
      } on Object catch (error) {
        debugPrint('Opening store URL failed: ${error.runtimeType}');
      }
    }
    if (!opened) return false;
    try {
      final prefs = await _prefs();
      await prefs.setInt(ratedAtKey, _now().millisecondsSinceEpoch);
      _saveProfile(prefs);
    } on Object catch (error) {
      debugPrint('Saving rating state failed: ${error.runtimeType}');
    }
    return true;
  }

  Future<SharedPreferences> _prefs() async =>
      preferences ?? await SharedPreferences.getInstance();

  ReviewPromptState _read(SharedPreferences prefs) {
    DateTime? date(String key) {
      final value = prefs.getInt(key);
      return value == null ? null : DateTime.fromMillisecondsSinceEpoch(value);
    }

    final lastRequestAt = date(lastRequestKey);
    return ReviewPromptState(
      firstUseAt: date(firstUseKey),
      positiveActions: prefs.getInt(actionCountKey) ?? 0,
      lastRequestAt: lastRequestAt,
      // Installs from before the attempt counter already asked once.
      attempts: prefs.getInt(attemptsKey) ?? (lastRequestAt == null ? 0 : 1),
      optedOut: prefs.getBool(optedOutKey) ?? false,
      ratedAt: date(ratedAtKey),
    );
  }

  Future<void> _mergeProfileOnce(SharedPreferences prefs) async {
    if (_profileMerged) return;
    _profileMerged = true;
    ReviewPromptState? remote;
    try {
      remote = await _profileStore.load();
    } on Object catch (error) {
      debugPrint('Review profile state unavailable: ${error.runtimeType}');
    }
    if (remote == null) return;
    final merged = _read(prefs).mergeWith(remote);
    await prefs.setInt(attemptsKey, merged.attempts);
    await prefs.setBool(optedOutKey, merged.optedOut);
    if (merged.lastRequestAt case final at?) {
      await prefs.setInt(lastRequestKey, at.millisecondsSinceEpoch);
    }
    if (merged.ratedAt case final at?) {
      await prefs.setInt(ratedAtKey, at.millisecondsSinceEpoch);
    }
  }

  void _saveProfile(SharedPreferences prefs) {
    final state = _read(prefs);
    unawaited(
      Future<void>.sync(() => _profileStore.save(state)).catchError((
        Object error,
      ) {
        debugPrint('Review profile sync skipped: ${error.runtimeType}');
      }),
    );
  }

  static bool _safe(bool Function() check, bool fallback) {
    try {
      return check();
    } on Object {
      return fallback;
    }
  }

  static bool _defaultIsForeground() {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  static bool _defaultTextInputFocused() {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context == null) return false;
    return context.widget is EditableText ||
        context.findAncestorWidgetOfExactType<EditableText>() != null;
  }
}

/// Add to the `State` of forms: no review prompt while the form is open.
mixin ReviewPromptFormGuard<T extends StatefulWidget> on State<T> {
  late final ReviewPromptService _reviewPrompts;

  @override
  void initState() {
    super.initState();
    _reviewPrompts = ReviewPromptService.instance..beginFormEditing();
  }

  @override
  void dispose() {
    _reviewPrompts.endFormEditing();
    super.dispose();
  }
}
