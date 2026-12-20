import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/tank_care_schedule.dart';
import '../services/care_reminder_sync.dart';
import '../services/pro_access_service.dart';
import '../services/tank_care_schedule_service.dart';
import '../utils/app_snackbar.dart';
import 'pro_paywall_dialog.dart';
import '../models/paywall_telemetry_models.dart';
import '../services/review_prompt_service.dart';

/// Validates the water change interval field (1–30 days).
String? validateCareInterval(String? value, AppLocalizations l10n) {
  final days = int.tryParse(value?.trim() ?? '');
  if (days == null ||
      days < TankCareSchedule.minIntervalDays ||
      days > TankCareSchedule.maxIntervalDays) {
    return l10n.careIntervalError;
  }
  return null;
}

String careIntervalLabel(AppLocalizations l10n, int days) =>
    days == 1 ? l10n.careIntervalDaily : l10n.careIntervalDays(days);

/// Opens the care schedule editor for one tank and saves through [store].
Future<TankCareSchedule?> showTankCareScheduleEditor(
  BuildContext context, {
  required String tankId,
  required String tankName,
  TankCareScheduleStore? store,
}) async {
  final careStore = store ?? TankCareScheduleStore.instance;
  final initial = await careStore.load(tankId);
  if (!context.mounted) return null;
  final isPro = context.read<ProAccessService?>()?.isProUser ?? false;
  final result = await Navigator.of(context).push<TankCareSchedule>(
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(tankName)),
        body: SafeArea(
          child: TankCareScheduleForm(initial: initial, isPro: isPro),
        ),
      ),
    ),
  );
  if (result == null || !context.mounted) return null;
  final l10n = AppLocalizations.of(context)!;
  final write = await careStore.save(result);
  CareReminderCoordinator.instance.requestSync();
  if (context.mounted) {
    context.showAppSnackBar(
      SnackBar(
        content: Text(write.synced ? l10n.careSaved : l10n.careSavedOffline),
      ),
    );
  }
  return write.value;
}

/// Editor for a tank's water change plan and reminder preferences. Pops the
/// edited schedule; never blocks editing of existing data on the Free plan.
class TankCareScheduleForm extends StatefulWidget {
  const TankCareScheduleForm({
    required this.initial,
    required this.isPro,
    this.onSubmit,
    this.clock,
    super.key,
  });

  final TankCareSchedule initial;
  final bool isPro;

  /// Defaults to popping the route with the result.
  final ValueChanged<TankCareSchedule>? onSubmit;
  final DateTime Function()? clock;

  @override
  State<TankCareScheduleForm> createState() => _TankCareScheduleFormState();
}

class _TankCareScheduleFormState extends State<TankCareScheduleForm>
    with ReviewPromptFormGuard {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _interval;
  late bool _noSchedule;
  late DateTime _anchor;
  late int _waterMinute;
  late bool _fixedCycle;
  late bool _waterReminders;
  late bool _fertilizerReminders;
  late int _fertilizerMinute;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _interval = TextEditingController(text: '${initial.intervalDays}');
    _noSchedule = initial.isConfigured && !initial.waterChangeEnabled;
    final now = _now;
    _anchor = initial.anchorDate ?? DateTime(now.year, now.month, now.day);
    _waterMinute = initial.waterChangeMinuteOfDay;
    _fixedCycle = initial.fixedCycle;
    _waterReminders = initial.waterChangeReminders;
    _fertilizerReminders = initial.fertilizerReminders;
    _fertilizerMinute = initial.fertilizerMinuteOfDay;
  }

  @override
  void dispose() {
    _interval.dispose();
    super.dispose();
  }

  String _time(int minuteOfDay) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay(hour: minuteOfDay ~/ 60, minute: minuteOfDay % 60),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  Future<int?> _pickTime(int minuteOfDay) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minuteOfDay ~/ 60, minute: minuteOfDay % 60),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  Future<void> _pickAnchor() async {
    final now = _now;
    final picked = await showDatePicker(
      context: context,
      initialDate: _anchor,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) setState(() => _anchor = picked);
  }

  Future<void> _toggleFixedCycle(bool value) async {
    // Turning the PRO rule off (or keeping existing data) is always allowed.
    if (value && !widget.isPro) {
      await ProPaywallDialog.show(context, source: PaywallSource.waterChangeSchedule,
        headline: AppLocalizations.of(context)!.careFixedCycle,
      );
      return;
    }
    setState(() => _fixedCycle = value);
  }

  void _submit() {
    if (!_noSchedule && !(_formKey.currentState?.validate() ?? false)) return;
    final parsed = int.tryParse(_interval.text.trim());
    // With "no schedule" the field is not validated; keep the stored
    // interval instead of saving an out-of-range value.
    final interval =
        parsed != null &&
            parsed >= TankCareSchedule.minIntervalDays &&
            parsed <= TankCareSchedule.maxIntervalDays
        ? parsed
        : widget.initial.intervalDays;
    final result = widget.initial.copyWith(
      waterChangeEnabled: !_noSchedule,
      intervalDays: interval,
      anchorDate: _anchor,
      waterChangeMinuteOfDay: _waterMinute,
      fixedCycle: _fixedCycle,
      waterChangeReminders: _waterReminders,
      fertilizerReminders: _fertilizerReminders,
      fertilizerMinuteOfDay: _fertilizerMinute,
    );
    final onSubmit = widget.onSubmit;
    if (onSubmit != null) {
      onSubmit(result);
    } else {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final planEnabled = !_noSchedule;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(l10n.careScheduleTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          SwitchListTile(
            key: const Key('care-no-schedule'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.careNoSchedule),
            subtitle: Text(l10n.careNoScheduleHint),
            value: _noSchedule,
            onChanged: (value) => setState(() => _noSchedule = value),
          ),
          const Divider(),
          TextFormField(
            key: const Key('care-interval-field'),
            controller: _interval,
            enabled: planEnabled,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.careIntervalLabel),
            validator: (value) =>
                planEnabled ? validateCareInterval(value, l10n) : null,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final days in const [1, 3, 7, 14])
                ChoiceChip(
                  key: Key('care-interval-$days'),
                  label: Text(careIntervalLabel(l10n, days)),
                  selected: _interval.text.trim() == '$days',
                  onSelected: planEnabled
                      ? (_) => setState(() => _interval.text = '$days')
                      : null,
                ),
            ],
          ),
          ListTile(
            key: const Key('care-anchor-day'),
            contentPadding: EdgeInsets.zero,
            enabled: planEnabled,
            leading: const Icon(Icons.event_outlined),
            title: Text(l10n.careStartDay),
            subtitle: Text(DateFormat.yMMMEd(locale).format(_anchor)),
            onTap: _pickAnchor,
          ),
          ListTile(
            key: const Key('care-water-time'),
            contentPadding: EdgeInsets.zero,
            enabled: planEnabled,
            leading: const Icon(Icons.schedule_outlined),
            title: Text(l10n.careReminderTime),
            subtitle: Text(_time(_waterMinute)),
            onTap: () async {
              final minute = await _pickTime(_waterMinute);
              if (minute != null) setState(() => _waterMinute = minute);
            },
          ),
          SwitchListTile(
            key: const Key('care-fixed-cycle'),
            contentPadding: EdgeInsets.zero,
            title: Row(
              children: [
                Flexible(child: Text(l10n.careFixedCycle)),
                if (!widget.isPro) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.workspace_premium_outlined,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ],
            ),
            subtitle: Text(l10n.careFixedCycleHint),
            value: _fixedCycle,
            onChanged: planEnabled ? _toggleFixedCycle : null,
          ),
          SwitchListTile(
            key: const Key('care-water-reminders'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.careWaterReminders),
            value: _waterReminders,
            onChanged: planEnabled
                ? (value) => setState(() => _waterReminders = value)
                : null,
          ),
          const Divider(),
          SwitchListTile(
            key: const Key('care-fertilizer-reminders'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.careFertilizerReminders),
            value: _fertilizerReminders,
            onChanged: (value) => setState(() => _fertilizerReminders = value),
          ),
          ListTile(
            key: const Key('care-fertilizer-time'),
            contentPadding: EdgeInsets.zero,
            enabled: _fertilizerReminders,
            leading: const Icon(Icons.alarm_outlined),
            title: Text(l10n.careFertilizerTime),
            subtitle: Text(_time(_fertilizerMinute)),
            onTap: () async {
              final minute = await _pickTime(_fertilizerMinute);
              if (minute != null) setState(() => _fertilizerMinute = minute);
            },
          ),
          if (!widget.isPro) ...[
            const SizedBox(height: 8),
            Text(
              l10n.careFreeNote,
              key: const Key('care-free-note'),
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('care-save'),
            onPressed: _submit,
            icon: const Icon(Icons.save_outlined),
            label: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
