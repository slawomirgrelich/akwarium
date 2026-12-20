import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/tank_fertilizer_schedule.dart';

/// Same accent and card treatment as the calculators screen.
const fertilizerScheduleAccent = Color(0xFF10B981);

class ScheduleGlassCard extends StatelessWidget {
  const ScheduleGlassCard({required this.child, this.padding, super.key});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: theme.primaryColor.withAlpha(12), blurRadius: 18),
        ],
      ),
      child: Material(
        color: theme.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark
                ? const Color(0xFF334155)
                : theme.primaryColor.withAlpha(35),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}

class ScheduleSectionTitle extends StatelessWidget {
  const ScheduleSectionTitle(this.text, {this.icon, this.trailing, super.key});
  final String text;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: fertilizerScheduleAccent, size: 20),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (trailing case final widget?) widget,
        ],
      ),
    );
  }
}

class ScheduleEmptyState extends StatelessWidget {
  const ScheduleEmptyState({
    required this.icon,
    required this.message,
    this.actions = const [],
    super.key,
  });
  final IconData icon;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Icon(icon, size: 40, color: fertilizerScheduleAccent.withAlpha(180)),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

String formatScheduleAmount(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  var text = value.toStringAsFixed(2);
  while (text.endsWith('0')) {
    text = text.substring(0, text.length - 1);
  }
  return text;
}

/// Accepts both `1,5` and `1.5`.
double? parseScheduleAmount(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

String weekdayShortLabel(BuildContext context, int weekday) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  try {
    // 2024-01-01 was a Monday.
    return DateFormat.E(locale).format(DateTime(2024, 1, weekday));
  } on Object {
    return const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][weekday - 1];
  }
}

String cadenceLabel(
  BuildContext context,
  TankFertilizerScheduleEntry entry,
) {
  final l10n = AppLocalizations.of(context)!;
  return switch (entry.cadence) {
    FertilizerCadence.daily => l10n.fertScheduleDaily,
    FertilizerCadence.everyNDays => l10n.fertScheduleEveryNDays(
      entry.intervalDays,
    ),
    FertilizerCadence.weekdays => entry.weekdays
        .map((day) => weekdayShortLabel(context, day))
        .join(', '),
  };
}
