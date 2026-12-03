import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/services/app_update_service.dart';
import 'package:akwarium/services/review_prompt_service.dart';

void main() {
  group('AppUpdateService frequency', () {
    test('checks initially and after twenty four hours', () {
      final now = DateTime(2026, 1, 8, 12);
      expect(AppUpdateService.shouldCheck(now: now, lastCheck: null), isTrue);
      expect(
        AppUpdateService.shouldCheck(
          now: now,
          lastCheck: now.subtract(const Duration(hours: 23, minutes: 59)),
        ),
        isFalse,
      );
      expect(
        AppUpdateService.shouldCheck(
          now: now,
          lastCheck: now.subtract(const Duration(hours: 24)),
        ),
        isTrue,
      );
    });
  });

  group('AppUpdateService version selection', () {
    const installed = InstalledAppVersion(
      versionName: '1.0.2',
      buildNumber: 23,
    );

    test('uses only a strictly newer build number', () {
      expect(
        AppUpdateService.isNewerBuild(localBuild: 23, remoteBuild: 24),
        isTrue,
      );
      expect(
        AppUpdateService.isNewerBuild(localBuild: 23, remoteBuild: 23),
        isFalse,
      );
      expect(
        AppUpdateService.isNewerBuild(localBuild: 23, remoteBuild: 22),
        isFalse,
      );
    });

    test('compares semantic version names numerically', () {
      expect(AppUpdateService.compareSemanticVersions('1.10.0', '1.9.9'), 1);
      expect(AppUpdateService.compareSemanticVersions('1.0.2', '1.0.2'), 0);
      expect(AppUpdateService.compareSemanticVersions('2.0.0', '2.1.0'), -1);
      expect(AppUpdateService.compareSemanticVersions('2.0.0+24', '2.0.0'), 0);
    });

    test('prefers the newest config and preserves matching Play flow', () {
      final playInfo = _availableUpdate(build: 24);
      final candidate = AppUpdateService.selectCandidate(
        installed: installed,
        playInfo: playInfo,
        config: const AppUpdateConfig(
          latestVersionCode: 25,
          latestVersionName: '1.1.0',
          changelog: 'Szybsze uruchamianie.',
          forceUpdate: true,
        ),
      );

      expect(candidate?.buildNumber, 25);
      expect(candidate?.source, AppUpdateSource.firestore);
      expect(candidate?.changelog, 'Szybsze uruchamianie.');
      expect(candidate?.forceUpdate, isTrue);
      expect(candidate?.playInfo, isNull);
    });

    test('does not select equal or lower releases', () {
      expect(
        AppUpdateService.selectCandidate(
          installed: installed,
          playInfo: _availableUpdate(build: 23),
          config: const AppUpdateConfig(
            latestVersionCode: 22,
            latestVersionName: '1.0.1',
          ),
        ),
        isNull,
      );
    });

    test('keeps Firestore fallback when Play has no update', () {
      final candidate = AppUpdateService.selectCandidate(
        installed: installed,
        playInfo: null,
        config: const AppUpdateConfig(
          latestVersionCode: 24,
          latestVersionName: '1.0.3',
          changelog: 'Aktualizacja z Firebase.',
        ),
      );

      expect(candidate?.source, AppUpdateSource.firestore);
      expect(candidate?.buildNumber, 24);
    });

    test('snoozes one build for three days but never a forced update', () {
      final now = DateTime(2026, 5, 12);
      expect(
        AppUpdateService.shouldSnooze(
          candidateBuild: 24,
          dismissedBuild: 24,
          dismissedAt: now.subtract(const Duration(days: 2)),
          now: now,
        ),
        isTrue,
      );
      expect(
        AppUpdateService.shouldSnooze(
          candidateBuild: 24,
          dismissedBuild: 24,
          dismissedAt: now.subtract(const Duration(days: 3)),
          now: now,
        ),
        isFalse,
      );
      expect(
        AppUpdateService.shouldSnooze(
          candidateBuild: 24,
          dismissedBuild: 24,
          dismissedAt: now.subtract(const Duration(hours: 1)),
          now: now,
          forceUpdate: true,
        ),
        isFalse,
      );
    });
  });

  testWidgets('update UI shows Firestore fallback despite Play failure', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final now = DateTime(2026, 6, 1);
    final service = AppUpdateService(
      preferences: preferences,
      now: () => now,
      isSupported: () => true,
      loadInstalledVersion: () async =>
          const InstalledAppVersion(versionName: '1.0.2', buildNumber: 23),
      checkForUpdate: () async => throw StateError('Play unavailable'),
      loadRemoteConfig: () async => const AppUpdateConfig(
        latestVersionCode: 24,
        latestVersionName: '1.0.3',
        changelog: 'Nowy raport i poprawki stabilności.',
      ),
      launchStore: (_) async => true,
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => service.checkAndPrompt(context),
              child: const Text('Sprawdź'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sprawdź'));
    await tester.pumpAndSettle();

    expect(find.text('Dostępna nowa wersja'), findsOneWidget);
    expect(find.text('Wersja 1.0.3'), findsOneWidget);
    expect(find.text('Nowy raport i poprawki stabilności.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Później'));
    await tester.pumpAndSettle();

    expect(preferences.getInt(AppUpdateService.dismissedBuildKey), 24);
    expect(preferences.getInt(AppUpdateService.dismissedAtKey), isNotNull);
  });

  testWidgets('matching or newer local build does not show update UI', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final service = AppUpdateService(
      preferences: preferences,
      isSupported: () => true,
      loadInstalledVersion: () async =>
          const InstalledAppVersion(versionName: '2.0.0', buildNumber: 30),
      checkForUpdate: () async => _availableUpdate(build: 30),
      loadRemoteConfig: () async => const AppUpdateConfig(
        latestVersionCode: 29,
        latestVersionName: '1.9.9',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => service.checkAndPrompt(context),
              child: const Text('Sprawdź'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sprawdź'));
    await tester.pumpAndSettle();

    expect(find.text('Dostępna nowa wersja'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test(
    'explicit update request opens store after Play flow is denied',
    () async {
      Uri? opened;
      final service = AppUpdateService(
        isSupported: () => true,
        startFlexibleUpdate: () async => AppUpdateResult.userDeniedUpdate,
        launchStore: (uri) async {
          opened = uri;
          return true;
        },
      );
      final candidate = AppUpdateCandidate(
        buildNumber: 32,
        versionName: '1.0.4',
        changelog: '',
        forceUpdate: false,
        source: AppUpdateSource.play,
        playInfo: _availableUpdate(build: 32),
      );

      final outcome = await service.startUpdate(candidate);

      expect(outcome, AppUpdateStartOutcome.storeOpened);
      expect(opened.toString(), contains('play.google.com'));
    },
  );

  group('ReviewPromptService', () {
    test('requires five actions and three days since first use', () {
      final now = DateTime(2026, 1, 10);
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 4,
          firstUseAt: now.subtract(const Duration(days: 10)),
          now: now,
          lastRequestAt: null,
          criticalFailure: false,
        ),
        isFalse,
      );
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 5,
          firstUseAt: now.subtract(const Duration(days: 2, hours: 23)),
          now: now,
          lastRequestAt: null,
          criticalFailure: false,
        ),
        isFalse,
      );
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 5,
          firstUseAt: now.subtract(const Duration(days: 3)),
          now: now,
          lastRequestAt: null,
          criticalFailure: false,
        ),
        isTrue,
      );
    });

    test('cooldown and critical session failure prevent prompting', () {
      final now = DateTime(2026, 3, 20);
      final old = now.subtract(const Duration(days: 90));
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 8,
          firstUseAt: old,
          now: now,
          lastRequestAt: now.subtract(const Duration(days: 59, hours: 23)),
          criticalFailure: false,
        ),
        isFalse,
      );
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 8,
          firstUseAt: old,
          now: now,
          lastRequestAt: now.subtract(const Duration(days: 60)),
          criticalFailure: false,
        ),
        isTrue,
      );
      expect(
        ReviewPromptService.shouldRequestReview(
          positiveActions: 8,
          firstUseAt: old,
          now: now,
          lastRequestAt: null,
          criticalFailure: true,
        ),
        isFalse,
      );
    });

    test(
      'records positive actions and requests review once when eligible',
      () async {
        final now = DateTime(2026, 4, 10);
        SharedPreferences.setMockInitialValues({
          ReviewPromptService.firstUseKey: now
              .subtract(const Duration(days: 5))
              .millisecondsSinceEpoch,
          ReviewPromptService.actionCountKey: 4,
        });
        final preferences = await SharedPreferences.getInstance();
        var requests = 0;
        final service = ReviewPromptService(
          preferences: preferences,
          now: () => now,
          isAvailable: () async => true,
          requestReview: () async => requests++,
        );

        await service.recordPositiveAction();

        expect(requests, 1);
        expect(preferences.getInt(ReviewPromptService.actionCountKey), 5);
        expect(
          preferences.containsKey(ReviewPromptService.lastRequestKey),
          isTrue,
        );
      },
    );

    test('review availability or request errors do not throw', () async {
      final now = DateTime(2026, 4, 10);
      SharedPreferences.setMockInitialValues({
        ReviewPromptService.firstUseKey: now
            .subtract(const Duration(days: 5))
            .millisecondsSinceEpoch,
        ReviewPromptService.actionCountKey: 4,
      });
      final preferences = await SharedPreferences.getInstance();
      final service = ReviewPromptService(
        preferences: preferences,
        now: () => now,
        isAvailable: () async => throw StateError('no store'),
        requestReview: () async => throw StateError('not available'),
      );

      await expectLater(service.recordPositiveAction(), completes);
      expect(preferences.getInt(ReviewPromptService.actionCountKey), 5);
    });
  });
}

AppUpdateInfo _availableUpdate({required int build}) => AppUpdateInfo(
  updateAvailability: UpdateAvailability.updateAvailable,
  immediateUpdateAllowed: false,
  immediateAllowedPreconditions: const [],
  flexibleUpdateAllowed: true,
  flexibleAllowedPreconditions: const [],
  availableVersionCode: build,
  installStatus: InstallStatus.pending,
  packageName: AppUpdateService.appPackageName,
  clientVersionStalenessDays: 0,
  updatePriority: 0,
);
