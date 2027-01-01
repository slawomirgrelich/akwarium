import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../utils/temporary_share_png_io.dart'
    if (dart.library.html) '../utils/temporary_share_png_web.dart'
    as temporary_share_png;

const _brand = 'Akwarysta';
const _cardBackground = Color(0xFF071924);
const _accent = Color(0xFF2DD4BF);
const _mutedText = Color(0xFF94A3B8);

class ShareSummaryRow {
  const ShareSummaryRow(this.label, this.value, {this.emphasized = false});

  final String label;
  final String value;
  final bool emphasized;
}

/// Content of a shareable result card. Contains only user-facing values —
/// never identifiers, tokens or raw error messages.
class ShareSummaryData {
  const ShareSummaryData({
    required this.title,
    required this.icon,
    this.subtitle,
    this.rows = const [],
    this.notesTitle,
    this.notes = const [],
    this.footer,
    this.imageBytes,
    this.fileStem = 'akwarysta-wynik',
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final List<ShareSummaryRow> rows;
  final String? notesTitle;
  final List<String> notes;
  final String? footer;
  final Uint8List? imageBytes;
  final String fileStem;

  List<ShareSummaryRow> get visibleRows => rows
      .where((row) => row.label.trim().isNotEmpty && row.value.trim().isNotEmpty)
      .toList(growable: false);

  List<String> get visibleNotes => notes
      .map((note) => note.trim())
      .where((note) => note.isNotEmpty)
      .toList(growable: false);

  String toPlainText() {
    final buffer = StringBuffer(title.trim());
    if (subtitle case final subtitle? when subtitle.trim().isNotEmpty) {
      buffer.write('\n${subtitle.trim()}');
    }
    final rows = visibleRows;
    if (rows.isNotEmpty) buffer.write('\n');
    for (final row in rows) {
      buffer.write('\n${row.label.trim()}: ${row.value.trim()}');
    }
    final notes = visibleNotes;
    if (notes.isNotEmpty) {
      buffer.write('\n');
      if (notesTitle case final title? when title.trim().isNotEmpty) {
        buffer.write('\n${title.trim()}');
      }
      for (final note in notes) {
        buffer.write('\n• $note');
      }
    }
    buffer.write('\n\n— $_brand');
    if (footer case final footer? when footer.trim().isNotEmpty) {
      buffer.write(' · ${footer.trim()}');
    }
    return buffer.toString();
  }

  String fileName(DateTime now) {
    final date =
        '${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
    final stem = fileStem.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '-');
    return '$stem-$date.png';
  }
}

/// Clean, full-bleed card rendered for export: no outer margins, borders or
/// shadows, so the PNG contains only the content.
class ShareSummaryCard extends StatelessWidget {
  const ShareSummaryCard({required this.data, this.width = 720, super.key});

  final ShareSummaryData data;
  final double width;

  @override
  Widget build(BuildContext context) {
    final rows = data.visibleRows;
    final notes = data.visibleNotes;
    final image = data.imageBytes;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Theme(
        data: AppTheme.dark,
        child: Material(
          color: _cardBackground,
          child: SizedBox(
            width: width,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0B2230), _cardBackground],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(40, 36, 40, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: _accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(data.icon, color: _accent, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (data.subtitle case final subtitle?
                                  when subtitle.trim().isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    subtitle,
                                    style: const TextStyle(
                                      color: Color(0xFFCBD5E1),
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (image != null) ...[
                      const SizedBox(height: 24),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: SizedBox(
                          height: 300,
                          child: Image.memory(
                            image,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ],
                    if (rows.isNotEmpty) const SizedBox(height: 24),
                    for (final row in rows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                row.label,
                                style: const TextStyle(
                                  color: _mutedText,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 3,
                              child: Text(
                                row.value,
                                style: TextStyle(
                                  color: row.emphasized
                                      ? const Color(0xFF67E8F9)
                                      : Colors.white,
                                  fontSize: row.emphasized ? 22 : 17,
                                  fontWeight: row.emphasized
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (notes.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      if (data.notesTitle case final title?
                          when title.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: Color(0xFF67E8F9),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      for (final note in notes)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 7, right: 10),
                                child: Icon(Icons.circle, size: 7, color: _accent),
                              ),
                              Expanded(
                                child: Text(
                                  note,
                                  style: const TextStyle(
                                    color: Color(0xFFE2E8F0),
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        const Icon(Icons.water_drop, color: _accent, size: 18),
                        const SizedBox(width: 6),
                        const Text(
                          _brand,
                          style: TextStyle(
                            color: _mutedText,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const Spacer(),
                        if (data.footer case final footer?)
                          Text(
                            footer,
                            style: const TextStyle(color: _mutedText, fontSize: 13),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Result of a share attempt.
enum ShareSummaryOutcome { image, textOnly }

typedef ShareSummaryHandler =
    Future<ShareSummaryOutcome> Function({
      required GlobalKey boundaryKey,
      required ShareSummaryData data,
      required String subject,
    });

/// Opens a full-screen preview of [data] with a share action.
Future<void> showShareSummaryPreview(
  BuildContext context,
  ShareSummaryData data, {
  ShareSummaryHandler? handler,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => ShareSummaryPreviewScreen(data: data, handler: handler),
    ),
  );
}

class ShareSummaryPreviewScreen extends StatefulWidget {
  const ShareSummaryPreviewScreen({
    required this.data,
    this.card,
    this.pixelRatio = 2,
    this.handler,
    super.key,
  });

  final ShareSummaryData data;

  /// Rendered instead of the default [ShareSummaryCard]; [data] then only
  /// provides the accompanying text and file name.
  final Widget? card;
  final double pixelRatio;
  final ShareSummaryHandler? handler;

  @override
  State<ShareSummaryPreviewScreen> createState() =>
      _ShareSummaryPreviewScreenState();
}

class _ShareSummaryPreviewScreenState extends State<ShareSummaryPreviewScreen> {
  final _boundaryKey = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    if (_sharing) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      final handler =
          widget.handler ??
          ({required boundaryKey, required data, required subject}) =>
              shareSummaryWithFallback(
                boundaryKey: boundaryKey,
                data: data,
                subject: subject,
                pixelRatio: widget.pixelRatio,
              );
      final outcome = await handler(
        boundaryKey: _boundaryKey,
        data: widget.data,
        subject: widget.data.title,
      );
      if (outcome == ShareSummaryOutcome.textOnly) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.shareSummaryTextOnly)),
        );
      }
    } on Object catch (error) {
      debugPrint('Share card failed: ${error.runtimeType}');
      messenger.showSnackBar(SnackBar(content: Text(l10n.shareSummaryFailed)));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actionLabel = widget.card == null
        ? l10n.shareSummaryAction
        : l10n.shareAsImageAction;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shareSummaryPreviewTitle),
        actions: [
          IconButton(
            key: const Key('shareSummaryShare'),
            tooltip: actionLabel,
            onPressed: _sharing ? null : _share,
            icon: _sharing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.ios_share),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: RepaintBoundary(
                key: _boundaryKey,
                child:
                    widget.card ??
                    ShareSummaryCard(
                      key: const Key('shareSummaryCard'),
                      data: widget.data,
                    ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          key: const Key('shareSummaryShareButton'),
          onPressed: _sharing ? null : _share,
          icon: const Icon(Icons.ios_share),
          label: Text(actionLabel),
        ),
      ),
    );
  }
}

/// Shares the card as PNG; when capturing or writing the image fails, falls
/// back to sharing the plain-text summary.
Future<ShareSummaryOutcome> shareSummaryWithFallback({
  required GlobalKey boundaryKey,
  required ShareSummaryData data,
  required String subject,
  double pixelRatio = 2,
}) async {
  final text = data.toPlainText();
  final origin = _shareOrigin(boundaryKey);
  Uint8List? bytes;
  try {
    bytes = await captureShareSummaryPng(boundaryKey, pixelRatio: pixelRatio);
  } on Object catch (error) {
    debugPrint('Share card capture failed: ${error.runtimeType}');
  }
  if (bytes != null) {
    final temporary = await temporary_share_png.writeTemporarySharePng(
      bytes,
      data.fileName(DateTime.now()),
    );
    try {
      await SharePlus.instance.share(
        ShareParams(
          subject: subject,
          text: text,
          files: [temporary.file],
          sharePositionOrigin: origin,
        ),
      );
      return ShareSummaryOutcome.image;
    } finally {
      try {
        await temporary.cleanup();
      } on Object catch (error) {
        debugPrint('Could not delete temporary share PNG: ${error.runtimeType}');
      }
    }
  }
  await SharePlus.instance.share(
    ShareParams(subject: subject, text: text, sharePositionOrigin: origin),
  );
  return ShareSummaryOutcome.textOnly;
}

/// iPad anchors the share sheet to this rect, which must lie on screen.
Rect? _shareOrigin(GlobalKey key) {
  final context = key.currentContext;
  final box = context?.findRenderObject();
  if (context == null || box is! RenderBox || !box.hasSize) return null;
  final view = View.of(context);
  final visible = Rect.fromPoints(
    box.localToGlobal(Offset.zero),
    box.localToGlobal(box.size.bottomRight(Offset.zero)),
  ).intersect(Offset.zero & view.physicalSize / view.devicePixelRatio);
  return visible.isEmpty ? null : visible;
}

Future<Uint8List> captureShareSummaryPng(
  GlobalKey boundaryKey, {
  double pixelRatio = 2,
}) async {
  final boundary =
      boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null || !boundary.attached) {
    throw StateError('Share card boundary is unavailable.');
  }
  // The preview has already been painted when the user taps "share".
  final image = await boundary.toImage(pixelRatio: pixelRatio);
  try {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) throw StateError('Could not encode share card.');
    return byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );
  } finally {
    image.dispose();
  }
}
