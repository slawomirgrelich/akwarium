import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/water_parameter_config.dart';

class WaterParameterConfigDialog extends StatefulWidget {
  const WaterParameterConfigDialog({
    required this.initial,
    super.key,
  });

  final WaterParameterConfig? initial;

  @override
  State<WaterParameterConfigDialog> createState() =>
      _WaterParameterConfigDialogState();
}

class _WaterParameterConfigDialogState
    extends State<WaterParameterConfigDialog> {
  late WaterParameterConfig _config;

  @override
  void initState() {
    super.initState();
    _config = widget.initial ?? WaterParameterConfig.full();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.waterParameterConfigTitle),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.waterParameterConfigDescription),
              const SizedBox(height: 14),
              SegmentedButton<WaterParameterPreset>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: WaterParameterPreset.basic,
                    label: Text(l10n.waterPresetBasic),
                  ),
                  ButtonSegment(
                    value: WaterParameterPreset.full,
                    label: Text(l10n.waterPresetFull),
                  ),
                  ButtonSegment(
                    value: WaterParameterPreset.none,
                    label: Text(l10n.waterPresetNone),
                  ),
                ],
                selected: {?_selectedPreset},
                onSelectionChanged: (selection) => setState(
                  () => _config = configForPreset(selection.single),
                ),
              ),
              if (_config.testsDisabled) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF112938),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.water_drop_outlined,
                        color: Color(0xFF22D3EE),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.waterTestsDisabledHint)),
                    ],
                  ),
                ),
              ] else ...[
                const SizedBox(height: 12),
                for (final parameter in TrackedWaterParameter.values)
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _config.isEnabled(parameter),
                    title: Text(_parameterLabel(l10n, parameter)),
                    onChanged: (value) => setState(
                      () => _config = _config.withParameter(
                        parameter,
                        value,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, _config),
          icon: const Icon(Icons.save_outlined),
          label: Text(l10n.save),
        ),
      ],
    );
  }

  WaterParameterPreset? get _selectedPreset {
    final enabled = _config.enabled;
    if (enabled.isEmpty) return WaterParameterPreset.none;
    if (enabled.length == TrackedWaterParameter.values.length) {
      return WaterParameterPreset.full;
    }
    if (enabled.containsAll(WaterParameterConfig.basic().enabled) &&
        enabled.length == WaterParameterConfig.basic().enabled.length) {
      return WaterParameterPreset.basic;
    }
    return null;
  }
}

String _parameterLabel(
  AppLocalizations l10n,
  TrackedWaterParameter parameter,
) => switch (parameter) {
  TrackedWaterParameter.ph => 'pH',
  TrackedWaterParameter.no3 => 'NO3',
  TrackedWaterParameter.no2 => 'NO2',
  TrackedWaterParameter.po4 => 'PO4',
  TrackedWaterParameter.co2 => l10n.co2Label,
  TrackedWaterParameter.nh3Nh4 => l10n.ammoniaParameterLabel,
  TrackedWaterParameter.tds => 'TDS',
  TrackedWaterParameter.chlorine => l10n.chlorineParameterLabel,
  TrackedWaterParameter.fe => 'Fe',
  TrackedWaterParameter.kh => 'KH',
  TrackedWaterParameter.gh => 'GH',
  TrackedWaterParameter.k => 'K',
  TrackedWaterParameter.mg => 'Mg',
  TrackedWaterParameter.temperature => l10n.temperature,
};
