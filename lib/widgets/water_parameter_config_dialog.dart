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
              LayoutBuilder(
                builder: (context, constraints) {
                  final options = [
                    (
                      WaterParameterPreset.basic,
                      l10n.waterPresetBasic,
                    ),
                    (WaterParameterPreset.full, l10n.waterPresetFull),
                    (WaterParameterPreset.none, l10n.waterPresetNone),
                  ];
                  final tiles = [
                    for (final option in options)
                      _PresetTile(
                        label: option.$2,
                        selected: _selectedPreset == option.$1,
                        onTap: () => setState(
                          () => _config = configForPreset(option.$1),
                        ),
                      ),
                  ];
                  if (constraints.maxWidth < 390) {
                    return Column(
                      children: [
                        for (var index = 0; index < tiles.length; index++) ...[
                          if (index > 0) const SizedBox(height: 8),
                          tiles[index],
                        ],
                      ],
                    );
                  }
                  return Row(
                    children: [
                      for (var index = 0; index < tiles.length; index++) ...[
                        if (index > 0) const SizedBox(width: 8),
                        Expanded(child: tiles[index]),
                      ],
                    ],
                  );
                },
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

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.18)
          : const Color(0xFF112938),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? colors.primary
                  : Colors.white.withValues(alpha: 0.08),
              width: selected ? 1.6 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: selected ? colors.primary : colors.onSurface,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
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
