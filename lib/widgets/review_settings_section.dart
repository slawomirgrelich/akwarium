import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/review_prompt_service.dart';
import '../utils/app_snackbar.dart';

/// Profile entries: a user-initiated "rate the app" action (store page) and
/// the "don't ask again" switch for automatic review prompts.
class ReviewSettingsSection extends StatefulWidget {
  const ReviewSettingsSection({super.key, this.service});

  final ReviewPromptService? service;

  @override
  State<ReviewSettingsSection> createState() => _ReviewSettingsSectionState();
}

class _ReviewSettingsSectionState extends State<ReviewSettingsSection> {
  ReviewPromptService get _service =>
      widget.service ?? ReviewPromptService.instance;

  bool? _promptsEnabled;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    _service.loadState().then((state) {
      if (mounted) setState(() => _promptsEnabled = !state.optedOut);
    });
  }

  Future<void> _openStore() async {
    if (_opening) return;
    setState(() => _opening = true);
    final opened = await _service.openStoreForRating();
    if (!mounted) return;
    setState(() => _opening = false);
    if (!opened) {
      context.showAppSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.reviewStoreOpenFailed),
        ),
      );
    }
  }

  Future<void> _toggle(bool enabled) async {
    setState(() => _promptsEnabled = enabled);
    await _service.setOptedOut(!enabled);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: ListTile(
            key: const Key('reviewRateAppTile'),
            leading: Icon(Icons.star_outline, color: theme.colorScheme.primary),
            title: Text(l10n.reviewRateAppTitle),
            subtitle: Text(l10n.reviewRateAppSubtitle),
            trailing: _opening
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.open_in_new, size: 18),
            onTap: _opening ? null : _openStore,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: SwitchListTile(
            key: const Key('reviewPromptsSwitch'),
            secondary: Icon(
              Icons.rate_review_outlined,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n.reviewPromptsToggleTitle),
            subtitle: Text(l10n.reviewPromptsToggleSubtitle),
            value: _promptsEnabled ?? true,
            onChanged: _promptsEnabled == null ? null : _toggle,
          ),
        ),
      ],
    );
  }
}
