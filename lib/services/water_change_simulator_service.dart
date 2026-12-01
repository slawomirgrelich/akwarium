enum WaterChangeGuidance {
  missingVolume,
  missingMeasurement,
  zeroChange,
  routine,
  caution,
  large,
}

class WaterChangeSimulationResult {
  const WaterChangeSimulationResult({
    required this.changePercent,
    required this.changeLiters,
    required this.currentConcentration,
    required this.replacementConcentration,
    required this.estimatedConcentration,
    required this.guidance,
  });

  final double changePercent;
  final double changeLiters;
  final double? currentConcentration;
  final double? replacementConcentration;
  final double? estimatedConcentration;
  final WaterChangeGuidance guidance;

  bool get hasValidVolume => changeLiters.isFinite && changeLiters > 0;
  bool get hasEstimate => estimatedConcentration != null;
}

WaterChangeSimulationResult simulateWaterChange({
  required double? netVolumeLiters,
  required double changePercent,
  double? currentConcentration,
  double? replacementConcentration = 0,
}) {
  final safePercent = changePercent.isFinite
      ? changePercent.clamp(0.0, 100.0).toDouble()
      : 0.0;
  final volume = netVolumeLiters != null &&
          netVolumeLiters.isFinite &&
          netVolumeLiters > 0
      ? netVolumeLiters
      : 0.0;
  final liters = volume * safePercent / 100;

  final safeCurrent = _validConcentration(currentConcentration);
  final safeReplacement = _validConcentration(replacementConcentration);
  final estimate = volume > 0 && safeCurrent != null && safeReplacement != null
      ? _finiteOrNull(
          safeCurrent * (1 - safePercent / 100) +
              safeReplacement * (safePercent / 100),
        )
      : null;

  final guidance = volume <= 0
      ? WaterChangeGuidance.missingVolume
      : estimate == null
      ? WaterChangeGuidance.missingMeasurement
      : safePercent <= 0
      ? WaterChangeGuidance.zeroChange
      : safePercent > 50
      ? WaterChangeGuidance.large
      : safePercent > 40
      ? WaterChangeGuidance.caution
      : WaterChangeGuidance.routine;

  return WaterChangeSimulationResult(
    changePercent: safePercent,
    changeLiters: liters.isFinite ? liters : 0,
    currentConcentration: safeCurrent,
    replacementConcentration: safeReplacement,
    estimatedConcentration: estimate,
    guidance: guidance,
  );
}

double? _validConcentration(double? value) =>
    value == null || !value.isFinite || value < 0 ? null : value;

double? _finiteOrNull(double value) => value.isFinite && value >= 0 ? value : null;
