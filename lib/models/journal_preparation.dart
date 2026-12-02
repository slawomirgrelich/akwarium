class JournalPreparation {
  const JournalPreparation({
    required this.name,
    this.dose,
    this.unit = 'ml',
  });

  final String name;
  final double? dose;
  final String unit;

  Map<String, dynamic> toMap() => {
    'name': name,
    if (dose != null) 'dose': dose,
    'unit': unit,
  };

  factory JournalPreparation.fromMap(Map<String, dynamic> map) =>
      JournalPreparation(
        name: map['name']?.toString().trim() ?? '',
        dose: (map['dose'] as num?)?.toDouble(),
        unit: map['unit']?.toString().trim().isNotEmpty == true
            ? map['unit'].toString()
            : 'ml',
      );
}
