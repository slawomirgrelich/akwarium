import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../models/partner_offer.dart';
import '../models/paywall_telemetry_models.dart';
import '../services/partner_offers_service.dart';
import '../services/pro_access_service.dart';
import '../utils/app_snackbar.dart';
import 'pro_paywall_dialog.dart';

typedef PartnerUrlLauncher = Future<bool> Function(Uri uri);

/// Partner links always leave the app (no in-app browser).
Future<bool> launchPartnerUrlExternally(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

bool _isProUser(BuildContext context) =>
    context.watch<ProAccessService?>()?.isProUser ?? false;

PaywallSource _paywallSourceFor(PartnerOfferSource source) => switch (source) {
  PartnerOfferSource.aiScanner => PaywallSource.aiScanner,
  _ => PaywallSource.other,
};

/// Click handling shared by recommendations and the PRO coupons section:
/// analytics, clipboard and opening the link in an external browser.
class _PartnerOfferClickHandler {
  const _PartnerOfferClickHandler({
    required this.source,
    required this.requestedTags,
    required this.launcher,
  });

  final PartnerOfferSource source;
  final List<String> requestedTags;
  final PartnerUrlLauncher launcher;

  void _log(PartnerOffer offer, bool isPro) {
    unawaited(
      PartnerOfferAnalytics.logClick(
        offer: offer,
        tag: PartnerOffersService.primaryTag(offer, requestedTags),
        source: source,
        isPro: isPro,
      ),
    );
  }

  Future<void> open(
    BuildContext context,
    PartnerOffer offer, {
    required bool isPro,
  }) async {
    _log(offer, isPro);
    await _launch(context, offer);
  }

  Future<void> copyCodeAndOpen(BuildContext context, PartnerOffer offer) async {
    final code = offer.proCouponCode;
    if (code == null) return open(context, offer, isPro: true);
    _log(offer, true);
    final l10n = AppLocalizations.of(context)!;
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    context.showAppSnackBar(
      SnackBar(content: Text(l10n.partnerOfferCodeCopied(code))),
    );
    await _launch(context, offer);
  }

  Future<void> _launch(BuildContext context, PartnerOffer offer) async {
    final l10n = AppLocalizations.of(context)!;
    final uri = isValidPartnerOfferUrl(offer.url)
        ? Uri.parse(offer.url.trim())
        : null;
    var opened = false;
    if (uri != null) {
      try {
        opened = await launcher(uri);
      } on Object {
        opened = false;
      }
    }
    if (!opened && context.mounted) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.partnerOfferLinkFailed)),
      );
    }
  }
}

/// Up to 2 partner offers matching AI [tags]. Renders nothing when there are
/// no tags or no active offers for the user's language, so screens never
/// show empty frames.
class RecommendedProductsSection extends StatefulWidget {
  const RecommendedProductsSection({
    required this.tags,
    required this.source,
    this.service,
    this.launcher,
    this.onUnlockPro,
    super.key,
  });

  final List<String> tags;
  final PartnerOfferSource source;
  final PartnerOffersService? service;
  final PartnerUrlLauncher? launcher;

  /// Opens the PRO purchase flow; defaults to the PRO paywall.
  final VoidCallback? onUnlockPro;

  @override
  State<RecommendedProductsSection> createState() =>
      _RecommendedProductsSectionState();
}

class _RecommendedProductsSectionState
    extends State<RecommendedProductsSection> {
  Stream<List<PartnerOffer>>? _stream;
  String? _streamKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureStream();
  }

  @override
  void didUpdateWidget(covariant RecommendedProductsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ensureStream();
  }

  void _ensureStream() {
    if (widget.tags.isEmpty) {
      _stream = null;
      _streamKey = null;
      return;
    }
    final locale = Localizations.localeOf(context).languageCode;
    final key = '$locale|${widget.tags.join(',')}';
    if (key == _streamKey && _stream != null) return;
    _streamKey = key;
    _stream = (widget.service ?? PartnerOffersService.instance)
        .watchMatchingOffers(tags: widget.tags, locale: locale);
  }

  @override
  Widget build(BuildContext context) {
    final stream = _stream;
    if (widget.tags.isEmpty || stream == null) return const SizedBox.shrink();
    return StreamBuilder<List<PartnerOffer>>(
      stream: stream,
      builder: (context, snapshot) {
        final offers = snapshot.data ?? const <PartnerOffer>[];
        if (offers.isEmpty) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context)!;
        final theme = Theme.of(context);
        final isPro = _isProUser(context);
        final handler = _PartnerOfferClickHandler(
          source: widget.source,
          requestedTags: widget.tags,
          launcher: widget.launcher ?? launchPartnerUrlExternally,
        );
        return Padding(
          key: const Key('recommendedProductsSection'),
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.partnerOffersSectionTitle,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final offer in offers)
                PartnerOfferCard(
                  offer: offer,
                  isPro: isPro,
                  onOpen: () => handler.open(context, offer, isPro: isPro),
                  onCopyCodeAndOpen: () =>
                      handler.copyCodeAndOpen(context, offer),
                  onUnlockPro:
                      widget.onUnlockPro ??
                      () => ProPaywallDialog.show(
                        context,
                        source: _paywallSourceFor(widget.source),
                      ),
                ),
              PartnerOffersDisclosure(color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        );
      },
    );
  }
}

class PartnerOffersDisclosure extends StatelessWidget {
  const PartnerOffersDisclosure({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Text(
      AppLocalizations.of(context)!.partnerOffersDisclosure,
      key: const Key('partnerOffersDisclosure'),
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: color, fontSize: 11.5),
    ),
  );
}

/// One offer tile. Behaviour depends on the plan and on the offer having a
/// PRO code; with null callbacks it is a non-interactive preview (admin).
class PartnerOfferCard extends StatelessWidget {
  const PartnerOfferCard({
    required this.offer,
    required this.isPro,
    this.onOpen,
    this.onCopyCodeAndOpen,
    this.onUnlockPro,
    super.key,
  });

  final PartnerOffer offer;
  final bool isPro;
  final VoidCallback? onOpen;
  final VoidCallback? onCopyCodeAndOpen;
  final VoidCallback? onUnlockPro;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = colors.onSurfaceVariant;
    final code = offer.proCouponCode;
    final showProCode = isPro && code != null;
    final cta = offer.ctaLabel ?? l10n.partnerOfferOpenShop;
    return Card(
      key: Key('partnerOffer_${offer.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.primary.withValues(alpha: 0.22)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: colors.primary.withValues(alpha: 0.14),
                  foregroundColor: colors.primary,
                  child: const Icon(Icons.storefront_outlined, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        offer.partnerName,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (showProCode) ...[
                  const SizedBox(width: 8),
                  _DiscountBadge(
                    label: offer.proDiscountLabel ??
                        l10n.partnerOfferProDiscountDefault,
                  ),
                ],
              ],
            ),
            if (offer.subtitle != null) ...[
              const SizedBox(height: 8),
              Text(offer.subtitle!, style: theme.textTheme.bodyMedium),
            ],
            if (showProCode) ...[
              const SizedBox(height: 8),
              SelectableText(
                l10n.partnerOfferCodeLabel(code),
                key: const Key('partnerOfferCode'),
                style: theme.textTheme.labelLarge?.copyWith(
                  letterSpacing: 0.8,
                  color: colors.primary,
                ),
              ),
            ],
            const SizedBox(height: 10),
            if (showProCode)
              FilledButton.icon(
                key: const Key('partnerOfferCopyAndOpen'),
                onPressed: onCopyCodeAndOpen,
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(l10n.partnerOfferCopyAndOpen),
              )
            else
              FilledButton.tonalIcon(
                key: const Key('partnerOfferOpen'),
                onPressed: onOpen,
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(cta),
              ),
            if (!isPro && code != null)
              InkWell(
                key: const Key('partnerOfferProHook'),
                onTap: onUnlockPro,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.lock_outline, size: 16, color: muted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.partnerOfferProHook,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                      ),
                      const ProBadge(compact: true),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('partnerOfferDiscountBadge'),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.amber.shade700,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

/// "Partner discount codes" for the PRO benefits screen. Hidden until at
/// least one active offer with a PRO code exists for the user's language.
class ProPartnerCouponsSection extends StatefulWidget {
  const ProPartnerCouponsSection({
    required this.onUnlockPro,
    this.service,
    this.launcher,
    super.key,
  });

  final VoidCallback onUnlockPro;
  final PartnerOffersService? service;
  final PartnerUrlLauncher? launcher;

  @override
  State<ProPartnerCouponsSection> createState() =>
      _ProPartnerCouponsSectionState();
}

class _ProPartnerCouponsSectionState extends State<ProPartnerCouponsSection> {
  Stream<List<PartnerOffer>>? _stream;
  String? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).languageCode;
    if (locale == _locale && _stream != null) return;
    _locale = locale;
    _stream = (widget.service ?? PartnerOffersService.instance)
        .watchActiveProCoupons(locale: locale);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PartnerOffer>>(
      stream: _stream,
      builder: (context, snapshot) {
        final offers = snapshot.data ?? const <PartnerOffer>[];
        if (offers.isEmpty) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context)!;
        final theme = Theme.of(context);
        final isPro = _isProUser(context);
        final handler = _PartnerOfferClickHandler(
          source: PartnerOfferSource.proBenefits,
          requestedTags: const [],
          launcher: widget.launcher ?? launchPartnerUrlExternally,
        );
        return Card(
          key: const Key('proPartnerCouponsSection'),
          margin: const EdgeInsets.only(top: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_offer_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.partnerCouponsTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isPro
                      ? l10n.partnerCouponsDescriptionPro
                      : l10n.partnerCouponsDescriptionFree,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                for (final offer in offers)
                  PartnerOfferCard(
                    offer: offer,
                    isPro: isPro,
                    onOpen: () => handler.open(context, offer, isPro: isPro),
                    onCopyCodeAndOpen: () =>
                        handler.copyCodeAndOpen(context, offer),
                    onUnlockPro: widget.onUnlockPro,
                  ),
                if (!isPro)
                  OutlinedButton.icon(
                    key: const Key('partnerCouponsUnlock'),
                    onPressed: widget.onUnlockPro,
                    icon: const Icon(Icons.lock_open_outlined),
                    label: Text(l10n.partnerCouponsUnlock),
                  ),
                const SizedBox(height: 4),
                PartnerOffersDisclosure(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
