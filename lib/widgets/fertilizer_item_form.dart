import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/fertilizer_item.dart';
import '../services/fertilizer_catalog_service.dart';
import '../utils/app_snackbar.dart';
import '../services/review_prompt_service.dart';

String fertilizerCategoryLabel(AppLocalizations l10n, FertilizerCategory category) =>
    switch (category) {
      FertilizerCategory.macro => l10n.fertilizerCatalogMacro,
      FertilizerCategory.micro => l10n.fertilizerCatalogMicro,
      FertilizerCategory.carbon => l10n.fertilizerCatalogCarbon,
      FertilizerCategory.conditioner => l10n.fertilizerCatalogConditioner,
      FertilizerCategory.other => l10n.fertilizerCatalogOther,
    };

class FertilizerItemForm extends StatefulWidget {
  const FertilizerItemForm({
    required this.item,
    required this.onSave,
    super.key,
  });
  final FertilizerItem item;
  final Future<void> Function(FertilizerItem item) onSave;

  @override
  State<FertilizerItemForm> createState() => _FertilizerItemFormState();
}

class _FertilizerItemFormState extends State<FertilizerItemForm>
    with ReviewPromptFormGuard {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item.name);
  late final _unit = TextEditingController(text: widget.item.unit);
  late final _note = TextEditingController(text: widget.item.note);
  late FertilizerCategory _category = widget.item.category;
  late FertilizerMode _mode = widget.item.mode;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _validate(String? value, int limit, {bool required = true}) {
    final l10n = AppLocalizations.of(context)!;
    final text = value?.trim() ?? '';
    if (required && text.isEmpty) return l10n.fertilizerCatalogRequired;
    if (text.length > limit) return l10n.fertilizerCatalogTooLong(limit);
    return null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(widget.item.copyWith(
        name: _name.text.trim(),
        unit: _unit.text.trim(),
        note: _note.text.trim(),
        category: _category,
        mode: _mode,
      ));
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      context.showAppSnackBar(SnackBar(content: Text(
        error is FertilizerLimitException
            ? l10n.fertilizerCatalogLimit
            : l10n.fertilizerCatalogError(error.toString()),
      )));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(
          widget.item.id.isEmpty ? l10n.fertilizerCatalogNew : l10n.editAction,
        )),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    key: const Key('fertilizer-name'),
                    controller: _name,
                    enabled: !_saving,
                    decoration: InputDecoration(labelText: l10n.fertilizerCatalogName),
                    validator: (value) => _validate(value, 120),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<FertilizerCategory>(
                    initialValue: _category,
                    decoration: InputDecoration(labelText: l10n.category),
                    items: [
                      for (final category in FertilizerCategory.values)
                        DropdownMenuItem(
                          value: category,
                          child: Text(fertilizerCategoryLabel(l10n, category)),
                        ),
                    ],
                    onChanged: _saving ? null : (value) => setState(() => _category = value!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('fertilizer-unit'),
                    controller: _unit,
                    enabled: !_saving,
                    decoration: InputDecoration(labelText: l10n.fertilizerCatalogUnit),
                    validator: (value) => _validate(value, 20),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<FertilizerMode>(
                    initialValue: _mode,
                    decoration: InputDecoration(labelText: l10n.fertilizerCatalogMode),
                    items: [
                      DropdownMenuItem(
                        value: FertilizerMode.readyMade,
                        child: Text(l10n.fertilizerCatalogBottle),
                      ),
                      DropdownMenuItem(
                        value: FertilizerMode.solution,
                        child: Text(l10n.fertilizerCatalogSolution),
                      ),
                    ],
                    onChanged: _saving ? null : (value) => setState(() => _mode = value!),
                  ),
                  if (_mode == FertilizerMode.solution) ...[
                    const SizedBox(height: 16),
                    FertilizerSolutionDetails(solution: widget.item.solution),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('fertilizer-note'),
                    controller: _note,
                    enabled: !_saving,
                    minLines: 2,
                    maxLines: 5,
                    decoration: InputDecoration(labelText: l10n.notesOptionalLabel),
                    validator: (value) => _validate(value, 2000, required: false),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FertilizerSolutionDetails extends StatelessWidget {
  const FertilizerSolutionDetails({required this.solution, super.key});
  final FertilizerSolution? solution;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = solution;
    if (value == null) return Text(l10n.fertilizerCatalogNoSolution);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text([value.saltName, value.element].whereType<String>().join(' · ')),
        if (value.solutionMl case final ml?)
          Text('${l10n.solutionCapacity}: $ml ml'),
        if (value.saltGrams case final grams?)
          Text('${l10n.saltAmount}: $grams g'),
        if (value.aquariumLiters case final liters?)
          Text('${l10n.netCapacity}: $liters l'),
        if (value.targetPpm case final ppm?)
          Text('${l10n.weeklyTarget}: $ppm mg/l'),
        if (value.elementMgPerMl case final mg?)
          Text(l10n.fertilizerCatalogConcentration(mg.toStringAsPrecision(6))),
        if (value.ppmPerMlAt100L case final ppm?)
          Text(l10n.fertilizerCatalogNormalized(ppm.toStringAsPrecision(6))),
      ],
    );
  }
}
