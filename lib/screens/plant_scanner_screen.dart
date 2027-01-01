import 'dart:async';

import 'dart:convert';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ai_scanner_service.dart';
import '../aquarium_calculators_screen.dart';
import '../l10n/app_localizations.dart';
import '../local_reminder_service.dart';
import '../models/aquarium_model.dart';
import '../models/aquarium_reminder.dart';
import '../models/partner_offer.dart';
import '../models/plant_scan.dart';
import '../services/ai_diagnostic_case_service.dart';
import '../services/ai_journal_service.dart';
import '../services/aquarium_journal_service.dart' show JournalEntryModel;
import '../services/crash_reporting.dart';
import '../services/database_service.dart';
import '../services/plant_scan_service.dart';
import '../services/pro_access_service.dart';
import '../services/review_prompt_service.dart';
import '../utils/app_snackbar.dart';
import '../utils/firebase_runtime.dart';
import '../utils/scan_image.dart';
import '../water_test_screen.dart';
import '../widgets/pro_paywall_dialog.dart';
import '../widgets/recommended_products_section.dart';
import '../models/paywall_telemetry_models.dart';
import '../widgets/share_card_widget.dart';
import '../widgets/share_summary_card.dart';
import 'tank_fertilizer_schedule_screen.dart';
import 'tank_stocking_screen.dart';

typedef PlantScanThumbnailBuilder = Future<String> Function(Uint8List bytes);

const _pendingPickKey = 'plant_scanner_pending_pick';

/// Readable, localized message for every scanner failure. Raw error text is
/// never shown to the user.
String localizedAiScannerFailure(
  AppLocalizations l10n,
  AiDiagnosisFailure failure, {
  DateTime? renewsAt,
  String? localeName,
}) => switch (failure) {
  AiDiagnosisFailure.missingApiKey => l10n.scannerApiKeyMissing,
  AiDiagnosisFailure.invalidApiKey => l10n.scannerApiKeyInvalid,
  AiDiagnosisFailure.authenticationRequired =>
    l10n.scannerAuthenticationRequired,
  AiDiagnosisFailure.proRequired => l10n.scannerProRequired,
  AiDiagnosisFailure.freeLimitReached =>
    renewsAt == null
        ? l10n.plantScanFreeLimitReachedNoDate
        : l10n.plantScanFreeLimitReached(
            formatPlantScanDate(renewsAt, localeName),
          ),
  AiDiagnosisFailure.backendConfiguration => l10n.scannerBackendConfiguration,
  AiDiagnosisFailure.network => l10n.scannerNetworkFailure,
  AiDiagnosisFailure.timeout => l10n.scannerAnalysisTimeout,
  AiDiagnosisFailure.overloaded => l10n.scannerServiceBusy,
  AiDiagnosisFailure.serviceUnavailable => l10n.scannerServiceUnavailable,
  AiDiagnosisFailure.invalidResponse => l10n.scannerInvalidResponse,
  AiDiagnosisFailure.requestFailed => l10n.scannerRequestFailure,
  AiDiagnosisFailure.invalidImage => l10n.scannerInvalidImage,
  AiDiagnosisFailure.unsupportedImage => l10n.scannerUnsupportedImage,
  AiDiagnosisFailure.imageTooLarge => l10n.scannerImageTooLarge,
  AiDiagnosisFailure.cameraPermissionDenied =>
    l10n.scannerCameraPermissionDenied,
  AiDiagnosisFailure.cameraUnavailable => l10n.scannerCameraUnavailable,
  AiDiagnosisFailure.galleryPermissionDenied =>
    l10n.scannerGalleryPermissionDenied,
  AiDiagnosisFailure.imagePicker => l10n.scannerPhotoPickerFailure,
  AiDiagnosisFailure.serverError => l10n.scannerServerError,
  AiDiagnosisFailure.unavailable => l10n.scannerUnexpectedFailure,
};

String formatPlantScanDate(DateTime value, String? localeName) =>
    DateFormat.yMMMd(localeName).add_Hm().format(value.toLocal());

String plantScanGoalLabel(AppLocalizations l10n, PlantScanGoal goal) =>
    switch (goal) {
      PlantScanGoal.identify => l10n.plantScanGoalIdentify,
      PlantScanGoal.diagnose => l10n.plantScanGoalDiagnose,
      PlantScanGoal.both => l10n.plantScanGoalBoth,
    };

String plantIssueKindLabel(AppLocalizations l10n, PlantIssueKind kind) =>
    switch (kind) {
      PlantIssueKind.deficiency => l10n.plantScanIssueDeficiency,
      PlantIssueKind.algae => l10n.plantScanIssueAlgae,
      PlantIssueKind.leafLoss => l10n.plantScanIssueLeafLoss,
      PlantIssueKind.pest => l10n.plantScanIssuePest,
      PlantIssueKind.other => l10n.plantScanIssueOther,
    };

String plantConditionLabel(AppLocalizations l10n, PlantCondition condition) =>
    switch (condition) {
      PlantCondition.healthy => l10n.plantScanConditionHealthy,
      PlantCondition.minor => l10n.plantScanConditionMinor,
      PlantCondition.attention => l10n.plantScanConditionAttention,
      PlantCondition.unknown => l10n.plantScanConditionUnknown,
    };

Color _conditionColor(PlantCondition condition) => switch (condition) {
  PlantCondition.healthy => const Color(0xFF34D399),
  PlantCondition.minor => const Color(0xFFFBBF24),
  PlantCondition.attention => const Color(0xFFF87171),
  PlantCondition.unknown => const Color(0xFF94A3B8),
};

IconData plantScanSubjectIcon(PlantScanSubject subject) => switch (subject) {
  PlantScanSubject.plant => Icons.eco_outlined,
  PlantScanSubject.fish => Icons.set_meal_outlined,
  PlantScanSubject.invertebrate => Icons.bug_report_outlined,
  PlantScanSubject.unknown => Icons.image_search_outlined,
};

IconData _issueIcon(PlantIssueKind kind, PlantScanSubject subject) =>
    switch (kind) {
      PlantIssueKind.deficiency => Icons.science_outlined,
      PlantIssueKind.algae => Icons.grass,
      PlantIssueKind.leafLoss => Icons.energy_savings_leaf_outlined,
      PlantIssueKind.pest => Icons.bug_report_outlined,
      PlantIssueKind.other =>
        subject.isAnimal
            ? Icons.monitor_heart_outlined
            : Icons.visibility_outlined,
    };

/// Shareable summary of a scan result: species and condition only, without
/// tank identifiers or account data.
ShareSummaryData buildPlantScanShareData(
  AppLocalizations l10n,
  PlantScanResult result, {
  required DateTime scannedAt,
  String? localeName,
  Uint8List? imageBytes,
}) {
  final rows = <ShareSummaryRow>[];
  final identification = result.goal.wantsIdentification
      ? result.identification
      : null;
  if (identification != null) {
    final primary = identification.primary;
    final latin =
        primary.latinName.isNotEmpty && primary.latinName != primary.displayName
        ? ' (${primary.latinName})'
        : '';
    final confidence = primary.confidence == null
        ? ''
        : ' · ${primary.confidence}%';
    rows.add(
      ShareSummaryRow(
        l10n.plantScanSpeciesSection,
        '${primary.displayName}$latin$confidence',
        emphasized: true,
      ),
    );
    if (identification.alternatives.isNotEmpty) {
      rows.add(
        ShareSummaryRow(
          l10n.plantScanAlternatives,
          identification.alternatives
              .map((alternative) => alternative.displayName)
              .join(', '),
        ),
      );
    }
  }
  final diagnosis = result.goal.wantsDiagnosis ? result.diagnosis : null;
  if (diagnosis != null) {
    rows.add(
      ShareSummaryRow(
        l10n.plantScanDiagnosisSection,
        plantConditionLabel(l10n, diagnosis.condition),
        emphasized: identification == null,
      ),
    );
    for (final issue in diagnosis.issues) {
      rows.add(
        ShareSummaryRow(
          plantIssueKindLabel(l10n, issue.kind),
          issue.confidence == null
              ? issue.name
              : '${issue.name} · ${issue.confidence}%',
        ),
      );
    }
  }
  return ShareSummaryData(
    title: l10n.plantScanShareTitle,
    subtitle: diagnosis?.summary.isNotEmpty == true
        ? diagnosis!.summary
        : plantScanGoalLabel(l10n, result.goal),
    icon: plantScanSubjectIcon(result.resolvedSubject),
    rows: rows,
    notesTitle: diagnosis == null ? null : l10n.plantScanRecommendedActions,
    notes: diagnosis?.actions ?? const [],
    footer: formatPlantScanDate(scannedAt, localeName),
    imageBytes: imageBytes,
    fileStem: 'akwarysta-skan',
  );
}

/// Social media card of a scan: recognized object or problem, status and the
/// key recommendations.
DiagnosisShareCardData buildPlantScanShareCardData(
  AppLocalizations l10n,
  PlantScanResult result, {
  Uint8List? imageBytes,
}) {
  final primary = result.goal.wantsIdentification
      ? result.identification?.primary
      : null;
  final diagnosis = result.goal.wantsDiagnosis ? result.diagnosis : null;
  final species = primary?.displayName ?? '';
  final issues = diagnosis?.issues.map((issue) => issue.name).take(3).join(', ');
  final problem = issues ?? '';
  final summary = diagnosis?.summary ?? '';
  final latin = primary?.latinName ?? '';

  final subject =
      [species, problem, summary].where((text) => text.isNotEmpty).firstOrNull ??
      l10n.plantScanShareTitle;
  final detail = species.isNotEmpty
      ? [
          problem,
          summary,
          if (latin != species) latin,
        ].where((text) => text.isNotEmpty).firstOrNull
      : problem.isNotEmpty
      ? summary
      : null;

  return DiagnosisShareCardData(
    subject: subject,
    detail: detail ?? '',
    status: switch (diagnosis?.condition) {
      PlantCondition.healthy => ShareCardStatus.ok,
      PlantCondition.minor ||
      PlantCondition.attention => ShareCardStatus.attention,
      PlantCondition.unknown || null => null,
    },
    recommendations: diagnosis?.actions ?? const [],
    imageBytes: imageBytes,
  );
}

enum _ScanState { idle, selectingImage, loading, success, error }

/// AI plant scanner: goal switch → photo → structured result (species,
/// condition, quick actions) → history. Free users get one backend-enforced
/// scan per week and a limited history view; existing entries stay readable.
class PlantScannerScreen extends StatefulWidget {
  const PlantScannerScreen({
    this.service,
    this.historyRepository,
    this.quotaSource,
    this.tanks,
    this.thumbnailBuilder,
    this.initialImageBytes,
    this.journal,
    this.clock = DateTime.now,
    super.key,
  });

  final PlantScanService? service;

  /// Defaults to Firestore for signed-in users; null hides saving.
  final PlantScanHistoryRepository? historyRepository;
  final PlantScanQuotaSource? quotaSource;

  /// Tanks for pinning; defaults to the active aquariums from the provider.
  final List<ScheduleTankRef>? tanks;
  final PlantScanThumbnailBuilder? thumbnailBuilder;
  final Uint8List? initialImageBytes;

  /// Where analyses are saved; defaults to the signed-in user's journal.
  final AiJournalRepository? journal;
  final DateTime Function() clock;

  @override
  State<PlantScannerScreen> createState() => _PlantScannerScreenState();
}

class _PlantScannerScreenState extends State<PlantScannerScreen> {
  final _picker = ImagePicker();
  late final PlantScanService _service = widget.service ?? PlantScanService();
  late final PlantScanQuotaSource _quotaSource =
      widget.quotaSource ?? FirestorePlantScanQuotaSource(clock: widget.clock);
  late final PlantScanHistoryRepository? _history =
      widget.historyRepository ?? _defaultHistory();
  late final AiJournalRepository? _journal =
      widget.journal ?? FirestoreAiJournalRepository.forCurrentUser();

  bool _journalEnabled = true;

  /// Journal entry saved for the result on screen, so pinning can move it.
  JournalEntryModel? _journalEntry;

  PlantScanGoal _goal = PlantScanGoal.both;
  Uint8List? _imageBytes;
  String? _mimeType;
  _ScanState _state = _ScanState.idle;
  PlantScanResult? _result;
  PlantScanRecord? _currentRecord;
  AiDiagnosisException? _failure;

  /// Source to retry when the current failure came from picking a photo.
  ImageSource? _failedSource;
  PlantScanQuota? _quota;
  bool? _quotaLoadedForPro;
  List<PlantScanRecord>? _records;
  bool _historyFailed = false;
  String? _tankFilter;

  bool get _isBusy =>
      _state == _ScanState.selectingImage || _state == _ScanState.loading;

  static PlantScanHistoryRepository? _defaultHistory() {
    final user = safeFirebaseCurrentUser('PlantScanHistory');
    return user == null
        ? null
        : FirestorePlantScanHistoryRepository(userId: user.uid);
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initialImageBytes;
    if (initial != null) {
      _imageBytes = initial;
      _mimeType = AiScannerService.detectImageMimeType(initial) ?? 'image/jpeg';
    } else {
      _recoverLostPhoto();
    }
    _loadHistory();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isPro = context.watch<ProAccessService>().isProUser;
    if (_quotaLoadedForPro != isPro) {
      _quotaLoadedForPro = isPro;
      _loadQuota(isPro);
    }
  }

  Future<void> _loadQuota(bool isPro) async {
    final quota = await _quotaSource.load(isPro: isPro);
    if (!mounted || _quotaLoadedForPro != isPro) return;
    setState(() => _quota = quota);
  }

  Future<void> _loadHistory() async {
    final history = _history;
    if (history == null) return;
    try {
      final records = await history.load();
      if (!mounted) return;
      setState(() {
        _records = records;
        _historyFailed = false;
      });
    } on Object catch (error) {
      if (kDebugMode) {
        debugPrint('Plant scan history load failed: ${error.runtimeType}');
      }
      if (!mounted) return;
      setState(() => _historyFailed = true);
    }
  }

  List<ScheduleTankRef> _tanks(BuildContext context) {
    final explicit = widget.tanks;
    if (explicit != null) return explicit;
    final provider = Provider.of<AquariumProvider?>(context, listen: false);
    return [
      for (final aquarium in provider?.aquariums ?? const <AquariumProfile>[])
        if (!aquarium.isArchived) ScheduleTankRef(aquarium.id, aquarium.name),
    ];
  }

  String? _activeTankId(BuildContext context) =>
      Provider.of<AquariumProvider?>(context, listen: false)?.activeAquariumId;

  /// The active tank, which new analyses are saved to.
  ScheduleTankRef? _journalTank(BuildContext context) {
    if (_journal == null) return null;
    final tanks = _tanks(context);
    final activeId = _activeTankId(context);
    return tanks.where((tank) => tank.id == activeId).firstOrNull ??
        tanks.firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isPro = context.watch<ProAccessService>().isProUser;
    final quota = isPro ? const PlantScanQuota.pro() : _quota;
    final canScan = quota?.canScan ?? true;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aiScannerTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.plantScanIntro),
                    const SizedBox(height: 12),
                    if (quota != null) ...[
                      _QuotaBanner(
                        quota: quota,
                        onSeePro: () => _openPaywall(l10n),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _GoalSelector(
                      goal: _goal,
                      enabled: !_isBusy,
                      onChanged: (goal) => setState(() => _goal = goal),
                    ),
                    const SizedBox(height: 12),
                    _buildPhotoPicker(context, l10n),
                    if (_journalTank(context) case final tank?) ...[
                      const SizedBox(height: 4),
                      SwitchListTile(
                        key: const Key('plantScanJournalSwitch'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.plantScanAutoJournal),
                        subtitle: Text(
                          l10n.plantScanAutoJournalTank(tank.name),
                        ),
                        value: _journalEnabled,
                        onChanged: _isBusy
                            ? null
                            : (value) =>
                                  setState(() => _journalEnabled = value),
                      ),
                    ],
                    if (_imageBytes != null) ...[
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        key: const Key('plantScanAnalyze'),
                        onPressed: _isBusy || !canScan ? null : _analyze,
                        icon: _state == _ScanState.loading
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.auto_awesome),
                        label: Text(
                          '${l10n.scannerAnalyzeAction} · '
                          '${plantScanGoalLabel(l10n, _goal)}',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _buildStatus(context, l10n, isPro),
                    const SizedBox(height: 20),
                    _buildHistory(context, l10n, isPro),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoPicker(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final image = _imageBytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 220,
            child: image == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            size: 48,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.scannerNoPhotoSelected,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : Image.memory(
                    image,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        Center(child: Text(l10n.scannerInvalidImage)),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _isBusy ? null : () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_outlined),
              label: Text(l10n.scannerTakePhoto),
            ),
            OutlinedButton.icon(
              onPressed: _isBusy ? null : () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l10n.scannerChoosePhoto),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatus(BuildContext context, AppLocalizations l10n, bool isPro) {
    final Widget child;
    if (_state == _ScanState.selectingImage || _state == _ScanState.loading) {
      child = _LoadingCard(
        key: ValueKey(_state),
        title: _state == _ScanState.selectingImage
            ? l10n.scannerSelectingPhoto
            : l10n.scannerLoadingTitle,
        description: l10n.scannerLoadingDescription,
      );
    } else if (_state == _ScanState.error && _failure != null) {
      final failedSource = _failedSource;
      child = PlantScanErrorCard(
        key: const Key('plantScanError'),
        failure: _failure!,
        onRetry: failedSource != null
            ? () => _pickImage(failedSource)
            : _imageBytes == null
            ? () => _pickImage(ImageSource.gallery)
            : _analyze,
        onOpenSettings: _openAppSettings,
      );
    } else if (_state == _ScanState.success && _result != null) {
      child = PlantScanResultView(
        key: const Key('plantScanResult'),
        result: _result!,
        imageBytes: _imageBytes,
        quickActions: _QuickActions(
          subject: _result!.resolvedSubject,
          isPro: isPro,
          onPin: () => _pinToTank(l10n),
          onCalculator: () => _openCalculator(l10n, isPro),
          onSchedule: () => _openSchedule(l10n),
          onWaterParameters: () => _push(const WaterTestScreen()),
          onStocking: () => _push(const TankStockingScreen()),
          onShare: () => showShareCardPreview(
            context,
            buildPlantScanShareCardData(
              l10n,
              _result!,
              imageBytes: _imageBytes,
            ),
            summary: buildPlantScanShareData(
              l10n,
              _result!,
              scannedAt: DateTime.now(),
              localeName: l10n.localeName,
            ),
          ),
        ),
      );
    } else {
      child = const SizedBox.shrink(key: ValueKey('idle'));
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: child,
    );
  }

  Widget _buildHistory(
    BuildContext context,
    AppLocalizations l10n,
    bool isPro,
  ) {
    if (_history == null) {
      return _HistoryFrame(
        child: Text(
          l10n.plantScanLoginForHistory,
          key: const Key('plantScanHistoryLogin'),
        ),
      );
    }
    if (_historyFailed) {
      return _HistoryFrame(child: Text(l10n.plantScanHistoryLoadError));
    }
    final records = _records;
    if (records == null) {
      return const _HistoryFrame(child: LinearProgressIndicator());
    }
    return PlantScanHistorySection(
      key: const Key('plantScanHistory'),
      records: records,
      isPro: isPro,
      tankFilter: _tankFilter,
      onTankFilterChanged: (tankId) => setState(() => _tankFilter = tankId),
      onOpen: (record) => _openRecord(l10n, record),
      onCompare: (records) =>
          isPro ? _openComparison(l10n, records) : _openPaywall(l10n),
    );
  }

  Future<void> _openPaywall(AppLocalizations l10n) async {
    try {
      await ProPaywallDialog.show(
        context,
        source: PaywallSource.aiScanner,
        headline: l10n.plantScanProBenefits,
      );
    } on Object catch (error) {
      if (kDebugMode) debugPrint('Paywall failed: ${error.runtimeType}');
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isBusy) return;
    final previous = _result == null ? _ScanState.idle : _ScanState.success;
    setState(() {
      _state = _ScanState.selectingImage;
      _failure = null;
      _failedSource = null;
    });
    try {
      await _setPendingPick(true);
      final file = await _picker.pickImage(
        source: source,
        imageQuality: scanImageQuality,
        maxWidth: scanImageMaxDimension,
        maxHeight: scanImageMaxDimension,
      );
      if (!mounted) return;
      if (file == null) {
        setState(() => _state = previous);
        return;
      }
      await _acceptPhoto(file, source);
    } on PlatformException catch (error) {
      if (!mounted) return;
      final code = error.code.toLowerCase();
      if (code == 'already_active') {
        setState(() => _state = previous);
        return;
      }
      final denied =
          code.contains('denied') ||
          code.contains('permission') ||
          code.contains('restricted');
      final AiDiagnosisFailure failure;
      if (source == ImageSource.gallery) {
        failure = denied
            ? AiDiagnosisFailure.galleryPermissionDenied
            : AiDiagnosisFailure.imagePicker;
      } else if (denied) {
        failure = AiDiagnosisFailure.cameraPermissionDenied;
      } else {
        failure = code.contains('camera') || code.contains('available')
            ? AiDiagnosisFailure.cameraUnavailable
            : AiDiagnosisFailure.imagePicker;
      }
      _showPickFailure(source, AiDiagnosisException(failure, code: error.code));
    } on Object catch (error, stackTrace) {
      CrashReporting.instance.record(
        StateError('Photo pick failed: ${error.runtimeType}'),
        stackTrace,
        reason: 'plant_scan_photo',
      );
      if (!mounted) return;
      _showPickFailure(
        source,
        AiDiagnosisException(
          AiDiagnosisFailure.imagePicker,
          code: '${error.runtimeType}',
        ),
      );
    } finally {
      unawaited(_setPendingPick(false));
    }
  }

  void _showPickFailure(ImageSource source, AiDiagnosisException failure) {
    setState(() {
      _failure = failure;
      _failedSource = source;
      _state = _ScanState.error;
    });
  }

  Future<void> _acceptPhoto(XFile file, ImageSource source) async {
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    final mimeType = bytes.isEmpty
        ? null
        : AiScannerService.detectImageMimeType(bytes);
    if (mimeType == null) {
      _showPickFailure(
        source,
        AiDiagnosisException(
          bytes.isEmpty
              ? AiDiagnosisFailure.invalidImage
              : AiDiagnosisFailure.unsupportedImage,
        ),
      );
      return;
    }
    setState(() {
      _imageBytes = bytes;
      _mimeType = mimeType;
      _result = null;
      _currentRecord = null;
      _journalEntry = null;
      _failure = null;
      _failedSource = null;
      _state = _ScanState.idle;
    });
  }

  /// Android may destroy the activity while the camera is open (common on
  /// MIUI); the flag marks photos requested by this screen for recovery.
  Future<void> _setPendingPick(bool pending) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      if (pending) {
        await preferences.setBool(_pendingPickKey, true);
      } else {
        await preferences.remove(_pendingPickKey);
      }
    } on Object catch (error) {
      if (kDebugMode) debugPrint('Pending pick flag: ${error.runtimeType}');
    }
  }

  Future<void> _recoverLostPhoto() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      if (preferences.getBool(_pendingPickKey) != true) return;
      await preferences.remove(_pendingPickKey);
      final lost = await _picker.retrieveLostData();
      final file = lost.file;
      if (file == null || !mounted || _isBusy || _imageBytes != null) return;
      await _acceptPhoto(file, ImageSource.camera);
    } on Object catch (error) {
      if (kDebugMode) debugPrint('Photo recovery: ${error.runtimeType}');
    }
  }

  Future<void> _openAppSettings() async {
    try {
      await AppSettings.openAppSettings();
    } on Object catch (error) {
      if (kDebugMode) debugPrint('Settings unavailable: ${error.runtimeType}');
    }
  }

  void _push(Widget screen) {
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _analyze() async {
    final image = _imageBytes;
    if (image == null || image.isEmpty) return;
    final goal = _goal;
    final languageCode = Localizations.localeOf(context).languageCode;
    final isPro = context.read<ProAccessService>().isProUser;
    setState(() {
      _state = _ScanState.loading;
      _failure = null;
      _failedSource = null;
      _result = null;
      _currentRecord = null;
      _journalEntry = null;
    });
    try {
      final outcome = await _service.scan(
        imageBytes: image,
        mimeType: _mimeType ?? 'image/jpeg',
        languageCode: languageCode,
        goal: goal,
      );
      if (!mounted) return;
      final now = widget.clock();
      setState(() {
        _result = outcome.result;
        _state = _ScanState.success;
        if (!isPro && !outcome.result.isMock) {
          _quota = outcome.quota ?? PlantScanQuota.fromLastScan(now, now);
        }
      });
      await _saveScan(outcome.result, image, now);
      if (!outcome.result.isMock) {
        unawaited(ReviewPromptService.instance.recordPositiveAction());
      }
    } on AiDiagnosisException catch (error, stackTrace) {
      if (error.failure == AiDiagnosisFailure.unavailable ||
          error.failure == AiDiagnosisFailure.requestFailed ||
          error.failure == AiDiagnosisFailure.serverError ||
          error.failure == AiDiagnosisFailure.network ||
          error.failure == AiDiagnosisFailure.backendConfiguration) {
        ReviewPromptService.instance.markCriticalFailure();
      }
      if (error.failure == AiDiagnosisFailure.unavailable ||
          error.failure == AiDiagnosisFailure.requestFailed ||
          error.failure == AiDiagnosisFailure.serverError ||
          error.failure == AiDiagnosisFailure.invalidResponse ||
          error.failure == AiDiagnosisFailure.backendConfiguration) {
        CrashReporting.instance.record(error, stackTrace, reason: 'plant_scan');
      }
      if (error.failure == AiDiagnosisFailure.freeLimitReached) {
        ReviewPromptService.instance.markPaywallShown();
      }
      if (!mounted) return;
      setState(() {
        _failure = error;
        _state = _ScanState.error;
        if (error.failure == AiDiagnosisFailure.freeLimitReached) {
          _quota = PlantScanQuota(
            isPro: false,
            remaining: 0,
            renewsAt: error.renewsAt,
          );
        }
      });
    } on Object catch (error, stackTrace) {
      ReviewPromptService.instance.markCriticalFailure();
      CrashReporting.instance.record(
        StateError('Plant scan failed: ${error.runtimeType}'),
        stackTrace,
        reason: 'plant_scan',
      );
      if (kDebugMode) debugPrint('Plant scan failed: ${error.runtimeType}');
      if (!mounted) return;
      setState(() {
        _failure = AiDiagnosisException(
          AiDiagnosisFailure.unavailable,
          code: '${error.runtimeType}',
        );
        _state = _ScanState.error;
      });
    }
  }

  Future<void> _saveScan(
    PlantScanResult result,
    Uint8List image,
    DateTime now,
  ) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final tank = _journalEnabled && !result.isMock
        ? _journalTank(context)
        : null;
    final record = await _saveToHistory(result, image, now, tank);
    if (tank == null) return;
    final entry = buildPlantScanJournalEntry(
      l10n: l10n,
      aquariumId: tank.id,
      scanId: record?.id ?? '${now.microsecondsSinceEpoch}',
      result: result,
      createdAt: now,
    );
    _journalEntry = entry;
    await _saveToJournal(l10n, entry, tank);
  }

  Future<bool> _saveToJournal(
    AppLocalizations l10n,
    JournalEntryModel entry,
    ScheduleTankRef tank,
  ) async {
    var saved = true;
    try {
      await _journal!.save(entry);
    } on Object catch (error) {
      if (kDebugMode) debugPrint('Scan journal: ${error.runtimeType}');
      saved = false;
    }
    if (mounted) {
      context.showAppSnackBar(
        SnackBar(
          content: Text(
            saved ? l10n.aiJournalSaved(tank.name) : l10n.aiJournalSaveFailed,
          ),
        ),
      );
    }
    return saved;
  }

  Future<PlantScanRecord?> _saveToHistory(
    PlantScanResult result,
    Uint8List image,
    DateTime now,
    ScheduleTankRef? tank,
  ) async {
    final history = _history;
    if (history == null) return null;
    try {
      final thumbnail =
          await (widget.thumbnailBuilder ?? buildPlantScanThumbnail)(image);
      final saved = await history.add(
        PlantScanRecord(
          id: '',
          goal: result.goal,
          result: result,
          thumbnailBase64: thumbnail,
          createdAt: now,
          updatedAt: now,
          tankId: tank?.id ?? '',
          tankName: tank?.name ?? '',
        ),
      );
      if (mounted) {
        setState(() {
          _currentRecord = saved;
          _records = [saved, ...?_records];
        });
      }
      return saved;
    } on Object catch (error) {
      if (kDebugMode) {
        debugPrint('Plant scan history save failed: ${error.runtimeType}');
      }
      return null;
    }
  }

  Future<void> _updateRecord(PlantScanRecord record) async {
    final history = _history;
    if (history == null) return;
    await history.update(record);
    if (!mounted) return;
    setState(() {
      _records = [
        for (final item in _records ?? const <PlantScanRecord>[])
          item.id == record.id ? record : item,
      ];
      if (_currentRecord?.id == record.id) _currentRecord = record;
    });
  }

  Future<void> _pinToTank(AppLocalizations l10n) async {
    final tanks = _tanks(context);
    if (tanks.isEmpty) {
      context.showAppSnackBar(SnackBar(content: Text(l10n.aiCaseNoAquarium)));
      return;
    }
    final result = _result;
    if (result == null) return;
    final options = await showDialog<_PinOptions>(
      context: context,
      builder: (_) => _PinToTankDialog(
        tanks: tanks,
        initialTankId: _currentRecord?.tankId.isNotEmpty == true
            ? _currentRecord!.tankId
            : _activeTankId(context),
        initialNote: _currentRecord?.note ?? '',
        canMonitor: result.diagnosis != null,
      ),
    );
    if (options == null || !mounted) return;
    final record = _currentRecord;
    try {
      if (record != null) {
        await _updateRecord(
          record.copyWith(
            tankId: options.tank.id,
            tankName: options.tank.name,
            note: options.note,
            updatedAt: widget.clock(),
          ),
        );
      } else if (_history == null && !options.monitor) {
        if (!mounted) return;
        context.showAppSnackBar(
          SnackBar(content: Text(l10n.plantScanLoginForHistory)),
        );
        return;
      }
      if (options.monitor) {
        if (!mounted) return;
        if (await _startMonitoring(l10n, result, options)) {
          // The monitored case is shown in the journal, so drop the plain
          // copy of the same analysis.
          final journaled = _journalEntry;
          if (journaled != null) {
            _journalEntry = null;
            await _journal!.delete(journaled);
          }
        }
      } else if (mounted) {
        context.showAppSnackBar(
          SnackBar(content: Text(l10n.plantScanPinned(options.tank.name))),
        );
        await _moveJournalEntry(l10n, result, options);
      }
    } on Object catch (error) {
      if (kDebugMode) debugPrint('Plant scan pin failed: ${error.runtimeType}');
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.plantScanSaveFailed)),
      );
    }
  }

  /// Keeps the journal copy in the pinned tank and adds the pin note to it.
  Future<void> _moveJournalEntry(
    AppLocalizations l10n,
    PlantScanResult result,
    _PinOptions options,
  ) async {
    final journaled = _journalEntry;
    if (journaled == null ||
        (journaled.aquariumId == options.tank.id && options.note.isEmpty)) {
      return;
    }
    final entry = buildPlantScanJournalEntry(
      l10n: l10n,
      aquariumId: options.tank.id,
      scanId: journaled.id.substring('ai_scan_'.length),
      result: result,
      createdAt: journaled.timestamp,
      note: options.note,
    );
    await _journal!.save(entry);
    if (journaled.aquariumId != options.tank.id) {
      await _journal.delete(journaled);
    }
    _journalEntry = entry;
  }

  /// Reuses the per-tank AI case flow (photo + follow-up reminder).
  Future<bool> _startMonitoring(
    AppLocalizations l10n,
    PlantScanResult result,
    _PinOptions options,
  ) async {
    final user = safeFirebaseCurrentUser('PlantScanMonitor');
    final diagnosis = result.toDiagnosisResult(
      fallbackSummary: l10n.plantScanDiagnosisSection,
    );
    if (user == null || diagnosis == null) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.aiCaseLoginRequired)),
      );
      return false;
    }
    final nextCheckAt = widget.clock().add(
      Duration(days: options.reminderDays),
    );
    final saved = await AiDiagnosticCaseService().saveScan(
      aquariumId: options.tank.id,
      result: diagnosis,
      imageBytes: _imageBytes,
      mimeType: _mimeType ?? 'image/jpeg',
      nextCheckAt: nextCheckAt,
    );
    var reminderSaved = false;
    try {
      final reminder = await DatabaseService().addReminder(
        user.uid,
        options.tank.id,
        AquariumReminder(
          id: '',
          tankId: options.tank.id,
          title: l10n.aiCaseReminderTitle(diagnosis.problemName),
          taskType: ReminderTaskType.custom,
          dueDate: nextCheckAt,
        ),
      );
      reminderSaved =
          await LocalReminderService.instance.schedule(
            ScheduledReminder(
              id: reminder.notificationId(),
              title: reminder.title,
              body: l10n.aiCaseReminderBody(options.tank.name),
              date: reminder.dueDate,
            ),
          ) ==
          NotificationScheduleResult.scheduled;
    } on Object catch (error) {
      if (kDebugMode) {
        debugPrint('AI case reminder not scheduled: ${error.runtimeType}');
      }
    }
    if (!mounted) return true;
    context.showAppSnackBar(
      SnackBar(
        content: Text(
          !reminderSaved
              ? l10n.aiCaseSavedReminderPending
              : saved.photoStored
              ? l10n.aiCaseSaved
              : l10n.aiCaseSavedPhotoPending,
        ),
      ),
    );
    return true;
  }

  void _openCalculator(AppLocalizations l10n, bool isPro) {
    if (!isPro) {
      _openPaywall(l10n);
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => const AquariumCalculatorsScreen(initialTab: 2),
      ),
    );
  }

  void _openSchedule(AppLocalizations l10n) {
    final tanks = _tanks(context);
    if (tanks.isEmpty) {
      context.showAppSnackBar(SnackBar(content: Text(l10n.aiCaseNoAquarium)));
      return;
    }
    final preferredId = _currentRecord?.tankId.isNotEmpty == true
        ? _currentRecord!.tankId
        : _activeTankId(context);
    final tank = tanks.firstWhere(
      (item) => item.id == preferredId,
      orElse: () => tanks.first,
    );
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => TankFertilizerScheduleScreen(
          tank: tank,
          otherTanks: [
            for (final other in tanks)
              if (other.id != tank.id) other,
          ],
        ),
      ),
    );
  }

  Future<void> _openRecord(
    AppLocalizations l10n,
    PlantScanRecord record,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            _RecordHeader(record: record),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (record.result != null && _journalTank(context) != null)
                  FilledButton.tonalIcon(
                    key: const Key('plantScanRecordToJournal'),
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      await _saveRecordToJournal(l10n, record);
                    },
                    icon: const Icon(Icons.book_outlined),
                    label: Text(l10n.plantScanSaveToJournal),
                  ),
                TextButton.icon(
                  key: const Key('plantScanEditNote'),
                  onPressed: () async {
                    Navigator.of(sheetContext).pop();
                    await _editNote(l10n, record);
                  },
                  icon: const Icon(Icons.edit_note),
                  label: Text(l10n.plantScanEditNote),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (record.result == null)
              Text(l10n.plantScanResultUnavailable)
            else
              PlantScanResultView(result: record.result!),
          ],
        ),
      ),
    );
  }

  /// Saves a history entry to its pinned tank, else asks which tank to use.
  Future<void> _saveRecordToJournal(
    AppLocalizations l10n,
    PlantScanRecord record,
  ) async {
    final tanks = _tanks(context);
    var tank = tanks.where((tank) => tank.id == record.tankId).firstOrNull;
    tank ??= tanks.length == 1
        ? tanks.single
        : await showDialog<ScheduleTankRef>(
            context: context,
            builder: (dialogContext) => SimpleDialog(
              title: Text(l10n.plantScanPickTank),
              children: [
                for (final option in tanks)
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(dialogContext, option),
                    child: Text(option.name),
                  ),
              ],
            ),
          );
    if (tank == null || !mounted) return;
    final saved = await _saveToJournal(
      l10n,
      buildPlantScanJournalEntry(
        l10n: l10n,
        aquariumId: tank.id,
        scanId: record.id,
        result: record.result!,
        createdAt: record.createdAt,
        note: record.note,
      ),
      tank,
    );
    if (!saved || !mounted || record.tankId.isNotEmpty) return;
    await _updateRecord(
      record.copyWith(
        tankId: tank.id,
        tankName: tank.name,
        updatedAt: widget.clock(),
      ),
    );
  }

  Future<void> _editNote(AppLocalizations l10n, PlantScanRecord record) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(initialNote: record.note),
    );
    if (note == null || !mounted) return;
    try {
      await _updateRecord(
        record.copyWith(note: note, updatedAt: widget.clock()),
      );
      if (!mounted) return;
      context.showAppSnackBar(SnackBar(content: Text(l10n.plantScanNoteSaved)));
    } on Object {
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.plantScanSaveFailed)),
      );
    }
  }

  Future<void> _openComparison(
    AppLocalizations l10n,
    List<PlantScanRecord> records,
  ) async {
    if (records.length < 2) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.plantScanCompareNeedsTwo)),
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PlantScanComparisonSheet(records: records),
    );
  }
}

class _GoalSelector extends StatelessWidget {
  const _GoalSelector({
    required this.goal,
    required this.enabled,
    required this.onChanged,
  });

  final PlantScanGoal goal;
  final bool enabled;
  final ValueChanged<PlantScanGoal> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hint = switch (goal) {
      PlantScanGoal.identify => l10n.plantScanGoalIdentifyHint,
      PlantScanGoal.diagnose => l10n.plantScanGoalDiagnoseHint,
      PlantScanGoal.both => l10n.plantScanGoalBothHint,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.plantScanGoalLabel, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            // Below ~400dp the icons would squeeze the labels; text only.
            final showIcons = constraints.maxWidth >= 400;
            ButtonSegment<PlantScanGoal> segment(
              PlantScanGoal value,
              IconData icon,
              String label,
            ) => ButtonSegment(
              value: value,
              icon: showIcons ? Icon(icon, size: 18) : null,
              label: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
              ),
            );
            return SegmentedButton<PlantScanGoal>(
              key: const Key('plantScanGoalSelector'),
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                visualDensity: VisualDensity.compact,
                textStyle: const TextStyle(fontSize: 13),
              ),
              segments: [
                segment(
                  PlantScanGoal.identify,
                  Icons.auto_awesome_outlined,
                  l10n.plantScanGoalIdentify,
                ),
                segment(
                  PlantScanGoal.diagnose,
                  Icons.healing_outlined,
                  l10n.plantScanGoalDiagnose,
                ),
                segment(
                  PlantScanGoal.both,
                  Icons.join_full_outlined,
                  l10n.plantScanGoalBoth,
                ),
              ],
              selected: {goal},
              onSelectionChanged: enabled
                  ? (selection) => onChanged(selection.single)
                  : null,
            );
          },
        ),
        const SizedBox(height: 6),
        Text(
          hint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Owns its controller so it outlives the dialog's closing animation.
class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initialNote});

  final String initialNote;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _controller = TextEditingController(text: widget.initialNote);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.plantScanEditNote),
      content: TextField(
        key: const Key('plantScanNoteField'),
        controller: _controller,
        maxLength: 500,
        maxLines: 4,
        minLines: 2,
        decoration: InputDecoration(labelText: l10n.plantScanNote),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _QuotaBanner extends StatelessWidget {
  const _QuotaBanner({required this.quota, required this.onSeePro});

  final PlantScanQuota quota;
  final VoidCallback onSeePro;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    if (quota.isPro) {
      return Row(
        key: const Key('plantScanQuota'),
        children: [
          const ProBadge(compact: true),
          const SizedBox(width: 8),
          Text(l10n.plantScanQuotaPro, style: theme.textTheme.bodySmall),
        ],
      );
    }
    final renewsAt = quota.renewsAt;
    if (quota.canScan) {
      return Card(
        key: const Key('plantScanQuota'),
        child: ListTile(
          leading: const Icon(Icons.bolt_outlined),
          title: Text(l10n.plantScanQuotaFree(quota.remaining, quota.limit)),
          trailing: TextButton(
            onPressed: onSeePro,
            child: const ProBadge(compact: true),
          ),
        ),
      );
    }
    return Card(
      key: const Key('plantScanQuotaExhausted'),
      color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.plantScanQuotaExhaustedTitle,
              style: theme.textTheme.titleMedium,
            ),
            if (renewsAt != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n.plantScanQuotaRenews(
                  formatPlantScanDate(renewsAt, locale),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              l10n.plantScanProBenefits,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onSeePro,
              icon: const Icon(Icons.workspace_premium_outlined),
              label: Text(l10n.plantScanSeePro),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({
    required this.title,
    required this.description,
    super.key,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const SizedBox.square(
            dimension: 26,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(description),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Localized error card with a short error code for support. Technical
/// details are shown in debug builds; user data never reaches this widget.
class PlantScanErrorCard extends StatelessWidget {
  const PlantScanErrorCard({
    required this.failure,
    required this.onRetry,
    this.onOpenSettings,
    super.key,
  });

  final AiDiagnosisException failure;
  final VoidCallback onRetry;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final details = failure.debugDetails;
    final isQuota = failure.failure == AiDiagnosisFailure.freeLimitReached;
    final needsPermission =
        failure.failure == AiDiagnosisFailure.cameraPermissionDenied ||
        failure.failure == AiDiagnosisFailure.galleryPermissionDenied;
    final code = failure.code;
    return Card(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.scannerErrorTitle,
              style: TextStyle(
                color: colors.onErrorContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              localizedAiScannerFailure(
                l10n,
                failure.failure,
                renewsAt: failure.renewsAt,
                localeName: Localizations.localeOf(context).toLanguageTag(),
              ),
              key: const Key('plantScanErrorMessage'),
              style: TextStyle(color: colors.onErrorContainer),
            ),
            if (code != null && !isQuota) ...[
              const SizedBox(height: 6),
              Text(
                l10n.scannerErrorCode(code),
                key: const Key('plantScanErrorCode'),
                style: TextStyle(color: colors.onErrorContainer, fontSize: 12),
              ),
            ],
            if (kDebugMode && details != null) ...[
              const SizedBox(height: 8),
              Text(
                '${l10n.scannerDebugDetails}: $details',
                key: const Key('plantScanErrorDebug'),
                style: TextStyle(
                  color: colors.onErrorContainer,
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
            ],
            if (!isQuota) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.scannerTryAgain),
                  ),
                  if (needsPermission && onOpenSettings != null)
                    OutlinedButton.icon(
                      key: const Key('plantScanOpenSettings'),
                      onPressed: onOpenSettings,
                      icon: const Icon(Icons.settings_outlined),
                      label: Text(l10n.scannerOpenSettings),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Structured result: species and condition are separate sections so a
/// diagnosis is never mistaken for an identification (and vice versa).
class PlantScanResultView extends StatelessWidget {
  const PlantScanResultView({
    required this.result,
    this.imageBytes,
    this.quickActions,
    super.key,
  });

  final PlantScanResult result;
  final Uint8List? imageBytes;
  final Widget? quickActions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final image = imageBytes;
    final subject = result.resolvedSubject;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (result.isMock)
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              avatar: const Icon(Icons.science_outlined, size: 18),
              label: Text(l10n.plantScanDemoBadge),
            ),
          ),
        if (image != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 160,
              child: Image.memory(
                image,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (result.goal.wantsIdentification)
          _SectionCard(
            key: const Key('plantScanSpeciesSection'),
            icon: plantScanSubjectIcon(subject),
            title: l10n.plantScanSpeciesSection,
            child: _SpeciesBody(
              identification: result.identification,
              subject: subject,
            ),
          ),
        if (result.goal.wantsDiagnosis)
          _SectionCard(
            key: const Key('plantScanDiagnosisSection'),
            icon: Icons.healing_outlined,
            title: l10n.plantScanDiagnosisSection,
            child: _DiagnosisBody(
              diagnosis: result.diagnosis,
              subject: subject,
            ),
          ),
        if (quickActions != null)
          _SectionCard(
            key: const Key('plantScanQuickActions'),
            icon: Icons.flash_on_outlined,
            title: l10n.plantScanQuickActionsSection,
            child: quickActions!,
          ),
        if (result.goal.wantsDiagnosis) ...[
          const SizedBox(height: 4),
          Text(
            l10n.scannerCareNotice,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    super.key,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}

class _ConfidenceBar extends StatelessWidget {
  const _ConfidenceBar({required this.confidence});

  final int confidence;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.scannerConfidence(confidence),
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: confidence / 100,
          minHeight: 6,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }
}

class _SpeciesBody extends StatelessWidget {
  const _SpeciesBody({required this.identification, required this.subject});

  final PlantIdentification? identification;
  final PlantScanSubject subject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final identification = this.identification;
    if (identification == null) return Text(l10n.plantScanNoSpecies);
    final primary = identification.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          primary.displayName,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (primary.latinName.isNotEmpty &&
            primary.latinName != primary.displayName)
          Text(
            primary.latinName,
            style: theme.textTheme.titleSmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        if (primary.confidence != null) ...[
          const SizedBox(height: 10),
          _ConfidenceBar(confidence: primary.confidence!),
        ],
        if (identification.alternatives.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(l10n.plantScanAlternatives, style: theme.textTheme.labelLarge),
          const SizedBox(height: 4),
          for (final alternative in identification.alternatives)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(plantScanSubjectIcon(subject), size: 20),
              title: Text(alternative.displayName),
              subtitle:
                  alternative.latinName.isNotEmpty &&
                      alternative.latinName != alternative.displayName
                  ? Text(
                      alternative.latinName,
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    )
                  : null,
              trailing: alternative.confidence == null
                  ? null
                  : Text('${alternative.confidence}%'),
            ),
        ],
      ],
    );
  }
}

class _DiagnosisBody extends StatelessWidget {
  const _DiagnosisBody({required this.diagnosis, required this.subject});

  final PlantDiagnosis? diagnosis;
  final PlantScanSubject subject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final diagnosis = this.diagnosis;
    if (diagnosis == null) return Text(l10n.plantScanNoDiagnosis);
    final color = _conditionColor(diagnosis.condition);
    final groups = <PlantIssueKind, List<PlantIssue>>{};
    for (final issue in diagnosis.issues) {
      groups.putIfAbsent(issue.kind, () => []).add(issue);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Chip(
          avatar: Icon(Icons.circle, size: 12, color: color),
          label: Text(plantConditionLabel(l10n, diagnosis.condition)),
          side: BorderSide(color: color.withValues(alpha: 0.6)),
        ),
        if (diagnosis.summary.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(diagnosis.summary),
        ],
        const SizedBox(height: 8),
        if (groups.isEmpty)
          Text(l10n.plantScanNoIssues)
        else
          for (final entry in groups.entries) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(_issueIcon(entry.key, subject), size: 18),
                const SizedBox(width: 6),
                Text(
                  plantIssueKindLabel(l10n, entry.key),
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
            for (final issue in entry.value)
              Padding(
                padding: const EdgeInsets.only(left: 24, top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      issue.confidence == null
                          ? issue.name
                          : '${issue.name} · ${issue.confidence}%',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (issue.details.isNotEmpty)
                      Text(
                        issue.details,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        if (diagnosis.actions.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            l10n.plantScanRecommendedActions,
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 6),
          for (final (index, action) in diagnosis.actions.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(radius: 11, child: Text('${index + 1}')),
                  const SizedBox(width: 10),
                  Expanded(child: Text(action)),
                ],
              ),
            ),
        ],
        RecommendedProductsSection(
          tags: diagnosis.recommendedTags,
          source: PartnerOfferSource.aiScanner,
        ),
      ],
    );
  }
}

/// Fertilizer tools for plants; water parameters and stocking for animals.
class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.subject,
    required this.isPro,
    required this.onPin,
    required this.onCalculator,
    required this.onSchedule,
    required this.onWaterParameters,
    required this.onStocking,
    required this.onShare,
  });

  final PlantScanSubject subject;
  final bool isPro;
  final VoidCallback onPin;
  final VoidCallback onCalculator;
  final VoidCallback onSchedule;
  final VoidCallback onWaterParameters;
  final VoidCallback onStocking;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.tonalIcon(
          key: const Key('plantScanPin'),
          onPressed: onPin,
          icon: const Icon(Icons.push_pin_outlined),
          label: Text(l10n.plantScanPinToTank),
        ),
        if (subject == PlantScanSubject.plant) ...[
          OutlinedButton.icon(
            key: const Key('plantScanCalculator'),
            onPressed: onCalculator,
            icon: const Icon(Icons.calculate_outlined),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.plantScanOpenCalculator),
                if (!isPro) ...[
                  const SizedBox(width: 6),
                  const ProBadge(compact: true),
                ],
              ],
            ),
          ),
          OutlinedButton.icon(
            key: const Key('plantScanSchedule'),
            onPressed: onSchedule,
            icon: const Icon(Icons.event_note_outlined),
            label: Text(l10n.plantScanOpenSchedule),
          ),
        ] else
          OutlinedButton.icon(
            key: const Key('plantScanWaterParameters'),
            onPressed: onWaterParameters,
            icon: const Icon(Icons.water_drop_outlined),
            label: Text(l10n.plantScanOpenWaterParameters),
          ),
        if (subject.isAnimal)
          OutlinedButton.icon(
            key: const Key('plantScanStocking'),
            onPressed: onStocking,
            icon: const Icon(Icons.set_meal_outlined),
            label: Text(l10n.plantScanOpenStocking),
          ),
        OutlinedButton.icon(
          key: const Key('plantScanShare'),
          onPressed: onShare,
          icon: const Icon(Icons.ios_share),
          label: Text(l10n.shareAsImageAction),
        ),
      ],
    );
  }
}

class _PinOptions {
  const _PinOptions({
    required this.tank,
    required this.note,
    required this.monitor,
    required this.reminderDays,
  });

  final ScheduleTankRef tank;
  final String note;
  final bool monitor;
  final int reminderDays;
}

class _PinToTankDialog extends StatefulWidget {
  const _PinToTankDialog({
    required this.tanks,
    required this.initialTankId,
    required this.initialNote,
    required this.canMonitor,
  });

  final List<ScheduleTankRef> tanks;
  final String? initialTankId;
  final String initialNote;
  final bool canMonitor;

  @override
  State<_PinToTankDialog> createState() => _PinToTankDialogState();
}

class _PinToTankDialogState extends State<_PinToTankDialog> {
  late String _tankId = widget.tanks.any((t) => t.id == widget.initialTankId)
      ? widget.initialTankId!
      : widget.tanks.first.id;
  late final _note = TextEditingController(text: widget.initialNote);
  bool _monitor = false;
  int _reminderDays = 7;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.plantScanPinToTank),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              key: const Key('plantScanPinTank'),
              initialValue: _tankId,
              decoration: InputDecoration(labelText: l10n.chooseAquarium),
              items: [
                for (final tank in widget.tanks)
                  DropdownMenuItem(value: tank.id, child: Text(tank.name)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _tankId = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('plantScanPinNote'),
              controller: _note,
              maxLength: 500,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(labelText: l10n.plantScanNote),
            ),
            if (widget.canMonitor) ...[
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _monitor,
                onChanged: (value) => setState(() => _monitor = value),
                title: Text(l10n.plantScanPinMonitor),
                subtitle: Text(l10n.aiCaseScheduleControlHint),
              ),
              if (_monitor)
                DropdownButtonFormField<int>(
                  initialValue: _reminderDays,
                  decoration: InputDecoration(
                    labelText: l10n.aiCaseReminderAfter,
                  ),
                  items: [
                    for (final days in const [1, 3, 7, 14, 30])
                      DropdownMenuItem(
                        value: days,
                        child: Text(l10n.aiCaseReminderDays(days)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _reminderDays = value);
                  },
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton.icon(
          key: const Key('plantScanPinConfirm'),
          onPressed: () => Navigator.pop(
            context,
            _PinOptions(
              tank: widget.tanks.firstWhere((tank) => tank.id == _tankId),
              note: _note.text.trim(),
              monitor: _monitor,
              reminderDays: _reminderDays,
            ),
          ),
          icon: const Icon(Icons.push_pin),
          label: Text(l10n.save),
        ),
      ],
    );
  }
}

class _HistoryFrame extends StatelessWidget {
  const _HistoryFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.plantScanHistoryTitle,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

/// Scan history. Free: full cards for the newest [freeFullEntries] entries and
/// compact (still openable) rows for older ones. PRO: every entry as a full
/// card, tank filter and comparison over time.
class PlantScanHistorySection extends StatelessWidget {
  const PlantScanHistorySection({
    required this.records,
    required this.isPro,
    required this.onOpen,
    required this.onCompare,
    this.tankFilter,
    this.onTankFilterChanged,
    super.key,
  });

  final List<PlantScanRecord> records;
  final bool isPro;
  final String? tankFilter;
  final ValueChanged<String?>? onTankFilterChanged;
  final ValueChanged<PlantScanRecord> onOpen;
  final ValueChanged<List<PlantScanRecord>> onCompare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tanks = <String, String>{
      for (final record in records)
        if (record.tankId.isNotEmpty) record.tankId: record.tankName,
    };
    final filter = isPro && tanks.containsKey(tankFilter) ? tankFilter : null;
    final visible = filter == null
        ? records
        : records.where((record) => record.tankId == filter).toList();
    final split = splitPlantScanHistory(visible, isPro: isPro);
    return _HistoryFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (records.isEmpty)
            Text(l10n.plantScanHistoryEmpty)
          else ...[
            if (isPro && tanks.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: Text(l10n.plantScanHistoryAllTanks),
                    selected: filter == null,
                    onSelected: (_) => onTankFilterChanged?.call(null),
                  ),
                  for (final tank in tanks.entries)
                    ChoiceChip(
                      label: Text(tank.value),
                      selected: filter == tank.key,
                      onSelected: (_) => onTankFilterChanged?.call(tank.key),
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: const Key('plantScanCompare'),
                onPressed: () => onCompare(split.full),
                icon: const Icon(Icons.compare_outlined),
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.plantScanCompare),
                    if (!isPro) ...[
                      const SizedBox(width: 6),
                      const ProBadge(compact: true),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            for (final record in split.full)
              _HistoryCard(
                key: Key('plantScanHistoryFull_${record.id}'),
                record: record,
                onTap: () => onOpen(record),
              ),
            if (split.compact.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                l10n.plantScanHistoryFreeHint(freeFullEntries),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.plantScanHistoryOlder(split.compact.length),
                style: theme.textTheme.labelLarge,
              ),
              for (final record in split.compact)
                ListTile(
                  key: Key('plantScanHistoryCompact_${record.id}'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history, size: 20),
                  title: Text(
                    record.headline.isEmpty
                        ? plantScanGoalLabel(l10n, record.goal)
                        : record.headline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    formatPlantScanDate(
                      record.createdAt,
                      Localizations.localeOf(context).toLanguageTag(),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => onOpen(record),
                ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.record, this.size = 64});

  final PlantScanRecord record;
  final double size;

  @override
  Widget build(BuildContext context) {
    Uint8List? bytes;
    final base64Data = record.thumbnailBase64;
    if (base64Data.isNotEmpty) {
      try {
        bytes = base64Decode(base64Data);
      } on FormatException {
        bytes = null;
      }
    }
    final placeholder = Container(
      width: size,
      height: size,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        plantScanSubjectIcon(
          record.result?.resolvedSubject ?? PlantScanSubject.unknown,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: bytes == null
          ? placeholder
          : Image.memory(
              bytes,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

class _RecordHeader extends StatelessWidget {
  const _RecordHeader({required this.record});

  final PlantScanRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Thumbnail(record: record),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                record.headline.isEmpty
                    ? plantScanGoalLabel(l10n, record.goal)
                    : record.headline,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${formatPlantScanDate(record.createdAt, locale)} · '
                '${record.tankName.isEmpty ? l10n.plantScanNoTank : record.tankName}',
                style: theme.textTheme.bodySmall,
              ),
              if (record.note.isNotEmpty)
                Text(
                  record.note,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.record, required this.onTap, super.key});

  final PlantScanRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final condition = record.result?.diagnosis?.condition;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(child: _RecordHeader(record: record)),
              if (condition != null)
                Icon(Icons.circle, size: 12, color: _conditionColor(condition)),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// PRO: two scans side by side (defaults to the oldest and newest).
class PlantScanComparisonSheet extends StatefulWidget {
  const PlantScanComparisonSheet({required this.records, super.key});

  final List<PlantScanRecord> records;

  @override
  State<PlantScanComparisonSheet> createState() =>
      _PlantScanComparisonSheetState();
}

class _PlantScanComparisonSheetState extends State<PlantScanComparisonSheet> {
  late final List<PlantScanRecord> _sorted = [...widget.records]
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  late PlantScanRecord _earlier = _sorted.first;
  late PlantScanRecord _later = _sorted.last;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    Widget column(
      String label,
      PlantScanRecord selected,
      ValueChanged<PlantScanRecord> onChanged,
    ) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          DropdownButton<PlantScanRecord>(
            isExpanded: true,
            value: selected,
            items: [
              for (final record in _sorted)
                DropdownMenuItem(
                  value: record,
                  child: Text(
                    formatPlantScanDate(record.createdAt, locale),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => onChanged(value));
            },
          ),
          const SizedBox(height: 8),
          _Thumbnail(record: selected, size: 120),
          const SizedBox(height: 8),
          _ComparisonSummary(record: selected),
        ],
      ),
    );
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('plantScanComparison'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.plantScanCompareTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                column(l10n.plantScanEarlier, _earlier, (r) => _earlier = r),
                const SizedBox(width: 12),
                column(l10n.plantScanLater, _later, (r) => _later = r),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.plantScanClose),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonSummary extends StatelessWidget {
  const _ComparisonSummary({required this.record});

  final PlantScanRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final result = record.result;
    if (result == null) return Text(l10n.plantScanResultUnavailable);
    final diagnosis = result.diagnosis;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (result.identification != null)
          Text(
            result.identification!.primary.displayName,
            style: theme.textTheme.titleSmall,
          ),
        if (diagnosis != null) ...[
          Text(
            plantConditionLabel(l10n, diagnosis.condition),
            style: TextStyle(color: _conditionColor(diagnosis.condition)),
          ),
          for (final issue in diagnosis.issues)
            Text(
              '• ${plantIssueKindLabel(l10n, issue.kind)}: ${issue.name}',
              style: theme.textTheme.bodySmall,
            ),
        ],
        if (record.note.isNotEmpty)
          Text(
            record.note,
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }
}
