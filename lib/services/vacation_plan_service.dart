enum VacationDuration { short, week, long }

extension VacationDurationDays on VacationDuration {
  int get days => switch (this) {
    VacationDuration.short => 3,
    VacationDuration.week => 7,
    VacationDuration.long => 14,
  };
}

enum VacationChecklistKind {
  inspectWater,
  checkFilter,
  checkHeater,
  checkAeration,
  restoreWaterLevel,
  prepareFeed,
  labelEquipment,
  longVisit,
  emergencyContact,
}

class VacationPlanInput {
  const VacationPlanInput({
    required this.aquariumName,
    required this.netVolumeLiters,
    required this.aquariumType,
    required this.duration,
    this.temperature,
    this.stock = const [],
  });

  final String? aquariumName;
  final double? netVolumeLiters;
  final String? aquariumType;
  final VacationDuration duration;
  final double? temperature;
  final List<String> stock;

  bool get hasAquarium => aquariumName?.trim().isNotEmpty == true;
}

class VacationChecklistItem {
  const VacationChecklistItem({
    required this.kind,
    required this.recommendedForLongStay,
  });

  final VacationChecklistKind kind;
  final bool recommendedForLongStay;

  String get id => kind.name;
}

class VacationPlan {
  const VacationPlan({
    required this.input,
    required this.checklist,
    required this.feedingFrequency,
    required this.requiresCaretakerVisit,
  });

  final VacationPlanInput input;
  final List<VacationChecklistItem> checklist;
  final String feedingFrequency;
  final bool requiresCaretakerVisit;
}

class VacationInstructionStrings {
  const VacationInstructionStrings({
    required this.title,
    required this.profile,
    required this.unknownProfile,
    required this.stock,
    required this.beforeLeaving,
    required this.completedTask,
    required this.daily,
    required this.feeding,
    required this.feedLongStay,
    required this.feedWeek,
    required this.feedShort,
    required this.notes,
    required this.emergency,
    required this.contact,
  });

  final String Function(String name, int days) title;
  final String Function(String volume, String type, String temperature) profile;
  final String unknownProfile;
  final String Function(String names) stock;
  final String Function(String tasks) beforeLeaving;

  /// Short description of a checklist item the owner has ticked off.
  final String Function(VacationChecklistKind kind) completedTask;
  final String daily;
  final String feeding;
  final String feedLongStay;
  final String feedWeek;
  final String feedShort;
  final String Function(String notes) notes;
  final String emergency;
  final String Function(String phone) contact;
}

VacationPlan generateVacationPlan(VacationPlanInput input) {
  final checklist = <VacationChecklistItem>[
    for (final kind in [
      VacationChecklistKind.inspectWater,
      VacationChecklistKind.checkFilter,
      VacationChecklistKind.checkHeater,
      VacationChecklistKind.checkAeration,
      VacationChecklistKind.restoreWaterLevel,
      VacationChecklistKind.prepareFeed,
      VacationChecklistKind.labelEquipment,
      VacationChecklistKind.emergencyContact,
    ])
      VacationChecklistItem(kind: kind, recommendedForLongStay: false),
    if (input.duration == VacationDuration.long)
      const VacationChecklistItem(
        kind: VacationChecklistKind.longVisit,
        recommendedForLongStay: true,
      ),
  ];
  return VacationPlan(
    input: input,
    checklist: checklist,
    feedingFrequency: switch (input.duration) {
      VacationDuration.short => 'short',
      VacationDuration.week => 'week',
      VacationDuration.long => 'long',
    },
    requiresCaretakerVisit: input.duration == VacationDuration.long,
  );
}

String buildCaretakerInstruction(
  VacationPlan plan,
  VacationInstructionStrings strings, {
  Set<String> completedIds = const {},
  String contactPhone = '',
  String extraNotes = '',
}) {
  final input = plan.input;
  final name = input.aquariumName?.trim();
  final volume = _validPositive(input.netVolumeLiters);
  final temperature = _validPositive(input.temperature);
  final type = input.aquariumType?.trim();
  final stock = input.stock.where((item) => item.trim().isNotEmpty).toList();
  final completed = [
    for (final item in plan.checklist)
      if (completedIds.contains(item.id)) strings.completedTask(item.kind),
  ];
  final phone = contactPhone.trim();
  final notes = extraNotes.trim();
  final profile =
      volume != null && type != null && type.isNotEmpty && temperature != null
      ? strings.profile(
          _formatVolume(volume),
          type,
          '${temperature.toStringAsFixed(1)}°C',
        )
      : strings.unknownProfile;
  final feedText = switch (plan.input.duration) {
    VacationDuration.short => strings.feedShort,
    VacationDuration.week => strings.feedWeek,
    VacationDuration.long => strings.feedLongStay,
  };
  return [
    strings.title(name?.isNotEmpty == true ? name! : '—', input.duration.days),
    profile,
    if (stock.isNotEmpty) strings.stock(stock.join(', ')),
    if (completed.isNotEmpty) ...[
      '',
      strings.beforeLeaving(completed.join(', ')),
    ],
    '',
    strings.feeding,
    feedText,
    if (notes.isNotEmpty) strings.notes(notes),
    '',
    strings.daily,
    '',
    strings.emergency,
    if (phone.isNotEmpty) strings.contact(phone),
  ].join('\n');
}

double? _validPositive(double? value) =>
    value != null && value.isFinite && value > 0 ? value : null;

/// "230" for whole liters, otherwise one decimal ("62.5").
String _formatVolume(double liters) {
  final text = liters.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}
