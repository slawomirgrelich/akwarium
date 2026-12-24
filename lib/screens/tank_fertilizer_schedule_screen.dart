import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/fertilizer_item.dart';
import '../models/tank_fertilizer_schedule.dart';
import '../services/care_reminder_sync.dart';
import '../services/fertilizer_catalog_service.dart';
import '../services/fertilizer_schedule_engine.dart';
import '../services/pro_access_service.dart';
import '../services/tank_fertilizer_schedule_service.dart';
import '../utils/app_snackbar.dart';
import '../utils/firebase_runtime.dart';
import '../widgets/fertilizer_due_doses_card.dart';
import '../widgets/fertilizer_schedule_entry_form.dart';
import '../widgets/fertilizer_schedule_style.dart';
import '../widgets/pro_paywall_dialog.dart';
import '../models/paywall_telemetry_models.dart';
import '../widgets/tank_care_schedule_form.dart';

class ScheduleTankRef {
  const ScheduleTankRef(this.id, this.name);
  final String id;
  final String name;
}

typedef FertilizerCatalogLoader = Future<List<FertilizerItem>> Function();

/// Loads active "Moje nawozy" items from the local catalog cache.
Future<List<FertilizerItem>> loadActiveFertilizerCatalog(
  BuildContext context,
) async {
  final userId = safeFirebaseCurrentUser('fertilizerSchedule')?.uid;
  final pro = context.read<ProAccessService>();
  final service = FertilizerCatalogService(
    userId: userId,
    isPro: () => pro.isProUser,
    remote: userId == null
        ? null
        : FirestoreFertilizerCatalogRemote(userId: userId),
  );
  try {
    await service.initialize();
    return service.items.where((item) => !item.isArchived).toList();
  } on Object catch (error) {
    debugPrint('Fertilizer schedule: catalog unavailable: $error');
    return const [];
  } finally {
    service.dispose();
  }
}

Future<bool> recordFertilizingWithFeedback(
  BuildContext context, {
  required TankFertilizerScheduleRepository repository,
  required String tankId,
  required List<TankFertilizerScheduleEntry> entries,
  required DateTime appliedAt,
}) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    final result = await repository.recordApplication(
      tankId: tankId,
      entries: entries,
      appliedAt: appliedAt,
      title: l10n.fertScheduleJournalTitle,
    );
    CareReminderCoordinator.instance.requestSync();
    if (context.mounted) {
      context.showAppSnackBar(
        SnackBar(
          content: Text(
            result.synced ? l10n.fertScheduleRecorded : l10n.fertScheduleQueued,
          ),
        ),
      );
    }
    return true;
  } on Object catch (error) {
    if (context.mounted) {
      context.showAppSnackBar(SnackBar(content: Text(error.toString())));
    }
    return false;
  }
}

class TankFertilizerScheduleScreen extends StatefulWidget {
  const TankFertilizerScheduleScreen({
    required this.tank,
    this.otherTanks = const [],
    this.repository,
    this.catalogLoader,
    this.engine = const FertilizerScheduleEngine(),
    this.clock = DateTime.now,
    super.key,
  });

  final ScheduleTankRef tank;
  final List<ScheduleTankRef> otherTanks;
  final TankFertilizerScheduleRepository? repository;
  final FertilizerCatalogLoader? catalogLoader;
  final FertilizerScheduleEngine engine;
  final DateTime Function() clock;

  @override
  State<TankFertilizerScheduleScreen> createState() =>
      _TankFertilizerScheduleScreenState();
}

class _TankFertilizerScheduleScreenState
    extends State<TankFertilizerScheduleScreen> {
  late final TankFertilizerScheduleRepository _repository =
      widget.repository ?? FirestoreTankFertilizerScheduleRepository();
  StreamSubscription<List<TankFertilizerScheduleEntry>>? _subscription;
  List<TankFertilizerScheduleEntry>? _entries;
  List<DateTime> _waterChanges = const [];
  Object? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _subscription = _repository
        .watch(widget.tank.id)
        .listen(
          (entries) {
            // Covers save, delete, copy and recorded doses (also offline).
            if (_entries != null) {
              CareReminderCoordinator.instance.requestSync();
            }
            setState(() {
              _entries = entries;
              _error = null;
            });
          },
          onError: (Object error) => setState(() => _error = error),
        );
    unawaited(_loadWaterChanges());
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _loadWaterChanges() async {
    final dates = await _repository.waterChangeDates(
      widget.tank.id,
      now: widget.clock(),
    );
    if (mounted) setState(() => _waterChanges = dates);
  }

  List<TankFertilizerScheduleEntry> get _items =>
      _entries ?? const <TankFertilizerScheduleEntry>[];

  void _replaceLocal(TankFertilizerScheduleEntry entry) {
    final entries = _entries;
    if (entries == null) return;
    setState(() {
      _entries = [
        for (final item in entries)
          if (item.id == entry.id) entry else item,
      ];
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error) {
      if (mounted) {
        context.showAppSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _notifyQueued(bool synced) {
    if (synced || !mounted) return;
    context.showAppSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.fertScheduleQueued),
      ),
    );
  }

  Future<void> _save(TankFertilizerScheduleEntry entry) async {
    final result = await _repository.save(entry);
    if (entry.id.isNotEmpty) _replaceLocal(result.value);
    _notifyQueued(result.synced);
  }

  Future<void> _openForm([TankFertilizerScheduleEntry? existing]) async {
    final loader =
        widget.catalogLoader ?? () => loadActiveFertilizerCatalog(context);
    final catalog = await loader();
    if (!mounted) return;
    final nextOrder = _items.fold<int>(
      0,
      (order, item) => item.sortOrder >= order ? item.sortOrder + 1 : order,
    );
    final entry =
        existing ??
        TankFertilizerScheduleEntry(
          id: '',
          tankId: widget.tank.id,
          fertilizerId: '',
          fertilizerNameSnapshot: '',
          dose: 0,
          sortOrder: nextOrder,
          updatedAt: widget.clock(),
        );
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FertilizerScheduleEntryForm(
          entry: entry,
          catalog: catalog,
          onSave: _save,
        ),
      ),
    );
  }

  Future<void> _quickDose(TankFertilizerScheduleEntry entry) async {
    final dose = await showDialog<double>(
      context: context,
      builder: (_) => _QuickDoseDialog(entry: entry),
    );
    if (dose == null || !mounted) return;
    await _run(() => _save(entry.copyWith(dose: dose)));
  }

  Future<void> _delete(TankFertilizerScheduleEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteAction),
        content: Text(l10n.fertScheduleDeletePrompt(entry.displayName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() async {
      final result = await _repository.delete(entry);
      _notifyQueued(result.synced);
    });
  }

  Future<void> _copyFromOtherTank() async {
    final l10n = AppLocalizations.of(context)!;
    if (!context.read<ProAccessService>().isProUser) {
      await ProPaywallDialog.show(context, source: PaywallSource.fertilizerSchedule, headline: l10n.fertScheduleCopy);
      return;
    }
    final sources = widget.otherTanks
        .where((tank) => tank.id != widget.tank.id && tank.id.isNotEmpty)
        .toList();
    if (sources.isEmpty) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.fertScheduleCopyNoTanks)),
      );
      return;
    }
    final source = await showDialog<ScheduleTankRef>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.fertScheduleCopyPick),
        children: [
          for (final tank in sources)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, tank),
              child: Text(tank.name),
            ),
        ],
      ),
    );
    if (source == null || !mounted) return;
    await _run(() async {
      final result = await _repository.copySchedule(
        fromTankId: source.id,
        toTankId: widget.tank.id,
      );
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(
          content: Text(
            result.synced
                ? l10n.fertScheduleCopied(result.value)
                : '${l10n.fertScheduleCopied(result.value)} · '
                      '${l10n.fertScheduleQueued}',
          ),
        ),
      );
    });
  }

  Future<void> _record(List<TankFertilizerScheduleEntry> entries) async {
    final appliedAt = widget.clock();
    final recorded = await recordFertilizingWithFeedback(
      context,
      repository: _repository,
      tankId: widget.tank.id,
      entries: entries,
      appliedAt: appliedAt,
    );
    // Reflect the dose immediately, also when the write is queued offline.
    final ids = entries.map((entry) => entry.id).toSet();
    final current = _entries;
    if (!recorded || !mounted || current == null) return;
    setState(() {
      _entries = [
        for (final item in current)
          ids.contains(item.id) ? item.copyWith(lastAppliedAt: appliedAt) : item,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isPro = context.watch<ProAccessService>().isProUser;
    final now = widget.clock();
    final entries = _items;
    final today = widget.engine
        .dueToday(
          entries: entries,
          now: now,
          waterChangeDates: {widget.tank.id: _waterChanges},
        )
        .firstOrNull;
    final weekly = widget.engine.weeklySummary(entries, now: now);
    final totals = FertilizerScheduleEngine.totalsByUnit(weekly);
    final copyButton = OutlinedButton.icon(
      key: const Key('copy-schedule'),
      onPressed: _busy ? null : _copyFromOtherTank,
      icon: Icon(isPro ? Icons.copy_all_outlined : Icons.lock_outline),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(l10n.fertScheduleCopy)),
          if (!isPro) ...[
            const SizedBox(width: 6),
            const ProBadge(compact: true),
          ],
        ],
      ),
    );
    final addButton = FilledButton.icon(
      key: const Key('add-schedule-entry'),
      style: FilledButton.styleFrom(backgroundColor: fertilizerScheduleAccent),
      onPressed: _busy ? null : () => _openForm(),
      icon: const Icon(Icons.add),
      label: Text(l10n.fertScheduleAdd),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.fertScheduleTitle),
        actions: [
          IconButton(
            key: const Key('open-care-schedule'),
            tooltip: l10n.careRemindersAction,
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () async {
              final saved = await showTankCareScheduleEditor(
                context,
                tankId: widget.tank.id,
                tankName: widget.tank.name,
              );
              if (saved != null && mounted) unawaited(_loadWaterChanges());
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              Text(
                widget.tank.name,
                style: TextStyle(
                  color: theme.textTheme.headlineSmall?.color,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              if (_busy) const LinearProgressIndicator(),
              if (_error case final error?)
                ScheduleGlassCard(
                  child: Text(
                    error.toString(),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                )
              else if (_entries == null)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (entries.isEmpty)
                ScheduleGlassCard(
                  child: ScheduleEmptyState(
                    icon: Icons.eco_outlined,
                    message: l10n.fertScheduleEmpty,
                    actions: [addButton, copyButton],
                  ),
                )
              else ...[
                FertilizerDueDosesCard(
                  title: l10n.fertScheduleTodayTitle,
                  doses: today?.doses ?? const [],
                  emptyMessage: l10n.fertScheduleTodayAllDone,
                  onRecord: _record,
                ),
                const SizedBox(height: 14),
                ScheduleGlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ScheduleSectionTitle(
                        l10n.fertScheduleWeeklyTitle,
                        icon: Icons.calendar_view_week_outlined,
                      ),
                      if (weekly.isEmpty)
                        Text(l10n.fertScheduleNothingToday)
                      else ...[
                        for (final row in weekly)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(child: Text(row.entry.displayName)),
                                Text(
                                  l10n.fertScheduleWeeklyRow(
                                    row.doseCount,
                                    formatScheduleAmount(row.entry.dose),
                                    row.entry.unit,
                                    formatScheduleAmount(row.totalAmount),
                                  ),
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const Divider(),
                        Text(
                          l10n.fertScheduleWeeklyTotal(
                            totals.entries
                                .map(
                                  (total) =>
                                      '${formatScheduleAmount(total.value)} ${total.key}',
                                )
                                .join(' · '),
                          ),
                          key: const Key('weekly-total'),
                          style: const TextStyle(
                            color: fertilizerScheduleAccent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        l10n.fertScheduleWeeklyNote,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ScheduleGlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ScheduleSectionTitle(
                        l10n.fertScheduleEntriesTitle,
                        icon: Icons.list_alt_outlined,
                      ),
                      for (final entry in entries)
                        _EntryTile(
                          entry: entry,
                          enabled: !_busy,
                          lastApplied: entry.lastAppliedAt == null
                              ? null
                              : DateFormat.yMd(
                                  Localizations.localeOf(
                                    context,
                                  ).toLanguageTag(),
                                ).add_Hm().format(
                                  entry.lastAppliedAt!.toLocal(),
                                ),
                          onToggle: (active) => _run(
                            () => _save(entry.copyWith(active: active)),
                          ),
                          onQuickDose: () => _quickDose(entry),
                          onEdit: () => _openForm(entry),
                          onDelete: () => _delete(entry),
                        ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [addButton, copyButton],
                      ),
                      if (!isPro)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            l10n.fertScheduleCopyProInfo,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.enabled,
    required this.lastApplied,
    required this.onToggle,
    required this.onQuickDose,
    required this.onEdit,
    required this.onDelete,
  });

  final TankFertilizerScheduleEntry entry;
  final bool enabled;
  final String? lastApplied;
  final ValueChanged<bool> onToggle;
  final VoidCallback onQuickDose;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final startDate = entry.startDate;
    final startsLater =
        startDate != null &&
        startDate.isAfter(scheduleDateOnly(DateTime.now()));
    return Opacity(
      opacity: entry.active ? 1 : 0.55,
      child: ListTile(
        key: Key('schedule-entry-${entry.id}'),
        contentPadding: EdgeInsets.zero,
        leading: Switch(
          key: Key('schedule-active-${entry.id}'),
          value: entry.active,
          onChanged: enabled ? onToggle : null,
        ),
        title: Text(entry.displayName),
        subtitle: Text(
          [
            cadenceLabel(context, entry),
            if (startsLater)
              l10n.fertScheduleStartsOn(
                MaterialLocalizations.of(context).formatMediumDate(startDate),
              ),
            if (entry.skipOnWaterChangeDay) l10n.fertScheduleSkipOnWaterChange,
            if (!entry.active) l10n.fertSchedulePaused,
            if (lastApplied case final date?) l10n.fertScheduleLastApplied(date),
          ].join(' · '),
          style: TextStyle(color: muted),
        ),
        onTap: enabled ? onEdit : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ActionChip(
              key: Key('quick-dose-${entry.id}'),
              tooltip: l10n.fertScheduleQuickDose,
              label: Text(
                '${formatScheduleAmount(entry.dose)} ${entry.unit}',
                style: const TextStyle(
                  color: fertilizerScheduleAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: enabled ? onQuickDose : null,
            ),
            PopupMenuButton<String>(
              enabled: enabled,
              onSelected: (action) {
                if (action == 'edit') {
                  onEdit();
                } else {
                  onDelete();
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(l10n.editAction)),
                PopupMenuItem(value: 'delete', child: Text(l10n.deleteAction)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickDoseDialog extends StatefulWidget {
  const _QuickDoseDialog({required this.entry});
  final TankFertilizerScheduleEntry entry;

  @override
  State<_QuickDoseDialog> createState() => _QuickDoseDialogState();
}

class _QuickDoseDialogState extends State<_QuickDoseDialog> {
  final _form = GlobalKey<FormState>();
  late final _controller = TextEditingController(
    text: formatScheduleAmount(widget.entry.dose),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, parseScheduleAmount(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.entry.displayName),
      content: Form(
        key: _form,
        child: TextFormField(
          key: const Key('quick-dose-field'),
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.fertScheduleQuickDose,
            suffixText: widget.entry.unit,
          ),
          validator: (value) => validateScheduleDose(l10n, value),
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}
