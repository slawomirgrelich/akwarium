import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import 'crash_reporting.dart';

typedef UpdateChecker = Future<AppUpdateInfo> Function();
typedef UpdateStarter = Future<AppUpdateResult> Function();
typedef ImmediateUpdateStarter = Future<AppUpdateResult> Function();
typedef UpdateCompleter = Future<void> Function();
typedef InstalledVersionLoader = Future<InstalledAppVersion> Function();
typedef UpdateConfigLoader = Future<AppUpdateConfig?> Function();
typedef UpdateConfigDocumentReader = Future<Map<String, dynamic>?> Function(
  String documentId,
);
typedef UpdateStoreLauncher = Future<bool> Function(Uri uri);

enum AppUpdateSource { play, firestore }

enum AppUpdateStartOutcome { flexibleStarted, storeOpened, failed }

enum AppUpdateSourceState { notChecked, success, unavailable, failed }

class AppUpdateSourceResult<T> {
  const AppUpdateSourceResult.notChecked()
    : state = AppUpdateSourceState.notChecked,
      value = null,
      error = null;

  const AppUpdateSourceResult.success(this.value)
    : state = AppUpdateSourceState.success,
      error = null;

  const AppUpdateSourceResult.unavailable()
    : state = AppUpdateSourceState.unavailable,
      value = null,
      error = null;

  const AppUpdateSourceResult.failed(this.error)
    : state = AppUpdateSourceState.failed,
      value = null;

  final AppUpdateSourceState state;
  final T? value;
  final Object? error;

  bool get succeeded => state == AppUpdateSourceState.success;
}

enum AppUpdateCheckState {
  skipped,
  unsupported,
  failed,
  upToDate,
  updateAvailable,
}

class AppUpdateCheckResult {
  const AppUpdateCheckResult({
    required this.state,
    required this.play,
    required this.firestore,
    this.candidate,
    this.installed,
    this.skippedReason,
  });

  final AppUpdateCheckState state;
  final AppUpdateSourceResult<AppUpdateInfo> play;
  final AppUpdateSourceResult<AppUpdateConfig> firestore;
  final AppUpdateCandidate? candidate;
  final InstalledAppVersion? installed;
  final String? skippedReason;

  bool get hasSuccessfulSource => play.succeeded || firestore.succeeded;
}

class InstalledAppVersion {
  const InstalledAppVersion({
    required this.versionName,
    required this.buildNumber,
  });

  final String versionName;
  final int buildNumber;
}

class AppUpdateConfig {
  const AppUpdateConfig({
    required this.latestVersionCode,
    required this.latestVersionName,
    this.changelog = '',
    this.forceUpdate = false,
    this.storeUrl,
  });

  final int latestVersionCode;
  final String latestVersionName;
  final String changelog;
  final bool forceUpdate;
  final String? storeUrl;

  static AppUpdateConfig? fromMap(
    Map<String, dynamic>? map, {
    bool forIos = false,
  }) {
    if (map == null) return null;
    final rawBuild = map['latestVersionCode'];
    final buildNumber = rawBuild is int
        ? rawBuild
        : rawBuild is num
        ? rawBuild.toInt()
        : int.tryParse('$rawBuild');
    if (buildNumber == null) return null;
    final versionName = '${map['latestVersionName'] ?? ''}'.trim();
    final rawStoreUrl = forIos
        ? map['appStoreUrl'] ?? map['iosStoreUrl'] ?? map['storeUrl']
        : map['playStoreUrl'] ?? map['storeUrl'];
    final storeUrl = rawStoreUrl?.toString().trim();
    return AppUpdateConfig(
      latestVersionCode: buildNumber,
      latestVersionName: versionName.isEmpty ? '$buildNumber' : versionName,
      changelog: '${map['changelog'] ?? ''}'.trim(),
      forceUpdate: map['forceUpdate'] == true,
      storeUrl: storeUrl == null || storeUrl.isEmpty ? null : storeUrl,
    );
  }
}

class AppUpdateCandidate {
  const AppUpdateCandidate({
    required this.buildNumber,
    required this.versionName,
    required this.changelog,
    required this.forceUpdate,
    required this.source,
    this.playInfo,
    this.storeUrl,
  });

  final int buildNumber;
  final String versionName;
  final String changelog;
  final bool forceUpdate;
  final AppUpdateSource source;
  final AppUpdateInfo? playInfo;
  final String? storeUrl;
}

class AppUpdateService {
  AppUpdateService({
    this.preferences,
    DateTime Function()? now,
    UpdateChecker? checkForUpdate,
    UpdateStarter? startFlexibleUpdate,
    ImmediateUpdateStarter? startImmediateUpdate,
    UpdateCompleter? completeFlexibleUpdate,
    Stream<InstallStatus>? updateStatus,
    InstalledVersionLoader? loadInstalledVersion,
    UpdateConfigLoader? loadRemoteConfig,
    UpdateStoreLauncher? launchStore,
    bool Function()? isSupported,
    bool Function()? isIos,
  }) : _now = now ?? DateTime.now,
       _checkForUpdate = checkForUpdate ?? InAppUpdate.checkForUpdate,
       _startFlexibleUpdate =
           startFlexibleUpdate ?? InAppUpdate.startFlexibleUpdate,
       _startImmediateUpdate =
           startImmediateUpdate ?? InAppUpdate.performImmediateUpdate,
       _completeFlexibleUpdate =
           completeFlexibleUpdate ?? InAppUpdate.completeFlexibleUpdate,
       _updateStatus = updateStatus ?? InAppUpdate.installUpdateListener,
       _loadInstalledVersion = loadInstalledVersion ?? _loadInstalledAppVersion,
       _loadRemoteConfig = loadRemoteConfig ?? _loadFirestoreUpdateConfig,
       _launchStore =
           launchStore ??
           ((uri) => launchUrl(uri, mode: LaunchMode.externalApplication)),
       _isIos =
           isIos ??
           (() => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS),
       _isSupported =
           isSupported ??
           (() =>
               !kIsWeb &&
               (defaultTargetPlatform == TargetPlatform.android ||
                   defaultTargetPlatform == TargetPlatform.iOS));

  static final AppUpdateService instance = AppUpdateService();
  static const appPackageName = 'com.slawek.grelich.akwarium';
  static const appStoreSearchUrl =
      'https://apps.apple.com/pl/search?term=Akwarysta%20PRO';
  static const lastCheckKey = 'app_update_last_check_at';
  static const dismissedBuildKey = 'app_update_dismissed_build';
  static const dismissedAtKey = 'app_update_dismissed_at';
  static const requiredUpdateKey = 'app_update_required_config';
  static const checkInterval = Duration(hours: 24);
  static const dismissInterval = Duration(days: 3);
  static const sourceTimeout = Duration(seconds: 10);

  final SharedPreferences? preferences;
  final DateTime Function() _now;
  final UpdateChecker _checkForUpdate;
  final UpdateStarter _startFlexibleUpdate;
  final ImmediateUpdateStarter _startImmediateUpdate;
  final UpdateCompleter _completeFlexibleUpdate;
  final Stream<InstallStatus> _updateStatus;
  final InstalledVersionLoader _loadInstalledVersion;
  final UpdateConfigLoader _loadRemoteConfig;
  final UpdateStoreLauncher _launchStore;
  final bool Function() _isIos;
  final bool Function() _isSupported;
  bool _checkedThisSession = false;
  bool _checkInProgress = false;
  bool _needsCompletionCheck = false;
  int? _promptedBuildThisSession;
  StreamSubscription<InstallStatus>? _statusSubscription;
  final _requiredUpdate = ValueNotifier<AppUpdateCandidate?>(null);
  Future<(InstalledAppVersion, AppUpdateSourceResult<AppUpdateConfig>)>?
  _requiredCheck;
  InstalledAppVersion? _installed;

  /// Set while the installed build must not be used anymore.
  /// [ForcedUpdateGate] shows the blocking dialog for it.
  ValueListenable<AppUpdateCandidate?> get requiredUpdate => _requiredUpdate;

  static bool shouldCheck({
    required DateTime now,
    required DateTime? lastCheck,
    Duration interval = checkInterval,
  }) => lastCheck == null || now.difference(lastCheck) >= interval;

  static bool isNewerBuild({
    required int localBuild,
    required int remoteBuild,
  }) => remoteBuild > localBuild;

  static int compareSemanticVersions(String left, String right) {
    List<int> parts(String value) {
      final core = value.trim().split('+').first.split('-').first;
      return core
          .split('.')
          .take(4)
          .map((part) => int.tryParse(part) ?? 0)
          .toList(growable: true);
    }

    final leftParts = parts(left);
    final rightParts = parts(right);
    final length = leftParts.length > rightParts.length
        ? leftParts.length
        : rightParts.length;
    for (var index = 0; index < length; index++) {
      final leftPart = index < leftParts.length ? leftParts[index] : 0;
      final rightPart = index < rightParts.length ? rightParts[index] : 0;
      final comparison = leftPart.compareTo(rightPart);
      if (comparison != 0) return comparison;
    }
    return 0;
  }

  static bool shouldSnooze({
    required int candidateBuild,
    required int? dismissedBuild,
    required DateTime? dismissedAt,
    required DateTime now,
    Duration interval = dismissInterval,
    bool forceUpdate = false,
  }) {
    if (forceUpdate ||
        dismissedBuild != candidateBuild ||
        dismissedAt == null) {
      return false;
    }
    return now.difference(dismissedAt) < interval;
  }

  @visibleForTesting
  static AppUpdateCandidate? selectCandidate({
    required InstalledAppVersion installed,
    required AppUpdateInfo? playInfo,
    required AppUpdateConfig? config,
  }) {
    AppUpdateCandidate? playCandidate;
    final availableUpdate =
        playInfo?.installStatus == InstallStatus.downloaded ||
        playInfo?.updateAvailability == UpdateAvailability.updateAvailable ||
        playInfo?.updateAvailability ==
            UpdateAvailability.developerTriggeredUpdateInProgress;
    final playBuild = playInfo?.availableVersionCode;
    if (availableUpdate &&
        playBuild != null &&
        isNewerBuild(
          localBuild: installed.buildNumber,
          remoteBuild: playBuild,
        )) {
      playCandidate = AppUpdateCandidate(
        buildNumber: playBuild,
        versionName: '',
        changelog: '',
        forceUpdate: false,
        source: AppUpdateSource.play,
        playInfo: playInfo,
      );
    }

    AppUpdateCandidate? configCandidate;
    if (config != null &&
        isNewerBuild(
          localBuild: installed.buildNumber,
          remoteBuild: config.latestVersionCode,
        )) {
      configCandidate = AppUpdateCandidate(
        buildNumber: config.latestVersionCode,
        versionName: config.latestVersionName,
        changelog: config.changelog,
        forceUpdate: config.forceUpdate,
        source: AppUpdateSource.firestore,
        playInfo: playCandidate?.buildNumber == config.latestVersionCode
            ? playCandidate?.playInfo
            : null,
        storeUrl: config.storeUrl,
      );
    }

    if (configCandidate == null) return playCandidate;
    if (playCandidate == null) return configCandidate;
    return configCandidate.buildNumber >= playCandidate.buildNumber
        ? configCandidate
        : playCandidate;
  }

  Future<AppUpdateCheckResult> checkAndPrompt(
    BuildContext context, {
    bool forceCheck = false,
    bool showFeedback = false,
    bool completionOnly = false,
  }) async {
    if (!_isSupported()) {
      final result = AppUpdateCheckResult(
        state: AppUpdateCheckState.unsupported,
        play: const AppUpdateSourceResult<AppUpdateInfo>.notChecked(),
        firestore: const AppUpdateSourceResult<AppUpdateConfig>.notChecked(),
      );
      if (showFeedback && context.mounted) {
        _showCheckFeedback(context, result);
      }
      return result;
    }
    if (_checkInProgress) {
      final result = AppUpdateCheckResult(
        state: AppUpdateCheckState.skipped,
        play: const AppUpdateSourceResult<AppUpdateInfo>.notChecked(),
        firestore: const AppUpdateSourceResult<AppUpdateConfig>.notChecked(),
        skippedReason: 'check-in-progress',
      );
      if (showFeedback && context.mounted) {
        _showCheckFeedback(context, result);
      }
      return result;
    }

    _checkInProgress = true;
    try {
      final preferences =
          this.preferences ?? await SharedPreferences.getInstance();
      // A forced update is decided first; the limits below are only for
      // optional updates.
      final (installed, firestore) = await _refreshRequiredUpdate();
      final required = _requiredUpdate.value;
      if (required != null) {
        return AppUpdateCheckResult(
          state: AppUpdateCheckState.updateAvailable,
          play: const AppUpdateSourceResult<AppUpdateInfo>.notChecked(),
          firestore: firestore,
          candidate: required,
          installed: installed,
        );
      }
      if (!forceCheck && _checkedThisSession) {
        return const AppUpdateCheckResult(
          state: AppUpdateCheckState.skipped,
          play: AppUpdateSourceResult<AppUpdateInfo>.notChecked(),
          firestore: AppUpdateSourceResult<AppUpdateConfig>.notChecked(),
          skippedReason: 'checked-this-session',
        );
      }
      final now = _now();
      final lastCheck = _dateFromMilliseconds(preferences.getInt(lastCheckKey));
      if (!forceCheck && !shouldCheck(now: now, lastCheck: lastCheck)) {
        _checkedThisSession = true;
        debugPrint(
          'App update check skipped: local cooldown active until '
          '${lastCheck?.add(checkInterval)}.',
        );
        return const AppUpdateCheckResult(
          state: AppUpdateCheckState.skipped,
          play: AppUpdateSourceResult<AppUpdateInfo>.notChecked(),
          firestore: AppUpdateSourceResult<AppUpdateConfig>.notChecked(),
          skippedReason: 'cooldown',
        );
      }

      final play = _isIos()
          ? const AppUpdateSourceResult<AppUpdateInfo>.notChecked()
          : await _tryPlayCheck(installed);
      final playInfo = play.value;
      final config = firestore.value;
      final candidate = selectCandidate(
        installed: installed,
        playInfo: playInfo,
        config: config,
      );
      final result = AppUpdateCheckResult(
        state: candidate == null
            ? AppUpdateCheckState.upToDate
            : AppUpdateCheckState.updateAvailable,
        play: play,
        firestore: firestore,
        candidate: candidate,
        installed: installed,
      );
      final semanticComparison = config == null
          ? null
          : compareSemanticVersions(
              config.latestVersionName,
              installed.versionName,
            );

      debugPrint(
        'App update check: local=${installed.versionName}'
        '+${installed.buildNumber}, play='
        '${playInfo?.availableVersionCode} (${play.state.name}), config='
        '${config?.latestVersionName}'
        '+${config?.latestVersionCode} (${firestore.state.name}), '
        'semanticDelta=$semanticComparison, candidate='
        '${candidate?.versionName}+${candidate?.buildNumber}.',
      );

      // iOS has no second source: a readable but empty config means that no
      // newer version has been published.
      final nothingPublished =
          _isIos() && firestore.state == AppUpdateSourceState.unavailable;
      if (!result.hasSuccessfulSource && !nothingPublished) {
        final failedResult = AppUpdateCheckResult(
          state: AppUpdateCheckState.failed,
          play: play,
          firestore: firestore,
          installed: installed,
        );
        if (showFeedback && context.mounted) {
          _showCheckFeedback(context, failedResult);
        }
        return failedResult;
      }
      _checkedThisSession = true;
      await preferences.setInt(lastCheckKey, now.millisecondsSinceEpoch);
      if (candidate == null) {
        if (completionOnly) {
          _needsCompletionCheck = false;
        }
        if (showFeedback && context.mounted) {
          _showCheckFeedback(context, result);
        }
        return result;
      }
      if (!context.mounted) return result;

      if (candidate.playInfo?.installStatus == InstallStatus.downloaded) {
        final outcome = await startUpdate(candidate);
        if (outcome == AppUpdateStartOutcome.failed && context.mounted) {
          _showStartFailure(context, candidate);
        }
        return result;
      }
      if (completionOnly) return result;

      final dismissedBuild = preferences.getInt(dismissedBuildKey);
      final dismissedAt = _dateFromMilliseconds(
        preferences.getInt(dismissedAtKey),
      );
      if (!forceCheck &&
          (shouldSnooze(
                candidateBuild: candidate.buildNumber,
                dismissedBuild: dismissedBuild,
                dismissedAt: dismissedAt,
                now: now,
              ) ||
              _promptedBuildThisSession == candidate.buildNumber)) {
        debugPrint(
          'App update prompt skipped for build ${candidate.buildNumber}: '
          'already dismissed or shown.',
        );
        return result;
      }

      _promptedBuildThisSession = candidate.buildNumber;
      if (!context.mounted) return result;
      final shouldUpdate = await _showUpdateSheet(context, candidate);
      if (!context.mounted) return result;
      if (shouldUpdate != true) {
        await preferences.setInt(dismissedBuildKey, candidate.buildNumber);
        await preferences.setInt(dismissedAtKey, _now().millisecondsSinceEpoch);
        return result;
      }
      final outcome = await startUpdate(candidate);
      if (!context.mounted) return result;
      if (outcome == AppUpdateStartOutcome.failed) {
        _showStartFailure(context, candidate);
      } else {
        _showStartOutcome(context, outcome);
      }
      return result;
    } on Object catch (error, stackTrace) {
      _reportFailure('update check failed', error, stackTrace);
      final result = AppUpdateCheckResult(
        state: AppUpdateCheckState.failed,
        play: const AppUpdateSourceResult<AppUpdateInfo>.notChecked(),
        firestore: const AppUpdateSourceResult<AppUpdateConfig>.notChecked(),
      );
      if (showFeedback && context.mounted) {
        _showCheckFeedback(context, result);
      }
      return result;
    } finally {
      _checkInProgress = false;
    }
  }

  /// Blocks the app when the config forces a newer build. Neither the cooldown
  /// nor a dismissed optional prompt applies.
  Future<void> checkRequiredUpdate() async {
    if (!_isSupported()) return;
    try {
      await _refreshRequiredUpdate();
    } on Object catch (error, stackTrace) {
      _reportFailure('required update check failed', error, stackTrace);
    }
  }

  // Concurrent callers (app start, dashboard) share one config read.
  Future<(InstalledAppVersion, AppUpdateSourceResult<AppUpdateConfig>)>
  _refreshRequiredUpdate() => _requiredCheck ??= _readRequiredUpdate()
      .whenComplete(() => _requiredCheck = null);

  Future<(InstalledAppVersion, AppUpdateSourceResult<AppUpdateConfig>)>
  _readRequiredUpdate() async {
    final preferences =
        this.preferences ?? await SharedPreferences.getInstance();
    final installed = _installed = await _loadInstalledVersion();
    // A block seen before applies at once, even if Firestore is slow or offline.
    final stored = _storedRequiredConfig(preferences);
    if (stored != null) _applyRequiredConfig(installed, stored);

    final firestore = await _tryConfigCheck();
    if (firestore.state != AppUpdateSourceState.failed) {
      _applyRequiredConfig(installed, firestore.value);
      await _storeRequiredConfig(preferences);
    }
    return (installed, firestore);
  }

  void _applyRequiredConfig(
    InstalledAppVersion installed,
    AppUpdateConfig? config,
  ) {
    _requiredUpdate.value = config?.forceUpdate == true
        ? selectCandidate(installed: installed, playInfo: null, config: config)
        : null;
  }

  Future<void> _storeRequiredConfig(SharedPreferences preferences) async {
    final required = _requiredUpdate.value;
    if (required == null) {
      await preferences.remove(requiredUpdateKey);
      return;
    }
    await preferences.setString(
      requiredUpdateKey,
      jsonEncode({
        'latestVersionCode': required.buildNumber,
        'latestVersionName': required.versionName,
        'changelog': required.changelog,
        'forceUpdate': true,
        'storeUrl': required.storeUrl,
      }),
    );
  }

  static AppUpdateConfig? _storedRequiredConfig(SharedPreferences preferences) {
    final raw = preferences.getString(requiredUpdateKey);
    if (raw == null) return null;
    try {
      return AppUpdateConfig.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } on Object catch (error) {
      debugPrint('Stored required app update is unreadable: $error');
      return null;
    }
  }

  /// Starts the update required by [requiredUpdate]. Google Play is asked only
  /// now, so showing the block never waits for it.
  Future<AppUpdateStartOutcome> startRequiredUpdate() async {
    final required = _requiredUpdate.value;
    final installed = _installed;
    if (required == null || installed == null) {
      return AppUpdateStartOutcome.failed;
    }
    final playInfo = _isIos() ? null : (await _tryPlayCheck(installed)).value;
    return startUpdate(
      AppUpdateCandidate(
        buildNumber: required.buildNumber,
        versionName: required.versionName,
        changelog: required.changelog,
        forceUpdate: true,
        source: required.source,
        storeUrl: required.storeUrl,
        playInfo: selectCandidate(
          installed: installed,
          playInfo: playInfo,
          config: null,
        )?.playInfo,
      ),
    );
  }

  Future<AppUpdateSourceResult<AppUpdateInfo>> _tryPlayCheck(
    InstalledAppVersion installed,
  ) async {
    try {
      final info = await _checkForUpdate().timeout(sourceTimeout);
      debugPrint(
        'Google Play update check: availability=${info.updateAvailability}, '
        'availableBuild=${info.availableVersionCode}, '
        'localBuild=${installed.buildNumber}, '
        'flexible=${info.flexibleUpdateAllowed}, '
        'immediate=${info.immediateUpdateAllowed}.',
      );
      return AppUpdateSourceResult.success(info);
    } on Object catch (error, stackTrace) {
      debugPrint('Google Play update check failed safely: $error\n$stackTrace');
      return AppUpdateSourceResult.failed(error);
    }
  }

  Future<AppUpdateSourceResult<AppUpdateConfig>> _tryConfigCheck() async {
    try {
      final config = await _loadRemoteConfig().timeout(sourceTimeout);
      if (config == null) {
        debugPrint('Firestore app update config is missing or disabled.');
        return const AppUpdateSourceResult.unavailable();
      }
      return AppUpdateSourceResult.success(config);
    } on Object catch (error, stackTrace) {
      final cause = error is FirebaseException
          ? error.code
          : '${error.runtimeType}';
      _reportFailure(
        'reading Firestore update config failed ($cause)',
        error,
        stackTrace,
      );
      return AppUpdateSourceResult.failed(error);
    }
  }

  static void _reportFailure(
    String reason,
    Object error,
    StackTrace stackTrace,
  ) {
    debugPrint('App update: $reason: $error\n$stackTrace');
    CrashReporting.instance.record(
      error,
      stackTrace,
      reason: 'app_update: $reason',
    );
  }

  Future<void> handleAppResumed(BuildContext context) async {
    if (_needsCompletionCheck) {
      await checkAndPrompt(
        context,
        forceCheck: true,
        showFeedback: true,
        completionOnly: true,
      );
    }
  }

  void _showCheckFeedback(BuildContext context, AppUpdateCheckResult result) {
    final l10n = AppLocalizations.of(context)!;
    final message = switch (result.state) {
      AppUpdateCheckState.unsupported => l10n.appUpdateUnsupported,
      AppUpdateCheckState.failed => l10n.appUpdateCheckFailed,
      AppUpdateCheckState.upToDate => l10n.appUpdateLatest,
      AppUpdateCheckState.skipped => l10n.appUpdateCheckInProgress,
      AppUpdateCheckState.updateAvailable => null,
    };
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String _outcomeMessage(
    AppLocalizations l10n,
    AppUpdateStartOutcome outcome,
  ) => switch (outcome) {
    AppUpdateStartOutcome.flexibleStarted => l10n.appUpdateDownloading,
    AppUpdateStartOutcome.storeOpened =>
      _isIos() ? l10n.appUpdateStoreOpenedAppStore : l10n.appUpdateStoreOpened,
    AppUpdateStartOutcome.failed =>
      _isIos() ? l10n.appUpdateStartFailedAppStore : l10n.appUpdateStartFailed,
  };

  void _showStartOutcome(BuildContext context, AppUpdateStartOutcome outcome) {
    final message = _outcomeMessage(AppLocalizations.of(context)!, outcome);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showStartFailure(BuildContext context, AppUpdateCandidate candidate) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isIos()
              ? l10n.appUpdateStartFailedAppStore
              : l10n.appUpdateStartFailed,
        ),
        action: SnackBarAction(
          label: l10n.retry,
          onPressed: () => unawaited(_retryUpdate(context, candidate)),
        ),
      ),
    );
  }

  Future<void> _retryUpdate(
    BuildContext context,
    AppUpdateCandidate candidate,
  ) async {
    final outcome = await startUpdate(candidate);
    if (!context.mounted) return;
    if (outcome == AppUpdateStartOutcome.failed) {
      _showStartFailure(context, candidate);
    } else {
      _showStartOutcome(context, outcome);
    }
  }

  Future<bool?> _showUpdateSheet(
    BuildContext context,
    AppUpdateCandidate candidate,
  ) => showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => SafeArea(
      child: _UpdateCard(
        candidate: candidate,
        onLater: () => Navigator.pop(context, false),
        onUpdate: () => Navigator.pop(context, true),
      ),
    ),
  );

  Future<AppUpdateStartOutcome> startUpdate(
    AppUpdateCandidate candidate,
  ) async {
    final playInfo = candidate.playInfo;
    if (playInfo?.installStatus == InstallStatus.downloaded) {
      return await _completeDownloadedUpdate()
          ? AppUpdateStartOutcome.flexibleStarted
          : AppUpdateStartOutcome.failed;
    }
    if (!_isIos()) {
      try {
        if (candidate.forceUpdate && playInfo?.immediateUpdateAllowed == true) {
          final result = await _startImmediateUpdate();
          if (result == AppUpdateResult.success) {
            _needsCompletionCheck = true;
            return AppUpdateStartOutcome.flexibleStarted;
          }
        } else if (playInfo?.flexibleUpdateAllowed == true) {
          final result = await _startFlexibleUpdate();
          if (result == AppUpdateResult.success) {
            _needsCompletionCheck = true;
            _listenForFlexibleUpdateCompletion();
            return AppUpdateStartOutcome.flexibleStarted;
          }
        }
      } on Object catch (error, stackTrace) {
        debugPrint(
          'Starting in-app update failed; opening Google Play: '
          '$error\n$stackTrace',
        );
      }
    }

    final uri = _storeUri(candidate);
    if (uri == null || !uri.hasScheme) {
      debugPrint('Invalid app update store URL for ${candidate.buildNumber}.');
      return AppUpdateStartOutcome.failed;
    }
    try {
      final opened = await _launchStore(uri);
      if (!opened) {
        debugPrint('Could not open the app update store URL: $uri');
        return AppUpdateStartOutcome.failed;
      }
      return AppUpdateStartOutcome.storeOpened;
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Opening the app update store URL failed: $uri\n'
        '$error\n$stackTrace',
      );
      return AppUpdateStartOutcome.failed;
    }
  }

  Uri? _storeUri(AppUpdateCandidate candidate) {
    final configuredUrl = candidate.storeUrl?.trim();
    if (_isIos()) {
      final configuredUri = configuredUrl == null || configuredUrl.isEmpty
          ? null
          : Uri.tryParse(configuredUrl);
      if (configuredUri != null && _isAppleStoreUri(configuredUri)) {
        return configuredUri;
      }
      return Uri.parse(appStoreSearchUrl);
    }
    final rawUrl = configuredUrl == null || configuredUrl.isEmpty
        ? 'https://play.google.com/store/apps/details?id=$appPackageName'
        : configuredUrl;
    return Uri.tryParse(rawUrl);
  }

  static bool _isAppleStoreUri(Uri uri) =>
      uri.scheme == 'itms-apps' ||
      ((uri.scheme == 'https' || uri.scheme == 'http') &&
          (uri.host == 'apps.apple.com' || uri.host == 'itunes.apple.com'));

  void _listenForFlexibleUpdateCompletion() {
    _statusSubscription ??= _updateStatus.listen(
      (status) async {
        if (status != InstallStatus.downloaded) return;
        await _completeDownloadedUpdate();
      },
      onError: (Object error, StackTrace stackTrace) {
        _needsCompletionCheck = true;
        debugPrint(
          'Listening for app update status failed: $error\n$stackTrace',
        );
      },
    );
  }

  Future<bool> _completeDownloadedUpdate() async {
    try {
      await _completeFlexibleUpdate();
      _needsCompletionCheck = false;
      return true;
    } on Object catch (error, stackTrace) {
      _needsCompletionCheck = true;
      debugPrint('Completing flexible app update failed: $error\n$stackTrace');
      return false;
    } finally {
      await _statusSubscription?.cancel();
      _statusSubscription = null;
    }
  }

  static DateTime? _dateFromMilliseconds(int? milliseconds) =>
      milliseconds == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(milliseconds);

  static Future<InstalledAppVersion> _loadInstalledAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final buildNumber = int.tryParse(packageInfo.buildNumber);
    if (buildNumber == null) {
      throw StateError(
        'Invalid app buildNumber from PackageInfo: '
        '${packageInfo.buildNumber}.',
      );
    }
    return InstalledAppVersion(
      versionName: packageInfo.version,
      buildNumber: buildNumber,
    );
  }

  static Future<AppUpdateConfig?> _loadFirestoreUpdateConfig() {
    final collection = FirebaseFirestore.instance.collection('app_config');
    return loadConfigFromDocuments(
      forIos: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS,
      readDocument: (documentId) async =>
          (await collection.doc(documentId).get()).data(),
    );
  }

  /// `ios_update` is an optional override of `android_update`, used on iOS only.
  @visibleForTesting
  static Future<AppUpdateConfig?> loadConfigFromDocuments({
    required bool forIos,
    required UpdateConfigDocumentReader readDocument,
  }) async {
    final documentIds = forIos
        ? const ['ios_update', 'android_update']
        : const ['android_update'];
    for (final documentId in documentIds) {
      final Map<String, dynamic>? data;
      try {
        data = await readDocument(documentId);
      } on FirebaseException catch (error, stackTrace) {
        if (documentId != 'ios_update' || error.code != 'permission-denied') {
          debugPrint('App update: cannot read app_config/$documentId.');
          rethrow;
        }
        _reportFailure(
          'app_config/$documentId denied by rules, using android_update',
          error,
          stackTrace,
        );
        continue;
      }
      if (data == null) {
        debugPrint('App update: app_config/$documentId does not exist.');
        continue;
      }
      final config = AppUpdateConfig.fromMap(data, forIos: forIos);
      if (config != null) return config;
      _reportFailure(
        'app_config/$documentId has no valid latestVersionCode',
        FormatException(
          'latestVersionCode: ${data['latestVersionCode']?.runtimeType}',
        ),
        StackTrace.current,
      );
    }
    return null;
  }
}

/// Wraps the app so a forced update blocks every screen, including login. The
/// config is read at start and after each resume until it asks for a block.
class ForcedUpdateGate extends StatefulWidget {
  const ForcedUpdateGate({
    required this.service,
    required this.builder,
    super.key,
  });

  final AppUpdateService service;

  /// Builds the app; [observer] must be in its `navigatorObservers`.
  final Widget Function(NavigatorObserver observer) builder;

  @override
  State<ForcedUpdateGate> createState() => _ForcedUpdateGateState();
}

class _ForcedUpdateGateState extends State<ForcedUpdateGate>
    with WidgetsBindingObserver {
  late final _observer = _RequiredUpdateNavigatorObserver(widget.service);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.service.requiredUpdate.addListener(_observer.scheduleSync);
    unawaited(widget.service.checkRequiredUpdate());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        widget.service.requiredUpdate.value == null) {
      unawaited(widget.service.checkRequiredUpdate());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.service.requiredUpdate.removeListener(_observer.scheduleSync);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_observer);
}

/// Keeps the blocking dialog as the top route. `pushReplacement` after login,
/// `pushNamedAndRemoveUntil` or a stray `pop` would otherwise remove it.
class _RequiredUpdateNavigatorObserver extends NavigatorObserver {
  _RequiredUpdateNavigatorObserver(this.service);

  final AppUpdateService service;
  Route<void>? _dialog;
  bool _syncScheduled = false;

  void scheduleSync() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    // The navigator cannot be changed while it is reporting a change.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      _sync();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _sync() {
    final navigator = this.navigator;
    if (navigator == null) return;
    final required = service.requiredUpdate.value != null;
    final dialog = _dialog;
    if (required && dialog != null && dialog.isCurrent) return;
    _dialog = null;
    if (dialog != null && dialog.isActive) navigator.removeRoute(dialog);
    if (!required) return;
    final route = DialogRoute<void>(
      context: navigator.context,
      barrierDismissible: false,
      barrierColor: Colors.black87,
      builder: (_) => _RequiredUpdateDialog(service: service),
    );
    _dialog = route;
    unawaited(navigator.push(route));
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      scheduleSync();

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      scheduleSync();

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      scheduleSync();

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      scheduleSync();
}

class _RequiredUpdateDialog extends StatefulWidget {
  const _RequiredUpdateDialog({required this.service});

  final AppUpdateService service;

  @override
  State<_RequiredUpdateDialog> createState() => _RequiredUpdateDialogState();
}

class _RequiredUpdateDialogState extends State<_RequiredUpdateDialog> {
  AppUpdateStartOutcome? _outcome;
  bool _busy = false;

  Future<void> _update() async {
    setState(() => _busy = true);
    final outcome = await widget.service.startRequiredUpdate();
    if (!mounted) return;
    // The dialog stays: only a newer installed build lifts the block.
    setState(() {
      _busy = false;
      _outcome = outcome;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: ValueListenableBuilder<AppUpdateCandidate?>(
            valueListenable: widget.service.requiredUpdate,
            builder: (context, candidate, _) {
              if (candidate == null) return const SizedBox.shrink();
              final outcome = _outcome;
              return _UpdateCard(
                candidate: candidate,
                onUpdate: _busy ? null : _update,
                status: outcome == null
                    ? null
                    : widget.service._outcomeMessage(
                        AppLocalizations.of(context)!,
                        outcome,
                      ),
                failed: outcome == AppUpdateStartOutcome.failed,
              );
            },
          ),
        ),
      ),
    ),
  );
}

/// Update details. Without [onLater] the update cannot be postponed.
class _UpdateCard extends StatelessWidget {
  const _UpdateCard({
    required this.candidate,
    required this.onUpdate,
    this.onLater,
    this.status,
    this.failed = false,
  });

  final AppUpdateCandidate candidate;
  final VoidCallback? onUpdate;
  final VoidCallback? onLater;
  final String? status;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final version = candidate.versionName.trim().isEmpty
        ? l10n.appUpdateBuild(candidate.buildNumber)
        : candidate.versionName;
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: const Color(0xFF071924),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF22D3EE).withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00E5FF).withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onLater != null) ...[
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF14B8A6).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.system_update_alt,
                  color: Color(0xFF22D3EE),
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      candidate.forceUpdate
                          ? l10n.appUpdateRequiredTitle
                          : l10n.appUpdateTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.appUpdateVersion(version),
                      style: const TextStyle(
                        color: Color(0xFF67E8F9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            candidate.forceUpdate
                ? l10n.appUpdateRequiredDescription
                : l10n.appUpdateDescription,
            style: const TextStyle(color: Color(0xFFCBD5E1), height: 1.4),
          ),
          if (candidate.changelog.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              constraints: const BoxConstraints(maxHeight: 150),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0B2230),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SingleChildScrollView(
                child: Text(
                  candidate.changelog,
                  style: const TextStyle(
                    color: Color(0xFFE2E8F0),
                    height: 1.35,
                  ),
                ),
              ),
            ),
          ],
          if (status case final message?) ...[
            const SizedBox(height: 14),
            Text(
              message,
              style: TextStyle(
                color: failed
                    ? const Color(0xFFFCA5A5)
                    : const Color(0xFF67E8F9),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (onLater case final later?)
            TextButton(
              onPressed: later,
              child: Text(
                l10n.laterAction,
                style: const TextStyle(color: Color(0xFFCBD5E1)),
              ),
            ),
          FilledButton.icon(
            onPressed: onUpdate,
            style: FilledButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.system_update_alt),
            label: Text(failed ? l10n.retry : l10n.updateNowAction),
          ),
        ],
      ),
    );
  }
}
