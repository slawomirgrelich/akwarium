import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import '../models/ai_diagnostic_case.dart';
import '../services/ai_diagnostic_case_service.dart';
import '../utils/app_snackbar.dart';
import '../utils/firebase_runtime.dart';
import '../utils/scan_image.dart';

class AiDiagnosticCasesSection extends StatefulWidget {
  const AiDiagnosticCasesSection({required this.aquariumId, super.key});

  final String aquariumId;

  @override
  State<AiDiagnosticCasesSection> createState() =>
      _AiDiagnosticCasesSectionState();
}

class _AiDiagnosticCasesSectionState extends State<AiDiagnosticCasesSection> {
  AiDiagnosticCaseService? _service;
  Stream<List<AiDiagnosticCase>>? _casesStream;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant AiDiagnosticCasesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.aquariumId != widget.aquariumId) _reload();
  }

  void _reload() {
    if (safeFirebaseCurrentUser('AiDiagnosticCasesSection') == null) {
      _casesStream = Stream.value(const []);
    } else {
      _casesStream = (_service ??= AiDiagnosticCaseService()).watchCases(
        widget.aquariumId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AiDiagnosticCase>>(
      stream: _casesStream,
      builder: (context, snapshot) {
        final cases = snapshot.data ?? const <AiDiagnosticCase>[];
        return AiDiagnosticCaseHistory(
          cases: cases,
          loading:
              snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData,
          error: snapshot.error,
          onRetry: () => setState(_reload),
          onStatusChanged: (item, status) => updateAiCaseStatus(
            context,
            _service,
            widget.aquariumId,
            item,
            status,
          ),
          onAddFollowUp: (item) =>
              addAiCaseFollowUp(context, _service, widget.aquariumId, item),
        );
      },
    );
  }
}

Future<void> updateAiCaseStatus(
  BuildContext context,
  AiDiagnosticCaseService? service,
  String aquariumId,
  AiDiagnosticCase item,
  AiDiagnosticCaseStatus status,
) async {
  if (service == null) return;
  try {
    await service.updateStatus(aquariumId, item.id, status);
  } on Object catch (error) {
    if (context.mounted) {
      context.showAppSnackBar(SnackBar(content: Text('$error')));
    }
  }
}

Future<void> addAiCaseFollowUp(
  BuildContext context,
  AiDiagnosticCaseService? service,
  String aquariumId,
  AiDiagnosticCase item,
) async {
  if (service == null) {
    context.showAppSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.aiCaseLoginRequired),
      ),
    );
    return;
  }
  final input = await showDialog<_FollowUpInput>(
    context: context,
    builder: (_) => const _AddFollowUpDialog(),
  );
  if (input == null || !context.mounted) return;
  try {
    final photoStored = await service.addFollowUp(
      aquariumId: aquariumId,
      caseId: item.id,
      note: input.note,
      imageBytes: input.imageBytes,
      mimeType: input.mimeType,
    );
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    context.showAppSnackBar(
      SnackBar(
        content: Text(
          photoStored
              ? l10n.aiCaseFollowUpSaved
              : l10n.aiCaseFollowUpPhotoPending,
        ),
      ),
    );
  } on Object catch (error) {
    if (context.mounted) {
      context.showAppSnackBar(SnackBar(content: Text('$error')));
    }
  }
}

class AiDiagnosticCaseHistory extends StatelessWidget {
  const AiDiagnosticCaseHistory({
    required this.cases,
    this.loading = false,
    this.error,
    this.onRetry,
    this.onStatusChanged,
    this.onAddFollowUp,
    super.key,
  });

  final List<AiDiagnosticCase> cases;
  final bool loading;
  final Object? error;
  final VoidCallback? onRetry;
  final void Function(AiDiagnosticCase caseItem, AiDiagnosticCaseStatus status)?
  onStatusChanged;
  final void Function(AiDiagnosticCase caseItem)? onAddFollowUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.health_and_safety_outlined,
                  color: Color(0xFF22D3EE),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.aiCaseHistoryTitle,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (error != null)
              Column(
                children: [
                  Text(
                    l10n.aiCaseHistoryLoadError,
                    textAlign: TextAlign.center,
                  ),
                  if (onRetry != null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.scannerTryAgain),
                    ),
                  ],
                ],
              )
            else if (cases.isEmpty)
              Text(
                l10n.aiCaseHistoryEmpty,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: const Color(0xFF94A3B8)),
              )
            else
              ...cases.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _AiCaseTile(
                    item: item,
                    onStatusChanged: onStatusChanged,
                    onAddFollowUp: onAddFollowUp,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AiCaseTile extends StatelessWidget {
  const _AiCaseTile({
    required this.item,
    required this.onStatusChanged,
    required this.onAddFollowUp,
  });

  final AiDiagnosticCase item;
  final void Function(AiDiagnosticCase caseItem, AiDiagnosticCaseStatus status)?
  onStatusChanged;
  final void Function(AiDiagnosticCase caseItem)? onAddFollowUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statusColor = _statusColor(context, item.status);
    return Material(
      color: const Color(0xFF112938),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: ListTile(
        isThreeLine: true,
        onTap: () => showAiDiagnosticCaseDetails(
          context,
          item,
          onStatusChanged: onStatusChanged,
          onAddFollowUp: onAddFollowUp,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.auto_awesome_outlined, color: statusColor),
        ),
        title: Text(
          item.problemName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 3),
            Text(
              '${_formatDate(item.createdAt)} · '
              '${aiCaseStatusLabel(l10n, item.status)}',
              style: TextStyle(color: statusColor, fontSize: 12),
            ),
            const SizedBox(height: 3),
            Text(item.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
            if (item.nextCheckAt != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n.aiCaseNextCheck(_formatDate(item.nextCheckAt!)),
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
            ],
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

Future<void> showAiDiagnosticCaseDetails(
  BuildContext context,
  AiDiagnosticCase item, {
  void Function(AiDiagnosticCase caseItem, AiDiagnosticCaseStatus status)?
  onStatusChanged,
  void Function(AiDiagnosticCase caseItem)? onAddFollowUp,
}) async {
  var currentStatus = item.status;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.problemName,
                  style: Theme.of(sheetContext).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_formatDateTime(item.createdAt)} · '
                  '${item.confidence}%',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<AiDiagnosticCaseStatus>(
                  initialValue: currentStatus,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(sheetContext)!
                        .aiCaseStatusLabel,
                  ),
                  items: AiDiagnosticCaseStatus.values
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(
                            aiCaseStatusLabel(
                              AppLocalizations.of(sheetContext)!,
                              status,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (status) {
                    if (status == null || onStatusChanged == null) return;
                    currentStatus = status;
                    setSheetState(() {});
                    onStatusChanged(item, status);
                  },
                ),
                const SizedBox(height: 16),
                _CasePhotoComparison(item: item),
                const SizedBox(height: 18),
                Text(item.summary),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(sheetContext)!.actionPlanTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                for (final action in item.actions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• '),
                        Expanded(child: Text(action)),
                      ],
                    ),
                  ),
                if (item.followUps.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    AppLocalizations.of(sheetContext)!.aiCaseFollowUps,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  for (final followUp in item.followUps.reversed)
                    _FollowUpCard(followUp: followUp),
                ],
                const SizedBox(height: 18),
                if (onAddFollowUp != null)
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      onAddFollowUp(item);
                    },
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: Text(
                      AppLocalizations.of(sheetContext)!.aiCaseAddFollowUp,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _CasePhotoComparison extends StatelessWidget {
  const _CasePhotoComparison({required this.item});

  final AiDiagnosticCase item;

  @override
  Widget build(BuildContext context) {
    if (item.initialPhotoUrl.isEmpty && item.followUps.isEmpty) {
      return const SizedBox.shrink();
    }
    final latestPhoto = item.followUps
        .where((item) => item.photoUrl.isNotEmpty)
        .lastOrNull
        ?.photoUrl;
    if (latestPhoto == null || item.initialPhotoUrl.isEmpty) {
      final source = latestPhoto ?? item.initialPhotoUrl;
      return _NetworkCasePhoto(
        url: source,
        label: AppLocalizations.of(context)!.aiCaseSavedPhoto,
      );
    }
    return Row(
      children: [
        Expanded(
          child: _NetworkCasePhoto(
            url: item.initialPhotoUrl,
            label: AppLocalizations.of(context)!.aiCaseBefore,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _NetworkCasePhoto(
            url: latestPhoto,
            label: AppLocalizations.of(context)!.aiCaseAfter,
          ),
        ),
      ],
    );
  }
}

class _NetworkCasePhoto extends StatelessWidget {
  const _NetworkCasePhoto({required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: const Color(0xFF112938),
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
      ),
      const SizedBox(height: 5),
      Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelMedium,
      ),
    ],
  );
}

class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({required this.followUp});

  final AiDiagnosticFollowUp followUp;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF112938),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formatDateTime(followUp.createdAt),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        ),
        if (followUp.note.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(followUp.note),
        ],
        if (followUp.photoUrl.isNotEmpty) ...[
          const SizedBox(height: 8),
          _NetworkCasePhoto(
            url: followUp.photoUrl,
            label: AppLocalizations.of(context)!.aiCaseSavedPhoto,
          ),
        ],
      ],
    ),
  );
}

class _FollowUpInput {
  const _FollowUpInput({
    required this.note,
    required this.imageBytes,
    required this.mimeType,
  });

  final String note;
  final Uint8List? imageBytes;
  final String mimeType;
}

class _AddFollowUpDialog extends StatefulWidget {
  const _AddFollowUpDialog();

  @override
  State<_AddFollowUpDialog> createState() => _AddFollowUpDialogState();
}

class _AddFollowUpDialogState extends State<_AddFollowUpDialog> {
  final _picker = ImagePicker();
  final _note = TextEditingController();
  Uint8List? _imageBytes;
  String _mimeType = 'image/jpeg';

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.aiCaseAddFollowUp),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _note,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: l10n.aiCaseFollowUpNote,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            if (_imageBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  _imageBytes!,
                  height: 160,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: Text(l10n.scannerTakePhoto),
                ),
                OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l10n.scannerChoosePhoto),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _FollowUpInput(
              note: _note.text.trim(),
              imageBytes: _imageBytes,
              mimeType: _mimeType,
            ),
          ),
          child: Text(l10n.save),
        ),
      ],
    );
  }

  Future<void> _pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      imageQuality: scanImageQuality,
      maxWidth: scanImageMaxDimension,
      maxHeight: scanImageMaxDimension,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _imageBytes = bytes;
      _mimeType = file.mimeType ?? 'image/jpeg';
    });
  }
}

Color _statusColor(BuildContext context, AiDiagnosticCaseStatus status) =>
    switch (status) {
      AiDiagnosticCaseStatus.observing => Colors.amber.shade600,
      AiDiagnosticCaseStatus.improving => const Color(0xFF14B8A6),
      AiDiagnosticCaseStatus.resolved => const Color(0xFF22C55E),
    };

String aiCaseStatusLabel(
  AppLocalizations l10n,
  AiDiagnosticCaseStatus status,
) => switch (status) {
  AiDiagnosticCaseStatus.observing => l10n.aiCaseStatusObserving,
  AiDiagnosticCaseStatus.improving => l10n.aiCaseStatusImproving,
  AiDiagnosticCaseStatus.resolved => l10n.aiCaseStatusResolved,
};

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.'
    '${date.month.toString().padLeft(2, '0')}.${date.year}';

String _formatDateTime(DateTime date) =>
    '${_formatDate(date)} · ${date.hour.toString().padLeft(2, '0')}:'
    '${date.minute.toString().padLeft(2, '0')}';
