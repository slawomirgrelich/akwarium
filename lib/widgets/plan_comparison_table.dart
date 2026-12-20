import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/plan_limits.dart';

/// A single Free vs PRO comparison row. A `null` value means "not included",
/// an empty string means "included" without extra details. Values may use
/// `\n` to split details into short lines that wrap cleanly in narrow columns.
class PlanComparisonRow {
  const PlanComparisonRow({
    required this.icon,
    required this.feature,
    required this.free,
    required this.pro,
  });

  final IconData icon;
  final String feature;
  final String? free;
  final String? pro;
}

/// Builds the comparison rows from [PlanLimits], so the paywall, benefits
/// screen and feature gates always show the same limits.
List<PlanComparisonRow> planComparisonRows(AppLocalizations l10n) => [
  PlanComparisonRow(
    icon: Icons.water_drop_outlined,
    feature: l10n.planRowAquariums,
    free: l10n.planRowAquariumsFree(PlanLimits.freeAquariums),
    pro: l10n.planUnlimited,
  ),
  PlanComparisonRow(
    icon: Icons.inventory_2_outlined,
    feature: l10n.planRowCatalog,
    free: l10n.planRowCatalogFree(PlanLimits.freeFertilizerActiveItems),
    pro: l10n.planRowCatalogPro,
  ),
  PlanComparisonRow(
    icon: Icons.calculate_outlined,
    feature: l10n.planRowSolutionCalculator,
    free: null,
    pro: '',
  ),
  PlanComparisonRow(
    icon: Icons.event_repeat_outlined,
    feature: l10n.planRowSchedules,
    free: l10n.planRowSchedulesFree,
    pro: l10n.planRowSchedulesPro,
  ),
  PlanComparisonRow(
    icon: Icons.notifications_active_outlined,
    feature: l10n.planRowReminders,
    free: l10n.planRowRemindersFree(PlanLimits.freeActiveReminders),
    pro: l10n.planRowRemindersPro,
  ),
  PlanComparisonRow(
    icon: Icons.auto_awesome,
    feature: l10n.planRowScanner,
    free: l10n.planRowScannerFree(
      PlanLimits.freeScansPerPeriod,
      PlanLimits.freeScanPeriodDays,
      PlanLimits.freeScanHistoryFullEntries,
    ),
    pro: l10n.planRowScannerPro,
  ),
  PlanComparisonRow(
    icon: Icons.photo_library_outlined,
    feature: l10n.planRowPhotos,
    free: l10n.planRowPhotosFree(PlanLimits.freeTankPhotos),
    pro: l10n.planUnlimited,
  ),
  PlanComparisonRow(
    icon: Icons.menu_book_outlined,
    feature: l10n.planRowAtlas,
    free: null,
    pro: '',
  ),
  PlanComparisonRow(
    icon: Icons.picture_as_pdf_outlined,
    feature: l10n.planRowReports,
    free: null,
    pro: '',
  ),
  PlanComparisonRow(
    icon: Icons.ios_share,
    feature: l10n.planRowSharing,
    free: '',
    pro: '',
  ),
];

/// Compact, narrow-screen friendly Free vs PRO comparison.
class PlanComparisonTable extends StatelessWidget {
  const PlanComparisonTable({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final rows = planComparisonRows(l10n);
    return Column(
      key: const Key('planComparisonTable'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const SizedBox(width: 28),
            Expanded(
              flex: 4,
              child: Text(l10n.planCompareFeature,
                  style: theme.textTheme.labelMedium?.copyWith(color: muted)),
            ),
            Expanded(
              flex: 3,
              child: Text('Free',
                  style: theme.textTheme.labelMedium?.copyWith(color: muted)),
            ),
            Expanded(
              flex: 3,
              child: Text(
                'PRO',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (final (index, row) in rows.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            color: index.isEven
                ? theme.colorScheme.onSurface.withValues(alpha: 0.04)
                : null,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Icon(row.icon, size: 18, color: theme.colorScheme.primary),
                ),
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.only(right: _columnGap),
                    child: Text(
                      row.feature,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
                Expanded(flex: 3, child: _Cell(value: row.free, highlight: false)),
                Expanded(flex: 3, child: _Cell(value: row.pro, highlight: true)),
              ],
            ),
          ),
      ],
    );
  }
}

const double _columnGap = 10;

class _Cell extends StatelessWidget {
  const _Cell({required this.value, required this.highlight});

  final String? value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final value = this.value;
    if (value == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Icon(
          Icons.remove,
          size: 18,
          color: theme.colorScheme.onSurfaceVariant,
          semanticLabel: l10n.planNotIncluded,
        ),
      );
    }
    if (value.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Icon(
          Icons.check_circle,
          size: 18,
          color: highlight
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant,
          semanticLabel: l10n.planIncluded,
        ),
      );
    }
    final style = theme.textTheme.bodySmall?.copyWith(
      color: highlight ? theme.colorScheme.primary : null,
      fontWeight: highlight ? FontWeight.w600 : null,
      height: 1.3,
    );
    final lines = [
      for (final line in value.split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ];
    return Padding(
      padding: const EdgeInsets.only(right: _columnGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, line) in lines.indexed)
            Padding(
              padding: EdgeInsets.only(top: index == 0 ? 0 : 4),
              child: Text(line, style: style),
            ),
        ],
      ),
    );
  }
}
