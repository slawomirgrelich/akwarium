import '../models/aquarium_firestore_model.dart';

enum WaterMeasurementRange { days7, days14, days30 }

int waterMeasurementRangeDays(WaterMeasurementRange range) => switch (range) {
  WaterMeasurementRange.days7 => 7,
  WaterMeasurementRange.days14 => 14,
  WaterMeasurementRange.days30 => 30,
};

List<WaterParametersModel> filterWaterMeasurementsByRange(
  List<WaterParametersModel> measurements,
  WaterMeasurementRange range, {
  DateTime? now,
}) {
  final end = now ?? DateTime.now();
  final days = waterMeasurementRangeDays(range);
  final start = DateTime(
    end.year,
    end.month,
    end.day,
  ).subtract(Duration(days: days - 1));
  return measurements
      .where(
        (measurement) =>
            !measurement.timestamp.isAfter(end) &&
            !measurement.timestamp.isBefore(start),
      )
      .toList(growable: false);
}
