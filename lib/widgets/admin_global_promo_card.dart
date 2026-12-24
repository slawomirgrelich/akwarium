import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/global_promo_config.dart';
import '../services/global_promo_service.dart';
import '../utils/app_snackbar.dart';
import 'global_promo_banner.dart';

enum GlobalPromoStatus { off, scheduled, active, ended }

GlobalPromoStatus globalPromoStatusAt(GlobalPromoConfig config, DateTime now) {
  if (!config.enabled || !config.hasValidRange) return GlobalPromoStatus.off;
  if (now.isBefore(config.startDate!)) return GlobalPromoStatus.scheduled;
  if (now.isAfter(config.endDate!)) return GlobalPromoStatus.ended;
  return GlobalPromoStatus.active;
}

/// Admin editor of the global PRO promotion (`app_config/promo`).
class AdminGlobalPromoCard extends StatefulWidget {
  const AdminGlobalPromoCard({this.load, this.save, this.clock, super.key});

  final Future<GlobalPromoConfig> Function()? load;
  final Future<void> Function(GlobalPromoConfig config)? save;
  final DateTime Function()? clock;

  @override
  State<AdminGlobalPromoCard> createState() => _AdminGlobalPromoCardState();
}

class _AdminGlobalPromoCardState extends State<AdminGlobalPromoCard> {
  final _banner = TextEditingController();
  GlobalPromoService? _service;
  GlobalPromoConfig _saved = GlobalPromoConfig.disabled;
  bool _enabled = false;
  late DateTime _start;
  late DateTime _end;
  bool _loading = true;
  bool _saving = false;
  String? _loadError;
  bool _rangeError = false;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  GlobalPromoService get _defaultService => _service ??= GlobalPromoService();

  @override
  void initState() {
    super.initState();
    final now = _now();
    _start = DateTime(now.year, now.month, now.day, now.hour);
    _end = _start.add(const Duration(days: 7));
    _load();
  }

  @override
  void dispose() {
    _banner.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final config = await (widget.load ?? _defaultService.load)();
      if (!mounted) return;
      setState(() {
        _saved = config;
        _enabled = config.enabled;
        if (config.startDate != null) _start = config.startDate!.toLocal();
        if (config.endDate != null) _end = config.endDate!.toLocal();
        _banner.text = config.bannerText;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _pick({required bool start}) async {
    final initial = start ? _start : _end;
    final now = _now();
    final firstDate = DateTime(now.year - 1);
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstDate) ? firstDate : initial,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      start ? _start = picked : _end = picked;
      _rangeError = false;
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_end.isAfter(_start)) {
      setState(() => _rangeError = true);
      return;
    }
    final config = GlobalPromoConfig(
      enabled: _enabled,
      startDate: _start,
      endDate: _end,
      bannerText: _banner.text.trim(),
    );
    setState(() => _saving = true);
    try {
      await (widget.save ?? _defaultService.save)(config);
      if (!mounted) return;
      setState(() => _saved = config);
      context.showAppSnackBar(SnackBar(content: Text(l10n.adminPromoSaved)));
    } on Object catch (error) {
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.adminPromoSaveError(error.toString()))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final status = globalPromoStatusAt(_saved, _now());
    final (statusLabel, statusColor) = switch (status) {
      GlobalPromoStatus.active => (
        l10n.adminPromoStatusActive,
        Colors.green.shade400,
      ),
      GlobalPromoStatus.scheduled => (
        l10n.adminPromoStatusScheduled,
        Colors.amber.shade400,
      ),
      GlobalPromoStatus.ended => (l10n.adminPromoStatusEnded, muted),
      GlobalPromoStatus.off => (l10n.adminPromoStatusOff, muted),
    };
    return Card(
      key: const Key('adminGlobalPromoCard'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.card_giftcard, color: Colors.amber.shade400),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.adminPromoTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (!_loading && _loadError == null)
                  Container(
                    key: Key('adminPromoStatus-${status.name}'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.adminPromoDescription,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              )
            else if (_loadError != null) ...[
              Text(
                l10n.adminLoadError(_loadError!),
                style: TextStyle(color: theme.colorScheme.error),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                ),
              ),
            ] else ...[
              SwitchListTile(
                key: const Key('adminPromoEnabled'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.adminPromoEnabled),
                value: _enabled,
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _enabled = value),
              ),
              _DateTimeField(
                key: const Key('adminPromoStart'),
                label: l10n.adminPromoStart,
                value: formatPromoDate(context, _start),
                onTap: _saving ? null : () => _pick(start: true),
              ),
              const SizedBox(height: 10),
              _DateTimeField(
                key: const Key('adminPromoEnd'),
                label: l10n.adminPromoEnd,
                value: formatPromoDate(context, _end),
                errorText: _rangeError ? l10n.adminPromoInvalidRange : null,
                onTap: _saving ? null : () => _pick(start: false),
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('adminPromoBanner'),
                controller: _banner,
                enabled: !_saving,
                maxLength: GlobalPromoConfig.maxBannerLength,
                decoration: InputDecoration(
                  labelText: l10n.adminPromoBannerLabel,
                  hintText: l10n.adminPromoBannerHint,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                key: const Key('adminPromoSave'),
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(l10n.save),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DateTimeField extends StatelessWidget {
  const _DateTimeField({
    required this.label,
    required this.value,
    required this.onTap,
    this.errorText,
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          errorMaxLines: 2,
          suffixIcon: const Icon(Icons.event),
        ),
        child: Text(value),
      ),
    );
  }
}
