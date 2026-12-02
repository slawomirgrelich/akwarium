enum TrackedWaterParameter {
  ph,
  no3,
  no2,
  po4,
  co2,
  nh3Nh4,
  tds,
  chlorine,
  fe,
  kh,
  gh,
  k,
  mg,
  temperature,
}

enum WaterParameterPreset { basic, full, none }

class WaterParameterConfig {
  const WaterParameterConfig({required this.enabled});

  factory WaterParameterConfig.legacyFull() => WaterParameterConfig.full();

  factory WaterParameterConfig.full() => WaterParameterConfig(
    enabled: TrackedWaterParameter.values.toSet(),
  );

  factory WaterParameterConfig.basic() => const WaterParameterConfig(
    enabled: {
      TrackedWaterParameter.ph,
      TrackedWaterParameter.no3,
      TrackedWaterParameter.no2,
      TrackedWaterParameter.temperature,
      TrackedWaterParameter.kh,
      TrackedWaterParameter.gh,
    },
  );

  const WaterParameterConfig.none() : enabled = const {};

  factory WaterParameterConfig.fromFirestore(Object? value) {
    if (value == null) return WaterParameterConfig.legacyFull();
    if (value is! List) return WaterParameterConfig.legacyFull();
    final enabled = <TrackedWaterParameter>{};
    for (final item in value) {
      for (final parameter in TrackedWaterParameter.values) {
        if (parameter.name == item) {
          enabled.add(parameter);
          break;
        }
      }
    }
    return WaterParameterConfig(enabled: enabled);
  }

  final Set<TrackedWaterParameter> enabled;

  bool get testsDisabled => enabled.isEmpty;

  bool isEnabled(TrackedWaterParameter parameter) =>
      enabled.contains(parameter);

  List<String> toFirestore() =>
      enabled.map((parameter) => parameter.name).toList(growable: false);

  WaterParameterConfig withParameter(
    TrackedWaterParameter parameter,
    bool value,
  ) {
    final next = enabled.toSet();
    value ? next.add(parameter) : next.remove(parameter);
    return WaterParameterConfig(enabled: next);
  }
}

extension WaterParameterKey on TrackedWaterParameter {
  String get formKey => switch (this) {
    TrackedWaterParameter.ph => 'pH',
    TrackedWaterParameter.no3 => 'NO3',
    TrackedWaterParameter.no2 => 'NO2',
    TrackedWaterParameter.po4 => 'PO4',
    TrackedWaterParameter.co2 => 'CO2',
    TrackedWaterParameter.nh3Nh4 => 'NH3/NH4',
    TrackedWaterParameter.tds => 'TDS',
    TrackedWaterParameter.chlorine => 'Chlor',
    TrackedWaterParameter.fe => 'Fe',
    TrackedWaterParameter.kh => 'KH',
    TrackedWaterParameter.gh => 'GH',
    TrackedWaterParameter.k => 'K',
    TrackedWaterParameter.mg => 'Mg',
    TrackedWaterParameter.temperature => 'Temperatura',
  };
}

WaterParameterConfig configForPreset(WaterParameterPreset preset) =>
    switch (preset) {
      WaterParameterPreset.basic => WaterParameterConfig.basic(),
      WaterParameterPreset.full => WaterParameterConfig.full(),
      WaterParameterPreset.none => const WaterParameterConfig.none(),
    };
