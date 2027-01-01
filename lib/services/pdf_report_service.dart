import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../l10n/app_localizations_en.dart';
import '../l10n/app_localizations_de.dart';
import '../l10n/app_localizations_pl.dart';
import '../models/aquarium_firestore_model.dart';
import '../models/water_standards.dart';
import '../utils/recurrence_format.dart';
import '../utils/recurrence_interval.dart';
import '../utils/water_chart_format.dart';
import 'aquarium_journal_service.dart';

class PdfReportService {
  static final _navy = PdfColor.fromHex('#040b12');
  static final _cyan = PdfColor.fromHex('#06b6d4');
  static final _cyanDark = PdfColor.fromHex('#0e7490');
  static final _ink = PdfColor.fromHex('#0f172a');
  static final _muted = PdfColor.fromHex('#64748b');
  static final _onNavy = PdfColor.fromHex('#94a3b8');
  static final _border = PdfColor.fromHex('#e2e8f0');
  static final _soft = PdfColor.fromHex('#f8fafc');
  static final _good = PdfColor.fromHex('#16a34a');
  static final _warning = PdfColor.fromHex('#ea8a04');
  static final _critical = PdfColor.fromHex('#dc2626');
  static const _url = 'https://slawomirgrelich.github.io/akwarium1/';
  static const _margin = 32.0;
  static const _tiles = <String, WaterParameter>{
    'pH': WaterParameter.ph,
    'NO3': WaterParameter.no3,
    'NO2': WaterParameter.no2,
    'PO4': WaterParameter.po4,
    'KH': WaterParameter.kh,
    'GH': WaterParameter.gh,
    'Fe': WaterParameter.fe,
    'Temp.': WaterParameter.temp,
  };
  static const _maxStockRows = 12;
  static const _maxTaskRows = 5;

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
    final document = pw.Document(
      title: '${labels.passport} · ${aquarium.name}',
      theme: pw.ThemeData.withFont(
        base: pw.Font.ttf(
          await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
        ),
        bold: pw.Font.ttf(
          await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
        ),
      ),
    );
    final logoData = await rootBundle.load('assets/icon/pdf_logo.png');
    final logo = pw.MemoryImage(
      logoData.buffer.asUint8List(
        logoData.offsetInBytes,
        logoData.lengthInBytes,
      ),
    );

    final stock = aggregateLivestock(livestockEntries, labels);
    final equipment = _equipment(aquarium, labels);
    // The maintenance plan goes to whichever page has room for it.
    final planOnFirstPage = stock.length <= 6;
    final plan = maintenanceTasks.isEmpty
        ? const <pw.Widget>[]
        : _maintenancePlan(maintenanceTasks, data.generatedAt, labels);
    // Fewer journal rows keep page two at full size when it carries the plan
    // or more parameters than usual.
    final extraStatistics = data.parameterStats.length - 11;
    final journalRows =
        (plan.isEmpty || planOnFirstPage ? 14 : 7) -
        (extraStatistics > 0 ? extraStatistics : 0);

    final pages = <List<pw.Widget>>[
      [
        _header(aquarium, data, labels, logo),
        _sectionTitle(labels.waterSummary),
        _tileGrid(data, labels),
        _sectionTitle(labels.stock),
        ..._livestockTable(stock, labels),
        if (equipment != null) ...[pw.SizedBox(height: 10), equipment],
        if (planOnFirstPage) ...plan,
      ],
      [
        _compactHeader(aquarium, data, labels, logo),
        _sectionTitle(labels.activitySummary),
        _activityTiles(data, labels),
        _sectionTitle(labels.journal),
        ..._journalTable(data.journalEntries, journalRows, labels),
        _sectionTitle(labels.statistics),
        _statisticsTable(data, labels),
        if (!planOnFirstPage) ...plan,
      ],
    ];
    for (final (index, body) in pages.indexed) {
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(_margin),
          build: (_) => pw.Column(
            children: [
              pw.Expanded(
                // Shrinks unusually long content instead of adding a page.
                child: pw.FittedBox(
                  fit: pw.BoxFit.scaleDown,
                  alignment: pw.Alignment.topCenter,
                  child: pw.SizedBox(
                    width: PdfPageFormat.a4.width - 2 * _margin,
                    child: pw.Column(
                      mainAxisSize: pw.MainAxisSize.min,
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: body,
                    ),
                  ),
                ),
              ),
              _footer(labels, '${index + 1} / ${pages.length}'),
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
    pw.ImageProvider logo,
  ) {
    final weight = aquarium.capacityLiters * 1.25;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.all(18),
          decoration: pw.BoxDecoration(
            color: _navy,
            borderRadius: const pw.BorderRadius.vertical(
              top: pw.Radius.circular(12),
            ),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Image(logo, width: 56, height: 56),
                  pw.SizedBox(width: 14),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          '${labels.passport} · ${labels.brand}'.toUpperCase(),
                          style: pw.TextStyle(
                            color: _cyan,
                            fontSize: 8,
                            letterSpacing: 1,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          _brief(aquarium.name, 30),
                          maxLines: 1,
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          labels.localizedAquariumType(aquarium.type),
                          style: pw.TextStyle(color: _onNavy, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        labels.generated,
                        style: pw.TextStyle(color: _onNavy, fontSize: 8),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        _date(data.generatedAt),
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 16),
              pw.Row(
                children: [
                  _headerFact(
                    labels.netVolume,
                    '${_number(aquarium.capacityLiters, labels)} l',
                  ),
                  _headerFact(
                    labels.estimatedWeight,
                    '${_number(weight, labels)} kg',
                  ),
                  _headerFact(
                    labels.period,
                    '${_date(data.rangeStart)} – ${_date(data.rangeEnd)}',
                  ),
                ],
              ),
            ],
          ),
        ),
        pw.Container(height: 4, color: _cyan),
      ],
    );
  }

  pw.Widget _headerFact(String label, String value) => pw.Expanded(
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: pw.TextStyle(color: _onNavy, fontSize: 8)),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    ),
  );

  pw.Widget _compactHeader(
    AquariumModel aquarium,
    AquariumReportData data,
    PdfReportLabels labels,
    pw.ImageProvider logo,
  ) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: pw.BoxDecoration(
          color: _navy,
          borderRadius: const pw.BorderRadius.vertical(
            top: pw.Radius.circular(10),
          ),
        ),
        child: pw.Row(
          children: [
            pw.Image(logo, width: 28, height: 28),
            pw.SizedBox(width: 10),
            pw.Expanded(
              child: pw.Text(
                _brief(aquarium.name, 30),
                maxLines: 1,
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Text(
              '${labels.history} · ${_date(data.generatedAt)}',
              style: pw.TextStyle(color: _onNavy, fontSize: 9),
            ),
          ],
        ),
      ),
      pw.Container(height: 3, color: _cyan),
    ],
  );

  pw.Widget _footer(PdfReportLabels labels, String page) => pw.Container(
    margin: const pw.EdgeInsets.only(top: 8),
    padding: const pw.EdgeInsets.only(top: 8),
    decoration: pw.BoxDecoration(
      border: pw.Border(top: pw.BorderSide(color: _border)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        _mutedText(labels.footer),
        pw.UrlLink(
          destination: _url,
          child: pw.Text(
            _url,
            style: pw.TextStyle(fontSize: 8, color: _cyanDark),
          ),
        ),
        _mutedText(page),
      ],
    ),
  );

  pw.Widget _tileGrid(AquariumReportData data, PdfReportLabels labels) {
    final stats = {for (final stat in data.parameterStats) stat.label: stat};
    final keys = _tiles.keys.toList();
    return pw.Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) pw.SizedBox(height: 8),
          pw.Row(
            children: [
              for (var column = 0; column < 4; column++) ...[
                if (column > 0) pw.SizedBox(width: 8),
                pw.Expanded(
                  child: _tile(
                    keys[row * 4 + column],
                    stats[keys[row * 4 + column]],
                    labels,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  pw.Widget _tile(
    String key,
    ReportParameterStatistic? stat,
    PdfReportLabels labels,
  ) {
    final status = stat == null
        ? null
        : assessWaterValue(_tiles[key]!, stat.latest).status;
    final color = switch (status) {
      WaterStatus.good => _good,
      WaterStatus.warning => _warning,
      WaterStatus.critical => _critical,
      null => _onNavy,
    };
    final unit = _unit(key);
    return pw.Container(
      height: 90,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: _border),
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  key,
                  style: pw.TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Container(
                width: 8,
                height: 8,
                decoration: pw.BoxDecoration(
                  color: color,
                  shape: pw.BoxShape.circle,
                ),
              ),
            ],
          ),
          pw.Spacer(),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                stat == null ? '—' : _number(stat.latest, labels),
                style: pw.TextStyle(
                  color: _ink,
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              if (stat != null && unit.isNotEmpty)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(left: 3, bottom: 3),
                  child: _mutedText(unit),
                ),
            ],
          ),
          pw.Spacer(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                labels.statusLabel(status),
                style: pw.TextStyle(
                  color: status == null ? _muted : color,
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              if (stat != null)
                _mutedText(_date(stat.samples.last.$1).substring(0, 5)),
            ],
          ),
        ],
      ),
    );
  }

  List<pw.Widget> _livestockTable(
    List<ReportLivestockRow> stock,
    PdfReportLabels labels,
  ) {
    if (stock.isEmpty) return [_emptyCard(labels.noLivestock)];
    return [
      _table(
        headers: [labels.species, labels.category, labels.quantity],
        flex: const [5, 3, 2],
        rows: [
          for (final row in stock.take(_maxStockRows))
            [
              _brief(row.name, 50),
              row.category,
              row.portions ? '${row.count} ${labels.portions}' : '${row.count}',
            ],
        ],
      ),
      ..._omitted(stock.length - _maxStockRows, labels),
    ];
  }

  pw.Widget? _equipment(AquariumModel aquarium, PdfReportLabels labels) {
    final equipment = aquarium.equipment;
    final values = [
      if (equipment?.lightingModel?.trim().isNotEmpty == true)
        '${labels.lighting}: ${equipment!.lightingModel}',
      if (equipment?.lightingPowerWatts case final watts?)
        '${labels.power}: ${_number(watts, labels)} W',
      if (equipment?.lightingHoursPerDay case final hours?)
        '${labels.photoperiod}: ${_number(hours, labels)} h',
      if (equipment?.co2System?.trim().isNotEmpty == true)
        'CO2: ${equipment!.co2System}',
      if (equipment?.co2BubblesPerSecond case final rate?)
        'CO2: ${_number(rate, labels)} ${labels.bubblesPerSecond}',
      if (equipment?.feedingNotes?.trim().isNotEmpty == true)
        '${labels.feeding}: ${equipment!.feedingNotes}',
    ];
    if (values.isEmpty) return null;
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: _soft,
        border: pw.Border.all(color: _border),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            labels.equipment,
            style: pw.TextStyle(
              color: _ink,
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            _brief(values.join('  ·  '), 220),
            maxLines: 3,
            style: pw.TextStyle(color: _ink, fontSize: 9, lineSpacing: 2),
          ),
        ],
      ),
    );
  }

  List<pw.Widget> _maintenancePlan(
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
    final upcoming = [...tasks]
      ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
    return [
      _sectionTitle(labels.maintenancePlan),
      _table(
        headers: [
          labels.task,
          labels.frequency,
          labels.nextDue,
          labels.yearOccurrences,
        ],
        flex: const [5, 3, 3, 2],
        rows: [
          for (final task in upcoming.take(_maxTaskRows))
            [
              _brief(task.title, 40),
              formatRecurrenceInterval(
                l10n,
                task.repeatCount,
                task.intervalUnit,
              ),
              _date(task.nextDueDate),
              '${countMaintenanceOccurrences(task: task, from: start)}',
            ],
        ],
      ),
      ..._omitted(tasks.length - _maxTaskRows, labels),
    ];
  }

  pw.Widget _activityTiles(AquariumReportData data, PdfReportLabels labels) =>
      pw.Row(
        children: [
          for (final (index, (label, count)) in [
            (labels.waterChanges, data.waterChangesCount),
            (labels.fertilizing, data.fertilizingCount),
            (labels.otherActivities, data.otherActivitiesCount),
          ].indexed) ...[
            if (index > 0) pw.SizedBox(width: 8),
            pw.Expanded(
              child: pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _border),
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Row(
                  children: [
                    pw.Text(
                      '$count',
                      style: pw.TextStyle(
                        color: _cyanDark,
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Expanded(child: _mutedText(label)),
                  ],
                ),
              ),
            ),
          ],
        ],
      );

  List<pw.Widget> _journalTable(
    List<JournalEntryModel> entries,
    int limit,
    PdfReportLabels labels,
  ) {
    if (entries.isEmpty) return [_emptyCard(labels.noActivities)];
    return [
      _table(
        headers: [labels.date, labels.event, labels.description],
        flex: const [9, 17, 39],
        rows: [
          for (final entry in entries.take(limit))
            [
              _date(entry.timestamp),
              _brief(labels.entryType(entry.entryType), 30),
              _brief(reportJournalDescription(entry, labels), 68),
            ],
        ],
      ),
      ..._omitted(entries.length - limit, labels),
    ];
  }

  pw.Widget _statisticsTable(AquariumReportData data, PdfReportLabels labels) {
    if (data.parameterStats.isEmpty) {
      return _emptyCard(labels.noMeasurements);
    }
    return _table(
      headers: [labels.parameter, labels.latest, labels.average, labels.range],
      flex: const [4, 2, 2, 3],
      numericFrom: 1,
      rows: [
        for (final stat in data.parameterStats)
          [
            _unit(stat.label).isEmpty
                ? stat.label
                : '${stat.label} (${_unit(stat.label)})',
            _number(stat.latest, labels),
            _number(stat.average, labels),
            _number(stat.minimum, labels) == _number(stat.maximum, labels)
                ? _number(stat.minimum, labels)
                : '${_number(stat.minimum, labels)} – '
                      '${_number(stat.maximum, labels)}',
          ],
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
    'Temp.' => '°C',
    'GH' => '°dGH',
    'KH' => '°dKH',
    'TDS' => 'ppm',
    _ => 'mg/l',
  };

  pw.Widget _table({
    required List<String> headers,
    required List<List<String>> rows,
    required List<int> flex,
    int? numericFrom,
  }) {
    pw.Widget line(List<String> cells, {bool header = false}) => pw.Container(
      padding: pw.EdgeInsets.symmetric(
        horizontal: 10,
        vertical: header ? 5 : 4,
      ),
      decoration: header
          ? pw.BoxDecoration(
              color: _soft,
              borderRadius: const pw.BorderRadius.vertical(
                top: pw.Radius.circular(7),
              ),
            )
          : pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: _border)),
            ),
      child: pw.Row(
        children: [
          for (final (index, cell) in cells.indexed)
            pw.Expanded(
              flex: flex[index],
              child: pw.Padding(
                padding: const pw.EdgeInsets.only(right: 6),
                child: pw.Text(
                  cell,
                  maxLines: 1,
                  textAlign: numericFrom != null && index >= numericFrom
                      ? pw.TextAlign.right
                      : pw.TextAlign.left,
                  style: header
                      ? pw.TextStyle(
                          color: _muted,
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                        )
                      : pw.TextStyle(color: _ink, fontSize: 9),
                ),
              ),
            ),
        ],
      ),
    );

    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _border),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          line(headers, header: true),
          for (final row in rows) line(row),
        ],
      ),
    );
  }

  pw.Widget _sectionTitle(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 16, bottom: 8),
    child: pw.Row(
      children: [
        pw.Container(width: 3, height: 13, color: _cyan),
        pw.SizedBox(width: 7),
        pw.Text(
          text,
          style: pw.TextStyle(
            color: _ink,
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    ),
  );

  pw.Widget _emptyCard(String text) => pw.Container(
    padding: const pw.EdgeInsets.all(12),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _border),
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: _mutedText(text),
  );

  List<pw.Widget> _omitted(int count, PdfReportLabels labels) => [
    if (count > 0)
      pw.Padding(
        padding: const pw.EdgeInsets.only(top: 4),
        child: _mutedText(labels.omitted(count)),
      ),
  ];

  pw.Widget _mutedText(String text) =>
      pw.Text(text, style: pw.TextStyle(color: _muted, fontSize: 8));

  String _date(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  String _number(double value, PdfReportLabels labels) =>
      formatReportNumber(value, labels);
}

/// At most one decimal place (`7.325` → `7,3`, `230.0` → `230`). A small
/// non-zero reading is shown as `<0,1` so it never looks like zero.
String formatReportNumber(
  double value,
  PdfReportLabels labels, {
  int decimals = 1,
}) {
  var text = formatWaterNumber(value, decimals: decimals);
  if (text == '0' && value > 0) {
    text = '<${formatWaterNumber(0.1, decimals: decimals)}';
  }
  return labels.polish || labels.german ? text.replaceAll('.', ',') : text;
}

class ReportLivestockRow {
  const ReportLivestockRow({
    required this.name,
    required this.category,
    required this.count,
    required this.portions,
  });

  final String name;
  final String category;
  final int count;

  /// Live food and similar items counted in portions instead of pieces.
  final bool portions;
}

/// One row per species: repeated additions of the same name are summed.
List<ReportLivestockRow> aggregateLivestock(
  List<Map<String, dynamic>> entries,
  PdfReportLabels labels,
) {
  final rows = <(String, bool), ReportLivestockRow>{};
  for (final entry in entries) {
    if (entry.isEmpty) continue;
    var name = '${entry['namePl'] ?? entry['name'] ?? ''}'.trim();
    if (name.isEmpty) name = '${entry['nameLatin'] ?? ''}'.trim();
    if (name.isEmpty) name = labels.unknown;
    final portions = entry['quantityUnit'] == 'portions';
    final key = (name.toLowerCase().replaceAll(RegExp(r'\s+'), ' '), portions);
    final rawCount = entry['count'];
    final count = rawCount is num
        ? rawCount.toInt()
        : int.tryParse('${rawCount ?? ''}') ?? 1;
    final previous = rows[key];
    rows[key] = ReportLivestockRow(
      name: previous?.name ?? name,
      category:
          previous?.category ??
          labels.categoryLabel(
            '${entry['categoryLabel'] ?? entry['category'] ?? ''}',
          ),
      count: (previous?.count ?? 0) + count,
      portions: portions,
    );
  }
  return rows.values.toList()..sort((a, b) {
    final byCategory = a.category.compareTo(b.category);
    return byCategory != 0 ? byCategory : a.name.compareTo(b.name);
  });
}

/// Journal description without repeating the event type or the title.
String reportJournalDescription(
  JournalEntryModel entry,
  PdfReportLabels labels,
) {
  String clean(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');
  String key(String text) =>
      clean(text).toLowerCase().replaceAll(RegExp(r'[.!:]+$'), '');
  // Removes a leading copy of one of [names]. It must be a whole phrase, so
  // "Filtr zewnętrzny" is not cut down to "zewnętrzny".
  String strip(String text, Iterable<String> names, RegExp boundary) {
    var result = clean(text);
    for (final name in names.map(key)) {
      if (name.isEmpty || !result.toLowerCase().startsWith(name)) continue;
      final rest = result.substring(name.length);
      final separator = boundary.matchAsPrefix(rest);
      if (rest.isNotEmpty && separator == null) continue;
      result = rest.substring(separator?.end ?? 0);
    }
    return result;
  }

  final typeNames = [
    for (final language in const ['pl', 'en', 'de'])
      PdfReportLabels.forLanguage(language).entryType(entry.entryType),
  ];
  const punctuation = r'\s*[.,:;·|–—-]+\s*';
  final title = strip(entry.title, typeNames, RegExp(punctuation));
  var notes = strip(entry.notes, [
    ...typeNames,
    entry.title,
  ], RegExp('$punctuation|\\s+(?=\\p{Lu})', unicode: true));
  // Completed tasks store this Polish note regardless of the app language.
  if (key(notes) == 'zadanie wykonane') notes = labels.taskCompleted;

  final preparations = entry.effectivePreparations;
  final parts = [
    if (!preparations.any((item) => key(item.name) == key(title))) title,
    if (entry.percentageWaterChanged case final percent?)
      '${formatReportNumber(percent, labels)}%',
    for (final item in preparations)
      item.dose == null
          ? item.name
          : '${item.name} '
                '${formatReportNumber(item.dose!, labels, decimals: 2)} '
                '${item.unit}',
    notes,
  ];
  final seen = <String>{};
  final unique = [
    for (final part in parts)
      if (part.trim().isNotEmpty && seen.add(key(part))) clean(part),
  ];
  return unique.isEmpty ? '—' : unique.join(' · ');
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
  String get stock => _localize('Obsada', 'Livestock', 'Besatz');
  String get history => _localize(
    'Historia i statystyki',
    'History and statistics',
    'Verlauf und Statistik',
  );
  String get statistics => _localize(
    'Statystyki parametrów',
    'Parameter statistics',
    'Statistik der Wasserwerte',
  );
  String get period => _localize('Okres', 'Period', 'Zeitraum');
  String get portions => _localize('porcje', 'portions', 'Portionen');
  String get taskCompleted =>
      _localize('Zadanie wykonane', 'Task completed', 'Aufgabe erledigt');
  String get journal => _localize(
    'Dziennik · ostatnie wpisy',
    'Journal · recent entries',
    'Tagebuch · letzte Einträge',
  );
  String get event => _localize('Typ zdarzenia', 'Event type', 'Ereignistyp');
  String get description => _localize('Opis', 'Description', 'Beschreibung');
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

  String statusLabel(WaterStatus? status) => switch (status) {
    WaterStatus.good => 'OK',
    WaterStatus.warning => _localize('Uwaga', 'Attention', 'Achtung'),
    WaterStatus.critical => _localize('Krytyczny', 'Critical', 'Kritisch'),
    null => _localize('Brak danych', 'No data', 'Keine Daten'),
  };

  String entryType(JournalEntryType type) => switch (type) {
    JournalEntryType.waterChange => waterChangeEntry,
    JournalEntryType.filter => filterEntry,
    JournalEntryType.trimming => trimmingEntry,
    JournalEntryType.medication => medicationEntry,
    JournalEntryType.cleaning => cleaningEntry,
    JournalEntryType.fertilizing => fertilizing,
    JournalEntryType.biological => biologicalProducts,
    JournalEntryType.waterTreatment => waterTreatment,
    JournalEntryType.waterTest => waterTestEntry,
    JournalEntryType.ai => _localize('AI', 'AI', 'KI'),
  };

  /// Singular, localized livestock category for stored values such as
  /// `fish`, `plant`, `shrimp` or older Polish labels.
  String categoryLabel(String value) {
    final normalized = value.trim().toLowerCase();
    bool has(List<String> parts) => parts.any(normalized.contains);
    if (has(['shrimp', 'krewet', 'garnel'])) {
      return _localize('Krewetka', 'Shrimp', 'Garnele');
    }
    if (has(['snail', 'ślimak', 'slimak', 'schneck'])) {
      return _localize('Ślimak', 'Snail', 'Schnecke');
    }
    if (has(['crab', 'krab', 'krabbe'])) {
      return _localize('Krab', 'Crab', 'Krabbe');
    }
    if (has(['coral', 'koral'])) {
      return _localize('Koral', 'Coral', 'Koralle');
    }
    if (has(['plant', 'flora', 'roślin', 'roslin', 'pflanz'])) {
      return _localize('Roślina', 'Plant', 'Pflanze');
    }
    if (has(['invertebrate', 'bezkręg', 'bezkreg', 'wirbellos'])) {
      return _localize('Bezkręgowiec', 'Invertebrate', 'Wirbelloses Tier');
    }
    if (has(['fish', 'ryb', 'fisch'])) {
      return _localize('Ryba', 'Fish', 'Fisch');
    }
    if (has(['fauna'])) return 'Fauna';
    return other;
  }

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
