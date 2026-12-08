import 'package:akwarium/models/aquarium_model.dart';
import 'package:akwarium/models/water_parameter_config.dart';
import 'package:akwarium/models/water_standards.dart';
import 'package:akwarium/utils/aquarium_model_conversion.dart';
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
}
