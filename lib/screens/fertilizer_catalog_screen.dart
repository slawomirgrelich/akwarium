import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../aquarium_calculators_screen.dart';
import '../l10n/app_localizations.dart';
import '../models/fertilizer_item.dart';
import '../services/fertilizer_catalog_service.dart';
import '../services/pro_access_service.dart';
import '../utils/app_snackbar.dart';
import '../utils/firebase_runtime.dart';
import '../widgets/fertilizer_item_form.dart';
import '../widgets/pro_paywall_dialog.dart';
import '../models/paywall_telemetry_models.dart';

class FertilizerCatalogScreen extends StatefulWidget {
  const FertilizerCatalogScreen({this.service, this.initialSolution, super.key});
  final FertilizerCatalogService? service;
  final FertilizerSolution? initialSolution;

  @override
  State<FertilizerCatalogScreen> createState() => _FertilizerCatalogScreenState();
}

class _FertilizerCatalogScreenState extends State<FertilizerCatalogScreen> {
  late final _users = safeFirebaseUserChanges('fertilizerCatalog');

  @override
  Widget build(BuildContext context) {
    if (widget.service case final service?) {
      return _Catalog(service: service, initialSolution: widget.initialSolution);
    }
    return StreamBuilder<User?>(
      stream: _users,
      initialData: safeFirebaseCurrentUser('fertilizerCatalog'),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(AppLocalizations.of(context)!.fertilizerCatalogTitle)),
            body: Center(child: Text(
                AppLocalizations.of(context)!.fertilizerCatalogErrorGeneric)),
          );
        }
        final userId = snapshot.data?.uid;
        return _Catalog(
          key: ValueKey(userId),
          userId: userId,
          initialSolution: widget.initialSolution,
        );
      },
    );
  }
}

class _Catalog extends StatefulWidget {
  const _Catalog({this.userId, this.service, this.initialSolution, super.key});
  final String? userId;
  final FertilizerCatalogService? service;
  final FertilizerSolution? initialSolution;

  @override
  State<_Catalog> createState() => _CatalogState();
}

class _CatalogState extends State<_Catalog> {
  late final FertilizerCatalogService _service;
  String _search = '';
  FertilizerCategory? _category;
  bool _showArchived = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final pro = context.read<ProAccessService>();
    _service = widget.service ?? FertilizerCatalogService(
      userId: widget.userId,
      isPro: () => pro.isProUser,
      remote: widget.userId == null ? null
          : FirestoreFertilizerCatalogRemote(userId: widget.userId!),
    );
    unawaited(_start());
  }

  Future<void> _start() async {
    try {
      await _service.initialize();
      if (!mounted) return;
      if (widget.initialSolution case final solution?) {
        await _edit(solution: solution);
      }
    } on Object catch (error) {
      // The service retains and displays initialization errors.
      debugPrint('Fertilizer catalog initialization failed: $error');
    }
  }

  @override
  void dispose() {
    if (widget.service == null) _service.dispose();
    super.dispose();
  }

  void _showError(Object error) {
    final l10n = AppLocalizations.of(context)!;
    context.showAppSnackBar(SnackBar(content: Text(
      error is FertilizerLimitException
          ? l10n.fertilizerCatalogLimit
          : l10n.fertilizerCatalogErrorGeneric,
    )));
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit({FertilizerItem? item, FertilizerSolution? solution}) async {
    if (item == null && !_service.canAddActive) {
      _showError(const FertilizerLimitException());
      return;
    }
    final now = DateTime.now();
    final draft = item ?? FertilizerItem(
      id: '',
      name: solution?.saltName ?? '',
      createdAt: now,
      updatedAt: now,
      category: solution == null ? FertilizerCategory.other
          : solution.element == 'Fe' ? FertilizerCategory.micro : FertilizerCategory.macro,
      mode: solution == null ? FertilizerMode.readyMade : FertilizerMode.solution,
      solution: solution,
    );
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => FertilizerItemForm(
        item: draft,
        onSave: (value) async { await _service.save(value); },
      ),
    ));
  }

  Future<void> _fromCalculator() async {
    if (!context.read<ProAccessService>().isProUser) {
      await ProPaywallDialog.show(context, source: PaywallSource.fertilizerCatalog);
      return;
    }
    final solution = await Navigator.of(context).push<FertilizerSolution>(
      MaterialPageRoute(builder: (_) =>
        const AquariumCalculatorsScreen(solutionPicker: true)),
    );
    if (solution != null && mounted) await _edit(solution: solution);
  }

  Future<void> _delete(FertilizerItem item) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteAction),
        content: Text(l10n.fertilizerCatalogDeletePrompt(item.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.deleteAction)),
        ],
      ),
    );
    if (confirmed == true && mounted) await _run(() => _service.delete(item.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isPro = context.watch<ProAccessService>().isProUser;
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final items = _service.items.where((item) =>
          (_showArchived || !item.isArchived) &&
          (_category == null || item.category == _category) &&
          item.name.toLowerCase().contains(_search.toLowerCase())).toList();
        return Scaffold(
          appBar: AppBar(title: Text(l10n.fertilizerCatalogTitle)),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (!isPro) Card(child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.fertilizerCatalogFreeInfo(
                          _service.activeCount, ProAccessService.freeFertilizerLimit)),
                        if (_service.activeCount >
                            ProAccessService.freeFertilizerLimit) ...[
                          const SizedBox(height: 8),
                          Text(
                            l10n.fertilizerCatalogOverLimit(
                              _service.activeCount,
                              ProAccessService.freeFertilizerLimit,
                            ),
                            key: const Key('fertilizerCatalogOverLimit'),
                          ),
                        ],
                        TextButton(
                          onPressed: () => ProPaywallDialog.show(context, source: PaywallSource.fertilizerCatalog),
                          child: Text(l10n.fertilizerCatalogProDetails),
                        ),
                      ],
                    ),
                  )),
                  Text(_service.remote == null ? l10n.fertilizerCatalogLocal
                      : _service.hasPendingWrites ? l10n.fertilizerCatalogPending
                      : l10n.fertilizerCatalogSynced),
                  if (_service.error != null) ...[
                    Text(l10n.fertilizerCatalogErrorGeneric),
                    TextButton(onPressed: _busy ? null : () => _run(_service.retry),
                      child: Text(l10n.retry)),
                  ],
                  if (!_service.ready && _service.error == null)
                    const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    FilledButton.icon(
                      onPressed: !_service.ready || _busy ? null : () => _edit(),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.add),
                    ),
                    OutlinedButton.icon(
                      onPressed: !_service.ready || _busy ? null : _fromCalculator,
                      icon: Icon(isPro ? Icons.calculate_outlined : Icons.lock_outline),
                      label: Text(l10n.fertilizerCatalogFromCalculator),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: InputDecoration(
                      labelText: l10n.fertilizerCatalogSearch,
                      prefixIcon: const Icon(Icons.search)),
                    onChanged: (value) => setState(() => _search = value),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<FertilizerCategory>(
                    initialValue: _category,
                    decoration: InputDecoration(labelText: l10n.category),
                    items: [
                      DropdownMenuItem(child: Text(l10n.fertilizerCatalogAll)),
                      for (final category in FertilizerCategory.values)
                        DropdownMenuItem(value: category,
                          child: Text(fertilizerCategoryLabel(l10n, category))),
                    ],
                    onChanged: (value) => setState(() => _category = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.fertilizerCatalogShowArchived),
                    value: _showArchived,
                    onChanged: (value) => setState(() => _showArchived = value),
                  ),
                  if (_service.ready && items.isEmpty) Text(l10n.fertilizerCatalogEmpty),
                  for (final item in items) Card(
                    child: ListTile(
                      title: Text(item.name.isEmpty ? l10n.fertilizerCatalogNew : item.name),
                      subtitle: Text([
                        fertilizerCategoryLabel(l10n, item.category),
                        item.unit,
                        if (item.isArchived) l10n.archivedTank,
                      ].join(' · ')),
                      onTap: _busy ? null : () => _edit(item: item),
                      trailing: PopupMenuButton<String>(
                        enabled: !_busy,
                        onSelected: (action) {
                          switch (action) {
                            case 'edit': _edit(item: item);
                            case 'duplicate': _run(() async {
                              await _service.duplicate(item,
                                name: l10n.fertilizerCatalogCopyName(item.name));
                            });
                            case 'archive': _run(() async {
                              await _service.save(item.copyWith(isArchived: !item.isArchived));
                            });
                            case 'delete': _delete(item);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'edit', child: Text(l10n.editAction)),
                          PopupMenuItem(value: 'duplicate', child: Text(l10n.fertilizerCatalogDuplicate)),
                          PopupMenuItem(value: 'archive', child: Text(item.isArchived
                            ? l10n.fertilizerCatalogRestore : l10n.fertilizerCatalogArchive)),
                          PopupMenuItem(value: 'delete', child: Text(l10n.deleteAction)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
