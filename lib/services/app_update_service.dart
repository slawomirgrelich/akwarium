import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

typedef UpdateChecker = Future<AppUpdateInfo> Function();
typedef UpdateStarter = Future<AppUpdateResult> Function();
typedef ImmediateUpdateStarter = Future<AppUpdateResult> Function();
typedef UpdateCompleter = Future<void> Function();
typedef InstalledVersionLoader = Future<InstalledAppVersion> Function();
typedef UpdateConfigLoader = Future<AppUpdateConfig?> Function();
typedef UpdateStoreLauncher = Future<bool> Function(Uri uri);

enum AppUpdateSource { play, firestore }

enum AppUpdateStartOutcome { flexibleStarted, storeOpened, failed }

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

  static AppUpdateConfig? fromMap(Map<String, dynamic>? map) {
    if (map == null) return null;
    final rawBuild = map['latestVersionCode'];
    final buildNumber = rawBuild is int
        ? rawBuild
        : rawBuild is num
        ? rawBuild.toInt()
        : int.tryParse('$rawBuild');
    if (buildNumber == null) return null;
    final versionName = '${map['latestVersionName'] ?? ''}'.trim();
    return AppUpdateConfig(
      latestVersionCode: buildNumber,
      latestVersionName: versionName.isEmpty ? '$buildNumber' : versionName,
      changelog: '${map['changelog'] ?? ''}'.trim(),
      forceUpdate: map['forceUpdate'] == true,
      storeUrl: map['storeUrl']?.toString(),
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
       _isSupported =
           isSupported ??
           (() => !kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  static final AppUpdateService instance = AppUpdateService();
  static const appPackageName = 'com.slawek.grelich.akwarium';
  static const lastCheckKey = 'app_update_last_check_at';
  static const dismissedBuildKey = 'app_update_dismissed_build';
  static const dismissedAtKey = 'app_update_dismissed_at';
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
  final bool Function() _isSupported;
  bool _checkedThisSession = false;
  int? _promptedBuildThisSession;
  StreamSubscription<InstallStatus>? _statusSubscription;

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

  Future<void> checkAndPrompt(BuildContext context) async {
    if (_checkedThisSession || !_isSupported()) return;
    _checkedThisSession = true;

    try {
      final preferences =
          this.preferences ?? await SharedPreferences.getInstance();
      final now = _now();
      final lastCheck = _dateFromMilliseconds(preferences.getInt(lastCheckKey));
      if (!shouldCheck(now: now, lastCheck: lastCheck)) {
        debugPrint(
          'App update check skipped: local cooldown active until '
          '${lastCheck?.add(checkInterval)}.',
        );
        return;
      }

      final installed = await _loadInstalledVersion();
      final results = await Future.wait<Object?>([
        _tryPlayCheck(installed),
        _tryConfigCheck(),
      ]);
      final playInfo = results[0] as AppUpdateInfo?;
      final config = results[1] as AppUpdateConfig?;
      final candidate = selectCandidate(
        installed: installed,
        playInfo: playInfo,
        config: config,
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
        '${playInfo?.availableVersionCode}, config='
        '${config?.latestVersionName}'
        '+${config?.latestVersionCode}, semanticDelta='
        '$semanticComparison, candidate='
        '${candidate?.versionName}+${candidate?.buildNumber}.',
      );

      await preferences.setInt(lastCheckKey, now.millisecondsSinceEpoch);
      if (!context.mounted || candidate == null) return;

      if (candidate.playInfo?.installStatus == InstallStatus.downloaded) {
        await _completeDownloadedUpdate();
        return;
      }

      final dismissedBuild = preferences.getInt(dismissedBuildKey);
      final dismissedAt = _dateFromMilliseconds(
        preferences.getInt(dismissedAtKey),
      );
      if (shouldSnooze(
            candidateBuild: candidate.buildNumber,
            dismissedBuild: dismissedBuild,
            dismissedAt: dismissedAt,
            now: now,
            forceUpdate: candidate.forceUpdate,
          ) ||
          _promptedBuildThisSession == candidate.buildNumber) {
        debugPrint(
          'App update prompt skipped for build ${candidate.buildNumber}: '
          'already dismissed or shown.',
        );
        return;
      }

      _promptedBuildThisSession = candidate.buildNumber;
      final shouldUpdate = await _showUpdateSheet(context, candidate);
      if (!context.mounted) return;
      if (shouldUpdate != true) {
        if (!candidate.forceUpdate) {
          await preferences.setInt(dismissedBuildKey, candidate.buildNumber);
          await preferences.setInt(
            dismissedAtKey,
            _now().millisecondsSinceEpoch,
          );
        }
        return;
      }
      final outcome = await startUpdate(candidate);
      if (!context.mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final messenger = ScaffoldMessenger.of(context);
      final message = switch (outcome) {
        AppUpdateStartOutcome.flexibleStarted => l10n.appUpdateDownloading,
        AppUpdateStartOutcome.storeOpened => l10n.appUpdateStoreOpened,
        AppUpdateStartOutcome.failed => l10n.appUpdateStartFailed,
      };
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } on Object catch (error, stackTrace) {
      debugPrint('App update check failed safely: $error\n$stackTrace');
    }
  }

  Future<AppUpdateInfo?> _tryPlayCheck(InstalledAppVersion installed) async {
    try {
      final info = await _checkForUpdate().timeout(sourceTimeout);
      debugPrint(
        'Google Play update check: availability=${info.updateAvailability}, '
        'availableBuild=${info.availableVersionCode}, '
        'localBuild=${installed.buildNumber}, '
        'flexible=${info.flexibleUpdateAllowed}, '
        'immediate=${info.immediateUpdateAllowed}.',
      );
      return info;
    } on Object catch (error, stackTrace) {
      debugPrint('Google Play update check failed safely: $error\n$stackTrace');
      return null;
    }
  }

  Future<AppUpdateConfig?> _tryConfigCheck() async {
    try {
      final config = await _loadRemoteConfig().timeout(sourceTimeout);
      if (config == null) {
        debugPrint('Firestore app update config is missing or disabled.');
      }
      return config;
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Firestore app update config failed safely: $error\n$stackTrace',
      );
      return null;
    }
  }

  Future<bool?> _showUpdateSheet(
    BuildContext context,
    AppUpdateCandidate candidate,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: !candidate.forceUpdate,
      enableDrag: !candidate.forceUpdate,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        final version = candidate.versionName.trim().isEmpty
            ? l10n.appUpdateBuild(candidate.buildNumber)
            : candidate.versionName;
        return SafeArea(
          child: Container(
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
                const SizedBox(height: 20),
                if (!candidate.forceUpdate)
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(
                      l10n.laterAction,
                      style: const TextStyle(color: Color(0xFFCBD5E1)),
                    ),
                  ),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.system_update_alt),
                  label: Text(l10n.updateNowAction),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<AppUpdateStartOutcome> startUpdate(
    AppUpdateCandidate candidate,
  ) async {
    final playInfo = candidate.playInfo;
    try {
      if (candidate.forceUpdate && playInfo?.immediateUpdateAllowed == true) {
        final result = await _startImmediateUpdate();
        if (result == AppUpdateResult.success) {
          return AppUpdateStartOutcome.flexibleStarted;
        }
      } else if (playInfo?.flexibleUpdateAllowed == true) {
        final result = await _startFlexibleUpdate();
        if (result == AppUpdateResult.success) {
          _listenForFlexibleUpdateCompletion();
          return AppUpdateStartOutcome.flexibleStarted;
        }
      }
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Starting in-app update failed; opening Play Store: '
        '$error\n$stackTrace',
      );
    }

    final storeUrl = candidate.storeUrl?.trim();
    final uri = Uri.parse(
      storeUrl == null || storeUrl.isEmpty
          ? 'https://play.google.com/store/apps/details?id=$appPackageName'
          : storeUrl,
    );
    final opened = await _launchStore(uri);
    if (!opened) {
      debugPrint('Could not open the Google Play update URL: $uri');
      return AppUpdateStartOutcome.failed;
    }
    return AppUpdateStartOutcome.storeOpened;
  }

  void _listenForFlexibleUpdateCompletion() {
    _statusSubscription ??= _updateStatus.listen(
      (status) async {
        if (status != InstallStatus.downloaded) return;
        await _completeDownloadedUpdate();
      },
      onError: (Object error, StackTrace stackTrace) => debugPrint(
        'Listening for app update status failed: $error\n$stackTrace',
      ),
    );
  }

  Future<void> _completeDownloadedUpdate() async {
    try {
      await _completeFlexibleUpdate();
    } on Object catch (error, stackTrace) {
      debugPrint('Completing flexible app update failed: $error\n$stackTrace');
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
        'Invalid Android buildNumber from PackageInfo: '
        '${packageInfo.buildNumber}.',
      );
    }
    return InstalledAppVersion(
      versionName: packageInfo.version,
      buildNumber: buildNumber,
    );
  }

  static Future<AppUpdateConfig?> _loadFirestoreUpdateConfig() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('app_config')
        .doc('android_update')
        .get();
    if (!snapshot.exists) return null;
    return AppUpdateConfig.fromMap(snapshot.data());
  }
}
