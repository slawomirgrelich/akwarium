import '../models/aquarium_model.dart';

AquariumModel aquariumModelFromProfile(AquariumProfile aquarium) =>
    AquariumModel(
      id: aquarium.id,
      name: aquarium.name,
      capacityLiters: aquarium.volumeNetLiters,
      setupDate: aquarium.setupDate,
      type: aquarium.type.name,
      lengthCm: aquarium.lengthCm,
      widthCm: aquarium.widthCm,
      heightCm: aquarium.heightCm,
      isArchived: aquarium.isArchived,
      waterParameterConfig: aquarium.waterParameterConfig,
      endDate: aquarium.endDate,
    );
