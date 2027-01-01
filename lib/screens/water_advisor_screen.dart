import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../ai_scanner_service.dart';
import '../l10n/app_localizations.dart';
import '../models/aquarium_firestore_model.dart';
import '../models/partner_offer.dart';
import '../models/paywall_telemetry_models.dart';
import '../models/water_advisor.dart';
import '../services/ai_journal_service.dart';
import '../services/partner_offers_service.dart';
import '../services/pro_access_service.dart';
import '../services/review_prompt_service.dart';
import '../services/water_advisor_service.dart';
import '../utils/app_snackbar.dart';
import '../widgets/pro_paywall_dialog.dart';
import '../widgets/recommended_products_section.dart';
import '../widgets/share_card_widget.dart';
import 'plant_scanner_screen.dart'
    show formatPlantScanDate, localizedAiScannerFailure;

String localizedWaterAdvisorFailure(
  AppLocalizations l10n,
  AiDiagnosisException error, {
  String? localeName,
}) {
  final renewsAt = error.renewsAt;
  if (error is WaterAdvisorException) {
    switch (error.reason) {
      case WaterAdvisorErrorReason.fairUse:
        return l10n.waterAdvisorFairUse;
      case WaterAdvisorErrorReason.invalidInput:
        return l10n.waterAdvisorNoData;
      case WaterAdvisorErrorReason.generic:
        break;
    }
  }
  if (error.failure == AiDiagnosisFailure.freeLimitReached) {
    return renewsAt == null
        ? l10n.waterAdvisorFreeLimit
        : l10n.waterAdvisorFreeLimitUntil(
            formatPlantScanDate(renewsAt, localeName),
          );
  }
  return localizedAiScannerFailure(
    l10n,
    error.failure,
    renewsAt: renewsAt,
    localeName: localeName,
  );
}

DiagnosisShareCardData buildWaterAdvisorShareCardData(
  AppLocalizations l10n,
  WaterAdvisorResult result, {
  required String tankName,
}) => DiagnosisShareCardData(
  subject:
      [result.headline, result.summary]
          .where((text) => text.isNotEmpty)
          .firstOrNull ??
      l10n.waterAdvisorTitle,
  detail: result.headline.isEmpty ? '' : result.summary,
  status: result.status == WaterAdvisorStatus.optimal
      ? ShareCardStatus.ok
      : ShareCardStatus.attention,
  recommendations: result.actions,
  tankName: tankName,
);

enum _AdvisorState { idle, loading, success, error }

/// AI analysis of the latest water measurements of one tank.
class WaterAdvisorScreen extends StatefulWidget {
  const WaterAdvisorScreen({
    required this.aquarium,
    required this.measurements,
    this.service,
    this.quotaSource,
    this.offersService,
    this.journal,
    super.key,
  });

  final AquariumModel aquarium;
  final List<WaterParametersModel> measurements;
  final WaterAdvisorService? service;
  final WaterAdvisorQuotaSource? quotaSource;
  final PartnerOffersService? offersService;

  /// Where analyses are saved; defaults to the signed-in user's journal.
  final AiJournalRepository? journal;

  @override
  State<WaterAdvisorScreen> createState() => _WaterAdvisorScreenState();
}

class _WaterAdvisorScreenState extends State<WaterAdvisorScreen> {
  late final WaterAdvisorService _service =
      widget.service ?? WaterAdvisorService();
  late final WaterAdvisorQuotaSource _quotaSource =
      widget.quotaSource ?? FirestoreWaterAdvisorQuotaSource();
  late final AiJournalRepository? _journal =
      widget.journal ?? FirestoreAiJournalRepository.forCurrentUser();

  _AdvisorState _state = _AdvisorState.idle;
  WaterAdvisorResult? _result;
  AiDiagnosisException? _failure;
  WaterAdvisorQuota? _quota;
  bool? _quotaLoadedForPro;

  int get _measurementCount => widget.measurements
      .where((m) => waterAdvisorMeasurementMap(m) != null)
      .length
      .clamp(0, kWaterAdvisorMaxMeasurements);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isPro = Provider.of<ProAccessService?>(context)?.isProUser ?? false;
    if (_quotaLoadedForPro != isPro) {
      _quotaLoadedForPro = isPro;
      unawaited(_loadQuota(isPro));
    }
  }

  Future<void> _loadQuota(bool isPro) async {
    final quota = await _quotaSource.load(isPro: isPro);
    if (!mounted || _quotaLoadedForPro != isPro) return;
    setState(() => _quota = quota);
  }

  Future<void> _analyze() async {
    if (_state == _AdvisorState.loading) return;
    final languageCode = Localizations.localeOf(context).languageCode;
    final isPro = context.read<ProAccessService?>()?.isProUser ?? false;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _state = _AdvisorState.loading;
      _failure = null;
    });
    try {
      final outcome = await _service.analyze(
        aquarium: widget.aquarium,
        measurements: widget.measurements,
        languageCode: languageCode,
      );
      final now = DateTime.now();
      // Saved even if the user already left, as the analysis is used up.
      unawaited(_saveToJournal(l10n, outcome.result, now));
      if (!mounted) return;
      setState(() {
        _result = outcome.result;
        _state = _AdvisorState.success;
        _quota = isPro
            ? const WaterAdvisorQuota.pro()
            : outcome.quota ?? WaterAdvisorQuota.fromLastScan(now, now);
      });
      unawaited(ReviewPromptService.instance.recordPositiveAction());
    } on AiDiagnosisException catch (error) {
      final limitReached = error.failure == AiDiagnosisFailure.freeLimitReached;
      if (limitReached) {
        ReviewPromptService.instance.markPaywallShown();
      } else {
        ReviewPromptService.instance.markCriticalFailure();
      }
      if (!mounted) return;
      setState(() {
        _failure = error;
        _state = _AdvisorState.error;
        if (limitReached) {
          _quota = WaterAdvisorQuota(
            isPro: false,
            remaining: 0,
            renewsAt: error.renewsAt,
          );
        }
      });
    } on Object catch (error) {
      ReviewPromptService.instance.markCriticalFailure();
      if (kDebugMode) debugPrint('Water advisor failed: ${error.runtimeType}');
      if (!mounted) return;
      setState(() {
        _failure = const AiDiagnosisException(AiDiagnosisFailure.unavailable);
        _state = _AdvisorState.error;
      });
    }
  }

  Future<void> _saveToJournal(
    AppLocalizations l10n,
    WaterAdvisorResult result,
    DateTime createdAt,
  ) async {
    final aquarium = widget.aquarium;
    if (aquarium.id.isEmpty || aquarium.isArchived) return;
    String message;
    try {
      final journal = _journal;
      if (journal == null) return;
      await journal.save(
        buildWaterAdvisorJournalEntry(
          l10n: l10n,
          aquariumId: aquarium.id,
          result: result,
          createdAt: createdAt,
        ),
      );
      message = l10n.aiJournalSaved(aquarium.name);
    } on Object catch (error) {
      if (kDebugMode) debugPrint('Advisor journal: ${error.runtimeType}');
      message = l10n.aiJournalSaveFailed;
    }
    if (mounted) context.showAppSnackBar(SnackBar(content: Text(message)));
  }

  void _openPaywall() =>
      unawaited(ProPaywallDialog.show(context, source: PaywallSource.other));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isPro = context.watch<ProAccessService?>()?.isProUser ?? false;
    final quota = isPro ? const WaterAdvisorQuota.pro() : _quota;
    final hasData = _measurementCount > 0;
    final limitReached = !isPro && quota != null && !quota.canScan;
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.waterAdvisorTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _AdvisorIntroCard(
              aquarium: widget.aquarium,
              measurementCount: _measurementCount,
              quota: quota,
              isPro: isPro,
            ),
            const SizedBox(height: 16),
            if (!hasData)
              _InfoCard(
                key: const Key('waterAdvisorNoData'),
                icon: Icons.science_outlined,
                text: l10n.waterAdvisorNoData,
              )
            else if (_state == _AdvisorState.loading)
              const _LoadingCard()
            else ...[
              FilledButton.icon(
                key: const Key('waterAdvisorAnalyze'),
                onPressed: limitReached ? null : _analyze,
                icon: const Icon(Icons.auto_awesome),
                label: Text(
                  result == null
                      ? l10n.waterAdvisorAnalyze
                      : l10n.waterAdvisorAnalyzeAgain,
                ),
              ),
              if (limitReached) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const Key('waterAdvisorUnlockPro'),
                  onPressed: _openPaywall,
                  icon: const Icon(Icons.workspace_premium_outlined),
                  label: Text(l10n.waterAdvisorUnlockPro),
                ),
              ],
            ],
            if (_state == _AdvisorState.error && _failure != null) ...[
              const SizedBox(height: 16),
              _InfoCard(
                key: const Key('waterAdvisorError'),
                icon: Icons.error_outline,
                isError: true,
                text: localizedWaterAdvisorFailure(
                  l10n,
                  _failure!,
                  localeName: l10n.localeName,
                ),
              ),
            ],
            if (result != null) ...[
              const SizedBox(height: 16),
              WaterAdvisorResultView(
                result: result,
                offersService: widget.offersService,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('waterAdvisorShare'),
                onPressed: () => showShareCardPreview(
                  context,
                  buildWaterAdvisorShareCardData(
                    l10n,
                    result,
                    tankName: widget.aquarium.name,
                  ),
                ),
                icon: const Icon(Icons.ios_share),
                label: Text(l10n.shareAsImageAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AdvisorIntroCard extends StatelessWidget {
  const _AdvisorIntroCard({
    required this.aquarium,
    required this.measurementCount,
    required this.quota,
    required this.isPro,
  });

  final AquariumModel aquarium;
  final int measurementCount;
  final WaterAdvisorQuota? quota;
  final bool isPro;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final renewsAt = quota?.renewsAt;
    final quotaText = isPro
        ? l10n.waterAdvisorQuotaPro
        : quota != null && !quota!.canScan && renewsAt != null
        ? l10n.waterAdvisorQuotaNext(
            formatPlantScanDate(renewsAt, l10n.localeName),
          )
        : l10n.waterAdvisorQuotaFree;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.water_drop_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    aquarium.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isPro) const ProBadge(compact: true),
              ],
            ),
            const SizedBox(height: 8),
            Text(l10n.waterAdvisorIntro(measurementCount)),
            const SizedBox(height: 8),
            Text(
              quotaText,
              key: const Key('waterAdvisorQuota'),
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) => Card(
    key: const Key('waterAdvisorLoading'),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(AppLocalizations.of(context)!.waterAdvisorLoading),
          ),
        ],
      ),
    ),
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.text,
    this.isError = false,
    super.key,
  });

  final IconData icon;
  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = isError ? colors.error : colors.primary;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}

/// Result body: status, findings, numbered actions, partner products and the
/// "not a substitute for expert advice" disclaimer.
class WaterAdvisorResultView extends StatelessWidget {
  const WaterAdvisorResultView({
    required this.result,
    this.offersService,
    super.key,
  });

  final WaterAdvisorResult result;
  final PartnerOffersService? offersService;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      key: const Key('waterAdvisorResult'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: _StatusBadge(status: result.status),
            ),
            if (result.headline.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                result.headline,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            if (result.summary.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(result.summary),
            ],
            if (result.keyFindings.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                l10n.waterAdvisorFindingsTitle,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              for (final finding in result.keyFindings)
                _FindingRow(finding: finding),
            ],
            if (result.actions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                l10n.waterAdvisorActionsTitle,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              for (final (index, action) in result.actions.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: theme.colorScheme.primary.withValues(
                          alpha: 0.16,
                        ),
                        child: Text(
                          '${index + 1}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(action)),
                    ],
                  ),
                ),
            ],
            RecommendedProductsSection(
              tags: result.recommendedTags,
              source: PartnerOfferSource.waterAdvisor,
              service: offersService,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.waterAdvisorDisclaimer,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final WaterAdvisorStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, color, icon) = switch (status) {
      WaterAdvisorStatus.optimal => (
        l10n.waterAdvisorStatusOptimal,
        Colors.green.shade600,
        Icons.check_circle_outline,
      ),
      WaterAdvisorStatus.attention => (
        l10n.waterAdvisorStatusAttention,
        Colors.amber.shade700,
        Icons.info_outline,
      ),
      WaterAdvisorStatus.critical => (
        l10n.waterAdvisorStatusCritical,
        Colors.red.shade600,
        Icons.warning_amber_rounded,
      ),
    };
    return Container(
      key: Key('waterAdvisorStatus_${status.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _FindingRow extends StatelessWidget {
  const _FindingRow({required this.finding});

  final WaterAdvisorFinding finding;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (finding.status) {
      WaterFindingStatus.ok => (Colors.green.shade600, Icons.check_circle),
      WaterFindingStatus.warn => (Colors.amber.shade700, Icons.error),
      WaterFindingStatus.danger => (Colors.red.shade600, Icons.dangerous),
    };
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  if (finding.parameter.isNotEmpty)
                    TextSpan(
                      text: '${finding.parameter}: ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  TextSpan(text: finding.message),
                ],
              ),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Entry point shown on the water parameters screen.
class WaterAdvisorEntryCard extends StatelessWidget {
  const WaterAdvisorEntryCard({
    required this.aquarium,
    required this.measurements,
    super.key,
  });

  final AquariumModel aquarium;
  final List<WaterParametersModel> measurements;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasData = hasWaterAdvisorData(measurements);
    return Card(
      key: const Key('waterAdvisorEntryCard'),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.14),
          foregroundColor: theme.colorScheme.primary,
          child: const Icon(Icons.auto_awesome),
        ),
        title: Text(
          l10n.waterAdvisorEntryTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          hasData
              ? l10n.waterAdvisorEntrySubtitle
              : l10n.waterAdvisorEntryNoData,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => WaterAdvisorScreen(
              aquarium: aquarium,
              measurements: measurements,
            ),
          ),
        ),
      ),
    );
  }
}
