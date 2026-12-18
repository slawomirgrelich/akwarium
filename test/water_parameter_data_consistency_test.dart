import 'package:akwarium/models/aquarium_model.dart';
import 'package:akwarium/models/water_parameter_config.dart';
import 'package:akwarium/models/water_standards.dart';
import 'package:akwarium/utils/aquarium_model_conversion.dart';
import 'package:akwarium/utils/measurement_date_time.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'WaterTest preserves TDS, potassium, and magnesium when round-tripped',
    () {
      final original = WaterTest(
        id: 'measurement-1',
        aquariumId: 'tank-1',
        date: DateTime(2026, 12, 8, 9, 30),
        tds: 185,
        k: 12.5,
        mg: 8.2,
      );

      final restored = WaterTest.fromMap(original.toMap());

      expect(restored.tds, 185);
      expect(restored.k, 12.5);
      expect(restored.mg, 8.2);
      expect(
        waterTestForParameters(restored, {
          TrackedWaterParameter.tds,
          TrackedWaterParameter.k,
          TrackedWaterParameter.mg,
        }).toMap(),
        containsPair('tds', 185),
      );
    },
  );

  test('AquariumProfile conversion keeps chart configuration', () {
    const config = WaterParameterConfig(
      enabled: {
        TrackedWaterParameter.ph,
        TrackedWaterParameter.tds,
        TrackedWaterParameter.k,
        TrackedWaterParameter.mg,
      },
    );
    final profile = AquariumProfile(
      id: 'tank-1',
      name: 'Roślinne',
      volumeNetLiters: 120,
      setupDate: DateTime(2025, 6, 1),
      type: TankType.planted,
      lengthCm: 80,
      widthCm: 40,
      heightCm: 45,
      waterParameterConfig: config,
    );

    final model = aquariumModelFromProfile(profile);

    expect(model.id, profile.id);
    expect(model.capacityLiters, profile.volumeNetLiters);
    expect(model.type, TankType.planted.name);
    expect(model.waterParameterConfig, same(config));
    expect(model.lengthCm, 80);
    expect(model.widthCm, 40);
    expect(model.heightCm, 45);
  });

  test('measurement models read legacy date fields without schema changes', () {
    final date = DateTime(2026, 12, 10, 8, 30);
    final firestoreModel = WaterParametersModel.fromMap({
      'id': 'measurement-1',
      'aquariumId': 'tank-1',
      'date': Timestamp.fromDate(date),
      'ph': 7,
    });
    final dashboardModel = WaterTest.fromMap({
      'id': 'measurement-1',
      'timestamp': Timestamp.fromDate(date),
      'aquariumId': 'tank-1',
      'ph': 7,
    });

    expect(firestoreModel.timestamp, date);
    expect(dashboardModel.date, date);
  });

  test('AquariumProvider exposes the newest measurement date first', () {
    final older = WaterTest(
      id: 'older',
      aquariumId: 'tank-1',
      date: DateTime(2026, 12, 10, 8),
      ph: 6.8,
    );
    final newer = WaterTest(
      id: 'newer',
      aquariumId: 'tank-1',
      date: DateTime(2026, 12, 15, 8),
      ph: 7.1,
    );
    final provider = AquariumProvider(
      aquariums: [
        AquariumProfile(
          id: 'tank-1',
          name: 'Test tank',
          volumeNetLiters: 60,
          setupDate: DateTime(2025),
          type: TankType.freshwater,
        ),
      ],
      activeAquariumId: 'tank-1',
      waterTests: [older, newer],
    );
    addTearDown(provider.dispose);

    expect(provider.waterTests.map((item) => item.id), ['newer', 'older']);
  });

  test('measurement date validation allows five years and five minutes', () {
    final now = DateTime(2026, 12, 18, 21, 18);

    expect(
      validateMeasurementDateTime(DateTime(2021, 12, 18), now: now),
      MeasurementDateTimeValidation.valid,
    );
    expect(
      validateMeasurementDateTime(
        now.add(measurementDateTimeFutureTolerance),
        now: now,
      ),
      MeasurementDateTimeValidation.valid,
    );
    expect(
      validateMeasurementDateTime(DateTime(2021, 12, 17, 23, 59), now: now),
      MeasurementDateTimeValidation.tooOld,
    );
    expect(
      validateMeasurementDateTime(
        now
            .add(measurementDateTimeFutureTolerance)
            .add(const Duration(minutes: 1)),
        now: now,
      ),
      MeasurementDateTimeValidation.inFuture,
    );
  });
}
