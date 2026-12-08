import 'package:akwarium/l10n/app_localizations_en.dart';
import 'package:akwarium/l10n/app_localizations_pl.dart';
import 'package:akwarium/utils/recurrence_format.dart';
import 'package:akwarium/utils/recurrence_interval.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final polish = AppLocalizationsPl();
  final english = AppLocalizationsEn();

  test('formats Polish recurrence plurals and special single intervals', () {
    expect(
      formatRecurrenceInterval(polish, 1, RecurrenceUnit.days),
      'Codziennie',
    );
    expect(
      formatRecurrenceInterval(polish, 1, RecurrenceUnit.weeks),
      'Co tydzień',
    );
    expect(
      formatRecurrenceInterval(polish, 1, RecurrenceUnit.months),
      'Co miesiąc',
    );
    expect(
      formatRecurrenceInterval(polish, 2, RecurrenceUnit.weeks),
      'Powtarzaj co 2 tygodnie',
    );
    expect(
      formatRecurrenceInterval(polish, 5, RecurrenceUnit.weeks),
      'Powtarzaj co 5 tygodni',
    );
    expect(
      formatRecurrenceInterval(polish, 12, RecurrenceUnit.months),
      'Powtarzaj co 12 miesięcy',
    );
  });

  test('formats English recurrence singular and plural units', () {
    expect(
      formatRecurrenceInterval(english, 1, RecurrenceUnit.days),
      'Daily',
    );
    expect(
      formatRecurrenceInterval(english, 1, RecurrenceUnit.weeks),
      'Weekly',
    );
    expect(
      formatRecurrenceInterval(english, 2, RecurrenceUnit.months),
      'Repeat every 2 months',
    );
  });

  test('unit options use grammatically correct plural labels', () {
    expect(formatRecurrenceUnit(polish, 2, RecurrenceUnit.days), 'dni');
    expect(formatRecurrenceUnit(polish, 2, RecurrenceUnit.weeks), 'tygodnie');
    expect(formatRecurrenceUnit(english, 2, RecurrenceUnit.months), 'months');
  });
}
