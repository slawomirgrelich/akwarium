import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

enum DashboardWaterChangeState { fresh, approaching, due, overdue, unscheduled }

/// Thresholds scale with the tank's interval (default weekly): due at
/// `interval`, overdue at `2 * interval`, approaching two days before due.
DashboardWaterChangeState dashboardWaterChangeState(
  int? daysSinceChange, {
  int intervalDays = 7,
  bool scheduleDisabled = false,
}) {
  if (scheduleDisabled) return DashboardWaterChangeState.unscheduled;
  final interval = intervalDays.clamp(1, 30);
  if (daysSinceChange == null || daysSinceChange < 0) {
    return DashboardWaterChangeState.due;
  }
  if (daysSinceChange >= interval * 2) return DashboardWaterChangeState.overdue;
  if (daysSinceChange >= interval) return DashboardWaterChangeState.due;
  if (interval > 2 && daysSinceChange >= interval - 2) {
    return DashboardWaterChangeState.approaching;
  }
  return DashboardWaterChangeState.fresh;
}

class DashboardWaterChangeTile extends StatelessWidget {
  const DashboardWaterChangeTile({
    required this.daysSinceChange,
    this.intervalDays = 7,
    this.scheduleDisabled = false,
    this.onTap,
    super.key,
  });

  final int? daysSinceChange;
  final int intervalDays;
  final bool scheduleDisabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = daysSinceChange;
    final interval = intervalDays.clamp(1, 30);
    final state = dashboardWaterChangeState(
      days,
      intervalDays: interval,
      scheduleDisabled: scheduleDisabled,
    );
    final (color, icon, title, description) = switch (state) {
      DashboardWaterChangeState.unscheduled => (
        const Color(0xFF94A3B8),
        Icons.event_busy_outlined,
        l10n.careNoSchedule,
        days == null || days < 0
            ? l10n.dashboardWaterStatusMissing
            : l10n.dashboardWaterFreshness(days),
      ),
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
            : days == interval - 1
            ? l10n.dashboardWaterStatusApproachingTomorrow
            : l10n.dashboardWaterStatusApproachingDays(interval - days),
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
