import 'dart:async';
import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_localizations.dart';
import '../models/aquarium_firestore_model.dart';
import '../services/firestore_service.dart';
import '../services/experience_mode_controller.dart';
import '../theme/app_theme.dart';
import '../utils/localized_labels.dart';
import '../utils/measurement_date_time.dart';
import '../utils/water_measurement_range.dart';
import '../utils/temporary_share_png_io.dart'
    if (dart.library.html) '../utils/temporary_share_png_web.dart'
    as temporary_share_png;
import '../widgets/experience_mode_banner.dart';
import '../widgets/measurement_date_time_field.dart';
import '../widgets/report_range_selector.dart';
import '../models/water_parameter_config.dart';

typedef WaterChartShareHandler = Future<void> Function({
  required GlobalKey boundaryKey,
  required String fileName,
  required String subject,
  required String text,
});

const double waterChartExportPixelRatio = 3.0;

enum _ChartParameter {
  ph,
  no3,
  no2,
  po4,
  co2,
  nh3Nh4,
  tds,
  chlorine,
  temp,
  gh,
  kh,
  fe,
  k,
  mg,
}

bool _chartParameterEnabled(
  Set<TrackedWaterParameter>? enabled,
  _ChartParameter parameter,
) {
  if (enabled == null) return true;
  return enabled.contains(switch (parameter) {
    _ChartParameter.ph => TrackedWaterParameter.ph,
    _ChartParameter.no3 => TrackedWaterParameter.no3,
    _ChartParameter.no2 => TrackedWaterParameter.no2,
    _ChartParameter.po4 => TrackedWaterParameter.po4,
    _ChartParameter.co2 => TrackedWaterParameter.co2,
    _ChartParameter.nh3Nh4 => TrackedWaterParameter.nh3Nh4,
    _ChartParameter.tds => TrackedWaterParameter.tds,
    _ChartParameter.chlorine => TrackedWaterParameter.chlorine,
    _ChartParameter.temp => TrackedWaterParameter.temperature,
    _ChartParameter.gh => TrackedWaterParameter.gh,
    _ChartParameter.kh => TrackedWaterParameter.kh,
    _ChartParameter.fe => TrackedWaterParameter.fe,
    _ChartParameter.k => TrackedWaterParameter.k,
    _ChartParameter.mg => TrackedWaterParameter.mg,
  });
}

class WaterParametersChartScreen extends StatefulWidget {
  const WaterParametersChartScreen({
    required this.aquarium,
    this.service,
    this.shareHandler,
    super.key,
  });

  final AquariumModel aquarium;
  final FirestoreService? service;
  final WaterChartShareHandler? shareHandler;

  @override
  State<WaterParametersChartScreen> createState() =>
      _WaterParametersChartScreenState();
}

class _WaterParametersChartScreenState
    extends State<WaterParametersChartScreen> {
  late final FirestoreService _service;
  late final Stream<List<WaterParametersModel>> _parametersStream;
  final GlobalKey _exportBoundaryKey = GlobalKey();
  List<WaterParametersModel> _latestMeasurements =
      const <WaterParametersModel>[];
  _ChartParameter _selected = _ChartParameter.ph;
  WaterMeasurementRange _range = WaterMeasurementRange.days30;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? FirestoreService();
    _parametersStream = _service.getWaterParameters(widget.aquarium.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chartTrendsTitle),
        actions: [
          IconButton(
            key: const Key('shareWaterChartButton'),
            tooltip: l10n.chartShareAction,
            onPressed: _isSharing ? null : () => _shareChart(context),
            icon: _isSharing
                ? const SizedBox(
                    key: Key('shareWaterChartLoading'),
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.ios_share_outlined),
          ),
          IconButton(
            tooltip: l10n.chartAddMeasurement,
            onPressed: () => _openMeasurementForm(context),
            icon: const Icon(Icons.add_chart_outlined),
          ),
        ],
      ),
      body: StreamBuilder<List<WaterParametersModel>>(
        stream: _parametersStream,
        builder: (context, snapshot) {
          final streamMeasurements =
              snapshot.data ?? const <WaterParametersModel>[];
          _latestMeasurements = streamMeasurements;
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError && !snapshot.hasData) {
            return _ErrorView(message: _errorMessage(snapshot.error));
          }
          final measurements = streamMeasurements;
          _latestMeasurements = measurements;
          if (measurements.isEmpty) {
            return _EmptyMeasurementsView(
              onAdd: () => _openMeasurementForm(context),
            );
          }

          final available = _ChartParameter.values
              .where(
                (parameter) => _chartParameterEnabled(
                  widget.aquarium.waterParameterConfig?.enabled,
                  parameter,
                ),
              )
              .toList(growable: false);
          final effectiveSelected = available.contains(_selected)
              ? _selected
              : available.firstOrNull ?? _ChartParameter.ph;
          if (available.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.waterTestsDisabledHint,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final exportMeasurements = _visibleChartMeasurements(
            measurements,
            effectiveSelected,
            _range,
          );
          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              _ChartContent(
                aquarium: widget.aquarium,
                measurements: measurements,
                selected: effectiveSelected,
                range: _range,
                onParameterChanged: (parameter) =>
                    setState(() => _selected = parameter),
                onRangeChanged: (range) => setState(() => _range = range),
                onAddMeasurement: () => _openMeasurementForm(context),
              ),
              if (_isSharing && exportMeasurements.isNotEmpty)
                Positioned(
                  left: 0,
                  top: 0,
                  child: ExcludeSemantics(
                    child: IgnorePointer(
                      child: RepaintBoundary(
                        key: _exportBoundaryKey,
                        child: _WaterChartExportCard(
                          key: const Key('waterChartExportCard'),
                          aquarium: widget.aquarium,
                          parameter: effectiveSelected,
                          range: _range,
                          measurements: exportMeasurements,
                        ),
                      ),
                    ),
                  ),
                ),
              if (_isSharing)
                Positioned.fill(
                  key: const Key('waterChartExportOverlay'),
                  child: ColoredBox(
                    color: const Color(0xFF04131C),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 14),
                          Text(
                            l10n.chartSharePreparing,
                            style: const TextStyle(
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openMeasurementForm(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            FirestoreWaterParametersFormScreen(aquarium: widget.aquarium),
      ),
    );
  }

  Future<void> _shareChart(BuildContext context) async {
    if (_isSharing) return;
    final l10n = AppLocalizations.of(context)!;
    final selected = _effectiveChartParameter();
    final visibleMeasurements = _visibleChartMeasurements(
      _latestMeasurements,
      selected,
      _range,
    );
    if (visibleMeasurements.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.chartShareNoData)));
      return;
    }

    setState(() => _isSharing = true);
    try {
      await _waitForExportBoundary();
      final handler = widget.shareHandler ?? _captureAndShareWaterChart;
      await handler(
        boundaryKey: _exportBoundaryKey,
        fileName: _chartExportFileName(selected),
        subject: l10n.chartShareSubject,
        text:
            '${_labelFor(selected)} · '
            '${l10n.reportRangeDays(waterMeasurementRangeDays(_range))}',
      );
    } on Object catch (error, stackTrace) {
      debugPrint('Water chart export failed: $error\n$stackTrace');
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.chartShareFailed)));
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  Future<void> _waitForNextPaint() {
    final frame = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!frame.isCompleted) frame.complete();
    });
    WidgetsBinding.instance.scheduleFrame();
    return frame.future;
  }

  Future<void> _waitForExportBoundary() async {
    for (var frame = 0; frame < 8; frame++) {
      await _waitForNextPaint();
      final boundary =
          _exportBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary != null && boundary.attached && !boundary.debugNeedsPaint) {
        return;
      }
    }
    throw StateError('Water chart export boundary did not finish painting.');
  }

  _ChartParameter _effectiveChartParameter() {
    final available = _ChartParameter.values.where(
      (parameter) => _chartParameterEnabled(
        widget.aquarium.waterParameterConfig?.enabled,
        parameter,
      ),
    );
    return available.contains(_selected)
        ? _selected
        : available.firstOrNull ?? _ChartParameter.ph;
  }

  String _chartExportFileName(_ChartParameter parameter) {
    final now = DateTime.now();
    final date =
        '${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
    return 'akwarysta-pro-${parameter.name}-$date.png';
  }

  String _errorMessage(Object? error) {
    if (error is FirestoreServiceException) return error.message;
    return AppLocalizations.of(context)!.chartLoadError;
  }
}

Future<void> _captureAndShareWaterChart({
  required GlobalKey boundaryKey,
  required String fileName,
  required String subject,
  required String text,
}) async {
  final boundary =
      boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null || !boundary.attached) {
    throw StateError('Water chart export boundary is unavailable.');
  }

  final image = await boundary.toImage(
    pixelRatio: waterChartExportPixelRatio,
  );
  try {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Could not encode the water chart as PNG.');
    }
    final bytes = byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );
    final temporary = await temporary_share_png.writeTemporarySharePng(
      bytes,
      fileName,
    );
    try {
      await SharePlus.instance.share(
        ShareParams(subject: subject, text: text, files: [temporary.file]),
      );
    } finally {
      try {
        await temporary.cleanup();
      } on Object catch (error, stackTrace) {
        debugPrint('Could not delete temporary water chart PNG: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  } finally {
    image.dispose();
  }
}

class _ChartContent extends StatelessWidget {
  const _ChartContent({
    required this.aquarium,
    required this.measurements,
    required this.selected,
    required this.range,
    required this.onParameterChanged,
    required this.onAddMeasurement,
    required this.onRangeChanged,
  });

  final AquariumModel aquarium;
  final List<WaterParametersModel> measurements;
  final _ChartParameter selected;
  final WaterMeasurementRange range;
  final ValueChanged<_ChartParameter> onParameterChanged;
  final ValueChanged<WaterMeasurementRange> onRangeChanged;
  final VoidCallback onAddMeasurement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final parameterMeasurements = measurements
        .where((measurement) => _valueFor(measurement, selected) != null)
        .toList();
    final visibleMeasurements = filterWaterMeasurementsByRange(
      parameterMeasurements,
      range,
    );
    final hasParameterData = visibleMeasurements.isNotEmpty;
    final standard = _standardFor(selected, aquarium.type);
    final latestFirst = [...visibleMeasurements]
      ..sort((first, second) => second.timestamp.compareTo(first.timestamp));
    final chronological = [...latestFirst]
      ..sort((first, second) => first.timestamp.compareTo(second.timestamp));
    final chronologicalValues = chronological
        .map((measurement) => _valueFor(measurement, selected))
        .whereType<double>()
        .toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AquariumHeading(aquarium: aquarium),
                const SizedBox(height: 16),
                if (hasParameterData)
                  _QuickStatsCard(
                    parameter: selected,
                    latest: latestFirst.first,
                    previous: latestFirst.length > 1 ? latestFirst[1] : null,
                    standard: standard,
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      parameterMeasurements.isEmpty
                          ? l10n.chartNoParameterData(_labelFor(selected))
                          : l10n.chartNoParameterDataInRange(
                              _labelFor(selected),
                            ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                const SizedBox(height: 20),
                ReportRangeSelector(
                  selectedDays: waterMeasurementRangeDays(range),
                  onSelected: (days) => onRangeChanged(
                    WaterMeasurementRange.values.singleWhere(
                      (item) => waterMeasurementRangeDays(item) == days,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.chartChooseParameter,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _ChartParameter.values
                      .where(
                        (parameter) => _chartParameterEnabled(
                          aquarium.waterParameterConfig?.enabled,
                          parameter,
                        ),
                      )
                      .map((parameter) {
                        return ChoiceChip(
                          label: Text(_labelFor(parameter)),
                          selected: selected == parameter,
                          onSelected: (_) => onParameterChanged(parameter),
                        );
                      })
                      .toList(),
                ),
                const SizedBox(height: 16),
                if (hasParameterData)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 18, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.chartChangeOverTime(_labelFor(selected)),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _chartRangeDescription(l10n, selected, standard),
                            style: TextStyle(
                              color: standard.hasUniversalRange
                                  ? Colors.teal.shade700
                                  : Colors.blueGrey.shade600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 280,
                            child: _LineChart(
                              chartKey: const Key('visibleWaterChart'),
                              measurements: chronological,
                              values: chronologicalValues,
                              standard: standard,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: onAddMeasurement,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.chartAddAnotherMeasurement),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WaterChartExportCard extends StatelessWidget {
  const _WaterChartExportCard({
    required this.aquarium,
    required this.parameter,
    required this.range,
    required this.measurements,
    super.key,
  });

  final AquariumModel aquarium;
  final _ChartParameter parameter;
  final WaterMeasurementRange range;
  final List<WaterParametersModel> measurements;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chronological = [...measurements]
      ..sort((first, second) => first.timestamp.compareTo(second.timestamp));
    final values = chronological
        .map((measurement) => _valueFor(measurement, parameter))
        .whereType<double>()
        .toList(growable: false);
    final standard = _standardFor(parameter, aquarium.type);
    final latest = chronological.last;
    final latestValue = values.last;
    final minimum = values.reduce(
      (first, second) => first < second ? first : second,
    );
    final maximum = values.reduce(
      (first, second) => first > second ? first : second,
    );
    final rangeDays = waterMeasurementRangeDays(range);
    final dateRange =
        '${_exportDate(chronological.first.timestamp)} — '
        '${_exportDate(latest.timestamp)}';

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Theme(
        data: AppTheme.dark,
        child: Material(
          color: const Color(0xFF04131C),
          child: SizedBox(
            width: 960,
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0B2230), Color(0xFF071924)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: const Color(0xFF22D3EE).withValues(alpha: 0.28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.24),
                      blurRadius: 32,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(40, 36, 40, 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: const Color(0xFF14B8A6)
                                  .withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.water_drop_outlined,
                              color: Color(0xFF22D3EE),
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  aquarium.name.trim().isEmpty
                                      ? l10n.netVolumeShort(
                                          aquarium.capacityLiters.round(),
                                        )
                                      : aquarium.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${l10n.netVolumeShort(aquarium.capacityLiters.round())} '
                                  '· ${aquariumTypeLabel(l10n, aquarium.type)}',
                                  style: const TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 17,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Text(
                        _labelFor(parameter),
                        style: const TextStyle(
                          color: Color(0xFF67E8F9),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${l10n.reportRangeDays(rangeDays)} · $dateRange',
                        style: const TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _chartRangeDescription(l10n, parameter, standard),
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Container(
                        height: 390,
                        padding: const EdgeInsets.fromLTRB(12, 22, 24, 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF061722),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: _LineChart(
                          chartKey: const Key('exportWaterChart'),
                          measurements: chronological,
                          values: values,
                          standard: standard,
                          interactive: false,
                          duration: Duration.zero,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: _ExportSummaryTile(
                              label: l10n.chartShareMinimum,
                              value:
                                  '${_formatNumber(minimum)} ${standard.unit}',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ExportSummaryTile(
                              label: l10n.chartShareMaximum,
                              value:
                                  '${_formatNumber(maximum)} ${standard.unit}',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ExportSummaryTile(
                              label: l10n.chartShareLatest,
                              value:
                                  '${_formatNumber(latestValue)} ${standard.unit}',
                              detail: _exportDateTime(latest.timestamp),
                              accent: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.water_drop,
                              color: Color(0xFF2DD4BF),
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Akwarysta PRO',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExportSummaryTile extends StatelessWidget {
  const _ExportSummaryTile({
    required this.label,
    required this.value,
    this.detail,
    this.accent = false,
  });

  final String label;
  final String value;
  final String? detail;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: accent
            ? const Color(0xFF14B8A6).withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accent
              ? const Color(0xFF2DD4BF).withValues(alpha: 0.38)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            value.trim(),
            style: TextStyle(
              color: accent ? const Color(0xFF67E8F9) : Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (detail != null) ...[
            const SizedBox(height: 3),
            Text(
              detail!,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}

class _LineChart extends StatelessWidget {
  const _LineChart({
    required this.measurements,
    required this.values,
    required this.standard,
    this.interactive = true,
    this.duration = const Duration(milliseconds: 150),
    this.chartKey,
  });

  final List<WaterParametersModel> measurements;
  final List<double> values;
  final _ChartStandard standard;
  final bool interactive;
  final Duration duration;
  final Key? chartKey;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold(standard.max, (max, value) {
      return value > max ? value : max;
    });
    final minValue = values.fold(standard.min, (min, value) {
      return value < min ? value : min;
    });
    final minY = (minValue < standard.chartMin ? minValue : standard.chartMin);
    final maxY = (maxValue > standard.chartMax ? maxValue : standard.chartMax);
    final paddedMin = minY == maxY ? minY - 1 : minY;
    final paddedMax = minY == maxY ? maxY + 1 : maxY;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (values.length - 1).toDouble().clamp(1, double.infinity),
        minY: paddedMin,
        maxY: paddedMax,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: Colors.grey.withValues(alpha: 0.16),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: interactive
            ? LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (spots) => spots.map((spot) {
                    final measurement = measurements[spot.x.round()];
                    return LineTooltipItem(
                      '${_fullDate(measurement.timestamp)}\n${_formatNumber(spot.y)} ${standard.unit}',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
              )
            : const LineTouchData(enabled: false),
        rangeAnnotations: RangeAnnotations(
          horizontalRangeAnnotations: [
            if (standard.hasUniversalRange && standard.max > standard.min)
              HorizontalRangeAnnotation(
                y1: standard.min,
                y2: standard.max,
                color: Colors.teal.withValues(alpha: 0.10),
              ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              getTitlesWidget: (value, meta) => Text(
                value.toStringAsFixed(value.abs() < 10 ? 1 : 0),
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: values.length > 6
                  ? (values.length / 4).ceilToDouble()
                  : 1,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= measurements.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Text(
                    _shortDate(measurements[index].timestamp),
                    style: const TextStyle(fontSize: 10),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: values.indexed
                .map((entry) => FlSpot(entry.$1.toDouble(), entry.$2))
                .toList(),
            isCurved: values.length > 2,
            color: const Color(0xFF10B981),
            barWidth: 3,
            dotData: FlDotData(
              show: values.length <= 24,
              getDotPainter: (spot, _, _, index) => FlDotCirclePainter(
                radius: 4,
                color: _pointColor(spot.y, standard),
                strokeWidth: 1.5,
                strokeColor: Theme.of(context).colorScheme.surface,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF10B981).withValues(alpha: 0.08),
            ),
          ),
        ],
      ),
      key: chartKey,
      duration: duration,
    );
  }
}

class _QuickStatsCard extends StatelessWidget {
  const _QuickStatsCard({
    required this.parameter,
    required this.latest,
    required this.previous,
    required this.standard,
  });

  final _ChartParameter parameter;
  final WaterParametersModel latest;
  final WaterParametersModel? previous;
  final _ChartStandard standard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final latestValue = _valueFor(latest, parameter)!;
    final previousValue = previous == null
        ? null
        : _valueFor(previous!, parameter);
    final difference = previousValue == null
        ? null
        : latestValue - previousValue;
    final isStable = difference == null || difference.abs() < 0.05;
    final isUp = difference != null && difference > 0;
    final trendColor = isStable
        ? Colors.blueGrey.shade600
        : isUp
        ? Colors.orange.shade800
        : Colors.teal.shade700;
    final trendIcon = isStable
        ? Icons.trending_flat
        : isUp
        ? Icons.trending_up
        : Icons.trending_down;
    final trendLabel = previous == null
        ? l10n.chartNoPreviousMeasurement
        : isStable
        ? l10n.chartStableTrend
        : isUp
        ? l10n.chartRisingTrend
        : l10n.chartFallingTrend;
    final inRange =
        !standard.hasUniversalRange ||
        (latestValue >= standard.min && latestValue <= standard.max);
    final status = !standard.hasUniversalRange
        ? l10n.waterAssessmentReferenceOnly
        : parameter == _ChartParameter.no2 && latestValue > 0
        ? l10n.waterAssessmentNitriteDetected
        : parameter == _ChartParameter.nh3Nh4 && latestValue > 0
        ? l10n.waterAssessmentAmmoniaDetected
        : latestValue < standard.min
        ? l10n.chartBelowRange
        : latestValue > standard.max
        ? l10n.chartAboveRange
        : l10n.chartWithinRange;
    final statusColor = !standard.hasUniversalRange
        ? Colors.blueGrey.shade600
        : inRange
        ? const Color(0xFF10B981)
        : const Color(0xFFF59E0B);

    return Card(
      color: !standard.hasUniversalRange
          ? Theme.of(context).cardColor
          : inRange
          ? Colors.white
          : Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.insights_outlined, color: Colors.teal),
                const SizedBox(width: 8),
                Text(
                  l10n.chartLastMeasurement(_labelFor(parameter)),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Icon(
                  !standard.hasUniversalRange
                      ? Icons.info_outline
                      : inRange
                      ? Icons.check_circle_outline
                      : Icons.warning_amber,
                  color: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatNumber(latestValue),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF123D39),
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(standard.unit),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Icon(trendIcon, color: trendColor),
                    Text(
                      trendLabel,
                      style: TextStyle(color: trendColor, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              standard.hasUniversalRange &&
                      !(parameter == _ChartParameter.no2 && latestValue > 0) &&
                      !(parameter == _ChartParameter.nh3Nh4 && latestValue > 0)
                  ? l10n.chartStatus(status)
                  : status,
              style: TextStyle(color: statusColor, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              _fullDate(latest.timestamp),
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _AquariumHeading extends StatelessWidget {
  const _AquariumHeading({required this.aquarium});

  final AquariumModel aquarium;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          aquarium.name,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF123D39),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${_formatNumber(aquarium.capacityLiters)} l · ${aquariumTypeLabel(l10n, aquarium.type)}',
          style: TextStyle(color: Colors.grey.shade700),
        ),
      ],
    );
  }
}

class _EmptyMeasurementsView extends StatelessWidget {
  const _EmptyMeasurementsView({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.show_chart, size: 56, color: Colors.teal.shade300),
            const SizedBox(height: 16),
            Text(
              l10n.chartEmptyTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.chartEmptyDescription,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_chart_outlined),
              label: Text(l10n.chartAddFirstMeasurement),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 44,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class FirestoreWaterParametersFormScreen extends StatefulWidget {
  const FirestoreWaterParametersFormScreen({
    required this.aquarium,
    this.service,
    this.initialMeasurementAt,
    this.now,
    super.key,
  });

  final AquariumModel aquarium;
  final FirestoreService? service;
  final DateTime? initialMeasurementAt;
  final DateTime Function()? now;

  @override
  State<FirestoreWaterParametersFormScreen> createState() =>
      _FirestoreWaterParametersFormScreenState();
}

class _FirestoreWaterParametersFormScreenState
    extends State<FirestoreWaterParametersFormScreen> {
  static const _beginnerParameterKeys = {
    'pH',
    'NO3',
    'NO2',
    'PO4',
    'CO2',
    'NH3/NH4',
    'TDS',
    'Temperatura',
  };

  final _formKey = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{
    'pH': TextEditingController(),
    'KH': TextEditingController(),
    'GH': TextEditingController(),
    'NO3': TextEditingController(),
    'NO2': TextEditingController(),
    'PO4': TextEditingController(),
    'CO2': TextEditingController(),
    'NH3/NH4': TextEditingController(),
    'TDS': TextEditingController(),
    'Chlor': TextEditingController(),
    'Fe': TextEditingController(),
    'K': TextEditingController(),
    'Mg': TextEditingController(),
    'Temperatura': TextEditingController(),
    'Notatka': TextEditingController(),
  };
  late final FirestoreService _service;
  late DateTime _measurementAt;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? FirestoreService();
    _measurementAt =
        widget.initialMeasurementAt ?? widget.now?.call() ?? DateTime.now();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBeginner = context.watch<ExperienceModeController>().isBeginner;
    final enabled =
        widget.aquarium.waterParameterConfig?.enabled ??
        TrackedWaterParameter.values.toSet();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.chartNewMeasurement)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  32 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                children: [
                  Text(
                    widget.aquarium.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF123D39),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.waterTestInfo),
                  if (isBeginner) ...[
                    const SizedBox(height: 4),
                    Text(l10n.beginnerWaterMeasurementsHint),
                    const SizedBox(height: 12),
                    const ExperienceModeBanner(compact: true),
                  ],
                  const SizedBox(height: 20),
                  MeasurementDateTimeField(
                    key: const Key('measurementDateTimeField'),
                    value: _measurementAt,
                    onChanged: (value) =>
                        setState(() => _measurementAt = value),
                    now: widget.now,
                    enabled: !_isSaving,
                  ),
                  const SizedBox(height: 18),
                  if (_error != null) ...[
                    Text(_error!, style: TextStyle(color: Colors.red.shade700)),
                    const SizedBox(height: 12),
                  ],
                  if (enabled.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF112938),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(l10n.waterTestsDisabledHint),
                    )
                  else
                    ..._controllers.entries
                        .where(
                          (entry) =>
                              entry.key != 'Notatka' &&
                              _isEnabledFormKey(entry.key, enabled) &&
                              (!isBeginner ||
                                  _beginnerParameterKeys.contains(entry.key)),
                        )
                        .map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TextFormField(
                              controller: entry.value,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: entry.key == 'Temperatura'
                                    ? l10n.temperature
                                    : entry.key == 'CO2'
                                    ? l10n.co2Label
                                    : entry.key == 'NH3/NH4'
                                    ? l10n.ammoniaParameterLabel
                                    : entry.key == 'Chlor'
                                    ? l10n.chlorineParameterLabel
                                    : entry.key,
                                suffixText:
                                    entry.key == 'CO2' ||
                                        entry.key == 'NH3/NH4' ||
                                        entry.key == 'NO2'
                                    ? 'mg/L'
                                    : entry.key == 'TDS'
                                    ? 'ppm'
                                    : entry.key == 'Chlor'
                                    ? 'mg/L'
                                    : null,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return null;
                                }
                                final parsed = double.tryParse(
                                  value.trim().replaceAll(',', '.'),
                                );
                                return parsed == null ||
                                        !parsed.isFinite ||
                                        parsed < 0
                                    ? l10n.chartInvalidNumber
                                    : null;
                              },
                            ),
                          ),
                        ),
                  if (enabled.isNotEmpty)
                    TextField(
                      controller: _controllers['Notatka'],
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: l10n.chartOptionalNote,
                      ),
                    ),
                  const SizedBox(height: 20),
                  if (enabled.isNotEmpty)
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: _isSaving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        _isSaving ? l10n.chartSaving : l10n.saveMeasurement,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final dateTimeError = measurementDateTimeValidationMessage(
      l10n,
      validateMeasurementDateTime(
        _measurementAt,
        now: widget.now?.call() ?? DateTime.now(),
      ),
    );
    if (dateTimeError != null) {
      setState(() => _error = dateTimeError);
      return;
    }
    if (_controllers.entries
        .where((entry) => entry.key != 'Notatka')
        .every((entry) => entry.value.text.trim().isEmpty)) {
      setState(() {
        _error = l10n.waterAtLeastOneParameter;
      });
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      await _service.addWaterParameters(
        WaterParametersModel(
          id: '',
          aquariumId: widget.aquarium.id,
          timestamp: _measurementAt,
          ph: _optionalNumber('pH'),
          kh: _optionalNumber('KH'),
          gh: _optionalNumber('GH'),
          no3: _optionalNumber('NO3'),
          no2: _optionalNumber('NO2'),
          po4: _optionalNumber('PO4'),
          co2: _optionalNumber('CO2'),
          nh3Nh4: _optionalNumber('NH3/NH4'),
          tds: _optionalNumber('TDS'),
          chlorine: _optionalNumber('Chlor'),
          fe: _optionalNumber('Fe'),
          k: _optionalNumber('K'),
          mg: _optionalNumber('Mg'),
          temp: _optionalNumber('Temperatura'),
          notes: _controllers['Notatka']!.text.trim(),
        ),
      );
      if (mounted) Navigator.pop(context);
    } on FirestoreServiceException catch (error) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = AppLocalizations.of(context)!.chartSaveError(error.message);
        });
      }
    }
  }

  double? _optionalNumber(String key) {
    final value = _controllers[key]!.text.trim().replaceAll(',', '.');
    return value.isEmpty ? null : double.parse(value);
  }

  bool _isEnabledFormKey(String key, Set<TrackedWaterParameter> enabled) {
    return TrackedWaterParameter.values.any(
      (parameter) => parameter.formKey == key && enabled.contains(parameter),
    );
  }
}

class _ChartStandard {
  const _ChartStandard({
    required this.min,
    required this.max,
    required this.chartMin,
    required this.chartMax,
    this.unit = '',
    this.hasUniversalRange = true,
  });

  final double min;
  final double max;
  final double chartMin;
  final double chartMax;
  final String unit;
  final bool hasUniversalRange;
}

_ChartStandard _standardFor(_ChartParameter parameter, String aquariumType) {
  final type = aquariumType.toLowerCase();
  final marine =
      type.contains('morsk') ||
      type.contains('marine') ||
      type.contains('salt');
  final shrimp = type.contains('krewet') || type.contains('shrimp');

  switch (parameter) {
    case _ChartParameter.ph:
      return marine
          ? const _ChartStandard(min: 7.8, max: 8.4, chartMin: 7, chartMax: 9)
          : shrimp
          ? const _ChartStandard(min: 6, max: 7.2, chartMin: 5, chartMax: 8.5)
          : const _ChartStandard(min: 6.5, max: 7.5, chartMin: 5, chartMax: 9);
    case _ChartParameter.no3:
      return marine
          ? const _ChartStandard(
              min: 2,
              max: 15,
              chartMin: 0,
              chartMax: 40,
              unit: 'mg/l',
            )
          : const _ChartStandard(
              min: 10,
              max: 25,
              chartMin: 0,
              chartMax: 60,
              unit: 'mg/l',
            );
    case _ChartParameter.no2:
      return marine
          ? const _ChartStandard(
              min: 0,
              max: 0,
              chartMin: 0,
              chartMax: 1,
              unit: 'mg/l',
            )
          : const _ChartStandard(
              min: 0,
              max: 0,
              chartMin: 0,
              chartMax: 1,
              unit: 'mg/l',
            );
    case _ChartParameter.po4:
      return marine
          ? const _ChartStandard(
              min: 0.02,
              max: 0.2,
              chartMin: 0,
              chartMax: 1,
              unit: 'mg/l',
            )
          : const _ChartStandard(
              min: 0.5,
              max: 1.5,
              chartMin: 0,
              chartMax: 3,
              unit: 'mg/l',
            );
    case _ChartParameter.co2:
      return const _ChartStandard(
        min: 15,
        max: 30,
        chartMin: 0,
        chartMax: 50,
        unit: 'mg/L',
      );
    case _ChartParameter.nh3Nh4:
      return const _ChartStandard(
        min: 0,
        max: 0,
        chartMin: 0,
        chartMax: 0.5,
        unit: 'mg/L',
      );
    case _ChartParameter.tds:
      return const _ChartStandard(
        min: 0,
        max: 0,
        chartMin: 0,
        chartMax: 100,
        unit: 'ppm',
        hasUniversalRange: false,
      );
    case _ChartParameter.chlorine:
      return const _ChartStandard(
        min: 0,
        max: 0,
        chartMin: 0,
        chartMax: 1,
        unit: 'mg/L',
      );
    case _ChartParameter.temp:
      return marine
          ? const _ChartStandard(
              min: 24,
              max: 27,
              chartMin: 20,
              chartMax: 30,
              unit: '°C',
            )
          : const _ChartStandard(
              min: 22,
              max: 28,
              chartMin: 18,
              chartMax: 32,
              unit: '°C',
            );
    case _ChartParameter.gh:
      return shrimp
          ? const _ChartStandard(
              min: 4,
              max: 10,
              chartMin: 0,
              chartMax: 18,
              unit: 'dGH',
            )
          : const _ChartStandard(
              min: 5,
              max: 12,
              chartMin: 0,
              chartMax: 18,
              unit: 'dGH',
            );
    case _ChartParameter.kh:
      return marine
          ? const _ChartStandard(
              min: 7,
              max: 12,
              chartMin: 0,
              chartMax: 16,
              unit: 'dKH',
            )
          : const _ChartStandard(
              min: 3,
              max: 8,
              chartMin: 0,
              chartMax: 12,
              unit: 'dKH',
            );
    case _ChartParameter.fe:
      return const _ChartStandard(
        min: 0.05,
        max: 0.2,
        chartMin: 0,
        chartMax: 0.5,
        unit: 'mg/l',
      );
    case _ChartParameter.k:
      return const _ChartStandard(
        min: 5,
        max: 15,
        chartMin: 0,
        chartMax: 25,
        unit: 'mg/l',
      );
    case _ChartParameter.mg:
      return const _ChartStandard(
        min: 5,
        max: 20,
        chartMin: 0,
        chartMax: 30,
        unit: 'mg/l',
      );
  }
}

Color _pointColor(double value, _ChartStandard standard) {
  if (!standard.hasUniversalRange) return const Color(0xFF0F766E);
  if (value >= standard.min && value <= standard.max) {
    return const Color(0xFF10B981);
  }
  return const Color(0xFFF59E0B);
}

double? _valueFor(WaterParametersModel measurement, _ChartParameter parameter) {
  switch (parameter) {
    case _ChartParameter.ph:
      return measurement.ph;
    case _ChartParameter.no3:
      return measurement.no3;
    case _ChartParameter.no2:
      return measurement.no2;
    case _ChartParameter.po4:
      return measurement.po4;
    case _ChartParameter.co2:
      return measurement.co2;
    case _ChartParameter.nh3Nh4:
      return measurement.nh3Nh4;
    case _ChartParameter.tds:
      return measurement.tds;
    case _ChartParameter.chlorine:
      return measurement.chlorine;
    case _ChartParameter.temp:
      return measurement.temp;
    case _ChartParameter.gh:
      return measurement.gh;
    case _ChartParameter.kh:
      return measurement.kh;
    case _ChartParameter.fe:
      return measurement.fe;
    case _ChartParameter.k:
      return measurement.k;
    case _ChartParameter.mg:
      return measurement.mg;
  }
}

List<WaterParametersModel> _visibleChartMeasurements(
  List<WaterParametersModel> measurements,
  _ChartParameter parameter,
  WaterMeasurementRange range,
) {
  final parameterMeasurements = measurements
      .where((measurement) => _valueFor(measurement, parameter) != null)
      .toList();
  final visible = filterWaterMeasurementsByRange(parameterMeasurements, range);
  visible.sort((first, second) => first.timestamp.compareTo(second.timestamp));
  return visible;
}

String _chartRangeDescription(
  AppLocalizations l10n,
  _ChartParameter parameter,
  _ChartStandard standard,
) => switch (parameter) {
  _ChartParameter.no2 => l10n.nitriteNonDetectableTarget,
  _ChartParameter.nh3Nh4 => l10n.ammoniaNonDetectableTarget,
  _ChartParameter.tds => l10n.tdsNoUniversalTarget,
  _ChartParameter.chlorine => l10n.chlorineNonDetectableTarget,
  _ => l10n.chartOptimalRange(
    _formatNumber(standard.min),
    _formatNumber(standard.max),
    standard.unit,
  ),
};

String _labelFor(_ChartParameter parameter) {
  switch (parameter) {
    case _ChartParameter.ph:
      return 'pH';
    case _ChartParameter.no3:
      return 'NO3';
    case _ChartParameter.no2:
      return 'NO2';
    case _ChartParameter.po4:
      return 'PO4';
    case _ChartParameter.co2:
      return 'CO2';
    case _ChartParameter.nh3Nh4:
      return 'NH4 (NH3/NH4)';
    case _ChartParameter.tds:
      return 'TDS';
    case _ChartParameter.chlorine:
      return 'Chlor';
    case _ChartParameter.temp:
      return 'Temp.';
    case _ChartParameter.gh:
      return 'GH';
    case _ChartParameter.kh:
      return 'KH';
    case _ChartParameter.fe:
      return 'Fe';
    case _ChartParameter.k:
      return 'K';
    case _ChartParameter.mg:
      return 'Mg';
  }
}

String _formatNumber(double value) {
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
}

String _shortDate(DateTime date) => '${date.day}.${date.month}';

String _exportDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}

String _exportDateTime(DateTime date) =>
    '${_exportDate(date)}, '
    '${date.hour.toString().padLeft(2, '0')}:'
    '${date.minute.toString().padLeft(2, '0')}';

String _fullDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$day.$month.${date.year}, $hour:$minute';
}
