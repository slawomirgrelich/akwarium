import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'models/aquarium_model.dart' as models;
import 'services/experience_mode_controller.dart';
import 'services/review_prompt_service.dart';
import 'utils/measurement_date_time.dart';
import 'widgets/experience_mode_banner.dart';
import 'widgets/measurement_date_time_field.dart';
import 'models/water_parameter_config.dart';

import 'package:akwarium/utils/app_snackbar.dart';

/// Formularz zapisu parametrów wody z dokładnym znacznikiem czasu.
class WaterTestScreen extends StatefulWidget {
  const WaterTestScreen({
    this.initialMeasurementAt,
    this.now,
    super.key,
  });

  final DateTime? initialMeasurementAt;
  final DateTime Function()? now;

  @override
  State<WaterTestScreen> createState() => _WaterTestScreenState();
}

class _WaterTestScreenState extends State<WaterTestScreen>
    with ReviewPromptFormGuard {
  static const _beginnerParameterKeys = {
    'pH',
    'NO3',
    'NO2',
    'PO4',
    'CO2',
    'NH3/NH4',
    'TDS',
    'Temperatura',
  };

  final _formKey = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{
    'pH': TextEditingController(),
    'NO3': TextEditingController(),
    'NO2': TextEditingController(),
    'PO4': TextEditingController(),
    'CO2': TextEditingController(),
    'NH3/NH4': TextEditingController(),
    'TDS': TextEditingController(),
    'Chlor': TextEditingController(),
    'Fe': TextEditingController(),
    'K': TextEditingController(),
    'Mg': TextEditingController(),
    'KH': TextEditingController(),
    'GH': TextEditingController(),
    'Temperatura': TextEditingController(),
  };
  late DateTime _measurementAt;

  @override
  void initState() {
    super.initState();
    _measurementAt =
        widget.initialMeasurementAt ?? widget.now?.call() ?? DateTime.now();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBeginner = context.watch<ExperienceModeController>().isBeginner;
    final config = context
        .watch<models.AquariumProvider>()
        .selectedAquarium
        ?.waterParameterConfig;
    final enabled = config?.enabled ?? TrackedWaterParameter.values.toSet();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.waterTestTitle),
        leading: IconButton(
          tooltip: 'Wróć',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                32 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.waterParameters,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: const Color(0xFF123D39),
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.waterTestInfo),
                    if (isBeginner) ...[
                      const SizedBox(height: 4),
                      Text(l10n.beginnerWaterMeasurementsHint),
                      const SizedBox(height: 12),
                      const ExperienceModeBanner(compact: true),
                    ],
                    const SizedBox(height: 20),
                    MeasurementDateTimeField(
                      key: const Key('measurementDateTimeField'),
                      value: _measurementAt,
                      onChanged: (value) =>
                          setState(() => _measurementAt = value),
                      now: widget.now,
                    ),
                    const SizedBox(height: 18),
                    if (enabled.isEmpty)
                      _WaterTestsDisabledCard(
                        l10n: l10n,
                        onConfigure: () => Navigator.pop(context),
                      )
                    else
                    ..._controllers.entries
                        .where(
                          (entry) =>
                              _parameterForKey(entry.key, enabled) != null &&
                              (!isBeginner ||
                                  _beginnerParameterKeys.contains(entry.key)),
                        )
                        .map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: TextFormField(
                              controller: entry.value,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return null;
                                }
                                final parsed = double.tryParse(
                                  value.trim().replaceAll(',', '.'),
                                );
                                if (parsed == null ||
                                    !parsed.isFinite ||
                                    parsed < 0) {
                                  return l10n.chartInvalidNumber;
                                }
                                return null;
                              },
                              onChanged: (_) => setState(() {}),
                              decoration: _decoration(context, entry.key),
                            ),
                          ),
                        ),
                    const SizedBox(height: 8),
                    if (enabled.isNotEmpty)
                    FilledButton.icon(
                      onPressed: () => _saveTest(enabled),
                      icon: const Icon(Icons.save_outlined),
                      label: Text(l10n.saveMeasurement),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _saveTest(Set<TrackedWaterParameter> enabled) {
    final l10n = AppLocalizations.of(context)!;
    final dateTimeError = measurementDateTimeValidationMessage(
      l10n,
      validateMeasurementDateTime(
        _measurementAt,
        now: widget.now?.call() ?? DateTime.now(),
      ),
    );
    if (dateTimeError != null) {
      context.showAppSnackBar(SnackBar(content: Text(dateTimeError)));
      return;
    }
    if (_controllers.entries
        .where(
          (entry) => TrackedWaterParameter.values.any(
            (parameter) =>
                parameter.formKey == entry.key && enabled.contains(parameter),
          ),
        )
        .every((entry) => entry.value.text.trim().isEmpty)) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.waterAtLeastOneParameter)),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<models.AquariumProvider>();
    if (provider.selectedAquarium?.isArchived == true) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.archivedHistoryNotice)),
      );
      return;
    }
    final aquariumId = provider.resolveAquariumId();
    if (aquariumId.isEmpty) {
      context.showAppSnackBar(SnackBar(content: Text(l10n.addAquariumToStart)));
      return;
    }

    final test = models.WaterTest(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      aquariumId: aquariumId,
      date: _measurementAt,
      ph: _optionalNumber('pH'),
      no3: _optionalNumber('NO3'),
      no2: _optionalNumber('NO2'),
      po4: _optionalNumber('PO4'),
      co2: _optionalNumber('CO2'),
      nh3Nh4: _optionalNumber('NH3/NH4'),
      tds: _optionalNumber('TDS'),
      chlorine: _optionalNumber('Chlor'),
      fe: _optionalNumber('Fe'),
      k: _optionalNumber('K'),
      mg: _optionalNumber('Mg'),
      kh: _optionalNumber('KH'),
      gh: _optionalNumber('GH'),
      temp: _optionalNumber('Temperatura'),
    );

    provider.addWaterTest(test);
    unawaited(ReviewPromptService.instance.recordPositiveAction());
    Navigator.of(context).pop();
  }

  double? _optionalNumber(String key) {
    final value = _controllers[key]!.text.trim().replaceAll(',', '.');
    return value.isEmpty ? null : double.parse(value);
  }

  InputDecoration _decoration(BuildContext context, String key) {
    return InputDecoration(
      labelText: key == 'Temperatura'
          ? AppLocalizations.of(context)!.temperature
          : key == 'CO2'
          ? AppLocalizations.of(context)!.co2Label
          : key == 'NH3/NH4'
          ? AppLocalizations.of(context)!.ammoniaParameterLabel
          : key == 'Chlor'
          ? AppLocalizations.of(context)!.chlorineParameterLabel
          : key,
      prefixIcon: const Icon(Icons.science_outlined),
      suffixText: key == 'Temperatura'
          ? '°C'
          : key == 'CO2' || key == 'NH3/NH4' || key == 'NO2'
          ? 'mg/L'
          : key == 'TDS'
          ? 'ppm'
          : key == 'Chlor'
          ? 'mg/L'
          : key == 'K' || key == 'Mg'
          ? 'mg/L'
          : null,
    );
  }

  TrackedWaterParameter? _parameterForKey(
    String key,
    Set<TrackedWaterParameter> enabled,
  ) {
    for (final parameter in TrackedWaterParameter.values) {
      if (parameter.formKey == key && enabled.contains(parameter)) {
        return parameter;
      }
    }
    return null;
  }
}

class _WaterTestsDisabledCard extends StatelessWidget {
  const _WaterTestsDisabledCard({
    required this.l10n,
    required this.onConfigure,
  });

  final AppLocalizations l10n;
  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF112938),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
    ),
    child: Column(
      children: [
        const Icon(
          Icons.water_drop_outlined,
          size: 36,
          color: Color(0xFF22D3EE),
        ),
        const SizedBox(height: 10),
        Text(l10n.waterTestsDisabledHint, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onConfigure,
          icon: const Icon(Icons.settings_outlined),
          label: Text(l10n.editTankDetails),
        ),
      ],
    ),
  );
}
