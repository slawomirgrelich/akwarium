import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

enum DashboardWaterChangeState { fresh, approaching, due, overdue }

DashboardWaterChangeState dashboardWaterChangeState(int? daysSinceChange) {
  if (daysSinceChange == null || daysSinceChange < 0) {
    return DashboardWaterChangeState.due;
  }
  if (daysSinceChange >= 14) return DashboardWaterChangeState.overdue;
  if (daysSinceChange >= 7) return DashboardWaterChangeState.due;
  if (daysSinceChange >= 5) return DashboardWaterChangeState.approaching;
  return DashboardWaterChangeState.fresh;
}

class DashboardWaterChangeTile extends StatelessWidget {
  const DashboardWaterChangeTile({
    required this.daysSinceChange,
    this.onTap,
    super.key,
  });

  final int? daysSinceChange;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = daysSinceChange;
    final state = dashboardWaterChangeState(days);
    final (color, icon, title, description) = switch (state) {
      DashboardWaterChangeState.fresh => (
        const Color(0xFF14B8A6),
        Icons.check_circle_outline,
        l10n.dashboardWaterStatusFresh,
        days == null
            ? l10n.dashboardWaterStatusFreshDescription
            : l10n.dashboardWaterFreshness(days),
      ),
      DashboardWaterChangeState.approaching => (
        Colors.amber.shade600,
        Icons.schedule_outlined,
        l10n.dashboardWaterStatusApproaching,
        days == null
            ? l10n.dashboardWaterStatusApproachingDescription
            : days == 6
            ? l10n.dashboardWaterStatusApproachingTomorrow
            : l10n.dashboardWaterStatusApproachingDays(7 - days),
      ),
      DashboardWaterChangeState.due => (
        Colors.orange.shade600,
        Icons.water_drop,
        l10n.dashboardWaterStatusDue,
        days == null
            ? l10n.dashboardWaterStatusMissing
            : l10n.dashboardWaterStatusDueDescription(days),
      ),
      DashboardWaterChangeState.overdue => (
        Theme.of(context).colorScheme.error,
        Icons.priority_high_rounded,
        l10n.dashboardWaterStatusOverdue,
        l10n.dashboardWaterStatusOverdueDescription(days ?? 0),
      ),
    };
    return Material(
      key: const Key('dashboardWaterChangeTile'),
      color: color.withValues(alpha: 0.09),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withValues(alpha: 0.45), width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 12,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: color, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
