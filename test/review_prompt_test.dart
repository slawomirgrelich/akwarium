import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/review_prompt_models.dart';
import 'package:akwarium/services/review_prompt_service.dart';
import 'package:akwarium/widgets/review_settings_section.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProfileStore implements ReviewPromptProfileStore {
  _FakeProfileStore([this.remote]);

  ReviewPromptState? remote;
  final saved = <ReviewPromptState>[];
  int loads = 0;

  @override
  Future<ReviewPromptState?> load() async {
    loads++;
    return remote;
  }

  @override
  Future<void> save(ReviewPromptState state) async => saved.add(state);
}

class _Harness {
  _Harness(this.preferences, {ReviewPromptState? remote})
    : profile = _FakeProfileStore(remote);

  final SharedPreferences preferences;
  final _FakeProfileStore profile;
  DateTime now = DateTime(2026, 5, 1, 12);
  int requests = 0;
  bool available = true;
  bool foreground = true;
  bool typing = false;
  bool storeListingFails = false;
  bool urlOpens = true;
  final launchedUrls = <Uri>[];
  Future<void> Function()? onWait;

  late final service = ReviewPromptService(
    preferences: preferences,
    now: () => now,
    isAvailable: () async => available,
    requestReview: () async => requests++,
    openStoreListing: () async {
      if (storeListingFails) throw StateError('no listing');
    },
    launchStoreUrl: (uri) async {
      launchedUrls.add(uri);
      return urlOpens;
    },
    profileStore: profile,
    wait: (_) async => onWait?.call(),
    isForeground: () => foreground,
    isTextInputFocused: () => typing,
  );
}

Future<_Harness> _eligibleHarness({
  Map<String, Object> extra = const {},
  ReviewPromptState? remote,
}) async {
  final now = DateTime(2026, 5, 1, 12);
  SharedPreferences.setMockInitialValues({
    ReviewPromptService.firstUseKey: now
        .subtract(const Duration(days: 30))
        .millisecondsSinceEpoch,
    ReviewPromptService.actionCountKey: ReviewPromptPolicy.minimumActions - 1,
    ...extra,
  });
  return _Harness(await SharedPreferences.getInstance(), remote: remote);
}

void main() {
  group('ReviewPromptPolicy', () {
    final now = DateTime(2026, 5, 1);
    final ready = ReviewPromptState(
      firstUseAt: now.subtract(const Duration(days: 30)),
      positiveActions: 5,
    );

    test('cooldown is a hard 90-day minimum', () {
      ReviewPromptState after(Duration gap) => ReviewPromptState(
        firstUseAt: ready.firstUseAt,
        positiveActions: 5,
        attempts: 1,
        lastRequestAt: now.subtract(gap),
      );
      expect(
        ReviewPromptPolicy.evaluate(
          after(const Duration(days: 89, hours: 23)),
          now: now,
        ),
        ReviewPromptDecision.coolingDown,
      );
      expect(
        ReviewPromptPolicy.evaluate(after(const Duration(days: 90)), now: now),
        ReviewPromptDecision.eligible,
      );
      // Clock moved backwards: still cooling down.
      expect(
        ReviewPromptPolicy.evaluate(
          after(const Duration(days: -3)),
          now: now,
        ),
        ReviewPromptDecision.coolingDown,
      );
    });

    test('opt-out, rating and attempt cap stop prompts for good', () {
      expect(
        ReviewPromptPolicy.evaluate(
          ReviewPromptState(
            firstUseAt: ready.firstUseAt,
            positiveActions: 5,
            optedOut: true,
          ),
          now: now,
        ),
        ReviewPromptDecision.optedOut,
      );
      expect(
        ReviewPromptPolicy.evaluate(
          ReviewPromptState(
            firstUseAt: ready.firstUseAt,
            positiveActions: 5,
            ratedAt: now,
          ),
          now: now,
        ),
        ReviewPromptDecision.alreadyRated,
      );
      expect(
        ReviewPromptPolicy.evaluate(
          ReviewPromptState(
            firstUseAt: ready.firstUseAt,
            positiveActions: 50,
            attempts: ReviewPromptPolicy.maxAttempts,
          ),
          now: now,
        ),
        ReviewPromptDecision.attemptsExhausted,
      );
    });

    test('any blocker prevents an otherwise eligible prompt', () {
      for (final blocker in ReviewPromptBlocker.values) {
        expect(
          ReviewPromptPolicy.evaluate(ready, now: now, blockers: {blocker}),
          ReviewPromptDecision.blocked,
          reason: blocker.name,
        );
      }
      expect(
        ReviewPromptPolicy.evaluate(ready, now: now),
        ReviewPromptDecision.eligible,
      );
    });

    test('profile map round-trips and tolerates malformed data', () {
      final state = ReviewPromptState(
        attempts: 2,
        optedOut: true,
        lastRequestAt: DateTime(2026, 1, 2),
      );
      final map = state.toProfileMap();
      expect(map.containsKey('ratedAt'), isFalse);
      final restored = ReviewPromptState.fromProfileMap(map);
      expect(restored.attempts, 2);
      expect(restored.optedOut, isTrue);
      expect(restored.lastRequestAt, DateTime(2026, 1, 2));

      final fromTimestamp = ReviewPromptState.fromProfileMap({
        'lastRequestAt': Timestamp.fromDate(DateTime(2026, 2, 3)),
        'ratedAt': '2026-02-04T00:00:00.000',
      });
      expect(fromTimestamp.lastRequestAt, DateTime(2026, 2, 3));
      expect(fromTimestamp.ratedAt, DateTime(2026, 2, 4));

      for (final raw in [
        null,
        'x',
        42,
        {'attempts': 'many', 'optedOut': 'yes', 'lastRequestAt': true},
        {'attempts': -4},
      ]) {
        final parsed = ReviewPromptState.fromProfileMap(raw);
        expect(parsed.attempts, 0);
        expect(parsed.optedOut, isFalse);
        expect(parsed.lastRequestAt, isNull);
      }
    });

    test('merge keeps the stricter value from each side', () {
      final local = ReviewPromptState(
        positiveActions: 3,
        attempts: 1,
        lastRequestAt: DateTime(2026, 1, 1),
      );
      final remote = ReviewPromptState(
        attempts: 2,
        optedOut: true,
        lastRequestAt: DateTime(2025, 12, 1),
      );
      final merged = local.mergeWith(remote);
      expect(merged.attempts, 2);
      expect(merged.optedOut, isTrue);
      expect(merged.lastRequestAt, DateTime(2026, 1, 1));
      expect(merged.positiveActions, 3);
    });
  });

  group('ReviewPromptService', () {
    test('asks once, then not again within the cooldown', () async {
      final h = await _eligibleHarness();
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.eligible,
      );
      expect(h.requests, 1);

      h.now = h.now.add(const Duration(days: 30));
      for (var i = 0; i < 10; i++) {
        await h.service.recordPositiveAction();
      }
      expect(h.requests, 1);

      h.now = h.now.add(const Duration(days: 61));
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.eligible,
      );
      expect(h.requests, 2);
      expect(h.preferences.getInt(ReviewPromptService.attemptsKey), 2);
    });

    test('stops after the attempt cap', () async {
      final h = await _eligibleHarness(
        extra: {ReviewPromptService.attemptsKey: ReviewPromptPolicy.maxAttempts},
      );
      for (var i = 0; i < 10; i++) {
        expect(
          await h.service.recordPositiveAction(),
          ReviewPromptDecision.attemptsExhausted,
        );
      }
      expect(h.requests, 0);
    });

    test('legacy installs that already asked count as one attempt', () async {
      final h = await _eligibleHarness(
        extra: {
          ReviewPromptService.lastRequestKey: DateTime(
            2025,
            1,
            1,
          ).millisecondsSinceEpoch,
        },
      );
      expect((await h.service.loadState()).attempts, 1);
    });

    test('critical failure blocks for the session', () async {
      final h = await _eligibleHarness();
      h.service.markCriticalFailure();
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.blocked,
      );
      expect(h.requests, 0);
      expect(h.preferences.containsKey(ReviewPromptService.lastRequestKey),
          isFalse);
    });

    test('paywall blocks for the session', () async {
      final h = await _eligibleHarness();
      h.service.markPaywallShown();
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.blocked,
      );
      expect(h.requests, 0);
    });

    test('open form, typing or background state block after the delay',
        () async {
      final h = await _eligibleHarness();
      h.onWait = () async => h.service.beginFormEditing();
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.blocked,
      );
      h.service.endFormEditing();

      h.onWait = () async => h.typing = true;
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.blocked,
      );
      h.typing = false;

      h.onWait = () async => h.foreground = false;
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.blocked,
      );
      expect(h.requests, 0);
      expect(h.preferences.containsKey(ReviewPromptService.lastRequestKey),
          isFalse);

      h.onWait = null;
      h.foreground = true;
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.eligible,
      );
      expect(h.requests, 1);
    });

    test('unavailable native flow still starts the cooldown', () async {
      final h = await _eligibleHarness();
      h.available = false;
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.unavailable,
      );
      expect(h.requests, 0);
      expect(h.preferences.containsKey(ReviewPromptService.lastRequestKey),
          isTrue);
      h.available = true;
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.coolingDown,
      );
    });

    test('opt-out from profile store is merged and respected', () async {
      final h = await _eligibleHarness(
        remote: const ReviewPromptState(optedOut: true, attempts: 1),
      );
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.optedOut,
      );
      expect(h.requests, 0);
      expect(h.preferences.getBool(ReviewPromptService.optedOutKey), isTrue);
      await h.service.recordPositiveAction();
      expect(h.profile.loads, 1);
    });

    test('setOptedOut persists locally and syncs the profile', () async {
      final h = await _eligibleHarness();
      await h.service.setOptedOut(true);
      await Future<void>.delayed(Duration.zero);
      expect(h.preferences.getBool(ReviewPromptService.optedOutKey), isTrue);
      expect(h.profile.saved.last.optedOut, isTrue);
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.optedOut,
      );
    });

    test('store rating falls back to the store URL and marks rated', () async {
      final h = await _eligibleHarness();
      h.storeListingFails = true;
      expect(await h.service.openStoreForRating(), isTrue);
      expect(h.launchedUrls.single, ReviewPromptService.storeUri);
      expect((await h.service.loadState()).ratedAt, isNotNull);
      expect(
        await h.service.recordPositiveAction(),
        ReviewPromptDecision.alreadyRated,
      );

      final failing = await _eligibleHarness();
      failing
        ..storeListingFails = true
        ..urlOpens = false;
      expect(await failing.service.openStoreForRating(), isFalse);
      expect((await failing.service.loadState()).ratedAt, isNull);
    });
  });

  group('widgets', () {
    late ReviewPromptService previous;
    setUp(() => previous = ReviewPromptService.instance);
    tearDown(() => ReviewPromptService.instance = previous);

    Widget app(Widget child) => MaterialApp(
      locale: const Locale('pl'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

    testWidgets('form guard blocks prompts while a form is open', (
      tester,
    ) async {
      final h = await _eligibleHarness();
      ReviewPromptService.instance = h.service;
      await tester.pumpWidget(app(const _GuardedForm()));
      expect(
        h.service.currentBlockers(),
        contains(ReviewPromptBlocker.formEditing),
      );
      await tester.pumpWidget(app(const SizedBox()));
      expect(h.service.currentBlockers(), isEmpty);
    });

    testWidgets('settings section toggles "don\'t ask again"', (tester) async {
      final h = await _eligibleHarness();
      await tester.pumpWidget(
        app(ReviewSettingsSection(service: h.service)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Oceń aplikację'), findsOneWidget);
      expect(find.textContaining('gwiazd'), findsNothing);
      final toggle = find.byKey(const Key('reviewPromptsSwitch'));
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      expect(h.preferences.getBool(ReviewPromptService.optedOutKey), isTrue);
    });

    testWidgets('rate tile shows a message when the store cannot open', (
      tester,
    ) async {
      final h = await _eligibleHarness();
      h
        ..storeListingFails = true
        ..urlOpens = false;
      await tester.pumpWidget(
        app(ReviewSettingsSection(service: h.service)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reviewRateAppTile')));
      await tester.pumpAndSettle();
      expect(
        find.text('Nie udało się otworzyć sklepu. Spróbuj ponownie później.'),
        findsOneWidget,
      );
    });
  });
}

class _GuardedForm extends StatefulWidget {
  const _GuardedForm();

  @override
  State<_GuardedForm> createState() => _GuardedFormState();
}

class _GuardedFormState extends State<_GuardedForm>
    with ReviewPromptFormGuard {
  @override
  Widget build(BuildContext context) => const TextField();
}
