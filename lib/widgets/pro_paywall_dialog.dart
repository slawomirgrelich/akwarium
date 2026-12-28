import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/paywall_telemetry_models.dart';
import '../services/paywall_telemetry.dart';
import '../services/review_prompt_service.dart';
import '../services/pro_access_service.dart';
import '../services/pro_store_gateway.dart';
import 'plan_comparison_table.dart';

import 'package:akwarium/utils/app_snackbar.dart';
import 'package:akwarium/utils/legal_links.dart';

enum ProPlanOption { monthly, yearly, lifetime }

class ProBadge extends StatelessWidget {
  const ProBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (context.watch<ProAccessService>().isProUser) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: Colors.amber.shade700,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'PRO',
        style: TextStyle(
          color: Colors.white,
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class ProPaywallDialog extends StatefulWidget {
  const ProPaywallDialog({
    this.source = PaywallSource.other,
    this.trackView = true,
    this.headline,
    this.restoreOnOpen = false,
    this.store,
    this.restoreTimeout = const Duration(seconds: 12),
    super.key,
  });

  final String? headline;

  /// Entry point, used for lightweight open/click counters.
  final PaywallSource source;

  /// False when the opening screen has already counted the view.
  final bool trackView;

  /// Starts restoring purchases as soon as the store is ready.
  final bool restoreOnOpen;

  /// Injected store (tests, alternative stores). When `null`, the platform
  /// store is used on supported platforms only.
  final ProStoreGateway? store;

  /// How long to wait for restored purchases before reporting that nothing
  /// was found.
  final Duration restoreTimeout;

  static Future<void> show(
    BuildContext context, {
    required PaywallSource source,
    bool trackView = true,
    String? headline,
    bool restoreOnOpen = false,
    ProStoreGateway? store,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ProPaywallDialog(
        source: source,
        trackView: trackView,
        headline: headline,
        restoreOnOpen: restoreOnOpen,
        store: store,
      ),
    );
  }

  @override
  State<ProPaywallDialog> createState() => _ProPaywallDialogState();
}

class _ProPaywallDialogState extends State<ProPaywallDialog> {
  static const _monthlyProductId = 'akwarysta_pro_monthly';
  static const _yearlyProductId = 'akwarysta_pro_yearly';
  static const _lifetimeProductId = 'akwarysta_pro_lifetime';
  static const _productIds = {
    _monthlyProductId,
    _yearlyProductId,
    _lifetimeProductId,
  };
  static const _fallbackMonthlyPrice = '16,99 zł';
  static const _fallbackYearlyPrice = '149,99 zł';
  static const _fallbackLifetimePrice = '249,99 zł';

  ProStoreGateway? _store;
  final Map<String, ProductDetails> _products = {};
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  Timer? _restoreTimer;

  ProPlanOption _selectedPlan = ProPlanOption.yearly;
  bool _loadingProducts = true;
  bool _storeAvailable = false;
  bool _purchasePending = false;
  bool _activating = false;
  bool _restoring = false;
  _PurchaseMessage? _purchaseMessage;

  String get _selectedProductId => switch (_selectedPlan) {
    ProPlanOption.monthly => _monthlyProductId,
    ProPlanOption.yearly => _yearlyProductId,
    ProPlanOption.lifetime => _lifetimeProductId,
  };
  ProductDetails? get _selectedProduct => _products[_selectedProductId];
  bool get _busy => _purchasePending || _activating || _restoring;
  bool get _canPurchase =>
      !_loadingProducts && _storeAvailable && !_busy && _selectedProduct != null;
  bool get _canRestore => !_loadingProducts && _storeAvailable && !_busy;

  bool get _storePlatformSupported => isProStorePlatformSupported();

  String? get _applicationUserName {
    // StoreKit maps this to a UUID appAccountToken; Firebase uids are not
    // UUIDs, so App Store purchases are linked to the user on the backend.
    if (_isAppStorePlatform) return null;
    final uid = context.read<ProAccessService>().user.uid.trim();
    return uid.isEmpty ? null : uid;
  }

  @override
  void initState() {
    super.initState();
    if (widget.trackView) PaywallTelemetry.instance.recordView(widget.source);
    ReviewPromptService.instance.markPaywallShown();
    if (widget.store == null && !_storePlatformSupported) {
      _loadingProducts = false;
      _purchaseMessage = _PurchaseMessage.storeUnavailable;
      return;
    }

    try {
      final store = widget.store ?? InAppPurchaseStoreGateway();
      _store = store;
      _purchaseSubscription = store.purchaseStream.listen(
        _onPurchaseUpdates,
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('Store purchase stream failed: ${error.runtimeType}');
          if (!mounted) return;
          _restoreTimer?.cancel();
          setState(() {
            _purchasePending = false;
            _activating = false;
            _restoring = false;
            _purchaseMessage = _PurchaseMessage.purchaseFailed;
          });
        },
      );
    } on Object catch (error) {
      debugPrint('Store initialization failed: ${error.runtimeType}');
      _store = null;
      _loadingProducts = false;
      _purchaseMessage = _PurchaseMessage.storeUnavailable;
      return;
    }
    unawaited(_initializeStore());
  }

  Future<void> _initializeStore() async {
    await _loadProducts();
    if (widget.restoreOnOpen && mounted) await _restore();
  }

  Future<void> _loadProducts() async {
    final store = _store;
    if (store == null) return;

    try {
      final available = await store.isAvailable();
      if (!mounted) return;
      if (!available) {
        setState(() {
          _loadingProducts = false;
          _purchaseMessage = _PurchaseMessage.storeUnavailable;
        });
        return;
      }

      final response = await store.queryProductDetails(_productIds);
      if (response.error != null) {
        debugPrint('Store product query failed: ${response.error!.code}');
      }
      if (response.notFoundIDs.isNotEmpty) {
        debugPrint(
          'Store products not found: ${response.notFoundIDs.join(', ')}',
        );
      }
      if (!mounted) return;

      setState(() {
        _storeAvailable = true;
        _loadingProducts = false;
        _products
          ..clear()
          ..addEntries(
            response.productDetails.map(
              (product) => MapEntry(product.id, product),
            ),
          );
        _purchaseMessage = response.error != null || _selectedProduct == null
            ? _PurchaseMessage.productsUnavailable
            : null;
      });
    } on Object catch (error) {
      debugPrint('Store initialization failed: ${error.runtimeType}');
      if (!mounted) return;
      setState(() {
        _loadingProducts = false;
        _purchaseMessage = _PurchaseMessage.storeUnavailable;
      });
    }
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    var activatedAny = false;
    for (final purchase in purchases) {
      if (!_productIds.contains(purchase.productID)) {
        debugPrint(
          'Ignoring purchase for an unexpected product: ${purchase.productID}',
        );
        continue;
      }

      switch (purchase.status) {
        case PurchaseStatus.pending:
          if (mounted) {
            setState(() {
              _purchasePending = true;
              _purchaseMessage = _PurchaseMessage.purchasePending;
            });
          }
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          activatedAny = true;
          await _activatePurchase(purchase);
        case PurchaseStatus.error:
          debugPrint('Store purchase failed: ${purchase.error?.code}');
          await _completePurchase(purchase);
          if (mounted) {
            setState(() {
              _purchasePending = false;
              _activating = false;
              _purchaseMessage = _PurchaseMessage.purchaseFailed;
            });
          }
        case PurchaseStatus.canceled:
          final completed = await _completePurchase(purchase);
          if (mounted) {
            setState(() {
              _purchasePending = false;
              _activating = false;
              _purchaseMessage = completed
                  ? _PurchaseMessage.purchaseCancelled
                  : _PurchaseMessage.purchaseFailed;
            });
          }
      }
    }
    if (_restoring && !activatedAny) _finishRestoreWithoutResults();
  }

  Future<void> _restore() async {
    final store = _store;
    if (store == null || !_canRestore) return;
    setState(() {
      _restoring = true;
      _purchaseMessage = _PurchaseMessage.restoring;
    });
    try {
      await store.restorePurchases(applicationUserName: _applicationUserName);
      if (!mounted || !_restoring) return;
      _restoreTimer?.cancel();
      _restoreTimer = Timer(widget.restoreTimeout, _finishRestoreWithoutResults);
    } on Object catch (error) {
      debugPrint('Store restore failed: ${error.runtimeType}');
      if (!mounted) return;
      setState(() {
        _restoring = false;
        _purchaseMessage = _PurchaseMessage.restoreFailed;
      });
    }
  }

  void _finishRestoreWithoutResults() {
    _restoreTimer?.cancel();
    if (!mounted || !_restoring) return;
    setState(() {
      _restoring = false;
      _purchaseMessage = _PurchaseMessage.nothingRestored;
    });
  }

  Future<void> _activatePurchase(PurchaseDetails purchase) async {
    final plan = switch (purchase.productID) {
      _monthlyProductId => 'monthly',
      _yearlyProductId => 'yearly',
      _lifetimeProductId => 'lifetime',
      _ => null,
    };
    if (plan == null) return;

    _restoreTimer?.cancel();
    if (mounted) {
      setState(() {
        _purchasePending = false;
        _restoring = false;
        _activating = true;
        _purchaseMessage = null;
      });
    }

    var activationFailed = false;
    try {
      final purchaseToken = purchase.verificationData.serverVerificationData
          .trim();
      if (purchaseToken.isEmpty) {
        throw StateError('Missing store purchase token.');
      }
      if (!mounted) return;
      if (_isAppStorePlatform) {
        await context.read<ProAccessService>().verifyAppStorePurchase(
          productId: purchase.productID,
          transactionId: purchase.purchaseID,
          signedTransaction: purchaseToken,
        );
      } else {
        await context.read<ProAccessService>().verifyGooglePlayPurchase(
          productId: purchase.productID,
          purchaseToken: purchaseToken,
        );
      }
    } on Object catch (error) {
      activationFailed = true;
      // Never log the purchase token or raw backend messages.
      debugPrint('PRO activation failed: ${error.runtimeType}');
    }
    final completed = activationFailed
        ? false
        : await _completePurchase(purchase);
    if (!mounted) return;

    setState(() {
      _activating = false;
      _purchasePending = false;
      if (activationFailed || !completed) {
        _purchaseMessage = _PurchaseMessage.purchaseFailed;
      }
    });
    final l10n = AppLocalizations.of(context)!;
    if (activationFailed) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.proActivationFailedGeneric)),
      );
      return;
    }
    if (!completed) return;

    Navigator.pop(context);
    context.showAppSnackBar(SnackBar(content: Text(l10n.proActivatedMessage)));
  }

  Future<bool> _completePurchase(PurchaseDetails purchase) async {
    if (!purchase.pendingCompletePurchase) return true;
    final store = _store;
    if (store == null) return false;
    try {
      await store.completePurchase(purchase);
      return true;
    } on Object catch (error) {
      debugPrint('Store transaction completion failed: ${error.runtimeType}');
      return false;
    }
  }

  Future<void> _startPurchase() async {
    final product = _selectedProduct;
    final store = _store;
    if (!_canPurchase || product == null || store == null) return;
    PaywallTelemetry.instance.recordClick(widget.source);

    setState(() {
      _purchasePending = true;
      _purchaseMessage = null;
    });
    try {
      final purchaseStarted = await store.buyNonConsumable(
        purchaseParam: PurchaseParam(
          productDetails: product,
          applicationUserName: _applicationUserName,
        ),
      );
      if (!purchaseStarted && mounted) {
        setState(() {
          _purchasePending = false;
          _purchaseMessage = _PurchaseMessage.purchaseFailed;
        });
      }
    } on Object catch (error) {
      debugPrint('Store purchase could not be started: ${error.runtimeType}');
      if (!mounted) return;
      setState(() {
        _purchasePending = false;
        _purchaseMessage = _PurchaseMessage.purchaseFailed;
      });
    }
  }

  void _selectPlan(ProPlanOption plan) {
    setState(() {
      _selectedPlan = plan;
      if (_restoring) return;
      if (!_storeAvailable) {
        _purchaseMessage = _PurchaseMessage.storeUnavailable;
      } else if (!_loadingProducts && _selectedProduct == null) {
        _purchaseMessage = _PurchaseMessage.productsUnavailable;
      } else {
        _purchaseMessage = null;
      }
    });
  }

  String? _messageText(AppLocalizations l10n) {
    return switch (_purchaseMessage) {
      _PurchaseMessage.storeUnavailable => l10n.subscriptionStoreUnavailable,
      _PurchaseMessage.productsUnavailable => l10n.purchaseNotConfigured,
      _PurchaseMessage.purchasePending => l10n.subscriptionPurchasePending,
      _PurchaseMessage.purchaseCancelled => l10n.subscriptionPurchaseCancelled,
      _PurchaseMessage.purchaseFailed => l10n.subscriptionPurchaseFailed,
      _PurchaseMessage.restoring => l10n.proRestoreInProgress,
      _PurchaseMessage.nothingRestored => l10n.proRestoreNothingFound,
      _PurchaseMessage.restoreFailed => l10n.proRestoreFailed,
      null => null,
    };
  }

  @override
  void dispose() {
    _restoreTimer?.cancel();
    unawaited(_purchaseSubscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    // A global promotion must not hide the purchase options.
    final isPro = context.watch<ProAccessService>().hasPaidPro;
    final showProActive = isPro && !_activating;
    final selectedStatusText = _messageText(l10n);
    return PopScope(
      canPop: !_purchasePending && !_activating,
      child: AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        titlePadding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        title: Row(
          children: [
            Expanded(
              child: Text(
                showProActive
                    ? l10n.proActiveTitle
                    : widget.headline ?? l10n.unlockProHeadline,
              ),
            ),
            const SizedBox(width: 8),
            const ProBadge(),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showProActive) ...[
                  Row(
                    key: const Key('proPaywallActive'),
                    children: [
                      Icon(Icons.verified, color: theme.colorScheme.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.proActiveDescription)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const PlanComparisonTable(),
                ] else ...[
                  Text(l10n.proPaywallSubtitle, style: TextStyle(color: muted)),
                  const SizedBox(height: 16),
                  const PlanComparisonTable(),
                  const SizedBox(height: 10),
                  Text(
                    '${l10n.proDataNeverBlocked} ${l10n.proNoAdsNote}',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  const SizedBox(height: 14),
                  _PlanTile(
                    title: l10n.monthlyPlan,
                    subtitle: l10n.monthlyPlanDescription,
                    price: _displayPriceFor(ProPlanOption.monthly, l10n),
                    selected: _selectedPlan == ProPlanOption.monthly,
                    onTap: () => _selectPlan(ProPlanOption.monthly),
                  ),
                  const SizedBox(height: 8),
                  _PlanTile(
                    title: l10n.yearlyPlan,
                    subtitle: l10n.yearlyPlanDescription,
                    price: _displayPriceFor(ProPlanOption.yearly, l10n),
                    badge: l10n.mostPopularBadge,
                    selected: _selectedPlan == ProPlanOption.yearly,
                    onTap: () => _selectPlan(ProPlanOption.yearly),
                  ),
                  const SizedBox(height: 8),
                  _PlanTile(
                    title: l10n.lifetimePlan,
                    subtitle: l10n.lifetimePlanDescription,
                    price: _displayPriceFor(ProPlanOption.lifetime, l10n),
                    badge: l10n.lifetimeBadge,
                    selected: _selectedPlan == ProPlanOption.lifetime,
                    onTap: () => _selectPlan(ProPlanOption.lifetime),
                  ),
                  if (selectedStatusText != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      selectedStatusText,
                      key: const Key('proPaywallStatus'),
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('proRestoreButton'),
                      onPressed: _canRestore ? _restore : null,
                      icon: _restoring
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.restore),
                      label: Text(l10n.proRestorePurchases),
                    ),
                  ),
                  if (!_loadingProducts && !_storeAvailable)
                    Text(
                      l10n.proRestoreUnavailableHint,
                      key: const Key('proRestoreUnavailableHint'),
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    _isAppStorePlatform
                        ? l10n.proAutoRenewDisclosureAppStore
                        : l10n.proAutoRenewDisclosureGooglePlay,
                    key: const Key('proAutoRenewDisclosure'),
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  const LegalLinksRow(),
                ],
              ],
            ),
          ),
        ),
        actions: [
          OverflowBar(
            alignment: MainAxisAlignment.end,
            overflowSpacing: 8,
            spacing: 8,
            children: [
              TextButton(
                onPressed: _purchasePending || _activating
                    ? null
                    : () => Navigator.pop(context),
                child: Text(
                  showProActive ? l10n.closeAction : l10n.maybeLater,
                ),
              ),
              if (!showProActive)
                FilledButton.icon(
                  key: const Key('proPurchaseButton'),
                  onPressed: _canPurchase ? _startPurchase : null,
                  icon: _purchasePending || _activating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(
                    _loadingProducts
                        ? l10n.loadingSubscriptionPrices
                        : _purchasePending || _activating
                        ? l10n.activatingEllipsis
                        : _selectedProduct == null
                        ? l10n.purchaseNotConfigured
                        : _selectedPlan == ProPlanOption.lifetime
                        ? l10n.buyLifetime
                        : l10n.tryPro,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _displayPriceFor(ProPlanOption plan, AppLocalizations l10n) {
    final productId = switch (plan) {
      ProPlanOption.monthly => _monthlyProductId,
      ProPlanOption.yearly => _yearlyProductId,
      ProPlanOption.lifetime => _lifetimeProductId,
    };
    final storePrice = _products[productId]?.price;
    if (storePrice != null) return storePrice;
    if (_loadingProducts) return l10n.loadingSubscriptionPrices;
    return switch (plan) {
      ProPlanOption.monthly => _fallbackMonthlyPrice,
      ProPlanOption.yearly => _fallbackYearlyPrice,
      ProPlanOption.lifetime => _fallbackLifetimePrice,
    };
  }
}

/// Purchases and restore are wired to Google Play (Android) and the
/// App Store (iOS).
bool isProStorePlatformSupported() =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

bool get _isAppStorePlatform =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

enum _PurchaseMessage {
  storeUnavailable,
  productsUnavailable,
  purchasePending,
  purchaseCancelled,
  purchaseFailed,
  restoring,
  nothingRestored,
  restoreFailed,
}


class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.title,
    required this.price,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String price;
  final String subtitle;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.outline;
    return Material(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: selected ? 2 : 1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: color,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(price),
                ],
              ),
            ),
            if (badge != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 116),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade700,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      ),
    );
  }
}
