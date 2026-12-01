import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/pro_access_service.dart';
import '../local_reminder_service.dart';
import '../widgets/pro_paywall_dialog.dart';
import '../l10n/app_localizations.dart';
import 'reminders_screen.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  static const _remindersKey = 'notifications_reminders_enabled';
  static const _waterTestsKey = 'notifications_water_tests_enabled';
  static const _weeklySummaryKey = 'notifications_weekly_summary_enabled';

  bool _remindersEnabled = true;
  bool _waterTestsEnabled = true;
  bool _weeklySummaryEnabled = false;
  NotificationDiagnostics? _diagnostics;
  bool _diagnosticsLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _loadDiagnostics();
  }

  Future<void> _loadPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _remindersEnabled = preferences.getBool(_remindersKey) ?? true;
      _waterTestsEnabled = preferences.getBool(_waterTestsKey) ?? true;
      _weeklySummaryEnabled = preferences.getBool(_weeklySummaryKey) ?? false;
    });
  }

  Future<void> _setPreference({
    required String key,
    required bool value,
    required VoidCallback update,
  }) async {
    setState(update);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(key, value);
    if (key == _remindersKey && !value) {
      await LocalReminderService.instance.cancelAll();
    }
  }

  Future<void> _loadDiagnostics() async {
    setState(() => _diagnosticsLoading = true);
    final diagnostics = await LocalReminderService.instance.diagnostics();
    if (!mounted) return;
    setState(() {
      _diagnostics = diagnostics;
      _diagnosticsLoading = false;
    });
  }

  Future<void> _requestExactAlarms() async {
    await LocalReminderService.instance.requestExactAlarmsPermission();
    if (mounted) await _loadDiagnostics();
  }

  Future<void> _sendTestNotification() async {
    await LocalReminderService.instance.scheduleTest();
    if (mounted) await _loadDiagnostics();
  }

  void _showProRequiredDialog() => ProPaywallDialog.show(
    context,
    headline: AppLocalizations.of(context)!.proFeatureTrialHeadline,
  );

  Widget _titleWithProBadge(String title, bool isProUser) => Row(
    children: [
      Expanded(child: Text(title)),
      if (!isProUser) const SizedBox(width: 8),
      if (!isProUser) const ProBadge(compact: true),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isProUser = context.watch<ProAccessService>().isProUser;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationSettings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: _titleWithProBadge(l10n.taskReminders, isProUser),
                  subtitle: Text(l10n.taskRemindersSubtitle),
                  value: isProUser && _remindersEnabled,
                  onChanged: (value) {
                    if (!isProUser) {
                      _showProRequiredDialog();
                      return;
                    }
                    _setPreference(
                      key: _remindersKey,
                      value: value,
                      update: () => _remindersEnabled = value,
                    );
                  },
                ),
                SwitchListTile(
                  title: _titleWithProBadge(l10n.waterTestReminders, isProUser),
                  subtitle: Text(l10n.waterTestRemindersSubtitle),
                  value: isProUser && _waterTestsEnabled,
                  onChanged: (value) {
                    if (!isProUser) {
                      _showProRequiredDialog();
                      return;
                    }
                    _setPreference(
                      key: _waterTestsKey,
                      value: value,
                      update: () => _waterTestsEnabled = value,
                    );
                  },
                ),
                SwitchListTile(
                  title: _titleWithProBadge(l10n.weeklySummary, isProUser),
                  subtitle: Text(l10n.weeklySummarySubtitle),
                  value: isProUser && _weeklySummaryEnabled,
                  onChanged: (value) {
                    if (!isProUser) {
                      _showProRequiredDialog();
                      return;
                    }
                    _setPreference(
                      key: _weeklySummaryKey,
                      value: value,
                      update: () => _weeklySummaryEnabled = value,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: isProUser
                ? () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(builder: (_) => const RemindersScreen()),
                  )
                : _showProRequiredDialog,
            icon: const Icon(Icons.checklist_outlined),
            label: Text(l10n.manageTaskReminders),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.notificationDiagnosticsTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.refreshNotificationDiagnostics,
                        onPressed: _diagnosticsLoading
                            ? null
                            : _loadDiagnostics,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                  if (_diagnosticsLoading || _diagnostics == null)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else ...[
                    _DiagnosticStatusRow(
                      label: l10n.notificationPermissionStatus,
                      active: _diagnostics!.notificationsEnabled,
                    ),
                    _DiagnosticStatusRow(
                      label: l10n.exactAlarmPermissionStatus,
                      active: _diagnostics!.exactAlarmsEnabled,
                    ),
                    _DiagnosticValueRow(
                      label: l10n.deviceTimezone,
                      value: _diagnostics!.timezone,
                    ),
                    _DiagnosticValueRow(
                      label: l10n.pendingNotificationsCount,
                      value: '${_diagnostics!.pendingCount}',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _requestExactAlarms,
                          icon: const Icon(Icons.alarm),
                          label: Text(l10n.enableExactAlarms),
                        ),
                        FilledButton.icon(
                          onPressed: _sendTestNotification,
                          icon: const Icon(Icons.notifications_active),
                          label: Text(l10n.sendTestNotification),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isProUser
                ? l10n.proNotificationsNote
                : l10n.proNotificationsRequired,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DiagnosticStatusRow extends StatelessWidget {
  const _DiagnosticStatusRow({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(
            active ? Icons.check_circle : Icons.warning_amber_rounded,
            color: active
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.error,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text(
            active
                ? AppLocalizations.of(context)!.diagnosticActive
                : AppLocalizations.of(context)!.diagnosticInactive,
            style: TextStyle(
              color: active
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.error,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DiagnosticValueRow extends StatelessWidget {
  const _DiagnosticValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
