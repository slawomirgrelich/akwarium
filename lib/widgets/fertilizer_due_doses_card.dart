import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/tank_fertilizer_schedule.dart';
import '../services/fertilizer_schedule_engine.dart';
import 'fertilizer_schedule_style.dart';

/// "Do podania dzisiaj" list with per-dose checkboxes and a single
/// "Zapisz podanie" action that logs the selected doses.
class FertilizerDueDosesCard extends StatefulWidget {
  const FertilizerDueDosesCard({
    required this.title,
    required this.doses,
    required this.onRecord,
    required this.emptyMessage,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<DueFertilizerDose> doses;
  final String emptyMessage;
  final Future<void> Function(List<TankFertilizerScheduleEntry> entries)
  onRecord;

  @override
  State<FertilizerDueDosesCard> createState() => _FertilizerDueDosesCardState();
}

class _FertilizerDueDosesCardState extends State<FertilizerDueDosesCard> {
  final _unchecked = <String>{};
  bool _recording = false;

  List<TankFertilizerScheduleEntry> get _selected => [
    for (final dose in widget.doses)
      if (dose.isDue && !_unchecked.contains(dose.entry.id)) dose.entry,
  ];

  Future<void> _record() async {
    final selected = _selected;
    if (selected.isEmpty) return;
    setState(() => _recording = true);
    try {
      await widget.onRecord(selected);
      if (mounted) setState(_unchecked.clear);
    } finally {
      if (mounted) setState(() => _recording = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final selected = _selected;
    return ScheduleGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScheduleSectionTitle(widget.title, icon: Icons.today_outlined),
          if (widget.subtitle case final subtitle?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                subtitle,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          if (widget.doses.isEmpty)
            ScheduleEmptyState(
              icon: Icons.check_circle_outline,
              message: widget.emptyMessage,
            )
          else ...[
            for (final dose in widget.doses)
              if (dose.isDue)
                CheckboxListTile(
                  key: Key('due-${dose.entry.id}'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: fertilizerScheduleAccent,
                  value: !_unchecked.contains(dose.entry.id),
                  onChanged: _recording
                      ? null
                      : (value) => setState(() {
                          value == true
                              ? _unchecked.remove(dose.entry.id)
                              : _unchecked.add(dose.entry.id);
                        }),
                  title: Text(dose.entry.displayName),
                  secondary: Text(
                    '${formatScheduleAmount(dose.entry.dose)} ${dose.entry.unit}',
                    style: const TextStyle(
                      color: fertilizerScheduleAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                ListTile(
                  key: Key('skipped-${dose.entry.id}'),
                  contentPadding: EdgeInsets.zero,
                  enabled: false,
                  leading: const Icon(Icons.water_drop_outlined),
                  title: Text(dose.entry.displayName),
                  subtitle: Text(l10n.fertScheduleSkippedWaterChange),
                ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const Key('record-dosing'),
              style: FilledButton.styleFrom(
                backgroundColor: fertilizerScheduleAccent,
                minimumSize: const Size.fromHeight(46),
              ),
              onPressed: _recording || selected.isEmpty ? null : _record,
              icon: _recording
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.task_alt),
              label: Text(l10n.fertScheduleRecord),
            ),
          ],
        ],
      ),
    );
  }
}
