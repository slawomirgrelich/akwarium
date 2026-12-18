import '../l10n/app_localizations.dart';

const measurementDateTimeFutureTolerance = Duration(minutes: 5);
const measurementDateTimeHistoryYears = 5;

enum MeasurementDateTimeValidation { valid, tooOld, inFuture }

DateTime earliestMeasurementDateTime(DateTime now) =>
    DateTime(now.year - measurementDateTimeHistoryYears, now.month, now.day);

DateTime latestMeasurementDateTime(DateTime now) =>
    now.add(measurementDateTimeFutureTolerance);

MeasurementDateTimeValidation validateMeasurementDateTime(
  DateTime value, {
  required DateTime now,
}) {
  if (value.isAfter(latestMeasurementDateTime(now))) {
    return MeasurementDateTimeValidation.inFuture;
  }
  if (value.isBefore(earliestMeasurementDateTime(now))) {
    return MeasurementDateTimeValidation.tooOld;
  }
  return MeasurementDateTimeValidation.valid;
}

String? measurementDateTimeValidationMessage(
  AppLocalizations l10n,
  MeasurementDateTimeValidation validation,
) => switch (validation) {
  MeasurementDateTimeValidation.valid => null,
  MeasurementDateTimeValidation.tooOld => l10n.measurementDateTimeTooOld,
  MeasurementDateTimeValidation.inFuture => l10n.measurementDateTimeInFuture,
};
