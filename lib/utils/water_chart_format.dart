import 'package:flutter/material.dart';

String formatWaterTooltipDateTime(BuildContext context, DateTime dateTime) {
  final localizations = MaterialLocalizations.of(context);
  return '${localizations.formatFullDate(dateTime)} · '
      '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(dateTime))}';
}

String formatWaterTooltipValue(double value, String unit) =>
    '${value.toString()}${unit.isEmpty ? '' : ' $unit'}';

/// Rounds to [decimals] places and drops trailing zeros: `25`, `24.5`.
String formatWaterNumber(double value, {int decimals = 2}) {
  var text = value.toStringAsFixed(decimals);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return text == '-0' ? '0' : text;
}
