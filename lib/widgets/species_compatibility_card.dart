import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/compatibility_checker.dart';

class SpeciesCompatibilityCard extends StatelessWidget {
  const SpeciesCompatibilityCard({
    required this.assessment,
    required this.aquariumName,
    this.compact = false,
    super.key,
  });

  final SpeciesCompatibilityAssessment assessment;
  final String aquariumName;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = switch (assessment.level) {
      SpeciesCompatibilityLevel.good => const Color(0xFF14B8A6),
      SpeciesCompatibilityLevel.caution => Colors.amber.shade600,
      SpeciesCompatibilityLevel.conflict =>
        Theme.of(context).colorScheme.error,
    };
    final title = switch (assessment.level) {
      SpeciesCompatibilityLevel.good => l10n.compatibilityGoodMatch,
      SpeciesCompatibilityLevel.caution => l10n.compatibilityReviewMatch,
      SpeciesCompatibilityLevel.conflict => l10n.compatibilityConflict,
    };
    return Container(
      key: const Key('speciesCompatibilityCard'),
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(compact ? 14 : 18),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                switch (assessment.level) {
                  SpeciesCompatibilityLevel.good =>
                    Icons.check_circle_outline,
                  SpeciesCompatibilityLevel.caution =>
                    Icons.warning_amber_rounded,
                  SpeciesCompatibilityLevel.conflict =>
                    Icons.report_outlined,
                },
                color: color,
                size: compact ? 20 : 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.compatibilityForAquarium(aquariumName),
                        style: const TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (assessment.issues.isEmpty) ...[
            SizedBox(height: compact ? 7 : 10),
            Text(
              l10n.speciesStockReady,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ] else ...[
            SizedBox(height: compact ? 7 : 10),
            for (final issue in assessment.issues)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: TextStyle(color: color)),
                    Expanded(
                      child: Text(
                        compatibilityIssueText(l10n, issue),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

String compatibilityIssueText(
  AppLocalizations l10n,
  SpeciesCompatibilityIssue issue,
) => switch (issue.type) {
  SpeciesCompatibilityIssueType.insufficientVolume =>
    l10n.compatibilityVolumeWarning(
      (issue.actual as num).round(),
      (issue.minimum as num).round(),
    ),
  SpeciesCompatibilityIssueType.missingVolume =>
    l10n.compatibilityMissingVolume,
  SpeciesCompatibilityIssueType.phOutsideRange => l10n.compatibilityPhWarning(
    issue.actual!,
    issue.minimum!,
    issue.maximum!,
  ),
  SpeciesCompatibilityIssueType.temperatureOutsideRange =>
    l10n.compatibilityTemperatureWarning(
      issue.actual!,
      issue.minimum!,
      issue.maximum!,
    ),
  SpeciesCompatibilityIssueType.ghOutsideRange => l10n.compatibilityGhWarning(
    issue.actual!,
    issue.minimum!,
    issue.maximum!,
  ),
  SpeciesCompatibilityIssueType.missingParameters =>
    l10n.compatibilityMissingParameters,
  SpeciesCompatibilityIssueType.groupSize => l10n.compatibilityGroupWarning(
    issue.actual!.toInt(),
    issue.minimum!.toInt(),
  ),
  SpeciesCompatibilityIssueType.marineTankMismatch =>
    l10n.compatibilityMarineTankWarning,
  SpeciesCompatibilityIssueType.fishInShrimpTank =>
    l10n.compatibilityShrimpTankFishWarning,
  SpeciesCompatibilityIssueType.predatorRisk =>
    l10n.compatibilityPredatorRisk(issue.otherSpecies ?? '—'),
  SpeciesCompatibilityIssueType.incompatibleTemperatureRanges =>
    l10n.compatibilityTemperatureStockWarning(issue.otherSpecies ?? '—'),
  SpeciesCompatibilityIssueType.incompatiblePhRanges =>
    l10n.compatibilityPhStockWarning(issue.otherSpecies ?? '—'),
  SpeciesCompatibilityIssueType.territorialRisk =>
    l10n.compatibilityTerritorialRisk(issue.otherSpecies ?? '—'),
  SpeciesCompatibilityIssueType.unverifiedStock =>
    l10n.compatibilityUnverifiedStock(issue.otherSpecies ?? '—'),
  SpeciesCompatibilityIssueType.currentStockUnavailable =>
    l10n.compatibilityStockUnavailable,
};
