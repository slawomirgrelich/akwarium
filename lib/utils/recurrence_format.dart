import '../l10n/app_localizations.dart';
import 'recurrence_interval.dart';

String formatRecurrenceUnit(
  AppLocalizations l10n,
  int count,
  RecurrenceUnit unit,
) {
  return switch (unit) {
    RecurrenceUnit.days => l10n.recurrenceDayUnit(count),
    RecurrenceUnit.weeks => l10n.recurrenceWeekUnit(count),
    RecurrenceUnit.months => l10n.recurrenceMonthUnit(count),
  };
}

String formatRecurrenceInterval(
  AppLocalizations l10n,
  int count,
  RecurrenceUnit unit,
) {
  if (count == 1) {
    return switch (unit) {
      RecurrenceUnit.days => l10n.dailyRecurrence,
      RecurrenceUnit.weeks => l10n.weeklyRecurrence,
      RecurrenceUnit.months => l10n.monthlyRecurrence,
    };
  }
  return '${l10n.repeatEveryLabel} $count '
      '${formatRecurrenceUnit(l10n, count, unit)}';
}
