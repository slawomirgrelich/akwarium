import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../aquarium_calculators_service.dart';

enum FertilizerCategory { macro, micro, carbon, conditioner, other }

enum FertilizerMode { readyMade, solution }

class FertilizerSolution {
  const FertilizerSolution({
    this.saltName,
    this.element,
    this.solutionMl,
    this.saltGrams,
    this.saltFactor,
    this.aquariumLiters,
    this.targetPpm,
    this.elementMgPerMl,
    this.ppmPerMlAt100L,
  });

  final String? saltName;
  final String? element;
  final double? solutionMl;
  final double? saltGrams;
  final double? saltFactor;
  final double? aquariumLiters;
  final double? targetPpm;
  final double? elementMgPerMl;
  final double? ppmPerMlAt100L;

  factory FertilizerSolution.fromCalculator({
    required SaltRecipe recipe,
    required double solutionMl,
    required double saltGrams,
    required double aquariumLiters,
    required double targetPpm,
  }) {
    final normalized = calculateFertilizerDose(
      aquariumLiters: 100,
      solutionMl: solutionMl,
      saltGrams: saltGrams,
      targetPpm: targetPpm,
      saltFactor: recipe.factor,
    );
    if (!aquariumLiters.isFinite || aquariumLiters <= 0 ||
        !normalized.ppmPerMl.isFinite ||
        !(normalized.ppmPerMl * 100).isFinite) {
      throw ArgumentError('Invalid solution concentration or aquarium volume.');
    }
    return FertilizerSolution(
      saltName: recipe.name,
      element: recipe.element,
      solutionMl: solutionMl,
      saltGrams: saltGrams,
      saltFactor: recipe.factor,
      aquariumLiters: aquariumLiters,
      targetPpm: targetPpm,
      elementMgPerMl: normalized.ppmPerMl * 100,
      ppmPerMlAt100L: normalized.ppmPerMl,
    );
  }

  Map<String, dynamic> toMap() => {
    if (saltName != null) 'saltName': saltName,
    if (element != null) 'element': element,
    if (solutionMl != null) 'solutionMl': solutionMl,
    if (saltGrams != null) 'saltGrams': saltGrams,
    if (saltFactor != null) 'saltFactor': saltFactor,
    if (aquariumLiters != null) 'aquariumLiters': aquariumLiters,
    if (targetPpm != null) 'targetPpm': targetPpm,
    if (elementMgPerMl != null) 'elementMgPerMl': elementMgPerMl,
    if (ppmPerMlAt100L != null) 'ppmPerMlAt100L': ppmPerMlAt100L,
  };

  factory FertilizerSolution.fromMap(Map<String, dynamic> map) =>
      FertilizerSolution(
        saltName: _text(map['saltName']),
        element: _text(map['element']),
        solutionMl: _number(map['solutionMl'], positive: true),
        saltGrams: _number(map['saltGrams']),
        saltFactor: _number(map['saltFactor'], positive: true),
        aquariumLiters: _number(map['aquariumLiters'], positive: true),
        targetPpm: _number(map['targetPpm']),
        elementMgPerMl: _number(map['elementMgPerMl']),
        ppmPerMlAt100L: _number(map['ppmPerMlAt100L']),
      );
}

class FertilizerItem {
  const FertilizerItem({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.category = FertilizerCategory.other,
    this.unit = 'ml',
    this.mode = FertilizerMode.readyMade,
    this.solution,
    this.note = '',
    this.isArchived = false,
  });

  final String id;
  final String name;
  final FertilizerCategory category;
  final String unit;
  final FertilizerMode mode;
  final FertilizerSolution? solution;
  final String note;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  FertilizerItem copyWith({
    String? id,
    String? name,
    FertilizerCategory? category,
    String? unit,
    FertilizerMode? mode,
    FertilizerSolution? solution,
    String? note,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => FertilizerItem(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    unit: unit ?? this.unit,
    mode: mode ?? this.mode,
    solution: mode == FertilizerMode.readyMade ? null : solution ?? this.solution,
    note: note ?? this.note,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'category': category.name,
    'unit': unit,
    'mode': mode.name,
    'solution': solution?.toMap(),
    'note': note,
    'isArchived': isArchived,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  Map<String, dynamic> toFirestore() => {
    ...toMap(),
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory FertilizerItem.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final createdAt = _date(map['createdAt']) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    final rawSolution = map['solution'];
    final solution = rawSolution is Map<String, dynamic>
        ? FertilizerSolution.fromMap(rawSolution)
        : null;
    if (rawSolution != null && solution == null) {
      debugPrint('FertilizerItem: ignoring malformed solution.');
    }
    return FertilizerItem(
      id: documentId ?? _text(map['id']) ?? '',
      name: _text(map['name']) ?? '',
      category: _enumValue(FertilizerCategory.values, map['category']) ??
          FertilizerCategory.other,
      unit: _text(map['unit']) ?? 'ml',
      mode: _enumValue(FertilizerMode.values, map['mode']) ??
          (solution == null ? FertilizerMode.readyMade : FertilizerMode.solution),
      solution: solution,
      note: _text(map['note']) ?? '',
      isArchived: map['isArchived'] == true,
      createdAt: createdAt,
      updatedAt: _date(map['updatedAt']) ?? createdAt,
    );
  }
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

T? _enumValue<T extends Enum>(List<T> values, Object? raw) {
  for (final value in values) {
    if (value.name == raw) return value;
  }
  if (raw != null) debugPrint('FertilizerItem: unknown enum value; using fallback.');
  return null;
}

double? _number(Object? value, {bool positive = false}) {
  if (value == null) return null;
  final parsed = value is num
      ? value.toDouble()
      : value is String
          ? double.tryParse(value.trim().replaceAll(',', '.'))
          : null;
  if (parsed != null && parsed.isFinite && (positive ? parsed > 0 : parsed >= 0)) {
    return parsed;
  }
  debugPrint('FertilizerItem: ignoring invalid solution number.');
  return null;
}

DateTime? _date(Object? value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  debugPrint('FertilizerItem: invalid date; using fallback.');
  return null;
}
