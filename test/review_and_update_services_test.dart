import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/services/app_update_service.dart';
import 'package:akwarium/models/review_prompt_models.dart';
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

  testWidgets('failed Play and Firestore checks do not start the cooldown', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final service = AppUpdateService(
      preferences: preferences,
      isSupported: () => true,
      loadInstalledVersion: () async =>
          const InstalledAppVersion(versionName: '1.0.2', buildNumber: 23),
      checkForUpdate: () async => throw StateError('Play unavailable'),
      loadRemoteConfig: () async => throw StateError('Firestore unavailable'),
    );
    AppUpdateCheckResult? result;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await service.checkAndPrompt(
                  context,
                  forceCheck: true,
                  showFeedback: true,
                );
              },
              child: const Text('Sprawdź'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sprawdź'));
    await tester.pumpAndSettle();

    expect(result?.state, AppUpdateCheckState.failed);
    expect(result?.play.state, AppUpdateSourceState.failed);
    expect(result?.firestore.state, AppUpdateSourceState.failed);
    expect(result?.hasSuccessfulSource, isFalse);
    expect(preferences.containsKey(AppUpdateService.lastCheckKey), isFalse);
    expect(
      find.text('Nie udało się sprawdzić aktualizacji. Spróbuj ponownie.'),
      findsOneWidget,
    );
  });

  testWidgets('manual check bypasses cooldown and reports up to date', (
    tester,
  ) async {
    final now = DateTime(2026, 6, 1);
    SharedPreferences.setMockInitialValues({
      AppUpdateService.lastCheckKey: now.millisecondsSinceEpoch,
    });
    final preferences = await SharedPreferences.getInstance();
    var playChecks = 0;
    final service = AppUpdateService(
      preferences: preferences,
      now: () => now,
      isSupported: () => true,
      loadInstalledVersion: () async =>
          const InstalledAppVersion(versionName: '1.0.2', buildNumber: 23),
      checkForUpdate: () async {
        playChecks++;
        return _availableUpdate(build: 23);
      },
      loadRemoteConfig: () async => null,
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => service.checkAndPrompt(
                context,
                forceCheck: true,
                showFeedback: true,
              ),
              child: const Text('Sprawdź'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sprawdź'));
    await tester.pumpAndSettle();

    expect(playChecks, 1);
    expect(find.text('Masz najnowszą wersję aplikacji'), findsOneWidget);
  });

  testWidgets('iOS checks only Firestore and opens the App Store', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    var playChecks = 0;
    Uri? opened;
    final service = AppUpdateService(
      preferences: preferences,
      isSupported: () => true,
      isIos: () => true,
      loadInstalledVersion: () async =>
          const InstalledAppVersion(versionName: '1.0.6', buildNumber: 45),
      checkForUpdate: () async {
        playChecks++;
        throw StateError('Play must not be checked on iOS');
      },
      loadRemoteConfig: () async => const AppUpdateConfig(
        latestVersionCode: 46,
        latestVersionName: '1.0.7',
        storeUrl: 'https://apps.apple.com/pl/app/id1234567890',
      ),
      launchStore: (uri) async {
        opened = uri;
        return true;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => service.checkAndPrompt(
                context,
                forceCheck: true,
                showFeedback: true,
              ),
              child: const Text('Sprawdź'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sprawdź'));
    await tester.pumpAndSettle();

    expect(playChecks, 0);
    expect(find.text('Dostępna nowa wersja'), findsOneWidget);

    await tester.tap(find.text('Aktualizuj'));
    await tester.pumpAndSettle();

    expect(opened?.host, 'apps.apple.com');
    expect(
      find.text('Otwarto App Store. Kontynuuj aktualizację w sklepie.'),
      findsOneWidget,
    );
  });

  testWidgets('iOS reports when the Firestore build is current', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    var playChecks = 0;
    final service = AppUpdateService(
      preferences: preferences,
      isSupported: () => true,
      isIos: () => true,
      loadInstalledVersion: () async =>
          const InstalledAppVersion(versionName: '1.0.6', buildNumber: 45),
      checkForUpdate: () async {
        playChecks++;
        throw StateError('Play must not be checked on iOS');
      },
      loadRemoteConfig: () async => const AppUpdateConfig(
        latestVersionCode: 45,
        latestVersionName: '1.0.6',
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
              onPressed: () => service.checkAndPrompt(
                context,
                forceCheck: true,
                showFeedback: true,
              ),
              child: const Text('Sprawdź'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sprawdź'));
    await tester.pumpAndSettle();

    expect(playChecks, 0);
    expect(find.text('Masz najnowszą wersję aplikacji'), findsOneWidget);
    expect(find.text('Dostępna nowa wersja'), findsNothing);
  });

  test(
    'iOS falls back to an App Store page when no store URL is set',
    () async {
      Uri? opened;
      final service = AppUpdateService(
        isSupported: () => true,
        isIos: () => true,
        launchStore: (uri) async {
          opened = uri;
          return true;
        },
      );

      final outcome = await service.startUpdate(
        const AppUpdateCandidate(
          buildNumber: 46,
          versionName: '1.0.7',
          changelog: '',
          forceUpdate: false,
          source: AppUpdateSource.firestore,
        ),
      );

      expect(outcome, AppUpdateStartOutcome.storeOpened);
      expect(opened, Uri.parse(AppUpdateService.appStoreSearchUrl));
    },
  );

  group('AppUpdateService config documents', () {
    const android = {'latestVersionCode': 48};

    test('iOS uses android_update when rules deny ios_update', () async {
      final config = await AppUpdateService.loadConfigFromDocuments(
        forIos: true,
        readDocument: (id) async => id == 'ios_update'
            ? throw FirebaseException(
                plugin: 'cloud_firestore',
                code: 'permission-denied',
              )
            : android,
      );

      expect(config?.latestVersionCode, 48);
      expect(config?.storeUrl, isNull);
    });

    test('other read errors are not hidden by the fallback', () {
      expect(
        AppUpdateService.loadConfigFromDocuments(
          forIos: true,
          readDocument: (id) async => id == 'ios_update'
              ? throw FirebaseException(
                  plugin: 'cloud_firestore',
                  code: 'unavailable',
                )
              : android,
        ),
        throwsA(isA<FirebaseException>()),
      );
    });

    test('iOS skips an ios_update without a build number', () async {
      final config = await AppUpdateService.loadConfigFromDocuments(
        forIos: true,
        readDocument: (id) async =>
            id == 'ios_update' ? {'changelog': 'x'} : android,
      );

      expect(config?.latestVersionCode, 48);
    });
  });

  testWidgets('iOS without any published config is up to date', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final service = AppUpdateService(
      preferences: preferences,
      isSupported: () => true,
      isIos: () => true,
      loadInstalledVersion: () async =>
          const InstalledAppVersion(versionName: '1.0.9', buildNumber: 48),
      loadRemoteConfig: () async => null,
    );
    AppUpdateCheckResult? result;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await service.checkAndPrompt(
                  context,
                  forceCheck: true,
                  showFeedback: true,
                );
              },
              child: const Text('Sprawdź'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sprawdź'));
    await tester.pumpAndSettle();

    expect(result?.state, AppUpdateCheckState.upToDate);
    expect(find.text('Masz najnowszą wersję aplikacji'), findsOneWidget);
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

  test('store launcher exception is returned as a failed update', () async {
    final service = AppUpdateService(
      isSupported: () => true,
      launchStore: (_) async => throw StateError('store unavailable'),
    );
    final candidate = AppUpdateCandidate(
      buildNumber: 32,
      versionName: '1.0.4',
      changelog: '',
      forceUpdate: false,
      source: AppUpdateSource.firestore,
    );

    expect(await service.startUpdate(candidate), AppUpdateStartOutcome.failed);
  });

  test(
    'download completion exception is returned as a failed update',
    () async {
      final service = AppUpdateService(
        isSupported: () => true,
        completeFlexibleUpdate: () async =>
            throw StateError('completion unavailable'),
      );
      final candidate = AppUpdateCandidate(
        buildNumber: 32,
        versionName: '1.0.4',
        changelog: '',
        forceUpdate: false,
        source: AppUpdateSource.play,
        playInfo: _availableUpdate(
          build: 32,
          installStatus: InstallStatus.downloaded,
        ),
      );

      expect(
        await service.startUpdate(candidate),
        AppUpdateStartOutcome.failed,
      );
    },
  );

  testWidgets('forced downloaded update retries its blocked completion', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    var completionAttempts = 0;
    final service = AppUpdateService(
      preferences: preferences,
      isSupported: () => true,
      loadInstalledVersion: () async =>
          const InstalledAppVersion(versionName: '1.0.2', buildNumber: 23),
      checkForUpdate: () async =>
          _availableUpdate(build: 24, installStatus: InstallStatus.downloaded),
      loadRemoteConfig: () async => const AppUpdateConfig(
        latestVersionCode: 24,
        latestVersionName: '1.0.3',
        forceUpdate: true,
      ),
      completeFlexibleUpdate: () async {
        completionAttempts++;
        if (completionAttempts == 1) {
          throw StateError('completion unavailable');
        }
      },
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

    expect(find.text('Wymagana aktualizacja'), findsOneWidget);
    expect(find.text('Spróbuj ponownie'), findsOneWidget);

    await tester.tap(find.text('Spróbuj ponownie'));
    await tester.pumpAndSettle();

    expect(completionAttempts, 2);
    expect(find.text('Wymagana aktualizacja'), findsNothing);
  });

  testWidgets('forced update remains blocking until store opens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    var launchAttempts = 0;
    final service = AppUpdateService(
      preferences: preferences,
      isSupported: () => true,
      loadInstalledVersion: () async =>
          const InstalledAppVersion(versionName: '1.0.2', buildNumber: 23),
      checkForUpdate: () async => _availableUpdate(build: 23),
      loadRemoteConfig: () async => const AppUpdateConfig(
        latestVersionCode: 24,
        latestVersionName: '1.0.3',
        forceUpdate: true,
      ),
      launchStore: (_) async {
        launchAttempts++;
        return launchAttempts > 1;
      },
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
    await tester.tap(find.text('Aktualizuj'));
    await tester.pumpAndSettle();

    expect(find.text('Wymagana aktualizacja'), findsOneWidget);
    expect(
      find.text(
        'Nie udało się uruchomić aktualizacji. Sprawdź Google Play i spróbuj ponownie.',
      ),
      findsOneWidget,
    );
    expect(find.text('Spróbuj ponownie'), findsOneWidget);

    await tester.tap(find.text('Spróbuj ponownie'));
    await tester.pumpAndSettle();

    expect(launchAttempts, 2);
    expect(find.text('Wymagana aktualizacja'), findsNothing);
  });

  testWidgets('resume completes a previously downloaded flexible update', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    var completions = 0;
    final service = AppUpdateService(
      preferences: preferences,
      isSupported: () => true,
      updateStatus: const Stream.empty(),
      loadInstalledVersion: () async =>
          const InstalledAppVersion(versionName: '1.0.2', buildNumber: 23),
      checkForUpdate: () async =>
          _availableUpdate(build: 24, installStatus: InstallStatus.downloaded),
      loadRemoteConfig: () async => null,
      startFlexibleUpdate: () async => AppUpdateResult.success,
      completeFlexibleUpdate: () async => completions++,
    );
    final pending = AppUpdateCandidate(
      buildNumber: 24,
      versionName: '',
      changelog: '',
      forceUpdate: false,
      source: AppUpdateSource.play,
      playInfo: _availableUpdate(build: 24),
    );
    expect(
      await service.startUpdate(pending),
      AppUpdateStartOutcome.flexibleStarted,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => service.handleAppResumed(context),
              child: const Text('Resume'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();

    expect(completions, 1);
  });

  group('ReviewPromptService', () {
    ReviewPromptDecision decide({
      required int actions,
      required DateTime firstUseAt,
      required DateTime now,
      DateTime? lastRequestAt,
      bool criticalFailure = false,
    }) => ReviewPromptPolicy.evaluate(
      ReviewPromptState(
        firstUseAt: firstUseAt,
        positiveActions: actions,
        lastRequestAt: lastRequestAt,
        attempts: lastRequestAt == null ? 0 : 1,
      ),
      now: now,
      blockers: {if (criticalFailure) ReviewPromptBlocker.criticalFailure},
    );

    test('requires five actions and three days since first use', () {
      final now = DateTime(2026, 1, 10);
      expect(
        decide(
          actions: 4,
          firstUseAt: now.subtract(const Duration(days: 10)),
          now: now,
        ),
        ReviewPromptDecision.tooFewActions,
      );
      expect(
        decide(
          actions: 5,
          firstUseAt: now.subtract(const Duration(days: 2, hours: 23)),
          now: now,
        ),
        ReviewPromptDecision.tooEarly,
      );
      expect(
        decide(
          actions: 5,
          firstUseAt: now.subtract(const Duration(days: 3)),
          now: now,
        ),
        ReviewPromptDecision.eligible,
      );
    });

    test('cooldown and critical session failure prevent prompting', () {
      final now = DateTime(2026, 6, 20);
      final old = now.subtract(const Duration(days: 200));
      expect(
        decide(
          actions: 8,
          firstUseAt: old,
          now: now,
          lastRequestAt: now.subtract(const Duration(days: 89, hours: 23)),
        ),
        ReviewPromptDecision.coolingDown,
      );
      expect(
        decide(
          actions: 8,
          firstUseAt: old,
          now: now,
          lastRequestAt: now.subtract(const Duration(days: 90)),
        ),
        ReviewPromptDecision.eligible,
      );
      expect(
        decide(actions: 8, firstUseAt: old, now: now, criticalFailure: true),
        ReviewPromptDecision.blocked,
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
          profileStore: _NoProfileStore(),
          promptDelay: Duration.zero,
          wait: (_) async {},
          isForeground: () => true,
          isTextInputFocused: () => false,
        );

        expect(
          await service.recordPositiveAction(),
          ReviewPromptDecision.eligible,
        );
        expect(requests, 1);
        expect(preferences.getInt(ReviewPromptService.actionCountKey), 0);
        expect(preferences.getInt(ReviewPromptService.attemptsKey), 1);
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
        profileStore: _NoProfileStore(),
        promptDelay: Duration.zero,
        wait: (_) async {},
        isForeground: () => true,
        isTextInputFocused: () => false,
      );

      await expectLater(service.recordPositiveAction(), completes);
      expect(preferences.getInt(ReviewPromptService.actionCountKey), 5);
    });
  });
}

class _NoProfileStore implements ReviewPromptProfileStore {
  @override
  Future<ReviewPromptState?> load() async => null;

  @override
  Future<void> save(ReviewPromptState state) async {}
}

AppUpdateInfo _availableUpdate({
  required int build,
  InstallStatus installStatus = InstallStatus.pending,
}) => AppUpdateInfo(
  updateAvailability: UpdateAvailability.updateAvailable,
  immediateUpdateAllowed: false,
  immediateAllowedPreconditions: const [],
  flexibleUpdateAllowed: true,
  flexibleAllowedPreconditions: const [],
  availableVersionCode: build,
  installStatus: installStatus,
  packageName: AppUpdateService.appPackageName,
  clientVersionStalenessDays: 0,
  updatePriority: 0,
);
