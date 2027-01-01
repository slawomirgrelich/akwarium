import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../l10n/app_localizations_en.dart';
import '../l10n/app_localizations_de.dart';
import '../l10n/app_localizations_pl.dart';
import '../models/aquarium_firestore_model.dart';
import '../utils/recurrence_format.dart';
import '../utils/recurrence_interval.dart';
import '../utils/water_chart_format.dart';
import 'aquarium_journal_service.dart';

class PdfReportService {
  static final _navy = PdfColor.fromHex('#040b12');
  static final _cyan = PdfColor.fromHex('#06b6d4');
  static const _url = 'https://slawomirgrelich.github.io/akwarium1/';
  static const _tiles = ['pH', 'NO3', 'NO2', 'PO4', 'KH', 'GH', 'Fe', 'Temp.'];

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
      title: '${labels.passport} · ${aquarium.name}',
      theme: pw.ThemeData.withFont(base: font, bold: font),
    );

    final equipment = _equipmentSummary(aquarium, labels);
    final stock = livestockEntries.where((entry) => entry.isNotEmpty).toList();
    final stats = {for (final stat in data.parameterStats) stat.label: stat};
    final trends = stats.values.where((s) => s.samples.length >= 2).take(3);
    final pages = <List<pw.Widget>>[
      [
        _sectionTitle(labels.summary),
        _summaryTable(aquarium, data, labels),
        _sectionTitle(labels.waterSummary),
        for (final offset in [0, 4])
          pw.Row(
            children: [
              for (final key in _tiles.skip(offset).take(4))
                pw.Expanded(child: _tile(key, stats[key])),
            ],
          ),
        if (stats.isEmpty) _emptyText(labels.noMeasurements),
        if (equipment != null || stock.isNotEmpty) ...[
          _sectionTitle(labels.inventory),
          ?equipment,
          if (stock.isNotEmpty) ...[
            _livestockSummary(stock.take(10).toList(), labels),
            if (stock.length > 10)
              _emptyText(labels.omitted(stock.length - 10)),
          ],
        ],
      ],
      [
        _sectionTitle(labels.history),
        _activitySummary(data, labels),
        _sectionTitle(labels.journal),
        if (data.journalEntries.isEmpty)
          _emptyText(labels.noActivities)
        else
          _journalTable(data.journalEntries.take(12), labels),
        if (trends.isNotEmpty) ...[
          _sectionTitle(labels.trends),
          for (final stat in trends) _trend(stat),
        ],
      ],
      if (maintenanceTasks.isNotEmpty ||
          trends.isNotEmpty ||
          stats.keys.any((key) => !_tiles.contains(key)))
        [
          if (stats.isNotEmpty) ...[
            _sectionTitle(labels.waterSummary),
            _parameterSummaryTable(data, labels),
          ],
          if (maintenanceTasks.isNotEmpty) ...[
            _sectionTitle(labels.maintenancePlan),
            _maintenancePlan(
              maintenanceTasks.take(12).toList(),
              data.generatedAt,
              labels,
            ),
            if (maintenanceTasks.length > 12)
              _emptyText(labels.omitted(maintenanceTasks.length - 12)),
          ],
        ],
    ];
    for (final body in pages) {
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _header(aquarium, data, labels),
              ...body,
              pw.Spacer(),
              pw.Divider(color: _cyan),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _emptyText(labels.footer),
                  pw.UrlLink(
                    destination: _url,
                    child: pw.Text(
                      _url,
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.cyan900,
                      ),
                    ),
                  ),
                  _emptyText('${context.pageNumber} / ${pages.length}'),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return document.save();
  }

  pw.Widget _header(
    AquariumModel aquarium,
    AquariumReportData data,
    PdfReportLabels labels,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: _navy,
        border: pw.Border(bottom: pw.BorderSide(color: _cyan, width: 3)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${labels.passport}   /   ${labels.brand.toUpperCase()}',
                  style: pw.TextStyle(color: _cyan, fontSize: 11),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  _brief(aquarium.name, 40),
                  maxLines: 2,
                  style: const pw.TextStyle(
                    fontSize: 20,
                    color: PdfColors.white,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(width: 12),
          pw.Text(
            '${_number(aquarium.capacityLiters)} l\n'
            '${_date(data.rangeStart)} – ${_date(data.rangeEnd)}\n'
            '${labels.generated}: ${_dateTime(data.generatedAt)}',
            textAlign: pw.TextAlign.right,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.white),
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
            '${_number(aquarium.capacityLiters)} l',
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

  pw.Widget? _equipmentSummary(AquariumModel aquarium, PdfReportLabels labels) {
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
      if (equipment?.co2BubblesPerSecond case final rate?)
        'CO2: ${_number(rate)} ${labels.bubblesPerSecond}',
      if (equipment?.feedingNotes?.trim().isNotEmpty == true)
        '${labels.feeding}: ${equipment!.feedingNotes}',
    ];
    if (values.isEmpty) return null;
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
            _brief(values.join(' · '), 200),
            maxLines: 3,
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
    final l10n = labels.german
        ? AppLocalizationsDe()
        : labels.polish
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

  pw.Widget _journalTable(
    Iterable<JournalEntryModel> entries,
    PdfReportLabels labels,
  ) {
    return pw.Table(
      columnWidths: const {
        0: pw.FixedColumnWidth(70),
        1: pw.FixedColumnWidth(160),
        2: pw.FlexColumnWidth(),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.cyan50),
          children: [
            labels.date,
            labels.event,
            labels.description,
          ].map(_tableHeader).toList(),
        ),
        for (final (index, entry) in entries.indexed)
          pw.TableRow(
            decoration: pw.BoxDecoration(
              color: index.isEven ? PdfColors.white : PdfColors.grey100,
            ),
            children: [
              _tableCell(_date(entry.timestamp)),
              _tableCell(_entryTypeLabel(entry.entryType, labels)),
              _tableCell(
                _brief(
                  [
                    entry.title,
                    if (entry.percentageWaterChanged case final percent?)
                      '${_number(percent)}%',
                    for (final item in entry.effectivePreparations)
                      item.dose == null
                          ? item.name
                          : '${item.name} ${_number(item.dose!)} ${item.unit}',
                    entry.notes,
                  ].where((part) => part.trim().isNotEmpty).join(' · '),
                  55,
                ),
              ),
            ],
          ),
      ],
    );
  }

  String _brief(String text, int limit) {
    final line = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    return line.length <= limit
        ? line
        : '${String.fromCharCodes(line.runes.take(limit - 1))}…';
  }

  String _unit(String key) => switch (key) {
    'pH' => '',
    'Temp.' => ' °C',
    'GH' => ' °dGH',
    'KH' => ' °dKH',
    'TDS' => ' ppm',
    _ => ' mg/l',
  };

  pw.Widget _tile(String key, ReportParameterStatistic? stat) {
    return pw.Container(
      margin: const pw.EdgeInsets.all(3),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey50,
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            key,
            style: const pw.TextStyle(color: PdfColors.cyan900, fontSize: 11),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            stat == null ? '—' : '${_number(stat.latest)}${_unit(key)}',
            style: pw.TextStyle(fontSize: 16, color: _navy),
          ),
          pw.SizedBox(height: 5),
          _emptyText(stat == null ? ' ' : _date(stat.samples.last.$1)),
        ],
      ),
    );
  }

  pw.Widget _trend(ReportParameterStatistic stat) {
    final points = stat.samples;
    final span = stat.maximum - stat.minimum;
    final elapsed = points.last.$1.difference(points.first.$1).inMilliseconds;
    final unit = _unit(stat.label);
    return pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.SizedBox(
            width: 105,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${stat.label}$unit',
                  style: const pw.TextStyle(fontSize: 11),
                ),
                _emptyText(
                  '${_number(stat.minimum)} – ${_number(stat.maximum)}',
                ),
              ],
            ),
          ),
          pw.CustomPaint(
            size: const PdfPoint(300, 38),
            painter: (canvas, size) {
              canvas.setStrokeColor(_cyan);
              canvas.setLineWidth(1.8);
              for (final (index, point) in points.indexed) {
                final fraction = elapsed == 0
                    ? index / (points.length - 1)
                    : point.$1.difference(points.first.$1).inMilliseconds /
                          elapsed;
                final x = fraction * size.x;
                final y = span == 0
                    ? size.y / 2
                    : (point.$2 - stat.minimum) / span * size.y;
                if (index == 0) {
                  canvas.moveTo(x, y);
                } else {
                  canvas.lineTo(x, y);
                }
              }
              canvas.strokePath();
            },
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              for (final (date, value) in [points.first, points.last])
                _emptyText(
                  '${_date(date).substring(0, 5)}   ·   ${_number(value)}',
                ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _sectionTitle(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 18, bottom: 8),
    child: pw.Row(
      children: [
        pw.Container(width: 3, height: 16, color: _cyan),
        pw.SizedBox(width: 7),
        pw.Text(text, style: pw.TextStyle(fontSize: 15, color: _navy)),
      ],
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
    padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
    child: pw.Text(
      _brief(text, 55),
      maxLines: 1,
      style: const pw.TextStyle(fontSize: 9),
    ),
  );

  pw.Widget _emptyText(String text) => pw.Text(
    text,
    style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 9),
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

  String _number(double value) => formatWaterNumber(value, decimals: 3);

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
      final samples = [
        for (final parameter in filteredParameters.reversed)
          if (valueOf(parameter) case final value?)
            (parameter.timestamp, value),
      ];
      if (samples.isEmpty) continue;
      final values = samples.map((sample) => sample.$2);
      stats.add(
        ReportParameterStatistic(
          label: label,
          latest: samples.last.$2,
          samples: samples,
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
    this.samples = const [],
    required this.label,
    required this.latest,
    required this.average,
    required this.minimum,
    required this.maximum,
  });

  final String label;
  final List<(DateTime, double)> samples;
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
    required this.german,
  });

  factory PdfReportLabels.forLanguage(String languageCode) {
    final normalized = languageCode.toLowerCase();
    if (normalized.startsWith('pl')) return const PdfReportLabels.polish();
    if (normalized.startsWith('de')) return const PdfReportLabels.german();
    return const PdfReportLabels.english();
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
      polish = true,
      german = false;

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
      polish = false,
      german = false;

  const PdfReportLabels.german()
    : brand = 'Aquarist PRO',
      page = 'Seite',
      generated = 'Erstellt',
      summary = 'Aquariumübersicht',
      netVolume = 'Nettovolumen',
      estimatedWeight = 'Geschätztes Gewicht',
      aquariumType = 'Aquariumtyp',
      waterSummary = 'Wasserwerte',
      noMeasurements = 'Keine Wassermessungen im gewählten Zeitraum.',
      parameter = 'Parameter',
      latest = 'Aktuell',
      average = 'Durchschnitt',
      range = 'Bereich',
      activitySummary = 'Aktivitätenübersicht',
      waterChanges = 'Wasserwechsel',
      fertilizing = 'Düngung',
      biologicalProducts = 'Bakterien / biologische Präparate',
      waterTreatment = 'Wasseraufbereiter / Conditioner',
      otherActivities = 'Sonstiges',
      noActivities = 'Keine Tagebucheinträge im gewählten Zeitraum.',
      waterChanged = 'Gewechselt',
      fertilizer = 'Präparat',
      dose = 'Dosierung',
      waterChangeEntry = 'Wasserwechsel',
      filterEntry = 'Filter',
      trimmingEntry = 'Zurückschneiden',
      medicationEntry = 'Medikamente',
      cleaningEntry = 'Reinigung',
      waterTestEntry = 'Wassertest',
      date = 'Datum',
      equipment = 'Ausstattung und Pflege',
      lighting = 'Beleuchtung',
      power = 'Leistung',
      photoperiod = 'Photoperiode',
      feeding = 'Fütterung',
      noEquipment = 'Keine Angaben zur Ausstattung gespeichert.',
      livestockSummary = 'Aktueller Besatz',
      noLivestock = 'Kein Besatz gespeichert.',
      species = 'Art',
      category = 'Kategorie',
      quantity = 'Anzahl',
      unknown = 'Unbekannte Art',
      other = 'Sonstiges',
      maintenancePlan = '12-Monats-Wartungsplan',
      noMaintenanceTasks = 'Keine wiederkehrenden Wartungsaufgaben.',
      task = 'Aufgabe / Verbrauchsmaterial',
      frequency = 'Rhythmus',
      nextDue = 'Nächster Termin',
      yearOccurrences = 'Anzahl in 12 Mon.',
      days = 'Tage',
      weeks = 'Wo.',
      months = 'Monate',
      polish = false,
      german = true;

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
  final bool german;

  String _localize(String polish, String english, String german) => this.german
      ? german
      : this.polish
      ? polish
      : english;

  String get passport =>
      _localize('Paszport Zbiornika', 'Aquarium Passport', 'Aquarium-Pass');
  String get inventory => _localize(
    'Obsada i sprzęt',
    'Livestock and equipment',
    'Besatz und Technik',
  );
  String get history => _localize(
    'Historia i trendy',
    'History and trends',
    'Verlauf und Trends',
  );
  String get journal => _localize(
    'Dziennik · ostatnie wpisy',
    'Journal · recent entries',
    'Tagebuch · letzte Einträge',
  );
  String get event => _localize('Typ zdarzenia', 'Event type', 'Ereignistyp');
  String get description => _localize('Opis', 'Description', 'Beschreibung');
  String get trends => _localize(
    'Trendy parametrów wody',
    'Water parameter trends',
    'Trends der Wasserwerte',
  );
  String get footer => _localize(
    'Wygenerowano w aplikacji $brand',
    'Generated in $brand',
    'Mit der App $brand erstellt',
  );
  String get bubblesPerSecond => _localize('bąb./s', 'bubbles/s', 'Blasen/s');
  String omitted(int count) => _localize(
    'Pominięte pozycje: $count',
    'Omitted items: $count',
    'Ausgelassene Einträge: $count',
  );

  String localizedAquariumType(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized.contains('brackish') ||
        normalized.contains('slonaw') ||
        normalized.contains('słonaw')) {
      return _localize('Słonawowodne', 'Brackish', 'Brackwasser');
    }
    if (normalized.contains('marine') ||
        normalized.contains('salt') ||
        normalized.contains('morsk')) {
      return _localize('Morskie', 'Marine', 'Meerwasser');
    }
    if (normalized.contains('shrimp') || normalized.contains('krewet')) {
      return _localize('Krewetkarium', 'Shrimp tank', 'Garnelenaquarium');
    }
    if (normalized.contains('plant') || normalized.contains('roślin')) {
      return _localize(
        'Roślinne / holenderskie',
        'Planted / Dutch',
        'Pflanzenaquarium / Holland-Stil',
      );
    }
    if (normalized.contains('biotope') || normalized.contains('biotop')) {
      return _localize('Biotopowe', 'Biotope', 'Biotop');
    }
    if (normalized.isEmpty) return _localize('Inne', 'Other', 'Sonstiges');
    if (normalized.contains('freshwater') ||
        normalized.contains('fresh water') ||
        normalized.contains('tropikal') ||
        normalized.contains('słodkow') ||
        normalized.contains('slodkow')) {
      return _localize('Słodkowodne', 'Freshwater', 'Süßwasser');
    }
    return _localize('Inne', 'Other', 'Sonstiges');
  }
}
