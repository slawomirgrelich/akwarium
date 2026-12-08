import 'aquarium_model.dart';
import 'water_parameter_config.dart';

enum WaterStatus { good, warning, critical }

enum WaterParameter {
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
  temp,
}

enum WaterAssessmentMessageKey {
  criticalNo3,
  phOutsideSafeRange,
  nitriteDetected,
  ammoniaDetected,
  tdsReferenceOnly,
  highNo3,
  lowPo4,
  highPo4,
  outsideMeasurementRange,
  outsideOptimalRange,
  withinOptimalRange,
  redfieldRatio,
}

class WaterAssessment {
  const WaterAssessment({
    required this.status,
    required this.messageKey,
    this.parameter,
    this.minValue,
    this.maxValue,
  });

  final WaterStatus status;
  final WaterAssessmentMessageKey messageKey;
  final WaterParameter? parameter;
  final double? minValue;
  final double? maxValue;

  bool get isGood => status == WaterStatus.good;
}

class WaterStandard {
  const WaterStandard({
    required this.parameter,
    required this.label,
    required this.unit,
    required this.optimalMin,
    required this.optimalMax,
    required this.chartMin,
    required this.chartMax,
    this.hasUniversalOptimalRange = true,
  });

  final WaterParameter parameter;
  final String label;
  final String unit;
  final double optimalMin;
  final double optimalMax;
  final double chartMin;
  final double chartMax;
  final bool hasUniversalOptimalRange;
}

const waterStandards = <WaterParameter, WaterStandard>{
  WaterParameter.ph: WaterStandard(
    parameter: WaterParameter.ph,
    label: 'pH',
    unit: '',
    optimalMin: 6.5,
    optimalMax: 7.5,
    chartMin: 5,
    chartMax: 9,
  ),
  WaterParameter.no3: WaterStandard(
    parameter: WaterParameter.no3,
    label: 'NO3',
    unit: 'mg/l',
    optimalMin: 10,
    optimalMax: 25,
    chartMin: 0,
    chartMax: 60,
  ),
  WaterParameter.no2: WaterStandard(
    parameter: WaterParameter.no2,
    label: 'NO2',
    unit: 'mg/L',
    optimalMin: 0,
    optimalMax: 0,
    chartMin: 0,
    chartMax: 1,
  ),
  WaterParameter.po4: WaterStandard(
    parameter: WaterParameter.po4,
    label: 'PO4',
    unit: 'mg/l',
    optimalMin: 0.2,
    optimalMax: 1.5,
    chartMin: 0,
    chartMax: 3,
  ),
  WaterParameter.co2: WaterStandard(
    parameter: WaterParameter.co2,
    label: 'CO2',
    unit: 'mg/L',
    optimalMin: 15,
    optimalMax: 30,
    chartMin: 0,
    chartMax: 50,
  ),
  WaterParameter.nh3Nh4: WaterStandard(
    parameter: WaterParameter.nh3Nh4,
    label: 'NH3/NH4',
    unit: 'mg/L',
    optimalMin: 0,
    optimalMax: 0,
    chartMin: 0,
    chartMax: 1,
  ),
  WaterParameter.tds: WaterStandard(
    parameter: WaterParameter.tds,
    label: 'TDS',
    unit: 'ppm',
    optimalMin: 0,
    optimalMax: 0,
    chartMin: 0,
    chartMax: 100,
    hasUniversalOptimalRange: false,
  ),
  WaterParameter.fe: WaterStandard(
    parameter: WaterParameter.fe,
    label: 'Fe',
    unit: 'mg/l',
    optimalMin: 0.05,
    optimalMax: 0.5,
    chartMin: 0,
    chartMax: 1,
  ),
  WaterParameter.chlorine: WaterStandard(
    parameter: WaterParameter.chlorine,
    label: 'Chlor',
    unit: 'mg/L',
    optimalMin: 0,
    optimalMax: 0,
    chartMin: 0,
    chartMax: 1,
  ),
  WaterParameter.kh: WaterStandard(
    parameter: WaterParameter.kh,
    label: 'KH',
    unit: 'dKH',
    optimalMin: 3,
    optimalMax: 8,
    chartMin: 0,
    chartMax: 12,
  ),
  WaterParameter.gh: WaterStandard(
    parameter: WaterParameter.gh,
    label: 'GH',
    unit: 'dGH',
    optimalMin: 5,
    optimalMax: 12,
    chartMin: 0,
    chartMax: 18,
  ),
  WaterParameter.temp: WaterStandard(
    parameter: WaterParameter.temp,
    label: 'Temp.',
    unit: '°C',
    optimalMin: 22,
    optimalMax: 28,
    chartMin: 18,
    chartMax: 32,
  ),
};

double? waterValue(WaterTest test, WaterParameter parameter) {
  switch (parameter) {
    case WaterParameter.ph:
      return test.ph;
    case WaterParameter.no3:
      return test.no3;
    case WaterParameter.no2:
      return test.no2;
    case WaterParameter.po4:
      return test.po4;
    case WaterParameter.co2:
      return test.co2;
    case WaterParameter.nh3Nh4:
      return test.nh3Nh4;
    case WaterParameter.tds:
      return test.tds;
    case WaterParameter.chlorine:
      return test.chlorine;
    case WaterParameter.fe:
      return test.fe;
    case WaterParameter.kh:
      return test.kh;
    case WaterParameter.gh:
      return test.gh;
    case WaterParameter.temp:
      return test.temp;
  }
}

WaterAssessment assessWaterValue(WaterParameter parameter, double value) {
  final standard = waterStandards[parameter]!;
  if (parameter == WaterParameter.nh3Nh4 && value > 0) {
    return const WaterAssessment(
      status: WaterStatus.warning,
      messageKey: WaterAssessmentMessageKey.ammoniaDetected,
      parameter: WaterParameter.nh3Nh4,
      minValue: 0,
      maxValue: 0,
    );
  }
  if (parameter == WaterParameter.no2 && value > 0) {
    return const WaterAssessment(
      status: WaterStatus.warning,
      messageKey: WaterAssessmentMessageKey.nitriteDetected,
      parameter: WaterParameter.no2,
      minValue: 0,
      maxValue: 0,
    );
  }
  if (parameter == WaterParameter.tds && value < 0) {
    return const WaterAssessment(
      status: WaterStatus.warning,
      messageKey: WaterAssessmentMessageKey.outsideMeasurementRange,
      parameter: WaterParameter.tds,
    );
  }
  if (parameter == WaterParameter.tds) {
    return const WaterAssessment(
      status: WaterStatus.good,
      messageKey: WaterAssessmentMessageKey.tdsReferenceOnly,
      parameter: WaterParameter.tds,
    );
  }
  if (parameter == WaterParameter.fe &&
      value >= standard.chartMin &&
      value < standard.optimalMin) {
    return const WaterAssessment(
      status: WaterStatus.good,
      messageKey: WaterAssessmentMessageKey.withinOptimalRange,
      parameter: WaterParameter.fe,
    );
  }
  if (parameter == WaterParameter.po4 && value < standard.optimalMin) {
    return WaterAssessment(
      status: WaterStatus.warning,
      messageKey: WaterAssessmentMessageKey.lowPo4,
      parameter: WaterParameter.po4,
      minValue: standard.optimalMin,
      maxValue: standard.optimalMax,
    );
  }
  if (parameter == WaterParameter.no3 && value > 50) {
    return const WaterAssessment(
      status: WaterStatus.critical,
      messageKey: WaterAssessmentMessageKey.criticalNo3,
      parameter: WaterParameter.no3,
    );
  }
  if (parameter == WaterParameter.ph && (value < 6 || value > 8)) {
    return const WaterAssessment(
      status: WaterStatus.warning,
      messageKey: WaterAssessmentMessageKey.phOutsideSafeRange,
      parameter: WaterParameter.ph,
    );
  }
  if (parameter == WaterParameter.no3 && value > 30) {
    return const WaterAssessment(
      status: WaterStatus.warning,
      messageKey: WaterAssessmentMessageKey.highNo3,
      parameter: WaterParameter.no3,
    );
  }
  if (parameter == WaterParameter.po4 && value > 2) {
    return const WaterAssessment(
      status: WaterStatus.warning,
      messageKey: WaterAssessmentMessageKey.highPo4,
      parameter: WaterParameter.po4,
    );
  }
  if (value < standard.chartMin || value > standard.chartMax) {
    return WaterAssessment(
      status: WaterStatus.warning,
      messageKey: WaterAssessmentMessageKey.outsideMeasurementRange,
      parameter: parameter,
    );
  }
  if (value < standard.optimalMin || value > standard.optimalMax) {
    return WaterAssessment(
      status: WaterStatus.warning,
      messageKey: WaterAssessmentMessageKey.outsideOptimalRange,
      parameter: parameter,
      minValue: standard.optimalMin,
      maxValue: standard.optimalMax,
    );
  }
  return WaterAssessment(
    status: WaterStatus.good,
    messageKey: WaterAssessmentMessageKey.withinOptimalRange,
    parameter: parameter,
  );
}

List<WaterAssessment> assessWaterTest(
  WaterTest test, {
  Set<TrackedWaterParameter>? enabled,
}) {
  return [
    for (final parameter in WaterParameter.values)
      if (enabled == null || enabled.contains(_trackedFor(parameter)))
      if (waterValue(test, parameter) case final value?)
        assessWaterValue(parameter, value),
  ];
}

double? redfieldRatio(WaterTest test) {
  final no3 = test.no3;
  final po4 = test.po4;
  if (no3 == null || po4 == null || po4 <= 0) return null;
  return no3 / po4;
}

WaterAssessment? latestWaterAlert(WaterTest? test) {
  return latestWaterAlerts(test).firstOrNull;
}

List<WaterAssessment> latestWaterAlerts(
  WaterTest? test, {
  Set<TrackedWaterParameter>? enabled,
}) {
  if (test == null) return const [];
  if (enabled != null && enabled.isEmpty) return const [];
  final assessments = assessWaterTest(test, enabled: enabled);
  final alerts = assessments.where((assessment) => !assessment.isGood).toList()
    ..sort((a, b) => b.status.index.compareTo(a.status.index));
  final ratio = redfieldRatio(test);
  if (ratio != null &&
      (enabled == null ||
          (enabled.contains(TrackedWaterParameter.no3) &&
              enabled.contains(TrackedWaterParameter.po4))) &&
      (ratio < 10 || ratio > 16)) {
    alerts.add(
      const WaterAssessment(
        status: WaterStatus.warning,
        messageKey: WaterAssessmentMessageKey.redfieldRatio,
      ),
    );
  }
  return alerts;
}

WaterTest waterTestForParameters(
  WaterTest test,
  Set<TrackedWaterParameter>? enabled,
) {
  if (enabled == null) return test;
  bool on(TrackedWaterParameter parameter) => enabled.contains(parameter);
  return WaterTest(
    id: test.id,
    aquariumId: test.aquariumId,
    date: test.date,
    ph: on(TrackedWaterParameter.ph) ? test.ph : null,
    no3: on(TrackedWaterParameter.no3) ? test.no3 : null,
    no2: on(TrackedWaterParameter.no2) ? test.no2 : null,
    po4: on(TrackedWaterParameter.po4) ? test.po4 : null,
    co2: on(TrackedWaterParameter.co2) ? test.co2 : null,
    nh3Nh4: on(TrackedWaterParameter.nh3Nh4) ? test.nh3Nh4 : null,
    tds: on(TrackedWaterParameter.tds) ? test.tds : null,
    chlorine: on(TrackedWaterParameter.chlorine) ? test.chlorine : null,
    fe: on(TrackedWaterParameter.fe) ? test.fe : null,
    k: on(TrackedWaterParameter.k) ? test.k : null,
    mg: on(TrackedWaterParameter.mg) ? test.mg : null,
    kh: on(TrackedWaterParameter.kh) ? test.kh : null,
    gh: on(TrackedWaterParameter.gh) ? test.gh : null,
    temp: on(TrackedWaterParameter.temperature) ? test.temp : null,
  );
}

TrackedWaterParameter _trackedFor(WaterParameter parameter) =>
    switch (parameter) {
      WaterParameter.ph => TrackedWaterParameter.ph,
      WaterParameter.no3 => TrackedWaterParameter.no3,
      WaterParameter.no2 => TrackedWaterParameter.no2,
      WaterParameter.po4 => TrackedWaterParameter.po4,
      WaterParameter.co2 => TrackedWaterParameter.co2,
      WaterParameter.nh3Nh4 => TrackedWaterParameter.nh3Nh4,
      WaterParameter.tds => TrackedWaterParameter.tds,
      WaterParameter.chlorine => TrackedWaterParameter.chlorine,
      WaterParameter.fe => TrackedWaterParameter.fe,
      WaterParameter.kh => TrackedWaterParameter.kh,
      WaterParameter.gh => TrackedWaterParameter.gh,
      WaterParameter.temp => TrackedWaterParameter.temperature,
    };
