import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

const reportRangeDayOptions = [7, 14, 30];

class ReportRangeSelector extends StatelessWidget {
  const ReportRangeSelector({
    required this.selectedDays,
    required this.onSelected,
    super.key,
  });

  final int selectedDays;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final vertical = constraints.maxWidth < 390;
        final options = reportRangeDayOptions
            .map(
              (days) => _ReportRangeOption(
                days: days,
                label: l10n.reportRangeDays(days),
                selected: selectedDays == days,
                onTap: () => onSelected(days),
              ),
            )
            .toList(growable: false);
        if (vertical) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < options.length; index++) ...[
                if (index > 0) const SizedBox(height: 8),
                options[index],
              ],
            ],
          );
        }
        return Row(
          children: [
            for (var index = 0; index < options.length; index++) ...[
              if (index > 0) const SizedBox(width: 10),
              Expanded(child: options[index]),
            ],
          ],
        );
      },
    );
  }
}

class _ReportRangeOption extends StatelessWidget {
  const _ReportRangeOption({
    required this.days,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int days;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.18)
          : const Color(0xFF0B2230),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? colors.primary
                  : colors.outlineVariant.withValues(alpha: 0.65),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(
                  selected ? Icons.check_circle : Icons.calendar_today_outlined,
                  size: 18,
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                Semantics(
                  label: '$days',
                  selected: selected,
                  child: const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
