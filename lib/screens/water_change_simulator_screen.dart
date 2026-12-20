import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/aquarium_model.dart';
import '../models/tank_care_schedule.dart';
import '../services/care_reminder_sync.dart';
import '../services/care_schedule_engine.dart';
import '../services/fertilizer_schedule_engine.dart';
import '../services/review_prompt_service.dart';
import '../services/tank_care_schedule_service.dart';
import '../services/tank_fertilizer_schedule_service.dart';
import '../services/water_change_simulator_service.dart';
import '../utils/app_snackbar.dart';
import '../utils/firebase_runtime.dart';
import '../widgets/tank_care_schedule_form.dart';

/// Outcome shown after saving: the recalculated next date (null when the
/// tank has no water change schedule) and doses skipped today.
class WaterChangeSaveOutcome {
  const WaterChangeSaveOutcome({
    required this.nextDue,
    required this.scheduleDisabled,
    this.skippedFertilizers = const [],
  });

  final DateTime? nextDue;
  final bool scheduleDisabled;
  final List<String> skippedFertilizers;
}

class WaterChangeSimulatorScreen extends StatefulWidget {
  const WaterChangeSimulatorScreen({
    super.key,
    this.aquariumId,
    this.careStore,
    this.fertilizerRepository,
    this.clock,
  });

  final String? aquariumId;
  final TankCareScheduleStore? careStore;

  /// Defaults to Firestore when a user is signed in; without it no doses
  /// are reported as skipped.
  final TankFertilizerScheduleRepository? fertilizerRepository;
  final DateTime Function()? clock;

  @override
  State<WaterChangeSimulatorScreen> createState() =>
      _WaterChangeSimulatorScreenState();
}

class _WaterChangeSimulatorScreenState
    extends State<WaterChangeSimulatorScreen> {
  final _currentNo3 = TextEditingController();
  final _replacementNo3 = TextEditingController(text: '0');
  final _notes = TextEditingController();
  double _percent = 30;
  String _loadedAquariumId = '';
  bool _saving = false;
  WaterChangeSaveOutcome? _outcome;
  String? _scheduleRefreshedFor;

  TankCareScheduleStore get _careStore =>
      widget.careStore ?? TankCareScheduleStore.instance;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  /// Re-reads the saved schedule once per selected tank so the card never
  /// sticks to defaults cached before sign-in or after an offline start.
  void _refreshSchedule(String tankId) {
    if (tankId.isEmpty || _scheduleRefreshedFor == tankId) return;
    _scheduleRefreshedFor = tankId;
    unawaited(_careStore.load(tankId, refresh: true));
  }

  TankFertilizerScheduleRepository? _fertilizerRepository() {
    final explicit = widget.fertilizerRepository;
    if (explicit != null) return explicit;
    return safeFirebaseCurrentUser('waterChangeSimulator') == null
        ? null
        : FirestoreTankFertilizerScheduleRepository();
  }

  @override
  void dispose() {
    _currentNo3.dispose();
    _replacementNo3.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AquariumProvider?>();
    final aquariums =
        provider?.aquariums.where((item) => !item.isArchived).toList() ??
        const <AquariumProfile>[];
    final selected = _resolveSelected(provider, aquariums);
    _syncAquariumValues(provider, selected);
    if (selected != null) _refreshSchedule(selected.id);
    final result = simulateWaterChange(
      netVolumeLiters: selected?.volumeNetLiters,
      changePercent: _percent,
      currentConcentration: _parse(_currentNo3.text),
      replacementConcentration: _parse(_replacementNo3.text),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF04131C),
      appBar: AppBar(
        title: Text(l10n.waterChangeSimulatorTitle),
        backgroundColor: const Color(0xFF04131C),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Text(
              l10n.waterChangeSimulatorDescription,
              style: const TextStyle(color: Color(0xFFCBD5E1)),
            ),
            const SizedBox(height: 16),
            if (aquariums.isEmpty)
              _PremiumSurface(
                child: Column(
                  children: [
                    const Icon(
                      Icons.water_drop_outlined,
                      color: Color(0xFF22D3EE),
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(l10n.addAquariumToStart, textAlign: TextAlign.center),
                  ],
                ),
              )
            else ...[
              _AquariumSelector(
                aquariums: aquariums,
                selectedId: selected?.id ?? aquariums.first.id,
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _outcome = null);
                  provider?.selectAquarium(value);
                },
              ),
              if (selected != null) ...[
                const SizedBox(height: 14),
                ListenableBuilder(
                  listenable: _careStore,
                  builder: (context, _) => _ScheduleCard(
                    loading: !_careStore.isLoaded(selected.id),
                    schedule: _careStore.peek(selected.id),
                    nextDue: nextWaterChangeDue(
                      _careStore.peek(selected.id),
                      lastChange: _lastChange(provider, selected.id),
                      now: _now(),
                    ),
                    now: _now(),
                    onEdit: () async {
                      await showTankCareScheduleEditor(
                        context,
                        tankId: selected.id,
                        tankName: selected.name,
                        store: _careStore,
                      );
                      if (mounted) setState(() {});
                    },
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _PremiumSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.waterChangeAmount,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          '${_percent.round()}%',
                          style: const TextStyle(
                            color: Color(0xFF00E5FF),
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      key: const Key('waterChangePercentSlider'),
                      value: _percent,
                      min: 0,
                      max: 100,
                      divisions: 20,
                      label: '${_percent.round()}%',
                      onChanged: (value) => setState(() => _percent = value),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final percent in [20, 30, 50])
                          ChoiceChip(
                            label: Text('$percent%'),
                            selected: _percent == percent,
                            onSelected: (_) =>
                                setState(() => _percent = percent.toDouble()),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _LitersResult(result: result, l10n: l10n),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _PremiumSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.waterChangeNo3Preview,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('waterChangeCurrentNo3'),
                            controller: _currentNo3,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: l10n.waterChangeCurrentNo3,
                              suffixText: 'mg/l',
                              helperText: l10n.waterChangeCurrentNo3Hint,
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            key: const Key('waterChangeReplacementNo3'),
                            controller: _replacementNo3,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: l10n.waterChangeReplacementNo3,
                              suffixText: 'mg/l',
                              helperText: l10n.waterChangeReplacementHint,
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _No3Preview(result: result, l10n: l10n),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _GuidanceCard(result: result),
              const SizedBox(height: 14),
              TextField(
                controller: _notes,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.waterChangeSimulatorNotes,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                key: const Key('saveWaterChangeButton'),
                onPressed: _saving || selected == null
                    ? null
                    : () => _save(context, provider!, selected, result),
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(_saving ? l10n.saving : l10n.waterChangeSaveAction),
              ),
              if (_outcome case final outcome?) ...[
                const SizedBox(height: 14),
                _SaveOutcomeCard(outcome: outcome),
              ],
            ],
          ],
        ),
      ),
    );
  }

  AquariumProfile? _resolveSelected(
    AquariumProvider? provider,
    List<AquariumProfile> aquariums,
  ) {
    if (aquariums.isEmpty) return null;
    final requested = widget.aquariumId?.trim() ?? '';
    if (requested.isNotEmpty) {
      for (final item in aquariums) {
        if (item.id == requested) return item;
      }
    }
    return provider?.selectedAquarium ??
        provider?.aquariums.where((item) => !item.isArchived).firstOrNull;
  }

  void _syncAquariumValues(
    AquariumProvider? provider,
    AquariumProfile? aquarium,
  ) {
    final id = aquarium?.id ?? '';
    if (_loadedAquariumId == id) return;
    _loadedAquariumId = id;
    final latestNo3 = provider?.waterTests
        .where((test) => test.aquariumId == id && test.no3 != null)
        .firstOrNull
        ?.no3;
    _currentNo3.text = latestNo3 == null ? '' : _format(latestNo3);
  }

  Future<void> _save(
    BuildContext context,
    AquariumProvider provider,
    AquariumProfile aquarium,
    WaterChangeSimulationResult result,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    if (!result.hasValidVolume || result.changePercent <= 0) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.invalidWaterChangeAmount)),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final savedAt = _now();
    try {
      provider.addWaterChange(
        WaterChange(
          id: savedAt.microsecondsSinceEpoch.toString(),
          aquariumId: aquarium.id,
          date: savedAt,
          volumeLiters: result.changeLiters,
          notes: [
            l10n.waterChangeSimulatorSavedNote(result.changePercent.round()),
            if (_notes.text.trim().isNotEmpty) _notes.text.trim(),
          ].join(' · '),
        ),
      );
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.waterChangeSavedLocal)),
      );
      CareReminderCoordinator.instance.requestSync();
      unawaited(_showOutcome(aquarium.id, savedAt));
      unawaited(ReviewPromptService.instance.recordPositiveAction());
    } on Object catch (error) {
      ReviewPromptService.instance.markCriticalFailure();
      if (mounted) {
        context.showAppSnackBar(
          SnackBar(content: Text(l10n.waterChangeSaveFailed('$error'))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  DateTime? _lastChange(AquariumProvider? provider, String aquariumId) {
    DateTime? latest;
    for (final change in provider?.waterChanges ?? const <WaterChange>[]) {
      if (change.aquariumId != aquariumId) continue;
      if (latest == null || change.date.isAfter(latest)) latest = change.date;
    }
    return latest;
  }

  /// Recalculates the next date from the saved change and lists doses that
  /// today's water change skips (same rule as "Fertilizing today").
  Future<void> _showOutcome(String tankId, DateTime savedAt) async {
    final schedule = await _careStore.load(tankId);
    final disabled = schedule.isConfigured && !schedule.waterChangeEnabled;
    final nextDue = nextWaterChangeDue(
      schedule,
      lastChange: savedAt,
      now: savedAt,
    );
    if (!mounted) return;
    setState(
      () => _outcome = WaterChangeSaveOutcome(
        nextDue: nextDue,
        scheduleDisabled: disabled,
      ),
    );
    final repository = _fertilizerRepository();
    if (repository == null) return;
    try {
      final entries = await repository
          .watch(tankId)
          .first
          .timeout(const Duration(seconds: 6));
      final groups = const FertilizerScheduleEngine().dueToday(
        entries: entries,
        now: savedAt,
        waterChangeDates: {
          tankId: [savedAt],
        },
      );
      final skipped = [
        for (final group in groups)
          for (final entry in group.skipped) entry.fertilizerNameSnapshot,
      ];
      if (!mounted || skipped.isEmpty) return;
      setState(
        () => _outcome = WaterChangeSaveOutcome(
          nextDue: nextDue,
          scheduleDisabled: disabled,
          skippedFertilizers: skipped,
        ),
      );
    } on Object catch (error) {
      debugPrint('Water change: fertilizer lookup failed: $error');
    }
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.schedule,
    required this.nextDue,
    required this.now,
    required this.onEdit,
    this.loading = false,
  });

  final bool loading;
  final TankCareSchedule schedule;
  final DateTime? nextDue;
  final DateTime now;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final next = nextDue;
    final lines = <String>[
      if (loading)
        ...<String>[]
      else if (!schedule.isConfigured)
        l10n.careDefaultSchedule
      else if (!schedule.waterChangeEnabled)
        l10n.careNoScheduleHint
      else ...[
        careIntervalLabel(l10n, schedule.intervalDays),
        if (next != null)
          careDay(next).isBefore(careDay(now))
              ? l10n.careOverdueSince(DateFormat.MMMEd(locale).format(next))
              : l10n.careNextChange(DateFormat.MMMEd(locale).format(next)),
      ],
    ];
    return _PremiumSurface(
      child: Row(
        children: [
          Icon(
            schedule.isConfigured && !schedule.waterChangeEnabled
                ? Icons.event_busy_outlined
                : Icons.event_repeat_outlined,
            color: const Color(0xFF22D3EE),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  schedule.isConfigured && !schedule.waterChangeEnabled
                      ? l10n.careNoSchedule
                      : l10n.careScheduleTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                if (loading)
                  const Padding(
                    key: Key('waterChangeScheduleLoading'),
                    padding: EdgeInsets.only(top: 8, right: 12),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
                for (final line in lines)
                  Text(
                    line,
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            key: const Key('waterChangeScheduleEdit'),
            onPressed: onEdit,
            child: Text(l10n.careEditSchedule),
          ),
        ],
      ),
    );
  }
}

class _SaveOutcomeCard extends StatelessWidget {
  const _SaveOutcomeCard({required this.outcome});

  final WaterChangeSaveOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final next = outcome.nextDue;
    return Container(
      key: const Key('waterChangeSaveOutcome'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF14B8A6).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF14B8A6).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            outcome.scheduleDisabled || next == null
                ? l10n.careAfterSaveNoSchedule
                : l10n.careAfterSaveNext(
                    DateFormat.yMMMEd(locale).add_Hm().format(next),
                  ),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          if (outcome.skippedFertilizers.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              l10n.careSkippedFertilizers(
                outcome.skippedFertilizers.join(', '),
              ),
              style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _PremiumSurface extends StatelessWidget {
  const _PremiumSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFF0B1F2C),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
    ),
    child: child,
  );
}

class _AquariumSelector extends StatelessWidget {
  const _AquariumSelector({
    required this.aquariums,
    required this.selectedId,
    required this.onChanged,
  });

  final List<AquariumProfile> aquariums;
  final String selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return _PremiumSurface(
      child: DropdownButtonFormField<String>(
        initialValue: selectedId,
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context)!.activeAquarium,
        ),
        items: aquariums
            .map(
              (aquarium) => DropdownMenuItem(
                value: aquarium.id,
                child: Text(
                  '${aquarium.name} · '
                  '${aquarium.volumeNetLiters.toStringAsFixed(0)} l',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class _LitersResult extends StatelessWidget {
  const _LitersResult({required this.result, required this.l10n});

  final WaterChangeSimulationResult result;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('waterChangeLitersValue'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF112938),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.water_drop, color: Color(0xFF14B8A6)),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.waterChangeLitersToReplace)),
          Text(
            '${result.changeLiters.toStringAsFixed(result.changeLiters < 10 ? 1 : 0)} l',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _No3Preview extends StatelessWidget {
  const _No3Preview({required this.result, required this.l10n});

  final WaterChangeSimulationResult result;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final before = result.currentConcentration;
    final after = result.estimatedConcentration;
    return Container(
      key: const Key('waterChangeNo3After'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF112938),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _No3Value(label: l10n.waterChangeBefore, value: before),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Icon(Icons.arrow_forward, color: Color(0xFF22D3EE)),
          ),
          Expanded(
            child: _No3Value(label: l10n.waterChangeAfter, value: after),
          ),
        ],
      ),
    );
  }
}

class _No3Value extends StatelessWidget {
  const _No3Value({required this.label, required this.value});

  final String label;
  final double? value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        label,
        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
      ),
      const SizedBox(height: 4),
      Text(
        value == null ? '—' : '${_format(value!)} mg/l',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
    ],
  );
}

class _GuidanceCard extends StatelessWidget {
  const _GuidanceCard({required this.result});

  final WaterChangeSimulationResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = switch (result.guidance) {
      WaterChangeGuidance.routine => const Color(0xFF14B8A6),
      WaterChangeGuidance.caution ||
      WaterChangeGuidance.zeroChange => Colors.amber.shade600,
      WaterChangeGuidance.large => Colors.orange.shade700,
      WaterChangeGuidance.missingVolume ||
      WaterChangeGuidance.missingMeasurement => Theme.of(
        context,
      ).colorScheme.error,
    };
    final text = switch (result.guidance) {
      WaterChangeGuidance.missingVolume =>
        l10n.waterChangeSimulatorMissingVolume,
      WaterChangeGuidance.missingMeasurement =>
        l10n.waterChangeSimulatorMissingNo3,
      WaterChangeGuidance.zeroChange => l10n.waterChangeSimulatorZeroChange,
      WaterChangeGuidance.routine => l10n.waterChangeSimulatorRoutineAdvice,
      WaterChangeGuidance.caution => l10n.waterChangeSimulatorCautionAdvice,
      WaterChangeGuidance.large => l10n.waterChangeSimulatorLargeAdvice,
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

double? _parse(String value) {
  final trimmed = value.trim().replaceAll(',', '.');
  if (trimmed.isEmpty) return null;
  return double.tryParse(trimmed);
}

String _format(double value) =>
    value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1);
