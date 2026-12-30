import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import 'app_snackbar.dart';

/// Public legal documents required on the paywall and in account settings.
abstract final class LegalLinks {
  static final privacyPolicy = Uri.parse(
    'https://slawomirgrelich.github.io/akwarium1/',
  );

  /// Terms of use and EULA.
  static final termsOfUse = Uri.parse(
    'https://slawomirgrelich.github.io/akwarium1/#eula',
  );

  static final support = Uri.parse(
    'https://slawomirgrelich.github.io/akwarium1/#support',
  );

  @visibleForTesting
  static Future<bool> Function(Uri uri)? launcherOverride;

  static Future<void> open(BuildContext context, Uri uri) async {
    var opened = false;
    try {
      opened =
          await (launcherOverride ??
              (target) =>
                  launchUrl(target, mode: LaunchMode.externalApplication))(uri);
    } on Object catch (error) {
      debugPrint('Opening legal link failed: $error');
    }
    if (opened || !context.mounted) return;
    context.showAppSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.legalLinkOpenFailed),
      ),
    );
  }
}

/// Compact "Privacy Policy · Terms of Use (EULA)" link row.
class LegalLinksRow extends StatelessWidget {
  const LegalLinksRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      minimumSize: const Size(0, 36),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: const TextStyle(
        fontSize: 12,
        decoration: TextDecoration.underline,
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton(
          key: const Key('legalPrivacyPolicyLink'),
          style: style,
          onPressed: () => LegalLinks.open(context, LegalLinks.privacyPolicy),
          child: Text(l10n.legalPrivacyPolicy),
        ),
        const Text('·'),
        TextButton(
          key: const Key('legalTermsOfUseLink'),
          style: style,
          onPressed: () => LegalLinks.open(context, LegalLinks.termsOfUse),
          child: Text(l10n.legalTermsOfUse),
        ),
      ],
    );
  }
}
