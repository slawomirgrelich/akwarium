import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/aquarium_firestore_model.dart';
import '../theme/app_theme.dart';
import '../utils/water_chart_format.dart';
import 'share_summary_card.dart';

const _background = Color(0xFF040B12);
const _tile = Color(0xFF0B1924);
const _accent = Color(0xFF06B6D4);
const _mutedText = Color(0xFF94A3B8);
const _bodyText = Color(0xFFE2E8F0);
const _okColor = Color(0xFF34D399);
const _attentionColor = Color(0xFFFBBF24);
const _brand = 'Akwarysta PRO';
const _maxRecommendations = 3;

/// Content of a social media card. Only user-facing values belong here.
sealed class ShareCardData {
  const ShareCardData();

  /// Text shared next to the image, and alone when the image cannot be made.
  ShareSummaryData toSummary(AppLocalizations l10n);
}

class ShareCardParameter {
  const ShareCardParameter(this.label, this.value, [this.unit = '']);

  final String label;
  final String value;
  final String unit;
}

class TankShareCardData extends ShareCardData {
  const TankShareCardData({
    required this.tankName,
    required this.volumeLiters,
    this.parameters = const [],
    this.measuredAt,
  });

  /// Takes the newest measurement that has at least one of the card values.
  factory TankShareCardData.fromMeasurements({
    required String tankName,
    required double volumeLiters,
    required List<WaterParametersModel> measurements,
  }) {
    final newestFirst = [...measurements]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    for (final measurement in newestFirst) {
      final parameters = _cardParameters(measurement);
      if (parameters.isEmpty) continue;
      return TankShareCardData(
        tankName: tankName,
        volumeLiters: volumeLiters,
        parameters: parameters,
        measuredAt: measurement.timestamp,
      );
    }
    return TankShareCardData(tankName: tankName, volumeLiters: volumeLiters);
  }

  static List<ShareCardParameter> _cardParameters(WaterParametersModel m) => [
    for (final (label, value, unit, decimals) in [
      ('pH', m.ph, '', 2),
      ('NO3', m.no3, 'mg/l', 2),
      ('NO2', m.no2, 'mg/l', 3),
      ('PO4', m.po4, 'mg/l', 3),
      ('KH', m.kh, 'dKH', 2),
      ('GH', m.gh, 'dGH', 2),
      ('Fe', m.fe, 'mg/l', 3),
      ('Temp', m.temp, '°C', 2),
    ])
      if (value != null && value.isFinite)
        ShareCardParameter(
          label,
          formatWaterNumber(value, decimals: decimals),
          unit,
        ),
  ];

  final String tankName;
  final double volumeLiters;
  final List<ShareCardParameter> parameters;
  final DateTime? measuredAt;

  String? get volumeText => volumeLiters > 0
      ? '${formatWaterNumber(volumeLiters, decimals: 1)} l'
      : null;

  String? measuredText(AppLocalizations l10n) => switch (measuredAt) {
    final date? => l10n.shareCardMeasuredAt(
      DateFormat.yMMMd(l10n.localeName).format(date.toLocal()),
    ),
    null => null,
  };

  @override
  ShareSummaryData toSummary(AppLocalizations l10n) => ShareSummaryData(
    title: tankName,
    subtitle: [?volumeText, ?measuredText(l10n)].join(' · '),
    icon: Icons.water,
    rows: [
      for (final parameter in parameters)
        ShareSummaryRow(
          parameter.label,
          '${parameter.value} ${parameter.unit}'.trim(),
        ),
    ],
    fileStem: 'akwarysta-zbiornik',
  );
}

enum ShareCardStatus { ok, attention }

class DiagnosisShareCardData extends ShareCardData {
  const DiagnosisShareCardData({
    required this.subject,
    this.detail = '',
    this.status,
    this.recommendations = const [],
    this.tankName,
    this.imageBytes,
  });

  /// Recognized object or problem.
  final String subject;
  final String detail;

  /// Null when nothing was assessed (species identification only).
  final ShareCardStatus? status;
  final List<String> recommendations;
  final String? tankName;
  final Uint8List? imageBytes;

  List<String> get keyRecommendations => recommendations
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .take(_maxRecommendations)
      .toList(growable: false);

  static String statusLabel(AppLocalizations l10n, ShareCardStatus status) =>
      switch (status) {
        ShareCardStatus.ok => l10n.shareCardStatusOk,
        ShareCardStatus.attention => l10n.shareCardStatusAttention,
      };

  @override
  ShareSummaryData toSummary(AppLocalizations l10n) => ShareSummaryData(
    title: subject,
    subtitle: detail,
    icon: Icons.auto_awesome,
    rows: [
      if (status case final status?)
        ShareSummaryRow(l10n.shareCardStatusLabel, statusLabel(l10n, status)),
    ],
    notesTitle: l10n.shareCardRecommendationsTitle,
    notes: keyRecommendations,
    fileStem: 'akwarysta-diagnoza',
  );
}

/// Opens a preview of the card with a share action. The PNG is rendered at
/// three times the card width. Free for every user.
Future<void> showShareCardPreview(
  BuildContext context,
  ShareCardData card, {
  ShareSummaryData? summary,
  ShareSummaryHandler? handler,
}) {
  final l10n = AppLocalizations.of(context)!;
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => ShareSummaryPreviewScreen(
        data: summary ?? card.toSummary(l10n),
        card: ShareCardWidget(data: card),
        pixelRatio: 3,
        handler: handler,
      ),
    ),
  );
}

class ShareCardWidget extends StatelessWidget {
  const ShareCardWidget({required this.data, super.key});

  static const width = 360.0;

  final ShareCardData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Theme(
        data: AppTheme.dark,
        child: Material(
          color: _background,
          child: SizedBox(
            width: width,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...switch (data) {
                    final TankShareCardData tank => _tank(l10n, tank),
                    final DiagnosisShareCardData diagnosis => _diagnosis(
                      l10n,
                      diagnosis,
                    ),
                  },
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: data is DiagnosisShareCardData
                            ? Text(
                                l10n.shareCardAiDisclaimer,
                                style: const TextStyle(
                                  color: _mutedText,
                                  fontSize: 9,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.water_drop, color: _accent, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        _brand,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _tank(AppLocalizations l10n, TankShareCardData tank) => [
    _Header(
      icon: Icons.water,
      kicker: l10n.shareCardTankKicker,
      title: tank.tankName,
      subtitle: tank.volumeText,
    ),
    const SizedBox(height: 18),
    _SectionTitle(l10n.shareCardParametersTitle),
    if (tank.parameters.isEmpty)
      _Tile(
        child: Text(
          l10n.shareCardNoParameters,
          style: const TextStyle(color: _mutedText, fontSize: 13),
        ),
      )
    else
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final parameter in tank.parameters)
            // Four tiles per row.
            SizedBox(width: 74, child: _ParameterTile(parameter)),
        ],
      ),
    if (tank.measuredText(l10n) case final measured?) ...[
      const SizedBox(height: 10),
      Text(measured, style: const TextStyle(color: _mutedText, fontSize: 11)),
    ],
  ];

  List<Widget> _diagnosis(
    AppLocalizations l10n,
    DiagnosisShareCardData diagnosis,
  ) {
    final recommendations = diagnosis.keyRecommendations;
    return [
      _Header(
        icon: Icons.auto_awesome,
        kicker: l10n.shareCardDiagnosisKicker,
        title: diagnosis.subject,
        subtitle: diagnosis.tankName,
      ),
      if (diagnosis.imageBytes case final image?) ...[
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 180,
            child: Image.memory(
              image,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ],
      if (diagnosis.status case final status?) ...[
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: _StatusPill(
            status: status,
            label: DiagnosisShareCardData.statusLabel(l10n, status),
          ),
        ),
      ],
      if (diagnosis.detail.trim().isNotEmpty) ...[
        const SizedBox(height: 10),
        Text(
          diagnosis.detail.trim(),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: _bodyText, fontSize: 13, height: 1.35),
        ),
      ],
      if (recommendations.isNotEmpty) ...[
        const SizedBox(height: 16),
        _SectionTitle(l10n.shareCardRecommendationsTitle),
        for (final (index, text) in recommendations.indexed)
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
            child: _Tile(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: _accent,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _bodyText,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.icon,
    required this.kicker,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String kicker;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: _accent.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: _accent, size: 24),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              kicker.toUpperCase(),
              style: const TextStyle(
                color: _accent,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            if (subtitle case final subtitle? when subtitle.trim().isNotEmpty)
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _mutedText, fontSize: 13),
              ),
          ],
        ),
      ),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        color: _mutedText,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: _tile,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _accent.withValues(alpha: 0.18)),
    ),
    child: child,
  );
}

class _ParameterTile extends StatelessWidget {
  const _ParameterTile(this.parameter);

  final ShareCardParameter parameter;

  @override
  Widget build(BuildContext context) {
    // Temperature reads as one value: `25 °C`.
    final isTemperature = parameter.unit == '°C';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
        color: _tile,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accent.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          Text(
            parameter.label,
            style: const TextStyle(
              color: _accent,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 24,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                isTemperature
                    ? '${parameter.value} ${parameter.unit}'
                    : parameter.value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Text(
            isTemperature ? '' : parameter.unit,
            style: const TextStyle(color: _mutedText, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status, required this.label});

  final ShareCardStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      ShareCardStatus.ok => (_okColor, Icons.check_circle),
      ShareCardStatus.attention => (_attentionColor, Icons.warning_rounded),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
