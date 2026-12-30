import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../l10n/app_localizations_en.dart';
import '../l10n/app_localizations_pl.dart';
import '../models/aquarium_firestore_model.dart';
import '../utils/recurrence_format.dart';
import '../utils/recurrence_interval.dart';
import 'aquarium_journal_service.dart';

class PdfReportService {
  Future<Uint8List> generateAquariumReportPdf({
    required AquariumModel aquarium,
    required List<WaterParametersModel> parametersHistory,
    required List<JournalEntryModel> journalEntries,
    List<Map<String, dynamic>> livestockEntries = const [],
    List<MaintenanceTaskModel> maintenanceTasks = const [],
    int rangeDays = 30,
    DateTime? generatedAt,
    String languageCode = 'pl',
  }) async {
    final data = AquariumReportData.fromEntries(
      parameters: parametersHistory,
      journalEntries: journalEntries,
      rangeDays: rangeDays,
      rangeEnd: generatedAt ?? DateTime.now(),
    );
    final labels = PdfReportLabels.forLanguage(languageCode);
    final fontData = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
    final font = pw.Font.ttf(fontData);
    final document = pw.Document(
      theme: pw.ThemeData.withFont(base: font, bold: font),
    );

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (_) => _header(aquarium, data, labels),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            '${labels.brand} · ${labels.page} ${context.pageNumber}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
        build: (_) => [
          pw.SizedBox(height: 18),
          _sectionTitle(labels.summary),
          pw.SizedBox(height: 8),
          _summaryTable(aquarium, data, labels),
          pw.SizedBox(height: 14),
          _equipmentSummary(aquarium, labels),
          pw.SizedBox(height: 14),
          _sectionTitle(labels.livestockSummary),
          pw.SizedBox(height: 8),
          if (livestockEntries.isEmpty)
            _emptyText(labels.noLivestock)
          else
            _livestockSummary(livestockEntries, labels),
          pw.SizedBox(height: 22),
          _sectionTitle(labels.maintenancePlan),
          pw.SizedBox(height: 8),
          if (maintenanceTasks.isEmpty)
            _emptyText(labels.noMaintenanceTasks)
          else
            _maintenancePlan(maintenanceTasks, data.generatedAt, labels),
          pw.SizedBox(height: 22),
          _sectionTitle(labels.waterSummary),
          pw.SizedBox(height: 8),
          if (data.parameters.isEmpty)
            _emptyText(labels.noMeasurements)
          else
            _parameterSummaryTable(data, labels),
          pw.SizedBox(height: 14),
          if (data.parameters.isEmpty)
            pw.SizedBox()
          else
            _parametersTable(data.parameters, labels),
          pw.SizedBox(height: 22),
          _sectionTitle(labels.activitySummary),
          pw.SizedBox(height: 8),
          _activitySummary(data, labels),
          pw.SizedBox(height: 12),
          if (data.journalEntries.isEmpty)
            _emptyText(labels.noActivities)
          else
            ...data.journalEntries.map((entry) => _journalEntry(entry, labels)),
        ],
      ),
    );

    return document.save();
  }

  pw.Widget _header(
    AquariumModel aquarium,
    AquariumReportData data,
    PdfReportLabels labels,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 12),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.teal700)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            color: PdfColors.teal700,
            child: pw.Text(
              'AKWARYSTA PRO',
              style: pw.TextStyle(
                color: PdfColors.white,
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(width: 12),
          pw.Expanded(
            child: pw.Text(
              aquarium.name,
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey900,
              ),
            ),
          ),
          pw.Text(
            '${_date(data.rangeStart)} – ${_date(data.rangeEnd)}\n'
            '${labels.generated}: ${_dateTime(data.generatedAt)}',
            textAlign: pw.TextAlign.right,
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
          ),
        ],
      ),
    );
  }

  pw.Widget _summaryTable(
    AquariumModel aquarium,
    AquariumReportData data,
    PdfReportLabels labels,
  ) {
    final estimatedWeight = aquarium.capacityLiters * 1.25;
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: const {
        0: pw.FlexColumnWidth(1),
        1: pw.FlexColumnWidth(1),
        2: pw.FlexColumnWidth(1),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey100),
          children: [
            labels.netVolume,
            labels.estimatedWeight,
            labels.aquariumType,
          ].map(_tableHeader).toList(),
        ),
        pw.TableRow(
          children: [
            '${aquarium.capacityLiters.toStringAsFixed(1)} l',
            '${estimatedWeight.toStringAsFixed(1)} kg',
            labels.localizedAquariumType(aquarium.type),
          ].map(_tableCell).toList(),
        ),
      ],
    );
  }

  pw.Widget _parameterSummaryTable(
    AquariumReportData data,
    PdfReportLabels labels,
  ) {
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColors.grey100),
        children: [
          labels.parameter,
          labels.latest,
          labels.average,
          labels.range,
        ].map(_tableHeader).toList(),
      ),
    ];
    for (final item in data.parameterStats) {
      rows.add(
        pw.TableRow(
          children: [
            _tableCell(item.label),
            _tableCell(_number(item.latest)),
            _tableCell(_number(item.average)),
            _tableCell('${_number(item.minimum)} – ${_number(item.maximum)}'),
          ],
        ),
      );
    }
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      children: rows,
    );
  }

  pw.Widget _equipmentSummary(AquariumModel aquarium, PdfReportLabels labels) {
    final equipment = aquarium.equipment;
    final values = [
      if (equipment?.lightingModel?.trim().isNotEmpty == true)
        '${labels.lighting}: ${equipment!.lightingModel}',
      if (equipment?.lightingPowerWatts case final watts?)
        '${labels.power}: ${_number(watts)} W',
      if (equipment?.lightingHoursPerDay case final hours?)
        '${labels.photoperiod}: ${_number(hours)} h',
      if (equipment?.co2System?.trim().isNotEmpty == true)
        'CO2: ${equipment!.co2System}',
      if (equipment?.feedingNotes?.trim().isNotEmpty == true)
        '${labels.feeding}: ${equipment!.feedingNotes}',
    ];
    return pw.Container(
      padding: const pw.EdgeInsets.all(9),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            labels.equipment,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            values.isEmpty ? labels.noEquipment : values.join(' · '),
            style: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );
  }

  pw.Widget _livestockSummary(
    List<Map<String, dynamic>> entries,
    PdfReportLabels labels,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: const {
        0: pw.FlexColumnWidth(3),
        1: pw.FlexColumnWidth(2),
        2: pw.FlexColumnWidth(1),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey100),
          children: [
            labels.species,
            labels.category,
            labels.quantity,
          ].map(_tableHeader).toList(),
        ),
        ...entries.map(
          (entry) => pw.TableRow(
            children: [
              '${entry['namePl'] ?? entry['name'] ?? labels.unknown}',
              '${entry['categoryLabel'] ?? entry['category'] ?? labels.other}',
              '${entry['count'] ?? 1}',
            ].map((value) => _tableCell(value)).toList(),
          ),
        ),
      ],
    );
  }

  pw.Widget _maintenancePlan(
    List<MaintenanceTaskModel> tasks,
    DateTime generatedAt,
    PdfReportLabels labels,
  ) {
    final start = DateTime(
      generatedAt.year,
      generatedAt.month,
      generatedAt.day,
    );
    final l10n = labels.polish
        ? AppLocalizationsPl()
        : AppLocalizationsEn();
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey100),
          children: [
            labels.task,
            labels.frequency,
            labels.nextDue,
            labels.yearOccurrences,
          ].map(_tableHeader).toList(),
        ),
        ...tasks.map((task) {
          final count = countMaintenanceOccurrences(
            task: task,
            from: start,
            months: 12,
          );
          return pw.TableRow(
            children: [
              task.title,
              formatRecurrenceInterval(
                l10n,
                task.repeatCount,
                task.intervalUnit,
              ),
              _date(task.nextDueDate),
              count.toString(),
            ].map(_tableCell).toList(),
          );
        }),
      ],
    );
  }

  pw.Widget _activitySummary(AquariumReportData data, PdfReportLabels labels) =>
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey300),
        children: [
          pw.TableRow(
            decoration: const pw.BoxDecoration(color: PdfColors.grey100),
            children: [
              labels.waterChanges,
              labels.fertilizing,
              labels.otherActivities,
            ].map(_tableHeader).toList(),
          ),
          pw.TableRow(
            children: [
              data.waterChangesCount.toString(),
              data.fertilizingCount.toString(),
              data.otherActivitiesCount.toString(),
            ].map(_tableCell).toList(),
          ),
        ],
      );

  pw.Widget _parametersTable(
    List<WaterParametersModel> parameters,
    PdfReportLabels labels,
  ) {
    final headers = [
      labels.date,
      'pH',
      'KH',
      'GH',
      'NO3',
      'NO2',
      'PO4',
      'CO2 (mg/L)',
      'NH3/NH4 (mg/L)',
      'TDS (ppm)',
      'Cl (mg/L)',
      'Fe',
      'Temp.',
    ];
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColors.grey100),
        children: headers.map(_tableHeader).toList(),
      ),
      ...parameters
          .take(30)
          .map(
            (item) => pw.TableRow(
              children: [
                _tableCell(_date(item.timestamp)),
                _parameterCell(item.ph, 6.5, 7.5),
                _parameterCell(item.kh, 3, 8),
                _parameterCell(item.gh, 5, 12),
                _parameterCell(item.no3, 10, 25),
                _parameterCell(item.no2, 0, 0),
                _parameterCell(item.po4, 0.5, 1.5),
                _parameterCell(item.co2, 15, 30),
                _parameterCell(item.nh3Nh4, 0, 0),
                _parameterCell(item.tds),
                _parameterCell(item.chlorine, 0, 0),
                _parameterCell(item.fe, 0.1, 0.5),
                _parameterCell(item.temp, 22, 28),
              ],
            ),
          ),
    ];
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: rows,
    );
  }

  pw.Widget _journalEntry(JournalEntryModel entry, PdfReportLabels labels) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.all(9),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  entry.title,
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Text(
                _date(entry.timestamp),
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            [
              _entryTypeLabel(entry.entryType, labels),
              if (entry.notes.trim().isNotEmpty) entry.notes.trim(),
            ].join(' · '),
          ),
          if (entry.percentageWaterChanged != null)
            pw.Text(
              '${labels.waterChanged}: '
              '${entry.percentageWaterChanged!.toStringAsFixed(0)}%',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
          if (entry.effectivePreparations.isNotEmpty)
            pw.Text(
              entry.effectivePreparations
                  .map(
                    (item) => [
                      item.name,
                      if (item.dose != null)
                        '${labels.dose}: ${_number(item.dose!)} ${item.unit}',
                    ].join(' · '),
                  )
                  .join('\n'),
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
        ],
      ),
    );
  }

  pw.Widget _parameterCell(double? value, [double? min, double? max]) {
    if (value == null) return _tableCell('—');
    final inRange =
        min == null || max == null || (value >= min && value <= max);
    return pw.Container(
      padding: const pw.EdgeInsets.all(5),
      color: inRange ? PdfColors.white : PdfColors.red100,
      child: pw.Text(
        value.toStringAsFixed(value.abs() < 10 ? 2 : 1),
        style: pw.TextStyle(
          fontSize: 8,
          color: inRange ? PdfColors.grey900 : PdfColors.red900,
          fontWeight: inRange ? pw.FontWeight.normal : pw.FontWeight.bold,
        ),
      ),
    );
  }

  pw.Widget _sectionTitle(String text) => pw.Text(
    text,
    style: pw.TextStyle(
      fontSize: 14,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.teal800,
    ),
  );

  pw.Widget _tableHeader(String text) => pw.Padding(
    padding: const pw.EdgeInsets.all(5),
    child: pw.Text(
      text,
      style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
    ),
  );

  pw.Widget _tableCell(String text) => pw.Padding(
    padding: const pw.EdgeInsets.all(5),
    child: pw.Text(text, style: const pw.TextStyle(fontSize: 8)),
  );

  pw.Widget _emptyText(String text) => pw.Text(
    text,
    style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 10),
  );

  String _date(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  String _dateTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${_date(date)} $hour:$minute';
  }

  String _number(double value) {
    final digits = value.abs() < 10 ? 2 : 1;
    return value.toStringAsFixed(digits);
  }

  String _entryTypeLabel(JournalEntryType type, PdfReportLabels labels) =>
      switch (type) {
        JournalEntryType.waterChange => labels.waterChangeEntry,
        JournalEntryType.filter => labels.filterEntry,
        JournalEntryType.trimming => labels.trimmingEntry,
        JournalEntryType.medication => labels.medicationEntry,
        JournalEntryType.cleaning => labels.cleaningEntry,
        JournalEntryType.fertilizing => labels.fertilizing,
        JournalEntryType.biological => labels.biologicalProducts,
        JournalEntryType.waterTreatment => labels.waterTreatment,
        JournalEntryType.waterTest => labels.waterTestEntry,
        JournalEntryType.ai => 'AI',
      };
}

int countMaintenanceOccurrences({
  required MaintenanceTaskModel task,
  required DateTime from,
  int months = 12,
}) {
  final horizon = nextRecurrenceDate(from, from, months, RecurrenceUnit.months);
  return countRecurrencesInRange(
    firstDueDate: task.nextDueDate,
    from: from,
    through: horizon.subtract(const Duration(microseconds: 1)),
    intervalCount: task.repeatCount,
    unit: task.intervalUnit,
  );
}

class AquariumReportData {
  const AquariumReportData({
    required this.rangeStart,
    required this.rangeEnd,
    required this.generatedAt,
    required this.parameters,
    required this.journalEntries,
    required this.parameterStats,
    required this.waterChangesCount,
    required this.fertilizingCount,
    required this.otherActivitiesCount,
  });

  factory AquariumReportData.fromEntries({
    required List<WaterParametersModel> parameters,
    required List<JournalEntryModel> journalEntries,
    required int rangeDays,
    required DateTime rangeEnd,
  }) {
    final end = rangeEnd;
    final start = DateTime(
      end.year,
      end.month,
      end.day,
    ).subtract(Duration(days: rangeDays - 1));
    bool inRange(DateTime date) => !date.isBefore(start) && !date.isAfter(end);
    final filteredParameters =
        parameters.where((item) => inRange(item.timestamp)).toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final filteredEntries =
        journalEntries.where((item) => inRange(item.timestamp)).toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final definitions = <(String, double? Function(WaterParametersModel))>[
      ('pH', (item) => item.ph),
      ('KH', (item) => item.kh),
      ('GH', (item) => item.gh),
      ('NO3', (item) => item.no3),
      ('NO2', (item) => item.no2),
      ('PO4', (item) => item.po4),
      ('Fe', (item) => item.fe),
      ('K', (item) => item.k),
      ('Mg', (item) => item.mg),
      ('CO2', (item) => item.co2),
      ('NH3/NH4', (item) => item.nh3Nh4),
      ('TDS', (item) => item.tds),
      ('Cl', (item) => item.chlorine),
      ('Temp.', (item) => item.temp),
    ];
    final stats = <ReportParameterStatistic>[];
    for (final (label, valueOf) in definitions) {
      final values = filteredParameters
          .map(valueOf)
          .whereType<double>()
          .toList(growable: false);
      if (values.isEmpty) continue;
      double? latest;
      for (final parameter in filteredParameters) {
        latest = valueOf(parameter);
        if (latest != null) break;
      }
      stats.add(
        ReportParameterStatistic(
          label: label,
          latest: latest!,
          average: values.reduce((a, b) => a + b) / values.length,
          minimum: values.reduce((a, b) => a < b ? a : b),
          maximum: values.reduce((a, b) => a > b ? a : b),
        ),
      );
    }

    return AquariumReportData(
      rangeStart: start,
      rangeEnd: end,
      generatedAt: end,
      parameters: filteredParameters,
      journalEntries: filteredEntries,
      parameterStats: stats,
      waterChangesCount: filteredEntries
          .where((entry) => entry.entryType == JournalEntryType.waterChange)
          .length,
      fertilizingCount: filteredEntries
          .where((entry) => entry.entryType == JournalEntryType.fertilizing)
          .length,
      otherActivitiesCount: filteredEntries
          .where(
            (entry) =>
                entry.entryType != JournalEntryType.waterChange &&
                entry.entryType != JournalEntryType.fertilizing,
          )
          .length,
    );
  }

  final DateTime rangeStart;
  final DateTime rangeEnd;
  final DateTime generatedAt;
  final List<WaterParametersModel> parameters;
  final List<JournalEntryModel> journalEntries;
  final List<ReportParameterStatistic> parameterStats;
  final int waterChangesCount;
  final int fertilizingCount;
  final int otherActivitiesCount;
}

class ReportParameterStatistic {
  const ReportParameterStatistic({
    required this.label,
    required this.latest,
    required this.average,
    required this.minimum,
    required this.maximum,
  });

  final String label;
  final double latest;
  final double average;
  final double minimum;
  final double maximum;
}

class PdfReportLabels {
  const PdfReportLabels({
    required this.brand,
    required this.page,
    required this.generated,
    required this.summary,
    required this.netVolume,
    required this.estimatedWeight,
    required this.aquariumType,
    required this.waterSummary,
    required this.noMeasurements,
    required this.parameter,
    required this.latest,
    required this.average,
    required this.range,
    required this.activitySummary,
    required this.waterChanges,
    required this.fertilizing,
    required this.biologicalProducts,
    required this.waterTreatment,
    required this.otherActivities,
    required this.noActivities,
    required this.waterChanged,
    required this.fertilizer,
    required this.dose,
    required this.waterChangeEntry,
    required this.filterEntry,
    required this.trimmingEntry,
    required this.medicationEntry,
    required this.cleaningEntry,
    required this.waterTestEntry,
    required this.date,
    required this.equipment,
    required this.lighting,
    required this.power,
    required this.photoperiod,
    required this.feeding,
    required this.noEquipment,
    required this.livestockSummary,
    required this.noLivestock,
    required this.species,
    required this.category,
    required this.quantity,
    required this.unknown,
    required this.other,
    required this.maintenancePlan,
    required this.noMaintenanceTasks,
    required this.task,
    required this.frequency,
    required this.nextDue,
    required this.yearOccurrences,
    required this.days,
    required this.weeks,
    required this.months,
    required this.polish,
  });

  factory PdfReportLabels.forLanguage(String languageCode) {
    final english = languageCode.toLowerCase().startsWith('en');
    return english
        ? const PdfReportLabels.english()
        : const PdfReportLabels.polish();
  }

  const PdfReportLabels.polish()
    : brand = 'Akwarysta PRO',
      page = 'strona',
      generated = 'Wygenerowano',
      summary = 'Podsumowanie zbiornika',
      netVolume = 'Pojemność netto',
      estimatedWeight = 'Szacowana waga',
      aquariumType = 'Typ akwarium',
      waterSummary = 'Parametry wody',
      noMeasurements = 'Brak zapisanych pomiarów wody w wybranym okresie.',
      parameter = 'Parametr',
      latest = 'Ostatni',
      average = 'Średnia',
      range = 'Zakres',
      activitySummary = 'Podsumowanie czynności',
      waterChanges = 'Podmiany wody',
      fertilizing = 'Nawożenie',
      biologicalProducts = 'Bakterie / preparaty biologiczne',
      waterTreatment = 'Uzdatniacze / kondycjonery wody',
      otherActivities = 'Pozostałe',
      noActivities = 'Brak wpisów dziennika w wybranym okresie.',
      waterChanged = 'Podmieniono',
      fertilizer = 'Preparat',
      dose = 'Dawka',
      waterChangeEntry = 'Podmiana wody',
      filterEntry = 'Filtr',
      trimmingEntry = 'Przycinanie',
      medicationEntry = 'Leki',
      cleaningEntry = 'Czyszczenie',
      waterTestEntry = 'Test wody',
      date = 'Data',
      equipment = 'Wyposażenie i pielęgnacja',
      lighting = 'Oświetlenie',
      power = 'Moc',
      photoperiod = 'Fotoperiod',
      feeding = 'Karmienie',
      noEquipment = 'Brak zapisanych informacji o wyposażeniu.',
      livestockSummary = 'Aktualna obsada',
      noLivestock = 'Brak zapisanej obsady.',
      species = 'Gatunek',
      category = 'Kategoria',
      quantity = 'Liczba',
      unknown = 'Nieznany gatunek',
      other = 'Inne',
      maintenancePlan = 'Plan konserwacji na 12 miesięcy',
      noMaintenanceTasks = 'Brak cyklicznych zadań konserwacyjnych.',
      task = 'Zadanie / wkład',
      frequency = 'Cykl',
      nextDue = 'Najbliższy termin',
      yearOccurrences = 'Ile w 12 mies.',
      days = 'dni',
      weeks = 'tyg.',
      months = 'mies.',
      polish = true;

  const PdfReportLabels.english()
    : brand = 'Aquarist PRO',
      page = 'page',
      generated = 'Generated',
      summary = 'Aquarium summary',
      netVolume = 'Net volume',
      estimatedWeight = 'Estimated weight',
      aquariumType = 'Aquarium type',
      waterSummary = 'Water parameters',
      noMeasurements = 'No water measurements in the selected period.',
      parameter = 'Parameter',
      latest = 'Latest',
      average = 'Average',
      range = 'Range',
      activitySummary = 'Activity summary',
      waterChanges = 'Water changes',
      fertilizing = 'Fertilizing',
      biologicalProducts = 'Bacteria / biological products',
      waterTreatment = 'Water conditioners',
      otherActivities = 'Other',
      noActivities = 'No journal entries in the selected period.',
      waterChanged = 'Replaced',
      fertilizer = 'Product',
      dose = 'Dose',
      waterChangeEntry = 'Water change',
      filterEntry = 'Filter',
      trimmingEntry = 'Trimming',
      medicationEntry = 'Medication',
      cleaningEntry = 'Cleaning',
      waterTestEntry = 'Water test',
      date = 'Date',
      equipment = 'Equipment and care',
      lighting = 'Lighting',
      power = 'Power',
      photoperiod = 'Photoperiod',
      feeding = 'Feeding',
      noEquipment = 'No equipment details have been saved.',
      livestockSummary = 'Current livestock',
      noLivestock = 'No livestock has been saved.',
      species = 'Species',
      category = 'Category',
      quantity = 'Quantity',
      unknown = 'Unknown species',
      other = 'Other',
      maintenancePlan = '12-month maintenance plan',
      noMaintenanceTasks = 'No recurring maintenance tasks.',
      task = 'Task / consumable',
      frequency = 'Cycle',
      nextDue = 'Next due',
      yearOccurrences = '12-month count',
      days = 'days',
      weeks = 'weeks',
      months = 'months',
      polish = false;

  final String brand;
  final String page;
  final String generated;
  final String summary;
  final String netVolume;
  final String estimatedWeight;
  final String aquariumType;
  final String waterSummary;
  final String noMeasurements;
  final String parameter;
  final String latest;
  final String average;
  final String range;
  final String activitySummary;
  final String waterChanges;
  final String fertilizing;
  final String biologicalProducts;
  final String waterTreatment;
  final String otherActivities;
  final String noActivities;
  final String waterChanged;
  final String fertilizer;
  final String dose;
  final String waterChangeEntry;
  final String filterEntry;
  final String trimmingEntry;
  final String medicationEntry;
  final String cleaningEntry;
  final String waterTestEntry;
  final String date;
  final String equipment;
  final String lighting;
  final String power;
  final String photoperiod;
  final String feeding;
  final String noEquipment;
  final String livestockSummary;
  final String noLivestock;
  final String species;
  final String category;
  final String quantity;
  final String unknown;
  final String other;
  final String maintenancePlan;
  final String noMaintenanceTasks;
  final String task;
  final String frequency;
  final String nextDue;
  final String yearOccurrences;
  final String days;
  final String weeks;
  final String months;
  final bool polish;

  String localizedAquariumType(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized.contains('brackish') ||
        normalized.contains('slonaw') ||
        normalized.contains('słonaw')) {
      return polish ? 'Słonawowodne' : 'Brackish';
    }
    if (normalized.contains('marine') ||
        normalized.contains('salt') ||
        normalized.contains('morsk')) {
      return polish ? 'Morskie' : 'Marine';
    }
    if (normalized.contains('shrimp') || normalized.contains('krewet')) {
      return polish ? 'Krewetkarium' : 'Shrimp tank';
    }
    if (normalized.contains('plant') || normalized.contains('roślin')) {
      return polish ? 'Roślinne / holenderskie' : 'Planted / Dutch';
    }
    if (normalized.contains('biotope') || normalized.contains('biotop')) {
      return polish ? 'Biotopowe' : 'Biotope';
    }
    if (normalized.isEmpty) return polish ? 'Inne' : 'Other';
    if (normalized.contains('freshwater') ||
        normalized.contains('fresh water') ||
        normalized.contains('tropikal') ||
        normalized.contains('słodkow') ||
        normalized.contains('slodkow')) {
      return polish ? 'Słodkowodne' : 'Freshwater';
    }
    return polish ? 'Inne' : 'Other';
  }
}
