import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

typedef UpdateChecker = Future<AppUpdateInfo> Function();
typedef UpdateStarter = Future<AppUpdateResult> Function();
typedef UpdateCompleter = Future<void> Function();

class AppUpdateService {
  AppUpdateService({
    this.preferences,
    DateTime Function()? now,
    UpdateChecker? checkForUpdate,
    UpdateStarter? startFlexibleUpdate,
    UpdateCompleter? completeFlexibleUpdate,
    Stream<InstallStatus>? updateStatus,
    bool Function()? isSupported,
  })  : _now = now ?? DateTime.now,
        _checkForUpdate = checkForUpdate ?? InAppUpdate.checkForUpdate,
        _startFlexibleUpdate =
            startFlexibleUpdate ?? InAppUpdate.startFlexibleUpdate,
        _completeFlexibleUpdate =
            completeFlexibleUpdate ?? InAppUpdate.completeFlexibleUpdate,
        _updateStatus = updateStatus ?? InAppUpdate.installUpdateListener,
        _isSupported = isSupported ??
            (() =>
                !kDebugMode &&
                !kIsWeb &&
                defaultTargetPlatform == TargetPlatform.android);

  static final AppUpdateService instance = AppUpdateService();
  static const lastCheckKey = 'app_update_last_check_at';
  static const checkInterval = Duration(days: 7);

  final SharedPreferences? preferences;
  final DateTime Function() _now;
  final UpdateChecker _checkForUpdate;
  final UpdateStarter _startFlexibleUpdate;
  final UpdateCompleter _completeFlexibleUpdate;
  final Stream<InstallStatus> _updateStatus;
  final bool Function() _isSupported;
  bool _checkedThisSession = false;
  StreamSubscription<InstallStatus>? _statusSubscription;

  static bool shouldCheck({
    required DateTime now,
    required DateTime? lastCheck,
    Duration interval = checkInterval,
  }) =>
      lastCheck == null || now.difference(lastCheck) >= interval;

  Future<void> checkAndPrompt(BuildContext context) async {
    if (_checkedThisSession || !_isSupported()) return;
    _checkedThisSession = true;
    try {
      final prefs = preferences ?? await SharedPreferences.getInstance();
      final lastCheckMilliseconds = prefs.getInt(lastCheckKey);
      final lastCheck = lastCheckMilliseconds == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(lastCheckMilliseconds);
      final now = _now();
      if (!shouldCheck(now: now, lastCheck: lastCheck)) return;
      await prefs.setInt(lastCheckKey, now.millisecondsSinceEpoch);
      final info = await _checkForUpdate();
      final updateAvailable =
          info.updateAvailability == UpdateAvailability.updateAvailable ||
              info.updateAvailability ==
                  UpdateAvailability.developerTriggeredUpdateInProgress;
      if (!updateAvailable || !info.flexibleUpdateAllowed || !context.mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context)!;
      final shouldUpdate = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.appUpdateTitle),
          content: Text(l10n.appUpdateDescription),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.laterAction),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.updateNowAction),
            ),
          ],
        ),
      );
      if (shouldUpdate != true || !context.mounted) return;
      final result = await _startFlexibleUpdate();
      if (result != AppUpdateResult.success) return;
      _statusSubscription ??= _updateStatus.listen(
        (status) async {
          if (status != InstallStatus.downloaded) return;
          try {
            await _completeFlexibleUpdate();
          } on Object catch (error, stackTrace) {
            debugPrint(
              'Completing flexible app update failed: $error\n$stackTrace',
            );
          } finally {
            await _statusSubscription?.cancel();
            _statusSubscription = null;
          }
        },
        onError: (Object error, StackTrace stackTrace) => debugPrint(
          'Listening for app update status failed: $error\n$stackTrace',
        ),
      );
    } on Object catch (error, stackTrace) {
      debugPrint('App update check failed safely: $error\n$stackTrace');
    }
  }
}
