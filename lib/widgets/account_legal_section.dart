import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../utils/app_snackbar.dart';
import '../utils/legal_links.dart';

/// Privacy policy, terms of use and self-service account deletion
/// (App Store Guideline 5.1.1(v)) shown in the profile settings.
class AccountLegalSection extends StatefulWidget {
  const AccountLegalSection({super.key, this.deleteAccount});

  /// Test seam; defaults to [AuthService.deleteAccount].
  final Future<void> Function()? deleteAccount;

  @override
  State<AccountLegalSection> createState() => _AccountLegalSectionState();
}

class _AccountLegalSectionState extends State<AccountLegalSection> {
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tile(
          key: const Key('profilePrivacyPolicyTile'),
          icon: Icons.privacy_tip_outlined,
          title: l10n.legalPrivacyPolicy,
          subtitle: l10n.legalPrivacyPolicySubtitle,
          onTap: () => LegalLinks.open(context, LegalLinks.privacyPolicy),
          trailing: const Icon(Icons.open_in_new, size: 18),
        ),
        const SizedBox(height: 10),
        _tile(
          key: const Key('profileTermsOfUseTile'),
          icon: Icons.description_outlined,
          title: l10n.legalTermsOfUse,
          subtitle: l10n.legalTermsOfUseSubtitle,
          onTap: () => LegalLinks.open(context, LegalLinks.termsOfUse),
          trailing: const Icon(Icons.open_in_new, size: 18),
        ),
        const SizedBox(height: 10),
        _tile(
          key: const Key('profileSupportFaqTile'),
          icon: Icons.support_agent_outlined,
          title: l10n.supportFaq,
          subtitle: l10n.supportFaqSubtitle,
          onTap: () => LegalLinks.open(context, LegalLinks.support),
          trailing: const Icon(Icons.open_in_new, size: 18),
        ),
        const SizedBox(height: 10),
        _tile(
          key: const Key('profileDeleteAccountTile'),
          icon: Icons.delete_forever_outlined,
          iconColor: theme.colorScheme.error,
          title: l10n.deleteAccountTitle,
          subtitle: _deleting
              ? l10n.deleteAccountInProgress
              : l10n.deleteAccountSubtitle,
          onTap: _deleting ? null : _confirmAndDelete,
          trailing: _deleting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _tile({
    required Key key,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
    required Widget trailing,
    Color? iconColor,
  }) {
    return Card(
      key: key,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: iconColor ?? Colors.teal.shade700),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: trailing,
      ),
    );
  }

  Future<void> _confirmAndDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          key: const Key('deleteAccountDialog'),
          icon: Icon(
            Icons.warning_amber_rounded,
            color: theme.colorScheme.error,
            size: 36,
          ),
          title: Text(l10n.deleteAccountConfirmTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.deleteAccountConfirmBody),
                const SizedBox(height: 12),
                Text(
                  l10n.deleteAccountSubscriptionNote,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('deleteAccountConfirmButton'),
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.deleteAccountConfirmAction),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      await (widget.deleteAccount ?? AuthService().deleteAccount)();
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.deleteAccountSuccess)),
      );
      await Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/login', (_) => false);
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      if (error.code == 'canceled') return;
      context.showAppSnackBar(SnackBar(content: Text(l10n.deleteAccountFailed)));
    } on Object catch (error) {
      debugPrint('Account deletion failed: $error');
      if (!mounted) return;
      setState(() => _deleting = false);
      context.showAppSnackBar(SnackBar(content: Text(l10n.deleteAccountFailed)));
    }
  }
}
