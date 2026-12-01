import '../models/species_models.dart';

enum SpeciesCompatibilityLevel { good, caution, conflict }

enum SpeciesCompatibilityIssueType {
  insufficientVolume,
  missingVolume,
  phOutsideRange,
  temperatureOutsideRange,
  ghOutsideRange,
  missingParameters,
  groupSize,
  marineTankMismatch,
  fishInShrimpTank,
  predatorRisk,
  incompatibleTemperatureRanges,
  incompatiblePhRanges,
  territorialRisk,
  unverifiedStock,
  currentStockUnavailable,
}

class SpeciesCompatibilityIssue {
  const SpeciesCompatibilityIssue({
    required this.type,
    required this.level,
    this.actual,
    this.minimum,
    this.maximum,
    this.otherSpecies,
  });

  final SpeciesCompatibilityIssueType type;
  final SpeciesCompatibilityLevel level;
  final num? actual;
  final num? minimum;
  final num? maximum;
  final String? otherSpecies;
}

class SpeciesCompatibilityAssessment {
  const SpeciesCompatibilityAssessment({
    required this.level,
    required this.issues,
  });

  final SpeciesCompatibilityLevel level;
  final List<SpeciesCompatibilityIssue> issues;

  bool get isCompatible => level == SpeciesCompatibilityLevel.good;
  bool get hasConflict => level == SpeciesCompatibilityLevel.conflict;
  bool get hasCaution => level == SpeciesCompatibilityLevel.caution;
}

class StockedSpecies {
  const StockedSpecies({
    required this.name,
    required this.nameLatin,
    required this.count,
    required this.category,
    this.species,
  });

  factory StockedSpecies.fromMap(Map<String, dynamic> entry) {
    return StockedSpecies(
      name: '${entry['namePl'] ?? entry['name'] ?? ''}',
      nameLatin: '${entry['nameLatin'] ?? entry['latinName'] ?? ''}',
      count: entry['count'] is num ? (entry['count'] as num).toInt() : 1,
      category: '${entry['categoryLabel'] ?? entry['category'] ?? ''}',
    );
  }

  final String name;
  final String nameLatin;
  final int count;
  final String category;
  final Species? species;

  StockedSpecies withCatalogSpecies(Species? value) => StockedSpecies(
    name: name,
    nameLatin: nameLatin,
    count: count,
    category: category,
    species: value,
  );
}

SpeciesCompatibilityAssessment evaluateSpeciesCompatibility({
  required Species species,
  required int plannedCount,
  required double? volumeLiters,
  String aquariumType = '',
  double? ph,
  double? temperature,
  double? gh,
  List<StockedSpecies> currentStock = const [],
  bool currentStockAvailable = true,
}) {
  final issues = <SpeciesCompatibilityIssue>[];
  final minimumLiters = species.aquariumMinimumLiters;
  final safeCount = plannedCount < 1 ? 1 : plannedCount;

  if (minimumLiters != null) {
    if (volumeLiters == null || volumeLiters <= 0) {
      issues.add(
        const SpeciesCompatibilityIssue(
          type: SpeciesCompatibilityIssueType.missingVolume,
          level: SpeciesCompatibilityLevel.caution,
        ),
      );
    } else if (volumeLiters < minimumLiters) {
      issues.add(
        SpeciesCompatibilityIssue(
          type: SpeciesCompatibilityIssueType.insufficientVolume,
          level: SpeciesCompatibilityLevel.conflict,
          actual: volumeLiters,
          minimum: minimumLiters,
        ),
      );
    }
  }

  final normalizedType = aquariumType.toLowerCase();
  if (normalizedType.contains('marine') ||
      normalizedType.contains('morsk') ||
      normalizedType.contains('salt')) {
    issues.add(
      const SpeciesCompatibilityIssue(
        type: SpeciesCompatibilityIssueType.marineTankMismatch,
        level: SpeciesCompatibilityLevel.conflict,
      ),
    );
  } else if ((normalizedType.contains('shrimp') ||
          normalizedType.contains('krewet')) &&
      species.category == SpeciesCategory.fish) {
    issues.add(
      const SpeciesCompatibilityIssue(
        type: SpeciesCompatibilityIssueType.fishInShrimpTank,
        level: SpeciesCompatibilityLevel.caution,
      ),
    );
  }

  if (ph != null && !species.phRange.contains(ph)) {
    issues.add(
      SpeciesCompatibilityIssue(
        type: SpeciesCompatibilityIssueType.phOutsideRange,
        level: SpeciesCompatibilityLevel.conflict,
        actual: ph,
        minimum: species.phRange.min,
        maximum: species.phRange.max,
      ),
    );
  }
  if (temperature != null &&
      !species.tempRange.contains(temperature)) {
    issues.add(
      SpeciesCompatibilityIssue(
        type: SpeciesCompatibilityIssueType.temperatureOutsideRange,
        level: SpeciesCompatibilityLevel.conflict,
        actual: temperature,
        minimum: species.tempRange.min,
        maximum: species.tempRange.max,
      ),
    );
  }
  if (gh != null && !species.ghRange.contains(gh)) {
    issues.add(
      SpeciesCompatibilityIssue(
        type: SpeciesCompatibilityIssueType.ghOutsideRange,
        level: SpeciesCompatibilityLevel.caution,
        actual: gh,
        minimum: species.ghRange.min,
        maximum: species.ghRange.max,
      ),
    );
  }
  if (ph == null || temperature == null || gh == null) {
    issues.add(
      const SpeciesCompatibilityIssue(
        type: SpeciesCompatibilityIssueType.missingParameters,
        level: SpeciesCompatibilityLevel.caution,
      ),
    );
  }

  final recommendedGroup = recommendedSpeciesGroupSize(species);
  final existingSameSpecies = currentStock
      .where(
        (item) =>
            item.species?.id == species.id ||
            (item.nameLatin.trim().isNotEmpty &&
                item.nameLatin.trim().toLowerCase() ==
                    species.nameLatin.toLowerCase()),
      )
      .fold(0, (total, item) => total + item.count);
  if (recommendedGroup > 1 && safeCount + existingSameSpecies < recommendedGroup) {
    issues.add(
      SpeciesCompatibilityIssue(
        type: SpeciesCompatibilityIssueType.groupSize,
        level: SpeciesCompatibilityLevel.caution,
        actual: safeCount + existingSameSpecies,
        minimum: recommendedGroup,
      ),
    );
  }

  if (!currentStockAvailable) {
    issues.add(
      const SpeciesCompatibilityIssue(
        type: SpeciesCompatibilityIssueType.currentStockUnavailable,
        level: SpeciesCompatibilityLevel.caution,
      ),
    );
  } else {
    for (final other in currentStock) {
      final otherSpecies = other.species;
      final sameSpecies =
          otherSpecies?.id == species.id ||
          (other.nameLatin.trim().isNotEmpty &&
              other.nameLatin.trim().toLowerCase() ==
                  species.nameLatin.toLowerCase());
      if (sameSpecies) continue;

      if (otherSpecies == null) {
        issues.add(
          SpeciesCompatibilityIssue(
            type: SpeciesCompatibilityIssueType.unverifiedStock,
            level: SpeciesCompatibilityLevel.caution,
            otherSpecies: _stockedSpeciesLabel(other),
          ),
        );
        continue;
      }

      if (_isPredatorConflict(species, otherSpecies) ||
          _isPredatorConflict(otherSpecies, species)) {
        issues.add(
          SpeciesCompatibilityIssue(
            type: SpeciesCompatibilityIssueType.predatorRisk,
            level: SpeciesCompatibilityLevel.conflict,
            otherSpecies: _stockedSpeciesLabel(other),
          ),
        );
        continue;
      }

      if (species.category != SpeciesCategory.plant &&
          otherSpecies.category != SpeciesCategory.plant) {
        if (!species.tempRange.overlaps(otherSpecies.tempRange)) {
          issues.add(
            SpeciesCompatibilityIssue(
              type:
                  SpeciesCompatibilityIssueType.incompatibleTemperatureRanges,
              level: SpeciesCompatibilityLevel.conflict,
              otherSpecies: _stockedSpeciesLabel(other),
            ),
          );
          continue;
        }
        if (!species.phRange.overlaps(otherSpecies.phRange)) {
          issues.add(
            SpeciesCompatibilityIssue(
              type: SpeciesCompatibilityIssueType.incompatiblePhRanges,
              level: SpeciesCompatibilityLevel.conflict,
              otherSpecies: _stockedSpeciesLabel(other),
            ),
          );
          continue;
        }
      }

      if (species.category != SpeciesCategory.plant &&
          otherSpecies.category != SpeciesCategory.plant &&
          (_isTerritorial(species) || _isTerritorial(otherSpecies))) {
        issues.add(
          SpeciesCompatibilityIssue(
            type: SpeciesCompatibilityIssueType.territorialRisk,
            level: SpeciesCompatibilityLevel.caution,
            otherSpecies: _stockedSpeciesLabel(other),
          ),
        );
      }
    }
  }

  final level = issues.any(
        (issue) => issue.level == SpeciesCompatibilityLevel.conflict,
      )
      ? SpeciesCompatibilityLevel.conflict
      : issues.isNotEmpty
      ? SpeciesCompatibilityLevel.caution
      : SpeciesCompatibilityLevel.good;
  final uniqueIssues = <String, SpeciesCompatibilityIssue>{};
  for (final issue in issues) {
    final key =
        '${issue.type.name}|${issue.otherSpecies ?? ''}|'
        '${issue.actual ?? ''}|${issue.minimum ?? ''}|${issue.maximum ?? ''}';
    if (!uniqueIssues.containsKey(key) ||
        _severity(issue.level) > _severity(uniqueIssues[key]!.level)) {
      uniqueIssues[key] = issue;
    }
  }
  return SpeciesCompatibilityAssessment(
    level: level,
    issues: uniqueIssues.values.toList(growable: false),
  );
}

int recommendedSpeciesGroupSize(Species species) {
  if (species.category == SpeciesCategory.plant) return 1;
  final normalized =
      '${species.id} ${species.namePl} ${species.description}'.toLowerCase();
  if (species.category == SpeciesCategory.invertebrate &&
      (normalized.contains('shrimp') || normalized.contains('krewet'))) {
    return 5;
  }
  if (species.category != SpeciesCategory.fish) return 1;
  if (normalized.contains('kiry') ||
      normalized.contains('corydoras') ||
      normalized.contains('otosek') ||
      normalized.contains('otocinclus')) {
    return 6;
  }
  if (normalized.contains('disc') ||
      normalized.contains('paletk') ||
      normalized.contains('synodontis')) {
    return 5;
  }
  if (normalized.contains('stadn') ||
      normalized.contains('ławic') ||
      normalized.contains('lawic') ||
      normalized.contains('grup') ||
      normalized.contains('towarzysk')) {
    return 6;
  }
  return 1;
}

List<StockedSpecies> resolveStockedSpecies(
  List<StockedSpecies> entries,
  List<Species> catalog,
) {
  return entries
      .map((entry) {
        final normalized = entry.nameLatin.trim().toLowerCase();
        Species? species;
        for (final candidate in catalog) {
          if (candidate.nameLatin.toLowerCase() == normalized) {
            species = candidate;
            break;
          }
        }
        return entry.withCatalogSpecies(species);
      })
      .toList(growable: false);
}

String _stockedSpeciesLabel(StockedSpecies item) {
  if (item.nameLatin.trim().isNotEmpty) return item.nameLatin.trim();
  return item.name.trim().isEmpty ? item.category : item.name.trim();
}

bool _isPredatorConflict(Species? predator, Species? prey) {
  if (predator == null || prey == null) return false;
  if (prey.category == SpeciesCategory.invertebrate) {
    final predatorText =
        '${predator.id} ${predator.namePl} ${predator.description}'.toLowerCase();
    return predator.category == SpeciesCategory.fish &&
        (predatorText.contains('drapież') ||
            predatorText.contains('drapieżny') ||
            predator.minTankVolumeLiters >= 180);
  }
  return false;
}

bool _isTerritorial(Species? species) {
  if (species == null) return false;
  final text =
      '${species.id} ${species.namePl} ${species.description}'.toLowerCase();
  return text.contains('terytorial') ||
      text.contains('agres') ||
      text.contains('pielęgnic');
}

int _severity(SpeciesCompatibilityLevel level) => switch (level) {
  SpeciesCompatibilityLevel.good => 0,
  SpeciesCompatibilityLevel.caution => 1,
  SpeciesCompatibilityLevel.conflict => 2,
};
