import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/fertilizer_item.dart';
import '../models/tank_fertilizer_schedule.dart';
import '../utils/app_snackbar.dart';
import 'fertilizer_schedule_style.dart';
import '../services/review_prompt_service.dart';

const maxScheduleDose = 10000.0;

/// Returns an error message or null; shared by the form and quick dose edit.
String? validateScheduleDose(AppLocalizations l10n, String? text) {
  final value = parseScheduleAmount(text ?? '');
  if (value == null || !value.isFinite || value <= 0 || value > maxScheduleDose) {
    return l10n.fertScheduleInvalidDose;
  }
  return null;
}

String? validateScheduleInterval(AppLocalizations l10n, String? text) {
  final value = int.tryParse(text?.trim() ?? '');
  if (value == null ||
      value < 1 ||
      value > TankFertilizerScheduleEntry.maxIntervalDays) {
    return l10n.fertScheduleInvalidInterval;
  }
  return null;
}

class FertilizerScheduleEntryForm extends StatefulWidget {
  const FertilizerScheduleEntryForm({
    required this.entry,
    required this.catalog,
    required this.onSave,
    super.key,
  });

  final TankFertilizerScheduleEntry entry;

  /// Active catalog items offered in the picker.
  final List<FertilizerItem> catalog;
  final Future<void> Function(TankFertilizerScheduleEntry entry) onSave;

  @override
  State<FertilizerScheduleEntryForm> createState() =>
      _FertilizerScheduleEntryFormState();
}

class _FertilizerScheduleEntryFormState
    extends State<FertilizerScheduleEntryForm>
    with ReviewPromptFormGuard {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.entry.fertilizerNameSnapshot,
  );
  late final _dose = TextEditingController(
    text: widget.entry.hasValidDose
        ? formatScheduleAmount(widget.entry.dose)
        : '',
  );
  late final _unit = TextEditingController(text: widget.entry.unit);
  late final _interval = TextEditingController(
    text: widget.entry.cadence == FertilizerCadence.everyNDays
        ? '${widget.entry.intervalDays}'
        : '2',
  );
  late String _fertilizerId = widget.entry.fertilizerId;
  late FertilizerCadence _cadence = widget.entry.cadence;
  late final Set<int> _weekdays = {...widget.entry.weekdays};
  late bool _skipOnWaterChange = widget.entry.skipOnWaterChangeDay;
  late DateTime _startDate =
      widget.entry.startDate ?? scheduleDateOnly(DateTime.now());
  bool _startDateChanged = false;
  bool _weekdaysError = false;
  bool _saving = false;

  List<FertilizerItem> get _options {
    final options = [...widget.catalog];
    // Keep a linked item selectable even if it was archived meanwhile.
    if (_fertilizerId.isNotEmpty &&
        options.every((item) => item.id != _fertilizerId)) {
      final now = DateTime.now();
      options.add(
        FertilizerItem(
          id: _fertilizerId,
          name: widget.entry.displayName,
          unit: widget.entry.unitSnapshot,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    return options;
  }

  @override
  void dispose() {
    _name.dispose();
    _dose.dispose();
    _unit.dispose();
    _interval.dispose();
    super.dispose();
  }

  void _pickFertilizer(String? id) {
    setState(() {
      _fertilizerId = id ?? '';
      final item = widget.catalog.where((item) => item.id == id).firstOrNull;
      if (item != null) {
        _name.text = item.name;
        _unit.text = item.unit;
      }
    });
  }

  Future<void> _pickStartDate() async {
    final today = DateTime.now();
    final initial = DateTime(_startDate.year, _startDate.month, _startDate.day);
    final earliest = DateTime(today.year - 1, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(earliest) ? initial : earliest,
      lastDate: DateTime(today.year + 2, today.month, today.day),
      helpText: AppLocalizations.of(context)!.fertScheduleStartDate,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _startDate = scheduleDateOnly(picked);
      _startDateChanged = true;
    });
  }

  String? _required(String? value, int limit) {
    final l10n = AppLocalizations.of(context)!;
    final text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.fertilizerCatalogRequired;
    if (text.length > limit) return l10n.fertilizerCatalogTooLong(limit);
    return null;
  }

  Future<void> _save() async {
    final formValid = _form.currentState!.validate();
    final weekdaysValid =
        _cadence != FertilizerCadence.weekdays || _weekdays.isNotEmpty;
    setState(() => _weekdaysError = !weekdaysValid);
    if (!formValid || !weekdaysValid) return;
    final unit = _unit.text.trim();
    final name = _name.text.trim();
    final selected = widget.catalog
        .where((item) => item.id == _fertilizerId)
        .firstOrNull;
    setState(() => _saving = true);
    try {
      await widget.onSave(
        widget.entry.copyWith(
          fertilizerId: _fertilizerId,
          fertilizerNameSnapshot: name,
          unitSnapshot: selected?.unit ?? unit,
          dose: parseScheduleAmount(_dose.text),
          unit: unit,
          cadence: _cadence,
          intervalDays: _cadence == FertilizerCadence.everyNDays
              ? int.parse(_interval.text.trim())
              : 1,
          weekdays: _cadence == FertilizerCadence.weekdays
              ? _weekdays
              : const <int>[],
          skipOnWaterChangeDay: _skipOnWaterChange,
          // Older rules without a start date keep their cycle unless the
          // user picks a date explicitly.
          startDate:
              widget.entry.id.isEmpty ||
                  widget.entry.startDate != null ||
                  _startDateChanged
              ? _startDate
              : null,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) {
        context.showAppSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final options = _options;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.entry.id.isEmpty ? l10n.fertScheduleAdd : l10n.fertScheduleEdit,
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ScheduleGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<String>(
                          key: const Key('schedule-fertilizer'),
                          initialValue: _fertilizerId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.fertScheduleFertilizer,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: '',
                              child: Text(l10n.fertScheduleFertilizerManual),
                            ),
                            for (final item in options)
                              DropdownMenuItem(
                                value: item.id,
                                child: Text(
                                  item.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: _saving ? null : _pickFertilizer,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('schedule-name'),
                          controller: _name,
                          enabled: !_saving,
                          decoration: InputDecoration(
                            labelText: l10n.fertilizerCatalogName,
                          ),
                          validator: (value) => _required(value, 120),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                key: const Key('schedule-dose'),
                                controller: _dose,
                                enabled: !_saving,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: InputDecoration(
                                  labelText: l10n.fertScheduleDose,
                                ),
                                validator: (value) =>
                                    validateScheduleDose(l10n, value),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                key: const Key('schedule-unit'),
                                controller: _unit,
                                enabled: !_saving,
                                decoration: InputDecoration(
                                  labelText: l10n.fertilizerCatalogUnit,
                                ),
                                validator: (value) => _required(value, 20),
                              ),
                            ),
                          ],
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
                          l10n.fertScheduleCadence,
                          icon: Icons.event_repeat,
                        ),
                        InkWell(
                          key: const Key('schedule-start-date'),
                          borderRadius: BorderRadius.circular(12),
                          onTap: _saving ? null : _pickStartDate,
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: l10n.fertScheduleStartDate,
                              suffixIcon: const Icon(Icons.event),
                            ),
                            child: Text(
                              MaterialLocalizations.of(
                                context,
                              ).formatMediumDate(_startDate),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SegmentedButton<FertilizerCadence>(
                          segments: [
                            ButtonSegment(
                              value: FertilizerCadence.daily,
                              label: Text(l10n.fertScheduleDaily),
                            ),
                            ButtonSegment(
                              value: FertilizerCadence.everyNDays,
                              label: Text(l10n.fertScheduleEveryNDaysOption),
                            ),
                            ButtonSegment(
                              value: FertilizerCadence.weekdays,
                              label: Text(l10n.fertScheduleWeekdays),
                            ),
                          ],
                          selected: {_cadence},
                          showSelectedIcon: false,
                          onSelectionChanged: _saving
                              ? null
                              : (value) => setState(() {
                                  _cadence = value.single;
                                  _weekdaysError = false;
                                }),
                        ),
                        if (_cadence == FertilizerCadence.everyNDays) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const Key('schedule-interval'),
                            controller: _interval,
                            enabled: !_saving,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: l10n.fertScheduleInterval,
                            ),
                            validator: (value) =>
                                validateScheduleInterval(l10n, value),
                          ),
                        ],
                        if (_cadence == FertilizerCadence.weekdays) ...[
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (var day = 1; day <= 7; day++)
                                FilterChip(
                                  key: Key('schedule-weekday-$day'),
                                  label: Text(weekdayShortLabel(context, day)),
                                  selected: _weekdays.contains(day),
                                  selectedColor: fertilizerScheduleAccent
                                      .withAlpha(60),
                                  onSelected: _saving
                                      ? null
                                      : (selected) => setState(() {
                                          selected
                                              ? _weekdays.add(day)
                                              : _weekdays.remove(day);
                                          _weekdaysError = false;
                                        }),
                                ),
                            ],
                          ),
                          if (_weekdaysError)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                l10n.fertScheduleWeekdaysRequired,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(height: 8),
                        SwitchListTile(
                          key: const Key('schedule-skip-water-change'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.fertScheduleSkipOnWaterChange),
                          value: _skipOnWaterChange,
                          onChanged: _saving
                              ? null
                              : (value) =>
                                    setState(() => _skipOnWaterChange = value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: fertilizerScheduleAccent,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
