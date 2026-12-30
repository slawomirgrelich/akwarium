import '../l10n/app_localizations.dart';
import '../models/plant_scan.dart';
import '../models/water_advisor.dart';
import '../screens/plant_scanner_screen.dart'
    show plantConditionLabel, plantScanGoalLabel;
import '../utils/firebase_runtime.dart';
import 'aquarium_journal_service.dart';

/// Writes and removes AI analyses kept in a tank's journal.
abstract interface class AiJournalRepository {
  Future<void> save(JournalEntryModel entry);
  Future<void> delete(JournalEntryModel entry);
}

class FirestoreAiJournalRepository implements AiJournalRepository {
  FirestoreAiJournalRepository({
    AquariumJournalService? service,
    this.syncTimeout = const Duration(seconds: 4),
  }) : _service = service ?? AquariumJournalService();

  final AquariumJournalService _service;
  final Duration syncTimeout;

  /// Null when nobody is signed in, as the journal is per account.
  static AiJournalRepository? forCurrentUser() =>
      safeFirebaseCurrentUser('AiJournal') == null
      ? null
      : FirestoreAiJournalRepository();

  // Offline, Firestore keeps the write queued and never completes the future,
  // so a timeout counts as saved.
  @override
  Future<void> save(JournalEntryModel entry) =>
      _service.addJournalEntry(entry).timeout(syncTimeout, onTimeout: () {});

  @override
  Future<void> delete(JournalEntryModel entry) =>
      _service.deleteJournalEntry(entry).timeout(syncTimeout, onTimeout: () {});
}

const aiJournalTag = 'ai';

JournalEntryModel buildWaterAdvisorJournalEntry({
  required AppLocalizations l10n,
  required String aquariumId,
  required WaterAdvisorResult result,
  required DateTime createdAt,
}) {
  final status = switch (result.status) {
    WaterAdvisorStatus.optimal => l10n.waterAdvisorStatusOptimal,
    WaterAdvisorStatus.attention => l10n.waterAdvisorStatusAttention,
    WaterAdvisorStatus.critical => l10n.waterAdvisorStatusCritical,
  };
  return JournalEntryModel(
    id: 'ai_water_${createdAt.microsecondsSinceEpoch}',
    aquariumId: aquariumId,
    timestamp: createdAt,
    entryType: JournalEntryType.ai,
    title: l10n.aiJournalAdvisorTitle(
      result.headline.isEmpty ? status : result.headline,
    ),
    notes: _sections([
      [status, result.summary],
      if (result.keyFindings.isNotEmpty)
        [
          l10n.waterAdvisorFindingsTitle,
          for (final finding in result.keyFindings)
            finding.parameter.isEmpty
                ? '• ${finding.message}'
                : '• ${finding.parameter}: ${finding.message}',
        ],
      if (result.actions.isNotEmpty)
        [
          l10n.waterAdvisorActionsTitle,
          for (final (index, action) in result.actions.indexed)
            '${index + 1}. $action',
        ],
    ]),
    tags: const [aiJournalTag, 'water_advisor'],
  );
}

/// One journal entry per scan: saving the same [scanId] again overwrites it.
JournalEntryModel buildPlantScanJournalEntry({
  required AppLocalizations l10n,
  required String aquariumId,
  required String scanId,
  required PlantScanResult result,
  required DateTime createdAt,
  String note = '',
}) {
  final species = result.identification?.primary;
  final diagnosis = result.diagnosis;
  final headline = result.headline.isNotEmpty
      ? result.headline
      : plantScanGoalLabel(l10n, result.goal);
  return JournalEntryModel(
    id: 'ai_scan_$scanId',
    aquariumId: aquariumId,
    timestamp: createdAt,
    entryType: JournalEntryType.ai,
    title: l10n.aiJournalScanTitle(headline),
    notes: _sections([
      if (species != null)
        [
          l10n.plantScanSpeciesSection,
          [
            species.displayName,
            if (species.latinName.isNotEmpty &&
                species.latinName != species.displayName)
              '(${species.latinName})',
            if (species.confidence != null) '${species.confidence}%',
          ].join(' '),
        ],
      if (diagnosis != null)
        [
          plantConditionLabel(l10n, diagnosis.condition),
          diagnosis.summary,
          for (final issue in diagnosis.issues) '• ${issue.name}',
        ],
      if (diagnosis != null && diagnosis.actions.isNotEmpty)
        [
          l10n.plantScanRecommendedActions,
          for (final action in diagnosis.actions) '• $action',
        ],
      [note],
    ]),
    tags: const [aiJournalTag, 'scanner'],
  );
}

String _sections(List<List<String>> sections) => sections
    .map((lines) => lines.where((line) => line.trim().isNotEmpty).join('\n'))
    .where((section) => section.isNotEmpty)
    .join('\n\n');
