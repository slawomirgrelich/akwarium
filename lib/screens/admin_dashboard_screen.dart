import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/admin_insights.dart';
import '../models/partner_model.dart';
import '../models/paywall_telemetry_models.dart';
import '../models/ticket_models.dart';
import '../services/admin_service.dart';
import '../widgets/admin_global_promo_card.dart';
import 'admin_partner_offers_screen.dart';

import 'package:akwarium/utils/app_snackbar.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      return _AdminRouteGuard(
        title: l10n.adminDashboardTitle,
        message: l10n.adminAccessDenied,
      );
    }

    final service = AdminService();
    return StreamBuilder<bool>(
      stream: service.watchAdminAccess(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.adminDashboardTitle)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return _AdminRouteGuard(
            title: l10n.adminDashboardTitle,
            message: l10n.adminLoadError(snapshot.error.toString()),
          );
        }
        if (snapshot.data != true) {
          return _AdminRouteGuard(
            title: l10n.adminDashboardTitle,
            message: l10n.adminAccessDenied,
          );
        }
        return _AdminDashboardTabs(service: service);
      },
    );
  }
}

class _AdminDashboardTabs extends StatelessWidget {
  const _AdminDashboardTabs({required this.service});

  final AdminService service;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.adminDashboardTitle),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            padding: EdgeInsets.zero,
            labelPadding: const EdgeInsets.symmetric(horizontal: 12),
            tabs: [
              Tab(
                icon: const Icon(Icons.query_stats),
                text: l10n.adminStatsTab,
              ),
              Tab(
                icon: const Icon(Icons.support_agent),
                text: l10n.adminTicketsTab,
              ),
              Tab(
                icon: const Icon(Icons.people_outline),
                text: l10n.adminUsersTab,
              ),
              Tab(
                icon: const Icon(Icons.workspace_premium_outlined),
                text: l10n.adminSubscriptionsTab,
              ),
              Tab(
                icon: const Icon(Icons.handshake_outlined),
                text: l10n.adminPartnersTab,
              ),
              Tab(
                icon: const Icon(Icons.local_offer_outlined),
                text: l10n.adminPartnerOffersTab,
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _AdminOverviewTab(service: service),
            AdminTicketsTab(service: service),
            AdminUsersTab(service: service),
            _AdminSubscriptionsTab(service: service),
            _AdminPartnersTab(service: service),
            const AdminPartnerOffersScreen(),
          ],
        ),
      ),
    );
  }
}

enum _AdminSubscriptionFilter { all, monthly, yearly }

class _AdminSubscriptionsTab extends StatefulWidget {
  const _AdminSubscriptionsTab({required this.service});

  final AdminService service;

  @override
  State<_AdminSubscriptionsTab> createState() => _AdminSubscriptionsTabState();
}

class _AdminSubscriptionsTabState extends State<_AdminSubscriptionsTab> {
  late Future<List<AdminUserRecord>> _users;
  _AdminSubscriptionFilter _filter = _AdminSubscriptionFilter.all;
  AdminSubscriptionRetention _retention = AdminSubscriptionRetention.all;

  @override
  void initState() {
    super.initState();
    _users = widget.service.loadUsers(sort: AdminUserSort.newest);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CustomScrollView(
      key: const Key('adminSubscriptionsList'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          sliver: SliverToBoxAdapter(
            child: AdminGlobalPromoCard(
              load: widget.service.loadGlobalPromo,
              save: widget.service.saveGlobalPromo,
            ),
          ),
        ),
        _subscriptionsSliver(l10n),
      ],
    );
  }

  Widget _subscriptionsSliver(AppLocalizations l10n) {
    return FutureBuilder<List<AdminUserRecord>>(
      future: _users,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: _AdminErrorState(
              message: l10n.adminLoadError(snapshot.error.toString()),
              onRetry: () => setState(
                () => _users = widget.service.loadUsers(
                  sort: AdminUserSort.newest,
                ),
              ),
            ),
          );
        }
        final all = (snapshot.data ?? const <AdminUserRecord>[])
            .where((user) => user.hasPurchasePlan)
            .toList(growable: false);
        final now = DateTime.now();
        final monthly = filterAdminSubscriptions(
          all,
          plan: AdminSubscriptionPlan.monthly,
          now: now,
        );
        final yearly = filterAdminSubscriptions(
          all,
          plan: AdminSubscriptionPlan.yearly,
          now: now,
        );
        final selectedPlan = switch (_filter) {
          _AdminSubscriptionFilter.all => null,
          _AdminSubscriptionFilter.monthly => AdminSubscriptionPlan.monthly,
          _AdminSubscriptionFilter.yearly => AdminSubscriptionPlan.yearly,
        };
        final shown = filterAdminSubscriptions(
          all,
          plan: selectedPlan,
          retention: _retention,
          now: now,
        );
        final planFiltered = filterAdminSubscriptions(
          all,
          plan: selectedPlan,
          now: now,
        );
        final expiringCount = filterAdminSubscriptions(
          planFiltered,
          retention: AdminSubscriptionRetention.expiringSoon,
          now: now,
        ).length;
        final canceledCount = filterAdminSubscriptions(
          planFiltered,
          retention: AdminSubscriptionRetention.canceled,
          now: now,
        ).length;
        return SliverMainAxisGroup(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: Text(l10n.adminSubscriptionsAll(all.length)),
                    selected: _filter == _AdminSubscriptionFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _AdminSubscriptionFilter.all),
                  ),
                  FilterChip(
                    label: Text(l10n.adminSubscriptionsExpiring(expiringCount)),
                    selected:
                        _retention == AdminSubscriptionRetention.expiringSoon,
                    onSelected: (_) => setState(
                      () => _retention =
                          _retention == AdminSubscriptionRetention.expiringSoon
                          ? AdminSubscriptionRetention.all
                          : AdminSubscriptionRetention.expiringSoon,
                    ),
                  ),
                  FilterChip(
                    label: Text(l10n.adminSubscriptionsCanceled(canceledCount)),
                    selected: _retention == AdminSubscriptionRetention.canceled,
                    onSelected: (_) => setState(
                      () => _retention =
                          _retention == AdminSubscriptionRetention.canceled
                          ? AdminSubscriptionRetention.all
                          : AdminSubscriptionRetention.canceled,
                    ),
                  ),
                  FilterChip(
                    label: Text(
                      l10n.adminSubscriptionsMonthly(
                        monthly.where((u) => u.isProActiveAt(now)).length,
                        monthly.length,
                      ),
                    ),
                    selected: _filter == _AdminSubscriptionFilter.monthly,
                    onSelected: (_) => setState(
                      () => _filter = _AdminSubscriptionFilter.monthly,
                    ),
                  ),
                  FilterChip(
                    label: Text(
                      l10n.adminSubscriptionsYearly(
                        yearly.where((u) => u.isProActiveAt(now)).length,
                        yearly.length,
                      ),
                    ),
                    selected: _filter == _AdminSubscriptionFilter.yearly,
                    onSelected: (_) => setState(
                      () => _filter = _AdminSubscriptionFilter.yearly,
                    ),
                  ),
                ],
              ),
              ),
            ),
            if (shown.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.all(32),
                sliver: SliverToBoxAdapter(
                  child: Center(child: Text(l10n.adminNoSubscriptions)),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                sliver: SliverList.separated(
                  itemCount: shown.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final user = shown[index];
                    return AdminSubscriptionTile(
                      user: user,
                      onTap: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AdminUserDetailScreen(
                            service: widget.service,
                            user: user,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class AdminSubscriptionTile extends StatelessWidget {
  const AdminSubscriptionTile({
    required this.user,
    required this.onTap,
    super.key,
  });

  final AdminUserRecord user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = user.displayName.trim().isEmpty
        ? (user.email.trim().isEmpty ? l10n.adminNameUnavailable : user.email)
        : user.displayName;
    final remaining = user.remainingProDurationAt(DateTime.now());
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final header = Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.workspace_premium_outlined),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  if (constraints.maxWidth >= 520) ...[
                    const SizedBox(width: 10),
                    _SubscriptionLifecycleBadge(user: user),
                  ],
                ],
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  header,
                  if (constraints.maxWidth < 520) ...[
                    const SizedBox(height: 10),
                    _SubscriptionLifecycleBadge(user: user),
                  ],
                  const SizedBox(height: 12),
                  _SubscriptionMetadataRow(
                    label: l10n.adminSubscriptionPlan,
                    value: _subscriptionPlanLabel(
                      l10n,
                      user.normalizedSubscriptionPlan,
                    ),
                  ),
                  _SubscriptionMetadataRow(
                    label: l10n.adminPurchasedAt,
                    value: _optionalDateLabel(
                      context,
                      user.purchasedAt,
                      l10n.adminNoGooglePlayPurchase,
                    ),
                  ),
                  _SubscriptionMetadataRow(
                    label: l10n.adminExpires,
                    value: _optionalDateLabel(
                      context,
                      user.proExpiryDate,
                      l10n.adminNoExpiry,
                    ),
                  ),
                  _SubscriptionMetadataRow(
                    label: l10n.adminOrderId,
                    value: user.orderId.isEmpty
                        ? l10n.adminNoData
                        : user.orderId,
                  ),
                  if (remaining != null) ...[
                    const SizedBox(height: 7),
                    Text(
                      _remainingProLabel(l10n, remaining),
                      style: TextStyle(
                        color: remaining <= const Duration(days: 7)
                            ? Colors.orange.shade800
                            : Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SubscriptionMetadataRow extends StatelessWidget {
  const _SubscriptionMetadataRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminPartnersTab extends StatefulWidget {
  const _AdminPartnersTab({required this.service});

  final AdminService service;

  @override
  State<_AdminPartnersTab> createState() => _AdminPartnersTabState();
}

class _AdminPartnersTabState extends State<_AdminPartnersTab> {
  final Set<String> _updating = {};

  Future<void> _openEditor([Partner? partner]) async {
    await showDialog<bool>(
      context: context,
      builder: (_) => AdminPartnerEditorDialog(
        partner: partner,
        onSave: (draft) =>
            widget.service.savePartner(partnerId: partner?.id, partner: draft),
      ),
    );
  }

  Future<void> _updateVisibility(Partner partner, bool isActive) async {
    if (_updating.contains(partner.id)) return;
    setState(() => _updating.add(partner.id));
    try {
      await widget.service.updatePartnerVisibility(
        partnerId: partner.id,
        isActive: isActive,
      );
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.adminPartnerVisibilitySaved,
          ),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.adminLoadError(error.toString()),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _updating.remove(partner.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: Text(l10n.adminAddPartner),
      ),
      body: StreamBuilder<List<Partner>>(
        stream: widget.service.watchPartners(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _AdminErrorState(
              message: l10n.adminLoadError(snapshot.error.toString()),
              onRetry: () => setState(() {}),
            );
          }
          final partners = snapshot.data ?? const <Partner>[];
          if (partners.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.adminNoPartners, textAlign: TextAlign.center),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: partners.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final partner = partners[index];
              final updating = _updating.contains(partner.id);
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary
                        .withValues(alpha: 0.14),
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    child: Icon(_partnerIcon(partner.category)),
                  ),
                  title: Text(
                    partner.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${_partnerCategoryLabel(l10n, partner.category)} · '
                    '${l10n.adminPartnerOrder(partner.order)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (updating)
                        const SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Tooltip(
                          message: l10n.adminPartnerVisibility,
                          child: Switch(
                            value: partner.isActive,
                            onChanged: (value) =>
                                _updateVisibility(partner, value),
                          ),
                        ),
                      IconButton(
                        tooltip: l10n.adminEditPartner,
                        onPressed: updating ? null : () => _openEditor(partner),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class AdminPartnerEditorDialog extends StatefulWidget {
  const AdminPartnerEditorDialog({
    required this.onSave,
    this.partner,
    super.key,
  });

  final Partner? partner;
  final Future<void> Function(PartnerDraft draft) onSave;

  @override
  State<AdminPartnerEditorDialog> createState() =>
      _AdminPartnerEditorDialogState();
}

class _AdminPartnerEditorDialogState extends State<AdminPartnerEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _urlController;
  late final TextEditingController _promoCodeController;
  late final TextEditingController _promoTextController;
  late final TextEditingController _tipController;
  late final TextEditingController _orderController;
  late PartnerCategory _category;
  late bool _isActive;
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final partner = widget.partner;
    _nameController = TextEditingController(text: partner?.name);
    _subtitleController = TextEditingController(text: partner?.subtitle);
    _descriptionController = TextEditingController(text: partner?.description);
    _urlController = TextEditingController(text: partner?.url);
    _promoCodeController = TextEditingController(text: partner?.promoCode);
    _promoTextController = TextEditingController(text: partner?.promoText);
    _tipController = TextEditingController(text: partner?.tipText);
    _orderController = TextEditingController(text: '${partner?.order ?? 10}');
    _category = partner?.category == PartnerCategory.unknown
        ? PartnerCategory.creator
        : partner?.category ?? PartnerCategory.creator;
    _isActive = partner?.isActive ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subtitleController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    _promoCodeController.dispose();
    _promoTextController.dispose();
    _tipController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty
        ? AppLocalizations.of(context)!.adminPartnerRequired
        : null;
  }

  String? _urlValidator(String? value) {
    final requiredError = _required(value);
    if (requiredError != null) return requiredError;
    final uri = Uri.tryParse(value!.trim());
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return AppLocalizations.of(context)!.adminPartnerInvalidUrl;
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(
        PartnerDraft(
          name: _nameController.text,
          category: _category,
          subtitle: _subtitleController.text,
          description: _descriptionController.text,
          url: _urlController.text,
          promoCode: _promoCodeController.text,
          promoText: _promoTextController.text,
          tipText: _tipController.text,
          order: int.parse(_orderController.text.trim()),
          isActive: _isActive,
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on Object catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenSize = MediaQuery.sizeOf(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        width: math.min(620, screenSize.width - 32),
        height: math.min(760, screenSize.height - 32),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.partner == null
                          ? l10n.adminAddPartner
                          : l10n.adminEditPartner,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        maxLength: 80,
                        decoration: InputDecoration(
                          labelText: l10n.adminPartnerName,
                        ),
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<PartnerCategory>(
                        initialValue: _category,
                        decoration: InputDecoration(
                          labelText: l10n.adminPartnerCategory,
                        ),
                        items: [
                          for (final category in [
                            PartnerCategory.creator,
                            PartnerCategory.shop,
                            PartnerCategory.breeder,
                          ])
                            DropdownMenuItem(
                              value: category,
                              child: Text(
                                _partnerCategoryLabel(l10n, category),
                              ),
                            ),
                        ],
                        onChanged: _saving
                            ? null
                            : (value) => setState(
                                () => _category =
                                    value ?? PartnerCategory.creator,
                              ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _subtitleController,
                        maxLength: 100,
                        decoration: InputDecoration(
                          labelText: l10n.adminPartnerSubtitle,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descriptionController,
                        minLines: 2,
                        maxLines: 4,
                        maxLength: 400,
                        decoration: InputDecoration(
                          labelText: l10n.adminPartnerDescription,
                          alignLabelWithHint: true,
                        ),
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _urlController,
                        keyboardType: TextInputType.url,
                        maxLength: 500,
                        decoration: InputDecoration(
                          labelText: l10n.adminPartnerUrl,
                        ),
                        validator: _urlValidator,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _promoCodeController,
                        maxLength: 60,
                        decoration: InputDecoration(
                          labelText: l10n.adminPartnerPromoCode,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _promoTextController,
                        maxLength: 160,
                        decoration: InputDecoration(
                          labelText: l10n.adminPartnerPromoText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _tipController,
                        minLines: 2,
                        maxLines: 5,
                        maxLength: 600,
                        decoration: InputDecoration(
                          labelText: l10n.adminPartnerTip,
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _orderController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.adminPartnerOrderLabel,
                        ),
                        validator: (value) =>
                            int.tryParse(value?.trim() ?? '') == null
                            ? l10n.adminPartnerOrderInvalid
                            : null,
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.adminPartnerVisibility),
                        subtitle: Text(l10n.adminPartnerVisibilityHint),
                        value: _isActive,
                        onChanged: _saving
                            ? null
                            : (value) => setState(() => _isActive = value),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        _InlineError(message: l10n.adminLoadError(_error!)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(l10n.save),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminOverviewTab extends StatefulWidget {
  const _AdminOverviewTab({required this.service});

  final AdminService service;

  @override
  State<_AdminOverviewTab> createState() => _AdminOverviewTabState();
}

class _AdminOverviewTabState extends State<_AdminOverviewTab> {
  late Future<AdminOverview> _overview;

  @override
  void initState() {
    super.initState();
    _overview = widget.service.loadOverview();
  }

  void _reload() => setState(() => _overview = widget.service.loadOverview());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<AdminOverview>(
      future: _overview,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _AdminErrorState(
            message: l10n.adminLoadError(snapshot.error.toString()),
            onRetry: _reload,
          );
        }
        final data = snapshot.data!;
        return LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900
                ? 4
                : constraints.maxWidth >= 580
                ? 3
                : 2;
            return ListView(
              key: const Key('adminStatsList'),
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                32 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.45,
                  children: [
                    _AdminStatTile(
                      icon: Icons.people_outline,
                      title: l10n.adminTotalUsers,
                      value: '${data.totalUsers}',
                    ),
                    _AdminStatTile(
                      icon: Icons.workspace_premium_outlined,
                      title: l10n.adminActivePro,
                      value: '${data.activePro}',
                    ),
                    _AdminStatTile(
                      icon: Icons.calendar_month_outlined,
                      title: l10n.adminMonthlyPlans,
                      value: '${data.monthlyPlans}',
                    ),
                    _AdminStatTile(
                      icon: Icons.event_repeat_outlined,
                      title: l10n.adminYearlyPlans,
                      value: '${data.yearlyPlans}',
                    ),
                    _AdminStatTile(
                      icon: Icons.all_inclusive,
                      title: l10n.adminLifetimePlans,
                      value: '${data.lifetimePlans}',
                    ),
                    _AdminStatTile(
                      icon: Icons.admin_panel_settings_outlined,
                      title: l10n.adminManualGrants,
                      value: '${data.manualGrants}',
                    ),
                    _AdminStatTile(
                      icon: Icons.forum_outlined,
                      title: l10n.adminTotalTickets,
                      value: '${data.totalTickets}',
                    ),
                    _AdminStatTile(
                      icon: Icons.mark_email_unread_outlined,
                      title: l10n.adminOpenTickets,
                      value: '${data.openTickets}',
                    ),
                    _AdminStatTile(
                      icon: Icons.card_giftcard_outlined,
                      title: l10n.adminSuccessfulReferrals,
                      value: '${data.successfulReferrals}',
                    ),
                    _AdminStatTile(
                      icon: Icons.percent,
                      title: l10n.adminProConversion,
                      value: NumberFormat.decimalPercentPattern(
                        locale: l10n.localeName,
                        decimalDigits: 1,
                      ).format(data.proConversion),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AdminPaywallStatsCard(service: widget.service),
              ],
            );
          },
        );
      },
    );
  }
}

/// Paywall opens, purchase clicks and CTR per source (7 / 30 days).
class AdminPaywallStatsCard extends StatefulWidget {
  const AdminPaywallStatsCard({required this.service, this.now, super.key});

  final AdminService service;
  final DateTime? now;

  @override
  State<AdminPaywallStatsCard> createState() => _AdminPaywallStatsCardState();
}

class _AdminPaywallStatsCardState extends State<AdminPaywallStatsCard> {
  int _days = 7;
  late Future<PaywallStatsSummary> _stats;

  @override
  void initState() {
    super.initState();
    _stats = _load();
  }

  // FutureBuilder subscribes on the next frame; mark early failures handled.
  Future<PaywallStatsSummary> _load() =>
      widget.service.loadPaywallStats(days: _days, now: widget.now)..ignore();

  void _setDays(int days) {
    if (days == _days) return;
    setState(() {
      _days = days;
      _stats = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.insights_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.adminPaywallStatsTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: 7,
                      label: Text(l10n.adminPaywallRangeDays(7)),
                    ),
                    ButtonSegment(
                      value: 30,
                      label: Text(l10n.adminPaywallRangeDays(30)),
                    ),
                  ],
                  selected: {_days},
                  onSelectionChanged: (value) => _setDays(value.first),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<PaywallStatsSummary>(
              future: _stats,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return Row(
                    children: [
                      Expanded(child: Text(l10n.adminPaywallLoadError)),
                      TextButton(
                        onPressed: () => setState(() {
                          _stats = _load();
                        }),
                        child: Text(l10n.adminRetry),
                      ),
                    ],
                  );
                }
                final stats = snapshot.data!;
                if (stats.isEmpty) return Text(l10n.adminPaywallEmpty);
                return _PaywallStatsTable(stats: stats);
              },
            ),
            const SizedBox(height: 8),
            Text(l10n.adminPaywallFootnote, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _PaywallStatsTable extends StatelessWidget {
  const _PaywallStatsTable({required this.stats});

  final PaywallStatsSummary stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final header = textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700);
    final bold = textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700);

    TableRow row(
      String label,
      int views,
      int clicks,
      double? ctr, {
      TextStyle? style,
    }) {
      Widget cell(String text, {bool end = true}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          text,
          style: style,
          textAlign: end ? TextAlign.end : TextAlign.start,
        ),
      );
      return TableRow(
        children: [
          cell(label, end: false),
          cell('$views'),
          cell('$clicks'),
          cell(formatPaywallCtr(ctr)),
        ],
      );
    }

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2.4),
        1: FlexColumnWidth(),
        2: FlexColumnWidth(),
        3: FlexColumnWidth(),
      },
      children: [
        TableRow(
          children: [
            Text(l10n.adminPaywallSource, style: header),
            for (final label in [
              l10n.adminPaywallViews,
              l10n.adminPaywallClicks,
              l10n.adminPaywallCtr,
            ])
              Text(label, style: header, textAlign: TextAlign.end),
          ],
        ),
        for (final MapEntry(key: source, value: value)
            in stats.bySource.entries)
          row(
            paywallSourceLabel(l10n, source),
            value.views,
            value.clicks,
            value.ctr,
          ),
        row(
          l10n.adminPaywallTotal,
          stats.totalViews,
          stats.totalClicks,
          stats.ctr,
          style: bold,
        ),
      ],
    );
  }
}

/// CTR as a percentage with one decimal, or a dash without views.
String formatPaywallCtr(double? ctr) =>
    ctr == null ? '–' : '${(ctr * 100).toStringAsFixed(1)}%';

String paywallSourceLabel(AppLocalizations l10n, PaywallSource source) {
  return switch (source) {
    PaywallSource.aiScanner => l10n.adminPaywallSourceAiScanner,
    PaywallSource.fertilizerCatalog => l10n.adminPaywallSourceFertilizerCatalog,
    PaywallSource.fertilizerSchedule =>
      l10n.adminPaywallSourceFertilizerSchedule,
    PaywallSource.waterChangeSchedule =>
      l10n.adminPaywallSourceWaterChangeSchedule,
    PaywallSource.profileBanner => l10n.adminPaywallSourceProfileBanner,
    PaywallSource.other => l10n.adminPaywallSourceOther,
  };
}

class _AdminStatTile extends StatelessWidget {
  const _AdminStatTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: colors.primary),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

enum _TicketFilter {
  all(null),
  open(TicketStatus.open),
  inProgress(TicketStatus.inProgress),
  resolved(TicketStatus.resolved),
  closed(TicketStatus.closed);

  const _TicketFilter(this.status);

  /// Null means every status.
  final TicketStatus? status;
}

class AdminTicketsTab extends StatefulWidget {
  const AdminTicketsTab({required this.service, super.key});

  final AdminService service;

  @override
  State<AdminTicketsTab> createState() => _AdminTicketsTabState();
}

class _AdminTicketsTabState extends State<AdminTicketsTab> {
  _TicketFilter _filter = _TicketFilter.all;

  List<TicketModel> _filtered(List<TicketModel> tickets) {
    final status = _filter.status;
    if (status == null) return tickets;
    return tickets.where((ticket) => ticket.status == status).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<List<TicketModel>>(
      stream: widget.service.watchTickets(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _AdminErrorState(
            message: l10n.adminLoadError(snapshot.error.toString()),
            onRetry: () => setState(() {}),
          );
        }
        final tickets = _filtered(snapshot.data ?? const <TicketModel>[]);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _filterChip(l10n.adminFilterAll, _TicketFilter.all),
                  _filterChip(l10n.adminFilterOpen, _TicketFilter.open),
                  _filterChip(
                    l10n.adminFilterInProgress,
                    _TicketFilter.inProgress,
                  ),
                  _filterChip(l10n.adminFilterResolved, _TicketFilter.resolved),
                  _filterChip(l10n.adminFilterClosed, _TicketFilter.closed),
                ],
              ),
            ),
            Expanded(
              child: tickets.isEmpty
                  ? Center(child: Text(l10n.adminNoTickets))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: tickets.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final ticket = tickets[index];
                        return _AdminTicketTile(
                          ticket: ticket,
                          onTap: () async {
                            await Navigator.push<void>(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => AdminTicketDetailScreen(
                                  service: widget.service,
                                  ticket: ticket,
                                ),
                              ),
                            );
                          },
                          onDelete: () => _delete(ticket),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _filterChip(String label, _TicketFilter filter) => ChoiceChip(
    label: Text(label),
    selected: _filter == filter,
    onSelected: (_) => setState(() => _filter = filter),
  );

  // Uses the tab context: the tile disappears as soon as the delete starts.
  Future<void> _delete(TicketModel ticket) async {
    if (!await _confirmTicketDelete(context, ticket) || !mounted) return;
    await _deleteTicket(context, widget.service, ticket);
  }
}

Future<bool> _confirmTicketDelete(
  BuildContext context,
  TicketModel ticket,
) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colors = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        title: Text(l10n.adminDeleteTicketTitle),
        content: Text(l10n.adminDeleteTicketBody(ticket.subject)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.adminCancel),
          ),
          FilledButton(
            key: const Key('adminTicketDeleteConfirm'),
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.adminDeleteTicketConfirm),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// Deletes the ticket and reports the result. Returns true on success.
Future<bool> _deleteTicket(
  BuildContext context,
  AdminService service,
  TicketModel ticket,
) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    await service.deleteTicket(ticket.ticketId);
    if (context.mounted) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.adminTicketDeleted)),
      );
    }
    return true;
  } on Object catch (error) {
    if (context.mounted) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.adminTicketDeleteError(error.toString()))),
      );
    }
    return false;
  }
}

class _AdminTicketTile extends StatelessWidget {
  const _AdminTicketTile({
    required this.ticket,
    required this.onTap,
    required this.onDelete,
  });

  final TicketModel ticket;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final awaitingReply =
        !ticket.hasResponse &&
        (ticket.status == TicketStatus.open ||
            ticket.status == TicketStatus.inProgress);
    final (replyIcon, replyLabel) = !ticket.hasResponse
        ? (Icons.mark_email_unread_outlined, l10n.adminTicketNoReply)
        : ticket.hasUnreadResponse
        ? (Icons.reply, l10n.adminTicketReplied)
        : (Icons.done_all, l10n.adminTicketReplyRead);
    return Card(
      child: ListTile(
        key: Key('adminTicketTile-${ticket.ticketId}'),
        onTap: onTap,
        isThreeLine: true,
        contentPadding: const EdgeInsets.only(left: 16, right: 4),
        leading: CircleAvatar(
          backgroundColor: awaitingReply
              ? colors.primary
              : colors.secondaryContainer,
          child: Icon(
            replyIcon,
            color: awaitingReply
                ? colors.onPrimary
                : colors.onSecondaryContainer,
          ),
        ),
        title: Text(
          ticket.subject,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: awaitingReply
              ? const TextStyle(fontWeight: FontWeight.w700)
              : null,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${ticket.category.emoji} ${_categoryLabel(l10n, ticket.category)} · ${ticket.userEmail}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              l10n.adminTicketCreated(_dateLabel(context, ticket.createdAt)),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _StatusBadge(status: ticket.status),
                Text(
                  replyLabel,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: l10n.adminDeleteTicket,
          onPressed: onDelete,
        ),
      ),
    );
  }
}

class AdminTicketDetailScreen extends StatefulWidget {
  const AdminTicketDetailScreen({
    required this.service,
    required this.ticket,
    super.key,
  });

  final AdminService service;
  final TicketModel ticket;

  @override
  State<AdminTicketDetailScreen> createState() =>
      _AdminTicketDetailScreenState();
}

class _AdminTicketDetailScreenState extends State<AdminTicketDetailScreen> {
  late final TextEditingController _replyController;
  late TicketStatus _status;

  /// Last state known to be stored in Firestore (the "saved" baseline).
  late TicketModel _ticket;
  late Future<AdminUserRecord?> _owner;
  StreamSubscription<TicketModel?>? _ticketSubscription;
  bool _saving = false;
  bool _deleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ticket = widget.ticket;
    _replyController = TextEditingController(text: _ticket.adminResponse ?? '')
      ..addListener(_onDraftChanged);
    _status = _ticket.status;
    _owner = _loadOwner();
    _ticketSubscription = widget.service
        .watchTicket(_ticket.ticketId)
        .listen(_onRemoteTicket, onError: (Object _) {});
  }

  @override
  void dispose() {
    unawaited(_ticketSubscription?.cancel());
    _replyController
      ..removeListener(_onDraftChanged)
      ..dispose();
    super.dispose();
  }

  Future<AdminUserRecord?> _loadOwner() async {
    try {
      return await widget.service.loadUserRecord(widget.ticket.userId);
    } on Object catch (_) {
      return null;
    }
  }

  void _onDraftChanged() {
    if (mounted) setState(() {});
  }

  TicketReplyStatus get _replyStatus => resolveTicketReplyStatus(
    savedResponse: _ticket.adminResponse,
    savedStatus: _ticket.status.firestoreValue,
    draftResponse: _replyController.text,
    draftStatus: _status.firestoreValue,
    repliedAt: _ticket.repliedAt,
    updatedAt: _ticket.updatedAtKnown ? _ticket.updatedAt : null,
    responseReadAt: _ticket.responseReadAt,
  );

  void _onRemoteTicket(TicketModel? remote) {
    if (remote == null || !mounted || _saving) return;
    final wasDirty = _replyStatus.isDirty;
    final sameReply =
        (remote.adminResponse ?? '').trim() ==
        (_ticket.adminResponse ?? '').trim();
    // Pending local writes report server timestamps as null; keep the
    // optimistic send date (and the cleared read receipt of a new reply)
    // until the server value arrives.
    final pendingReply =
        remote.repliedAt == null && sameReply && _ticket.repliedAt != null;
    final merged = pendingReply
        ? remote.copyWith(
            repliedAt: _ticket.repliedAt,
            responseReadAt: _ticket.responseReadAt,
            clearResponseReadAt: _ticket.responseReadAt == null,
          )
        : remote;
    setState(() {
      _ticket = merged;
      if (!wasDirty) _status = merged.status;
    });
    if (!wasDirty &&
        _replyController.text.trim() != (merged.adminResponse ?? '').trim()) {
      _replyController.text = merged.adminResponse ?? '';
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final previous = _ticket.adminResponse;
    final response = _replyController.text.trim();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.service.updateTicket(
        ticketId: _ticket.ticketId,
        status: _status,
        adminResponse: _replyController.text,
        previousResponse: previous,
      );
      if (!mounted) return;
      final now = DateTime.now();
      final replyChanged =
          response.isNotEmpty && response != (previous ?? '').trim();
      setState(() {
        _ticket = _ticket.copyWith(
          status: _status,
          adminResponse: response,
          updatedAt: now,
          repliedAt: replyChanged ? now : null,
          clearRepliedAt: response.isEmpty,
          // A new or removed reply has not been read yet; a status-only
          // change keeps the existing receipt.
          clearResponseReadAt: replyChanged || response.isEmpty,
        );
      });
      context.showAppSnackBar(SnackBar(content: Text(l10n.adminTicketSaved)));
    } on Object catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    if (!await _confirmTicketDelete(context, _ticket) || !mounted) return;
    setState(() => _deleting = true);
    final deleted = await _deleteTicket(context, widget.service, _ticket);
    if (!mounted) return;
    if (!deleted) {
      setState(() => _deleting = false);
    } else if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ticket = _ticket;
    final replyStatus = _replyStatus;
    final dirty = replyStatus.isDirty;
    final busy = _saving || _deleting;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminTicketDetails),
        actions: [
          IconButton(
            key: const Key('adminTicketDeleteButton'),
            icon: _deleting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.delete_outline),
            tooltip: l10n.adminDeleteTicket,
            onPressed: busy ? null : _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            ticket.subject,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          _InfoLine(
            label: l10n.adminTicketEmail,
            value: ticket.userEmail,
            icon: Icons.alternate_email,
          ),
          _InfoLine(
            label: l10n.adminTicketCategory,
            value:
                '${ticket.category.emoji} ${_categoryLabel(l10n, ticket.category)}',
            icon: Icons.sell_outlined,
          ),
          _InfoLine(
            label: l10n.adminTicketCreated(
              _dateLabel(context, ticket.createdAt),
            ),
            value: '',
            icon: Icons.schedule,
          ),
          const SizedBox(height: 10),
          _AdminTextBlock(
            title: l10n.adminTicketDescription,
            text: ticket.description,
          ),
          const SizedBox(height: 10),
          _TicketCreatorInfoCard(ticket: ticket, owner: _owner),
          if (ticket.imageUrl?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Text(
              l10n.adminTicketAttachment,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                ticket.imageUrl!,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const SizedBox(
                        height: 180,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _TicketReplyStatusBanner(status: replyStatus),
          const SizedBox(height: 12),
          DropdownButtonFormField<TicketStatus>(
            key: ValueKey('adminTicketStatus-${_status.name}'),
            initialValue: _status,
            decoration: InputDecoration(labelText: l10n.adminTicketStatusField),
            items: TicketStatus.values
                .map(
                  (status) => DropdownMenuItem(
                    value: status,
                    child: Text(_statusLabel(l10n, status)),
                  ),
                )
                .toList(),
            onChanged: busy
                ? null
                : (value) {
                    if (value != null) setState(() => _status = value);
                  },
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('adminTicketReplyField'),
            controller: _replyController,
            enabled: !busy,
            minLines: 4,
            maxLines: null,
            decoration: InputDecoration(
              labelText: l10n.adminSupportReply,
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            _InlineError(message: l10n.adminLoadError(_error!)),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('adminTicketSaveButton'),
            onPressed: busy || !dirty ? null : _save,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(dirty ? Icons.save_outlined : Icons.check),
            label: Text(
              dirty ? l10n.adminSaveTicket : l10n.adminTicketSavedState,
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketReplyStatusBanner extends StatelessWidget {
  const _TicketReplyStatusBanner({required this.status});

  final TicketReplyStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final (color, icon, title, hint) = switch (status.state) {
      TicketReplyState.notSent => (
        colors.outline,
        Icons.outgoing_mail,
        l10n.adminReplyNotSent,
        l10n.adminReplyNotSentHint,
      ),
      TicketReplyState.unsavedChanges => (
        Colors.amber,
        Icons.edit_note,
        l10n.adminReplyUnsaved,
        l10n.adminReplyUnsavedHint,
      ),
      TicketReplyState.sent => (
        Colors.green,
        Icons.mark_email_read_outlined,
        status.sentAt == null
            ? l10n.adminReplySentAt(l10n.adminNoData)
            : status.sentAtApproximate
            ? l10n.adminReplySentApprox(_dateLabel(context, status.sentAt!))
            : l10n.adminReplySentAt(_dateLabel(context, status.sentAt!)),
        null,
      ),
    };
    return Container(
      key: const Key('adminTicketReplyStatus'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (hint != null) ...[
                  const SizedBox(height: 2),
                  Text(hint, style: Theme.of(context).textTheme.bodySmall),
                ],
                if (status.state == TicketReplyState.sent) ...[
                  const SizedBox(height: 6),
                  if (status.isRead)
                    Row(
                      key: const Key('adminTicketReadBadge'),
                      children: [
                        Icon(Icons.done_all, size: 16, color: colors.primary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            l10n.adminReplyRead(
                              _dateLabel(context, status.readAt!),
                            ),
                            style: TextStyle(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    )
                  else if (status.readUnknown)
                    Text(
                      l10n.adminReplyReadUnknown,
                      key: const Key('adminTicketReadUnknown'),
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  else
                    Text(
                      l10n.adminReplyUnread,
                      key: const Key('adminTicketUnread'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketCreatorInfoCard extends StatelessWidget {
  const _TicketCreatorInfoCard({required this.ticket, required this.owner});

  final TicketModel ticket;
  final Future<AdminUserRecord?> owner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String info(String key) => ticket.deviceInfo[key]?.trim() ?? '';
    final appVersion = info('appVersion');
    final os = info('os');
    final model = info('model');
    return Card(
      key: const Key('adminTicketCreatorInfo'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.adminTicketDevice,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            if (appVersion.isNotEmpty)
              _InfoLine(
                label: l10n.adminAppVersion,
                value: _versionLabel(appVersion),
                icon: Icons.new_releases_outlined,
              ),
            if (os.isNotEmpty)
              _InfoLine(
                label: l10n.adminPlatform,
                value: os,
                icon: Icons.devices_other_outlined,
              ),
            if (model.isNotEmpty)
              _InfoLine(
                label: l10n.adminDeviceModel,
                value: model,
                icon: Icons.smartphone_outlined,
              ),
            FutureBuilder<AdminUserRecord?>(
              future: owner,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: LinearProgressIndicator(),
                  );
                }
                final user = snapshot.data;
                if (user == null) {
                  return _InfoLine(
                    label: l10n.adminTicketUserUnavailable,
                    value: '',
                    icon: Icons.person_off_outlined,
                  );
                }
                return _InfoLine(
                  label: l10n.adminUsageSummary,
                  value: _usageSummary(context, user, DateTime.now()),
                  icon: Icons.insights_outlined,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class AdminUsersTab extends StatefulWidget {
  const AdminUsersTab({required this.service, super.key});

  final AdminService service;

  @override
  State<AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends State<AdminUsersTab> {
  final _searchController = TextEditingController();
  late Future<List<AdminUserRecord>> _users;
  AdminUserSort _sort = AdminUserSort.lastActive;
  UserActivitySegment? _segment;

  @override
  void initState() {
    super.initState();
    _users = widget.service.loadUsers(sort: _sort);
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    labelText: l10n.adminSearchUsers,
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: MaterialLocalizations.of(context)
                                .deleteButtonTooltip,
                            onPressed: _searchController.clear,
                            icon: const Icon(Icons.clear),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 190,
                child: DropdownButtonFormField<AdminUserSort>(
                  initialValue: _sort,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.adminSortUsers),
                  items: [
                    DropdownMenuItem(
                      value: AdminUserSort.lastActive,
                      child: Text(l10n.adminSortLastActive),
                    ),
                    DropdownMenuItem(
                      value: AdminUserSort.newest,
                      child: Text(l10n.adminSortNewest),
                    ),
                    DropdownMenuItem(
                      value: AdminUserSort.alphabetical,
                      child: Text(l10n.adminSortAlphabetical),
                    ),
                    DropdownMenuItem(
                      value: AdminUserSort.activity,
                      child: Text(l10n.adminSortActivity),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null || value == _sort) return;
                    setState(() {
                      _sort = value;
                      _users = widget.service.loadUsers(sort: value);
                    });
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<AdminUserRecord>>(
            future: _users,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return _AdminErrorState(
                  message: l10n.adminLoadError(snapshot.error.toString()),
                  onRetry: () => setState(
                    () => _users = widget.service.loadUsers(sort: _sort),
                  ),
                );
              }
              final now = DateTime.now();
              final allUsers = snapshot.data ?? const <AdminUserRecord>[];
              final summary = AdminActivitySummary.fromSegments(
                allUsers.map((user) => user.activitySegmentAt(now)),
              );
              final query = _searchController.text.trim().toLowerCase();
              final users =
                  filterAdminUsersBySegment(allUsers, _segment, now: now)
                      .where(
                        (user) =>
                            query.isEmpty ||
                            user.email.toLowerCase().contains(query) ||
                            user.displayName.toLowerCase().contains(query),
                      )
                      .toList();
              return Column(
                children: [
                  _ActivitySummaryBar(
                    summary: summary,
                    selected: _segment,
                    onSelected: (segment) => setState(() => _segment = segment),
                  ),
                  Expanded(
                    child: users.isEmpty
                        ? Center(
                            child: Text(
                              _segment == null || allUsers.isEmpty
                                  ? l10n.adminNoUsers
                                  : l10n.adminNoUsersInSegment,
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: users.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final user = users[index];
                              return _AdminUserTile(
                                user: user,
                                now: now,
                                onTap: () async {
                                  await Navigator.push<void>(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) => AdminUserDetailScreen(
                                        service: widget.service,
                                        user: user,
                                      ),
                                    ),
                                  );
                                  if (mounted) {
                                    setState(
                                      () => _users = widget.service.loadUsers(
                                        sort: _sort,
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ActivitySummaryBar extends StatelessWidget {
  const _ActivitySummaryBar({
    required this.summary,
    required this.selected,
    required this.onSelected,
  });

  final AdminActivitySummary summary;
  final UserActivitySegment? selected;
  final ValueChanged<UserActivitySegment?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = <(UserActivitySegment?, String, int)>[
      (null, l10n.adminSummaryAll, summary.total),
      (UserActivitySegment.regular, l10n.adminSummaryRegular, summary.regular),
      (
        UserActivitySegment.occasional,
        l10n.adminSummaryOccasional,
        summary.occasional,
      ),
      (UserActivitySegment.oneTime, l10n.adminSummaryOneTime, summary.oneTime),
      (UserActivitySegment.newUser, l10n.adminSummaryNew, summary.newUsers),
      if (summary.unknown > 0)
        (
          UserActivitySegment.unknown,
          l10n.adminSegmentUnknown,
          summary.unknown,
        ),
    ];
    Widget tile((UserActivitySegment?, String, int) entry, {bool compact = false}) {
      final (segment, label, count) = entry;
      return _SegmentStat(
        key: Key('adminSegmentFilter-${segment?.name ?? 'all'}'),
        label: label,
        count: count,
        color: segment == null
            ? Theme.of(context).colorScheme.primary
            : _segmentColor(segment),
        selected: selected == segment,
        compact: compact,
        onTap: () => onSelected(segment),
      );
    }

    // The four headline counters share the width evenly so none of them is
    // clipped on narrow phones; the remaining segments go to a second row.
    final primary = entries.take(4).toList();
    final extra = entries.skip(4).toList();
    return Padding(
      key: const Key('adminActivitySummary'),
      padding: const EdgeInsets.fromLTRB(12, 0, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < primary.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: tile(primary[i], compact: true)),
              ],
              _legend(context, l10n),
            ],
          ),
          if (extra.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final entry in extra) tile(entry)],
            ),
          ],
        ],
      ),
    );
  }

  Widget _legend(BuildContext context, AppLocalizations l10n) {
    return Tooltip(
            message: l10n.adminSegmentLegend(
              kActivityNewUserDays,
              kActivityRegularMinDays,
              kActivityRegularRecentDays,
            ),
            triggerMode: TooltipTriggerMode.tap,
            showDuration: const Duration(seconds: 8),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.info_outline, size: 20),
            ),
          );
  }
}

class _SegmentStat extends StatelessWidget {
  const _SegmentStat({
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final String label;
  final int count;
  final Color color;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: BoxConstraints(minWidth: compact ? 0 : 78),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 4 : 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: selected ? 0.24 : 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withValues(alpha: selected ? 0.9 : 0.25),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$count',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: color, fontWeight: FontWeight.w800),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentBadge extends StatelessWidget {
  const _SegmentBadge({required this.segment});

  final UserActivitySegment segment;

  @override
  Widget build(BuildContext context) {
    final color = _segmentColor(segment);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        _segmentLabel(AppLocalizations.of(context)!, segment),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AdminUserTile extends StatelessWidget {
  const _AdminUserTile({
    required this.user,
    required this.now,
    required this.onTap,
  });

  final AdminUserRecord user;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isPro = user.isProActiveAt(now);
    final name = user.displayName.trim().isEmpty
        ? user.email
        : user.displayName;
    final email = user.email.trim();
    final showEmailRow =
        email.isNotEmpty && name.trim().toLowerCase() != email.toLowerCase();
    final segment = user.activitySegmentAt(now);
    final meta = _userMetaLine(l10n, user);
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
        ),
        title: Text(
          name.isEmpty ? l10n.adminNameUnavailable : name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showEmailRow)
              Text(email, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              '${l10n.adminRegisteredAt}: ${_optionalDateLabel(context, user.createdAt, l10n.adminNoData)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${l10n.adminLastActiveAt}: ${_optionalDateLabel(context, user.lastActiveAt, l10n.adminNoData)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _SegmentBadge(segment: segment),
                if (segment != UserActivitySegment.unknown)
                  Text(
                    _activeDaysLabel(l10n, user),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            if (meta.isNotEmpty)
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        isThreeLine: true,
        trailing: _PlanBadge(isPro: isPro),
      ),
    );
  }
}

class AdminUserDetailScreen extends StatefulWidget {
  const AdminUserDetailScreen({
    required this.service,
    required this.user,
    super.key,
  });

  final AdminService service;
  final AdminUserRecord user;

  @override
  State<AdminUserDetailScreen> createState() => _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends State<AdminUserDetailScreen> {
  late bool _isPro;
  late DateTime? _expiry;
  late String _plan;
  late Future<List<AdminInvitedUser>> _invitedUsers;
  late Future<List<String>> _authProviders;
  bool _updating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isPro = widget.user.isProActiveAt(DateTime.now());
    _expiry = widget.user.proExpiryDate;
    _plan = widget.user.subscriptionPlan;
    _invitedUsers = widget.service.loadInvitedUsers(widget.user.id);
    _authProviders = widget.service.loadAuthProviders(widget.user.id);
  }

  DateTime? _expiryFor(_ProGrantPeriod period) {
    final now = DateTime.now();
    return switch (period) {
      _ProGrantPeriod.day1 => now.add(const Duration(hours: 24)),
      _ProGrantPeriod.days7 => now.add(const Duration(days: 7)),
      _ProGrantPeriod.days14 => now.add(const Duration(days: 14)),
      _ProGrantPeriod.month => _addMonths(now, 1),
      _ProGrantPeriod.year => DateTime(
        now.year + 1,
        now.month,
        now.day,
        now.hour,
        now.minute,
        now.second,
      ),
      _ProGrantPeriod.indefinite => null,
    };
  }

  DateTime _addMonths(DateTime date, int months) {
    final monthIndex = date.month - 1 + months;
    final year = date.year + monthIndex ~/ 12;
    final month = monthIndex % 12 + 1;
    final lastDay = DateUtils.getDaysInMonth(year, month);
    return DateTime(
      year,
      month,
      math.min(date.day, lastDay),
      date.hour,
      date.minute,
      date.second,
    );
  }

  Future<void> _grantPro() async {
    final l10n = AppLocalizations.of(context)!;
    final period = await showModalBottomSheet<_ProGrantPeriod>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text(
                l10n.adminGrantDuration,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final period in _ProGrantPeriod.values)
              ListTile(
                leading: const Icon(Icons.schedule_outlined),
                title: Text(_periodLabel(l10n, period)),
                onTap: () => Navigator.pop(context, period),
              ),
          ],
        ),
      ),
    );
    if (period == null || !mounted) return;
    final expiry = _expiryFor(period);
    setState(() {
      _updating = true;
      _error = null;
    });
    try {
      await widget.service.grantPro(userId: widget.user.id, expiresAt: expiry);
      if (!mounted) return;
      setState(() {
        _isPro = true;
        _expiry = expiry;
        _plan = 'manual';
      });
      context.showAppSnackBar(SnackBar(content: Text(l10n.adminGrantSuccess)));
    } on Object catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _revokePro() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.adminConfirmRevokeTitle),
        content: Text(l10n.adminConfirmRevokeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.adminCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.adminConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _updating = true;
      _error = null;
    });
    try {
      await widget.service.revokePro(widget.user.id);
      if (!mounted) return;
      setState(() {
        _isPro = false;
        _expiry = null;
        _plan = '';
      });
      context.showAppSnackBar(SnackBar(content: Text(l10n.adminRevokeSuccess)));
    } on Object catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _sendPasswordReset() async {
    final l10n = AppLocalizations.of(context)!;
    if (widget.user.email.trim().isEmpty) {
      setState(() => _error = l10n.adminEmailUnavailable);
      return;
    }
    setState(() {
      _updating = true;
      _error = null;
    });
    try {
      final providers = await _authProviders;
      if (!providers.contains('password')) {
        throw AdminServiceException(l10n.adminPasswordResetGoogleOnly);
      }
      await widget.service.sendPasswordReset(widget.user.email);
      if (mounted) {
        context.showAppSnackBar(
          SnackBar(content: Text(l10n.adminPasswordResetSent)),
        );
      }
    } on AdminServiceException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = l10n.adminLoadError(error.toString()));
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context)!;
    final firstConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.warning_amber_rounded,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: Text(l10n.adminDeleteAccountTitle),
        content: Text(l10n.adminDeleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.adminCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.adminDeleteAccount),
          ),
        ],
      ),
    );
    if (firstConfirmed != true || !mounted) return;
    final secondConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminDeleteAccountSecondTitle),
        content: Text(
          l10n.adminDeleteAccountSecondBody(
            widget.user.email.isEmpty ? widget.user.id : widget.user.email,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.adminCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.adminConfirm),
          ),
        ],
      ),
    );
    if (secondConfirmed != true || !mounted) return;

    setState(() {
      _updating = true;
      _error = null;
    });
    try {
      await widget.service.deleteUserAccount(widget.user.id);
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.adminDeleteAccountSuccess)),
      );
      Navigator.pop(context);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = l10n.adminLoadError(error.toString()));
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final displayName = widget.user.displayName.trim().isEmpty
        ? l10n.adminNameUnavailable
        : widget.user.displayName;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminUserDetails)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  _InfoLine(
                    label: l10n.adminUserEmail,
                    value: widget.user.email,
                    icon: Icons.alternate_email,
                  ),
                  _InfoLine(
                    label: l10n.adminRegisteredAt,
                    value: _optionalDateLabel(
                      context,
                      widget.user.createdAt,
                      l10n.adminNoData,
                    ),
                    icon: Icons.person_add_alt_1_outlined,
                  ),
                  _InfoLine(
                    label: l10n.adminLastActiveAt,
                    value: _optionalDateLabel(
                      context,
                      widget.user.lastActiveAt,
                      l10n.adminNoData,
                    ),
                    icon: Icons.schedule_outlined,
                  ),
                  _InfoLine(
                    label: l10n.adminActivitySegment,
                    value: [
                      _segmentLabel(
                        l10n,
                        widget.user.activitySegmentAt(DateTime.now()),
                      ),
                      if (widget.user.activeDaysEstimate > 0)
                        _activeDaysLabel(l10n, widget.user),
                    ].join(' · '),
                    icon: Icons.insights_outlined,
                  ),
                  if (widget.user.appVersion.isNotEmpty)
                    _InfoLine(
                      label: l10n.adminAppVersion,
                      value: _versionLabel(widget.user.appVersion),
                      icon: Icons.new_releases_outlined,
                    ),
                  if (widget.user.platform.isNotEmpty)
                    _InfoLine(
                      label: l10n.adminPlatform,
                      value: widget.user.platform,
                      icon: Icons.devices_other_outlined,
                    ),
                  if (widget.user.tanksCount != null)
                    _InfoLine(
                      label: l10n.adminTanksCount(widget.user.tanksCount!),
                      value: '',
                      icon: Icons.water_outlined,
                    ),
                  _InfoLine(
                    label: l10n.adminSubscriptionPlan,
                    value: _plan.isEmpty
                        ? (_isPro ? l10n.adminProPlan : l10n.adminFreePlan)
                        : _plan,
                    icon: Icons.workspace_premium_outlined,
                  ),
                  _InfoLine(
                    label: _expiry == null
                        ? l10n.adminNoExpiry
                        : l10n.adminExpiryDate(_dateLabel(context, _expiry!)),
                    value: '',
                    icon: Icons.event_outlined,
                  ),
                  _InfoLine(
                    label: l10n.adminReferralsCount(
                      widget.user.successfulReferralsCount,
                    ),
                    value: '',
                    icon: Icons.card_giftcard_outlined,
                  ),
                  const SizedBox(height: 12),
                  if (_updating)
                    const Center(child: CircularProgressIndicator())
                  else
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: _grantPro,
                          icon: const Icon(Icons.workspace_premium_outlined),
                          label: Text(l10n.adminGrantPro),
                        ),
                        if (_isPro)
                          OutlinedButton.icon(
                            onPressed: _revokePro,
                            icon: const Icon(Icons.remove_circle_outline),
                            label: Text(l10n.adminRevokePro),
                          ),
                        OutlinedButton.icon(
                          onPressed: _sendPasswordReset,
                          icon: const Icon(Icons.lock_reset_outlined),
                          label: Text(l10n.adminSendPasswordReset),
                        ),
                        OutlinedButton.icon(
                          onPressed: _deleteAccount,
                          icon: Icon(
                            Icons.delete_forever_outlined,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          label: Text(
                            l10n.adminDeleteAccount,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  FutureBuilder<List<String>>(
                    future: _authProviders,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting ||
                          !snapshot.hasError) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: _InlineError(
                          message: l10n.adminAccountProvidersLoadError,
                        ),
                      );
                    },
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    _InlineError(message: l10n.adminLoadError(_error!)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AdminSubscriptionPaymentCard(user: widget.user, fallbackPlan: _plan),
          const SizedBox(height: 16),
          Text(
            l10n.adminInvitedUsers,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<AdminInvitedUser>>(
            future: _invitedUsers,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError) {
                return _InlineError(
                  message: l10n.adminLoadError(snapshot.error.toString()),
                );
              }
              final invited = snapshot.data ?? const <AdminInvitedUser>[];
              if (invited.isEmpty) return Text(l10n.adminNoInvitedUsers);
              return Column(
                children: [
                  for (final person in invited)
                    Card(
                      child: ListTile(
                        leading: Icon(
                          person.isCompleted
                              ? Icons.check_circle_outline
                              : Icons.hourglass_empty,
                        ),
                        title: Text(
                          person.displayName.trim().isEmpty
                              ? (person.email.isEmpty
                                    ? l10n.adminNameUnavailable
                                    : person.email)
                              : person.displayName,
                        ),
                        subtitle: Text(person.email),
                        trailing: Text(
                          person.isCompleted
                              ? l10n.adminReferralCompleted
                              : l10n.adminReferralPending,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class AdminSubscriptionPaymentCard extends StatelessWidget {
  const AdminSubscriptionPaymentCard({
    required this.user,
    this.fallbackPlan,
    super.key,
  });

  final AdminUserRecord user;
  final String? fallbackPlan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final title = Text(
              l10n.adminSubscriptionPaymentTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            );
            final badge = _SubscriptionLifecycleBadge(user: user);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (constraints.maxWidth >= 440)
                  Row(
                    children: [
                      Expanded(child: title),
                      const SizedBox(width: 12),
                      badge,
                    ],
                  )
                else ...[
                  title,
                  const SizedBox(height: 10),
                  badge,
                ],
                const SizedBox(height: 14),
                _InfoLine(
                  label: l10n.adminPurchasedAt,
                  value: _optionalDateLabel(
                    context,
                    user.purchasedAt,
                    user.isPro
                        ? l10n.adminNoGooglePlayPurchase
                        : l10n.adminNoData,
                  ),
                  icon: Icons.shopping_bag_outlined,
                ),
                _InfoLine(
                  label: l10n.adminSubscriptionPlan,
                  value: _subscriptionPlanLabel(
                    l10n,
                    user.normalizedSubscriptionPlan,
                    fallback: fallbackPlan,
                  ),
                  icon: Icons.calendar_month_outlined,
                ),
                _InfoLine(
                  label: l10n.adminValidUntil,
                  value: _optionalDateLabel(
                    context,
                    user.proExpiryDate,
                    l10n.adminNoExpiry,
                  ),
                  icon: Icons.event_available_outlined,
                ),
                _InfoLine(
                  label: l10n.adminLastVerified,
                  value: _optionalDateLabel(
                    context,
                    user.lastVerifiedAt,
                    l10n.adminNoData,
                  ),
                  icon: Icons.verified_outlined,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${l10n.adminOrderId}: '
                        '${user.orderId.isEmpty ? l10n.adminNoData : user.orderId}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (user.orderId.isNotEmpty)
                      IconButton(
                        tooltip: l10n.adminCopyOrderId,
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: user.orderId),
                          );
                          if (!context.mounted) return;
                          context.showAppSnackBar(
                            SnackBar(content: Text(l10n.adminOrderIdCopied)),
                          );
                        },
                        icon: const Icon(Icons.copy_outlined, size: 18),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

enum _ProGrantPeriod { day1, days7, days14, month, year, indefinite }

String _periodLabel(AppLocalizations l10n, _ProGrantPeriod period) =>
    switch (period) {
      _ProGrantPeriod.day1 => l10n.adminDuration1Day,
      _ProGrantPeriod.days7 => l10n.adminDuration7Days,
      _ProGrantPeriod.days14 => l10n.adminDuration14Days,
      _ProGrantPeriod.month => l10n.adminDuration1Month,
      _ProGrantPeriod.year => l10n.adminDuration1Year,
      _ProGrantPeriod.indefinite => l10n.adminDurationIndefinite,
    };

class _PaymentBadge extends StatelessWidget {
  const _PaymentBadge({required this.state});

  final AdminPaymentState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, icon, color) = switch (state) {
      AdminPaymentState.googlePlay => (
        l10n.adminPaymentGooglePlay,
        Icons.verified,
        Colors.green,
      ),
      AdminPaymentState.trial => (
        l10n.adminPaymentTrial,
        Icons.timer_outlined,
        Colors.blue,
      ),
      AdminPaymentState.granted => (
        l10n.adminPaymentGranted,
        Icons.admin_panel_settings_outlined,
        Colors.amber.shade800,
      ),
      AdminPaymentState.unsynced => (
        l10n.adminPaymentUnsynced,
        Icons.sync_problem_outlined,
        Colors.orange.shade800,
      ),
      AdminPaymentState.expiredOrUnpaid => (
        l10n.adminPaymentExpired,
        Icons.cancel_outlined,
        Theme.of(context).colorScheme.error,
      ),
    };
    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: Icon(icon, size: 16, color: color),
      // Keeps the avatar from widening when the label wraps.
      avatarBoxConstraints: const BoxConstraints.tightFor(
        width: 24,
        height: 24,
      ),
      label: Text(label, softWrap: true, maxLines: 3),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide(color: color.withValues(alpha: 0.35)),
    );
  }
}

class _SubscriptionLifecycleBadge extends StatelessWidget {
  const _SubscriptionLifecycleBadge({required this.user});

  final AdminUserRecord user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final expiry = user.proExpiryDate;
    // No expiry date is normal for lifetime access and indefinite grants.
    if (expiry == null || !expiry.isAfter(now)) {
      return _PaymentBadge(state: user.paymentStateAt(now));
    }
    final (label, icon, color) = user.isCanceled
        ? (
            l10n.adminCanceledActiveUntil(_shortDate(expiry)),
            Icons.cancel_schedule_send_outlined,
            Colors.orange.shade800,
          )
        : user.expiresWithinSevenDays(now)
        ? (l10n.adminExpiringSoon, Icons.timer_outlined, Colors.orange.shade800)
        : (null, null, null);
    if (label == null) {
      return _PaymentBadge(state: user.paymentStateAt(now));
    }
    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label),
      backgroundColor: color!.withValues(alpha: 0.1),
      side: BorderSide(color: color.withValues(alpha: 0.35)),
    );
  }
}

String _remainingProLabel(AppLocalizations l10n, Duration duration) {
  if (duration.inDays > 0) {
    return l10n.adminTimeRemainingDays(
      duration.inDays,
      duration.inHours.remainder(24),
    );
  }
  return l10n.adminTimeRemainingHours(
    duration.inHours,
    duration.inMinutes.remainder(60),
  );
}

String _shortDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.'
    '${date.month.toString().padLeft(2, '0')}.${date.year}';

String _subscriptionPlanLabel(
  AppLocalizations l10n,
  AdminSubscriptionPlan plan, {
  String? fallback,
}) => switch (plan) {
  AdminSubscriptionPlan.monthly => l10n.adminPlanMonthly,
  AdminSubscriptionPlan.yearly => l10n.adminPlanYearly,
  AdminSubscriptionPlan.other =>
    fallback?.trim().isNotEmpty == true ? fallback! : l10n.adminNoData,
};

class _AdminRouteGuard extends StatefulWidget {
  const _AdminRouteGuard({required this.title, required this.message});

  final String title;
  final String message;

  @override
  State<_AdminRouteGuard> createState() => _AdminRouteGuardState();
}

class _AdminRouteGuardState extends State<_AdminRouteGuard> {
  var _redirectStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirect());
  }

  void _redirect() {
    if (!mounted || _redirectStarted) return;
    _redirectStarted = true;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
      return;
    }
    final destination = FirebaseAuth.instance.currentUser == null
        ? '/login'
        : '/dashboard';
    navigator.pushNamedAndRemoveUntil(destination, (_) => false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 32),
            const SizedBox(height: 12),
            Text(widget.message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    ),
  );
}

class _AdminErrorState extends StatelessWidget {
  const _AdminErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 36),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(AppLocalizations.of(context)!.adminRetry),
          ),
        ],
      ),
    ),
  );
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Text(
    message,
    style: TextStyle(color: Theme.of(context).colorScheme.error),
  );
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value.isEmpty ? label : '$label: $value',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    ),
  );
}

class _AdminTextBlock extends StatelessWidget {
  const _AdminTextBlock({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SelectableText(text),
        ],
      ),
    ),
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final TicketStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      TicketStatus.open => Colors.orange,
      TicketStatus.inProgress => Colors.blue,
      TicketStatus.resolved => Colors.green,
      TicketStatus.closed => Colors.grey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(AppLocalizations.of(context)!, status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PlanBadge extends StatelessWidget {
  const _PlanBadge({required this.isPro});

  final bool isPro;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: Icon(
        isPro ? Icons.workspace_premium : Icons.person_outline,
        size: 16,
      ),
      label: Text(
        isPro
            ? AppLocalizations.of(context)!.adminProPlan
            : AppLocalizations.of(context)!.adminFreePlan,
      ),
      backgroundColor: isPro
          ? colors.tertiaryContainer
          : colors.surfaceContainerHighest,
      side: BorderSide.none,
    );
  }
}

String _statusLabel(AppLocalizations l10n, TicketStatus status) =>
    switch (status) {
      TicketStatus.open => l10n.adminStatusOpen,
      TicketStatus.inProgress => l10n.adminStatusInProgress,
      TicketStatus.resolved => l10n.adminStatusResolved,
      TicketStatus.closed => l10n.adminStatusClosed,
    };

IconData _partnerIcon(PartnerCategory category) => switch (category) {
  PartnerCategory.creator => Icons.play_circle_outline,
  PartnerCategory.shop => Icons.storefront_outlined,
  PartnerCategory.breeder => Icons.set_meal_outlined,
  PartnerCategory.unknown => Icons.handshake_outlined,
};

String _partnerCategoryLabel(AppLocalizations l10n, PartnerCategory category) =>
    switch (category) {
      PartnerCategory.creator => l10n.partnerCreator,
      PartnerCategory.shop => l10n.partnerShop,
      PartnerCategory.breeder => l10n.partnerBreeder,
      PartnerCategory.unknown => l10n.partnersTitle,
    };

String _categoryLabel(AppLocalizations l10n, TicketCategory category) =>
    switch (category) {
      TicketCategory.bug => l10n.ticketBugCategory.replaceFirst('🐛 ', ''),
      TicketCategory.feature => l10n.ticketFeatureCategory.replaceFirst(
        '💡 ',
        '',
      ),
      TicketCategory.subscription =>
        l10n.ticketSubscriptionCategory.replaceFirst('💳 ', ''),
      TicketCategory.business => l10n.ticketBusinessCategory.replaceFirst(
        '🤝 ',
        '',
      ),
      TicketCategory.other => l10n.ticketOtherCategory.replaceFirst('❓ ', ''),
    };

String _dateLabel(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
        .add_jm()
        .format(date.toLocal());

String _optionalDateLabel(
  BuildContext context,
  DateTime? date,
  String fallback,
) => date == null ? fallback : _dateLabel(context, date);

Color _segmentColor(UserActivitySegment segment) => switch (segment) {
  UserActivitySegment.regular => Colors.green,
  UserActivitySegment.occasional => Colors.lightBlue,
  UserActivitySegment.oneTime => Colors.orange,
  UserActivitySegment.newUser => Colors.purpleAccent,
  UserActivitySegment.unknown => Colors.grey,
};

String _segmentLabel(AppLocalizations l10n, UserActivitySegment segment) =>
    switch (segment) {
      UserActivitySegment.regular => l10n.adminSegmentRegular,
      UserActivitySegment.occasional => l10n.adminSegmentOccasional,
      UserActivitySegment.oneTime => l10n.adminSegmentOneTime,
      UserActivitySegment.newUser => l10n.adminSegmentNew,
      UserActivitySegment.unknown => l10n.adminSegmentUnknown,
    };

String _activeDaysLabel(AppLocalizations l10n, AdminUserRecord user) =>
    user.hasExactActiveDays
    ? l10n.adminActiveDays(user.activeDaysEstimate)
    : l10n.adminActiveDaysEstimated(user.activeDaysEstimate);

String _versionLabel(String version) {
  final trimmed = version.trim();
  return trimmed.toLowerCase().startsWith('v') ? trimmed : 'v$trimmed';
}

String _userMetaLine(AppLocalizations l10n, AdminUserRecord user) => [
  if (user.appVersion.isNotEmpty) _versionLabel(user.appVersion),
  if (user.platform.isNotEmpty) user.platform,
  if (user.tanksCount != null) l10n.adminTanksCount(user.tanksCount!),
].join(' · ');

String _usageSummary(BuildContext context, AdminUserRecord user, DateTime now) {
  final l10n = AppLocalizations.of(context)!;
  return [
    user.isProActiveAt(now) ? l10n.adminProPlan : l10n.adminFreePlan,
    if (user.tanksCount != null) l10n.adminTanksCount(user.tanksCount!),
    _segmentLabel(l10n, user.activitySegmentAt(now)),
    if (user.activeDaysEstimate > 0) _activeDaysLabel(l10n, user),
    if (user.appVersion.isNotEmpty && user.platform.isNotEmpty)
      '${_versionLabel(user.appVersion)} (${user.platform})',
  ].join(' · ');
}
