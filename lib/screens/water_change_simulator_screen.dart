import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/aquarium_model.dart';
import '../services/water_change_simulator_service.dart';
import '../utils/app_snackbar.dart';

class WaterChangeSimulatorScreen extends StatefulWidget {
  const WaterChangeSimulatorScreen({super.key, this.aquariumId});

  final String? aquariumId;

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
                    Text(
                      l10n.addAquariumToStart,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else ...[
              _AquariumSelector(
                aquariums: aquariums,
                selectedId: selected?.id ?? aquariums.first.id,
                onChanged: (value) {
                  if (value == null) return;
                  provider?.selectAquarium(value);
                },
              ),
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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('waterChangeCurrentNo3'),
                            controller: _currentNo3,
                            keyboardType:
                                const TextInputType.numberWithOptions(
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
                            keyboardType:
                                const TextInputType.numberWithOptions(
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
                label: Text(
                  _saving ? l10n.saving : l10n.waterChangeSaveAction,
                ),
              ),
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
    setState(() => _saving = true);
    try {
      provider.addWaterChange(
        WaterChange(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          aquariumId: aquarium.id,
          date: DateTime.now(),
          volumeLiters: result.changeLiters,
          notes: [
            l10n.waterChangeSimulatorSavedNote(result.changePercent.round()),
            if (_notes.text.trim().isNotEmpty) _notes.text.trim(),
          ].join(' · '),
        ),
      );
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.waterChangeSaved)),
      );
    } on Object catch (error) {
      if (mounted) {
        context.showAppSnackBar(
          SnackBar(content: Text(l10n.waterChangeSaveFailed('$error'))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
            child: _No3Value(
              label: l10n.waterChangeBefore,
              value: before,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Icon(Icons.arrow_forward, color: Color(0xFF22D3EE)),
          ),
          Expanded(child: _No3Value(label: l10n.waterChangeAfter, value: after)),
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
      WaterChangeGuidance.missingMeasurement =>
        Theme.of(context).colorScheme.error,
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

String _format(double value) => value.toStringAsFixed(
  value == value.roundToDouble() ? 0 : 1,
);
