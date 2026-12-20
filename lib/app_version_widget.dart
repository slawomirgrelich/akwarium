import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'l10n/app_localizations.dart';

/// User-facing version label (name + version only). The build number is kept
/// for support/diagnostics in the technical details sheet opened on tap.
class AppVersionWidget extends StatefulWidget {
  const AppVersionWidget({super.key, this.packageInfo});

  @visibleForTesting
  final Future<PackageInfo>? packageInfo;

  static const appName = 'Akwarysta PRO';

  static String publicLabel(PackageInfo? info) {
    final version = info?.version.trim() ?? '';
    return version.isEmpty ? appName : '$appName v$version';
  }

  @override
  State<AppVersionWidget> createState() => _AppVersionWidgetState();
}

class _AppVersionWidgetState extends State<AppVersionWidget> {
  late final Future<PackageInfo> _packageInfo;

  @override
  void initState() {
    super.initState();
    _packageInfo = widget.packageInfo ?? PackageInfo.fromPlatform();
  }

  Future<void> _showDetails(PackageInfo info) {
    final l10n = AppLocalizations.of(context)!;
    final build = info.buildNumber.trim();
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          key: const Key('appVersionDetailsSheet'),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appVersionDetailsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _DetailRow(label: l10n.appVersionLabel, value: info.version),
              _DetailRow(
                label: l10n.appBuildNumberLabel,
                value: build.isEmpty ? '—' : build,
              ),
              if (info.packageName.isNotEmpty)
                _DetailRow(
                  label: l10n.appPackageNameLabel,
                  value: info.packageName,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<PackageInfo>(
      future: _packageInfo,
      builder: (context, snapshot) {
        final info = snapshot.data;
        final label = Text(
          AppVersionWidget.publicLabel(info),
          key: const Key('appVersionLabel'),
          style: TextStyle(
            color: Colors.grey.shade700.withValues(alpha: 0.72),
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        );
        if (info == null) return Center(child: label);
        return Center(
          child: Tooltip(
            message: l10n.appVersionDetailsHint,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _showDetails(info),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: label,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          SelectableText(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
