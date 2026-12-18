import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../utils/measurement_date_time.dart';

class MeasurementDateTimeField extends StatelessWidget {
  const MeasurementDateTimeField({
    required this.value,
    required this.onChanged,
    this.now,
    this.enabled = true,
    super.key,
  });

  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final DateTime Function()? now;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: enabled,
      label: l10n.measurementDateTime,
      value: DateFormat('dd.MM.yyyy, HH:mm').format(value),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? () => _pickDateTime(context) : null,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.measurementDateTime,
              prefixIcon: const Icon(Icons.event_available_outlined),
              suffixIcon: const Icon(Icons.edit_calendar_outlined),
              enabled: enabled,
            ),
            isEmpty: false,
            child: Text(
              DateFormat('dd.MM.yyyy, HH:mm').format(value),
              key: const Key('measurementDateTimeValue'),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDateTime(BuildContext context) async {
    final currentTime = now?.call() ?? DateTime.now();
    final firstDate = earliestMeasurementDateTime(currentTime);
    final lastDateTime = latestMeasurementDateTime(currentTime);
    final lastDate = DateTime(
      lastDateTime.year,
      lastDateTime.month,
      lastDateTime.day,
    );
    final selectedDate = DateTime(value.year, value.month, value.day);
    final initialDate = selectedDate.isBefore(firstDate)
        ? firstDate
        : selectedDate.isAfter(lastDate)
        ? lastDate
        : selectedDate;
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: AppLocalizations.of(context)!.measurementDateTime,
    );
    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
    );
    if (pickedTime == null || !context.mounted) return;

    final selected = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    final validation = validateMeasurementDateTime(
      selected,
      now: now?.call() ?? DateTime.now(),
    );
    final message = measurementDateTimeValidationMessage(
      AppLocalizations.of(context)!,
      validation,
    );
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }
    onChanged(selected);
  }
}
