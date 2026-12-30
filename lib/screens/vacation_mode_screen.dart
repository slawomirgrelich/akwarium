import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_localizations.dart';
import '../models/aquarium_model.dart';
import '../services/vacation_plan_service.dart';
import '../utils/app_snackbar.dart';
import '../utils/localized_labels.dart';

class VacationModeScreen extends StatefulWidget {
  const VacationModeScreen({this.aquariumId, super.key});

  final String? aquariumId;

  @override
  State<VacationModeScreen> createState() => _VacationModeScreenState();
}

class _VacationModeScreenState extends State<VacationModeScreen> {
  VacationDuration _duration = VacationDuration.week;
  final Set<String> _completed = {};
  final _phone = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AquariumProvider?>();
    final aquariums =
        provider?.aquariums.where((item) => !item.isArchived).toList() ??
        const <AquariumProfile>[];
    final aquarium = _resolveAquarium(provider, aquariums);
    final latest = provider?.waterTests
        .where((test) => test.aquariumId == aquarium?.id && test.temp != null)
        .firstOrNull;
    final stock = provider?.inhabitants
        .where((item) => item.aquariumId == aquarium?.id)
        .map((item) => '${item.name} ×${item.count}')
        .toList(growable: false);
    final plan = aquarium == null
        ? null
        : generateVacationPlan(
            VacationPlanInput(
              aquariumName: aquarium.name,
              netVolumeLiters: aquarium.volumeNetLiters,
              aquariumType: tankTypeLabel(l10n, aquarium.type),
              duration: _duration,
              temperature: latest?.temp,
              stock: stock ?? const [],
            ),
          );
    final completedCount = plan == null
        ? 0
        : plan.checklist.where((item) => _completed.contains(item.id)).length;

    return Scaffold(
      backgroundColor: const Color(0xFF04131C),
      appBar: AppBar(
        title: Text(l10n.vacationModeTitle),
        backgroundColor: const Color(0xFF04131C),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Text(
              l10n.vacationModeDescription,
              style: const TextStyle(color: Color(0xFFCBD5E1)),
            ),
            const SizedBox(height: 16),
            if (aquarium == null || plan == null)
              _VacationSurface(
                child: Column(
                  children: [
                    const Icon(
                      Icons.luggage_outlined,
                      size: 42,
                      color: Color(0xFF22D3EE),
                    ),
                    const SizedBox(height: 12),
                    Text(l10n.addAquariumToStart, textAlign: TextAlign.center),
                  ],
                ),
              )
            else ...[
              _VacationSurface(
                child: DropdownButtonFormField<String>(
                  initialValue: aquarium.id,
                  decoration: InputDecoration(labelText: l10n.activeAquarium),
                  items: aquariums
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(item.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _completed.clear();
                      _notes.clear();
                    });
                    provider?.selectAquarium(value);
                  },
                ),
              ),
              const SizedBox(height: 14),
              _VacationSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.vacationDurationTitle,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<VacationDuration>(
                      segments: [
                        ButtonSegment(
                          value: VacationDuration.short,
                          label: Text(l10n.vacationDurationShort),
                        ),
                        ButtonSegment(
                          value: VacationDuration.week,
                          label: Text(l10n.vacationDurationWeek),
                        ),
                        ButtonSegment(
                          value: VacationDuration.long,
                          label: Text(l10n.vacationDurationLong),
                        ),
                      ],
                      selected: {_duration},
                      onSelectionChanged: (value) =>
                          setState(() => _duration = value.single),
                    ),
                    const SizedBox(height: 14),
                    LinearProgressIndicator(
                      key: const Key('vacationChecklistProgress'),
                      value: plan.checklist.isEmpty
                          ? 0
                          : completedCount / plan.checklist.length,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.vacationChecklistProgress(
                        completedCount,
                        plan.checklist.length,
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _VacationSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.vacationChecklistTitle,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    for (final item in plan.checklist)
                      CheckboxListTile(
                        key: ValueKey('vacation-${item.id}'),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _completed.contains(item.id),
                        title: Text(_checklistTitle(l10n, item.kind)),
                        subtitle: item.recommendedForLongStay
                            ? Text(l10n.vacationLongStayHint)
                            : null,
                        onChanged: (checked) => setState(() {
                          if (checked == true) {
                            _completed.add(item.id);
                          } else {
                            _completed.remove(item.id);
                          }
                        }),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _VacationSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.vacationCaretakerDetailsTitle,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const Key('vacationPhone'),
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      decoration: InputDecoration(
                        labelText: l10n.vacationPhoneLabel,
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const Key('vacationNotes'),
                      controller: _notes,
                      minLines: 2,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: l10n.vacationNotesLabel,
                        alignLabelWithHint: true,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _VacationSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.assignment_outlined,
                          color: Color(0xFF22D3EE),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.vacationCaretakerTitle,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SelectableText(_instruction(plan, l10n)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _copyInstruction(
                              context,
                              _instruction(plan, l10n),
                            ),
                            icon: const Icon(Icons.copy_outlined),
                            label: Text(l10n.vacationCopyInstruction),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _shareInstruction(
                              context,
                              _instruction(plan, l10n),
                            ),
                            icon: const Icon(Icons.ios_share_outlined),
                            label: Text(l10n.vacationShareInstruction),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  AquariumProfile? _resolveAquarium(
    AquariumProvider? provider,
    List<AquariumProfile> aquariums,
  ) {
    if (aquariums.isEmpty) return null;
    final requested = widget.aquariumId?.trim() ?? '';
    for (final aquarium in aquariums) {
      if (aquarium.id == requested) return aquarium;
    }
    return provider?.selectedAquarium ?? aquariums.firstOrNull;
  }

  String _instruction(VacationPlan plan, AppLocalizations l10n) =>
      buildCaretakerInstruction(
        plan,
        VacationInstructionStrings(
          title: l10n.vacationInstructionTitle,
          profile: l10n.vacationInstructionProfile,
          unknownProfile: l10n.vacationInstructionUnknownProfile,
          stock: l10n.vacationInstructionStock,
          beforeLeaving: l10n.vacationInstructionBeforeLeaving,
          completedTask: (kind) => _completedTaskLabel(l10n, kind),
          daily: l10n.vacationInstructionDaily,
          feeding: l10n.vacationInstructionFeeding,
          feedLongStay: l10n.vacationInstructionFeedLong,
          feedWeek: l10n.vacationInstructionFeedWeek,
          feedShort: l10n.vacationInstructionFeedShort,
          notes: l10n.vacationInstructionNotes,
          emergency: l10n.vacationInstructionEmergency,
          contact: l10n.vacationInstructionContact,
        ),
        completedIds: _completed,
        contactPhone: _phone.text,
        extraNotes: _notes.text,
      );

  Future<void> _copyInstruction(BuildContext context, String text) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted || !context.mounted) return;
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.vacationInstructionCopied)),
      );
    } on Object catch (_) {
      if (!mounted || !context.mounted) return;
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.vacationInstructionCopyFailed)),
      );
    }
  }

  Future<void> _shareInstruction(BuildContext context, String text) async {
    final subject = AppLocalizations.of(context)!.vacationCaretakerTitle;
    try {
      await SharePlus.instance.share(ShareParams(subject: subject, text: text));
    } on Object catch (_) {
      if (!mounted || !context.mounted) return;
      await _copyInstruction(context, text);
    }
  }
}

class _VacationSurface extends StatelessWidget {
  const _VacationSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF0B1F2C),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: const EdgeInsets.all(18), child: child),
  );
}

String _checklistTitle(AppLocalizations l10n, VacationChecklistKind kind) =>
    switch (kind) {
      VacationChecklistKind.inspectWater => l10n.vacationCheckWater,
      VacationChecklistKind.checkFilter => l10n.vacationCheckFilter,
      VacationChecklistKind.checkHeater => l10n.vacationCheckHeater,
      VacationChecklistKind.checkAeration => l10n.vacationCheckAeration,
      VacationChecklistKind.restoreWaterLevel => l10n.vacationCheckWaterLevel,
      VacationChecklistKind.prepareFeed => l10n.vacationCheckFeed,
      VacationChecklistKind.labelEquipment => l10n.vacationCheckEquipment,
      VacationChecklistKind.longVisit => l10n.vacationCheckLongVisit,
      VacationChecklistKind.emergencyContact =>
        l10n.vacationCheckEmergencyContact,
    };

String _completedTaskLabel(AppLocalizations l10n, VacationChecklistKind kind) =>
    switch (kind) {
      VacationChecklistKind.inspectWater => l10n.vacationDoneWater,
      VacationChecklistKind.checkFilter => l10n.vacationDoneFilter,
      VacationChecklistKind.checkHeater => l10n.vacationDoneHeater,
      VacationChecklistKind.checkAeration => l10n.vacationDoneAeration,
      VacationChecklistKind.restoreWaterLevel => l10n.vacationDoneWaterLevel,
      VacationChecklistKind.prepareFeed => l10n.vacationDoneFeed,
      VacationChecklistKind.labelEquipment => l10n.vacationDoneEquipment,
      VacationChecklistKind.longVisit => l10n.vacationDoneLongVisit,
      VacationChecklistKind.emergencyContact =>
        l10n.vacationDoneEmergencyContact,
    };
