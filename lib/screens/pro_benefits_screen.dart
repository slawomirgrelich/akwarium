import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/paywall_telemetry_models.dart';
import '../services/paywall_telemetry.dart';
import '../services/review_prompt_service.dart';
import '../services/pro_access_service.dart';
import '../services/pro_store_gateway.dart';
import '../widgets/global_promo_banner.dart';
import '../widgets/plan_comparison_table.dart';
import '../widgets/pro_paywall_dialog.dart';
import '../widgets/recommended_products_section.dart';

/// Free vs PRO overview with purchase and restore entry points. Works fully
/// offline: the comparison is static and store errors are handled by the
/// paywall with safe fallbacks.
class ProBenefitsScreen extends StatefulWidget {
  const ProBenefitsScreen({
    this.source = PaywallSource.profileBanner,
    this.store,
    super.key,
  });

  final PaywallSource source;
  final ProStoreGateway? store;

  @override
  State<ProBenefitsScreen> createState() => _ProBenefitsScreenState();
}

class _ProBenefitsScreenState extends State<ProBenefitsScreen> {
  @override
  void initState() {
    super.initState();
    PaywallTelemetry.instance.recordView(widget.source);
    ReviewPromptService.instance.markPaywallShown();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final pro = context.watch<ProAccessService>();
    final isPro = pro.isProUser;
    // A global promotion unlocks PRO without a purchase; buying stays possible.
    final promoOnly = pro.isGlobalPromoActive && !pro.hasPaidPro;
    final muted = theme.colorScheme.onSurfaceVariant;
    final canRestore = widget.store != null || isProStorePlatformSupported();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.proBenefitsTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                key: Key(
                  isPro ? 'proBenefitsStatusPro' : 'proBenefitsStatusFree',
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        isPro
                            ? Icons.verified
                            : Icons.workspace_premium_outlined,
                        color: isPro ? theme.colorScheme.primary : muted,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              promoOnly
                                  ? l10n.promoActiveTitle
                                  : isPro
                                  ? l10n.proActiveTitle
                                  : l10n.proFreeStatusTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              promoOnly
                                  ? l10n.promoActiveDescription(
                                      formatPromoDate(
                                        context,
                                        pro.globalPromo.endDate!,
                                      ),
                                    )
                                  : isPro
                                  ? l10n.proActiveDescription
                                  : l10n.proFreeStatusDescription,
                              style: TextStyle(color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.planCompareTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const PlanComparisonTable(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _Note(
                icon: Icons.lock_open_outlined,
                text: l10n.proDataNeverBlocked,
              ),
              _Note(icon: Icons.block, text: l10n.proNoAdsNote),
              ProPartnerCouponsSection(
                onUnlockPro: () => _openPaywall(context),
              ),
              const SizedBox(height: 16),
              if (!pro.hasPaidPro)
                FilledButton.icon(
                  key: const Key('proBenefitsChoosePlan'),
                  onPressed: () => _openPaywall(context),
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(l10n.proChoosePlan),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('proBenefitsRestore'),
                onPressed: canRestore
                    ? () => _openPaywall(context, restore: true)
                    : null,
                icon: const Icon(Icons.restore),
                label: Text(l10n.proRestorePurchases),
              ),
              if (!canRestore) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.proRestoreUnavailableHint,
                  key: const Key('proBenefitsRestoreUnavailable'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPaywall(BuildContext context, {bool restore = false}) {
    // The view was already counted when this screen opened.
    return ProPaywallDialog.show(
      context,
      source: widget.source,
      trackView: false,
      restoreOnOpen: restore,
      store: widget.store,
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
