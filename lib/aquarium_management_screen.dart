import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/aquarium_model.dart';
import 'models/water_parameter_config.dart';
import 'models/species_models.dart';
import 'models/community_models.dart';
import 'l10n/app_localizations.dart';
import 'screens/aquarium_details_screen.dart';
import 'screens/species_atlas_screen.dart';
import 'screens/tank_stocking_screen.dart';
import 'screens/tank_photo_journal_screen.dart';
import 'screens/community_screen.dart';
import 'screens/water_parameters_chart_screen.dart';
import 'services/firestore_service.dart';
import 'services/experience_mode_controller.dart';
import 'services/pro_access_service.dart';
import 'widgets/confirm_livestock_removal_dialog.dart';
import 'widgets/pro_paywall_dialog.dart';
import 'models/paywall_telemetry_models.dart';
import 'widgets/water_parameter_config_dialog.dart';
import 'widgets/species_autocomplete_field.dart';
import 'utils/localized_labels.dart';
import 'utils/species_search.dart';
import 'utils/aquarium_model_conversion.dart';
import 'utils/scan_image.dart';

import 'package:akwarium/utils/app_snackbar.dart';

Future<void> showCreateAquariumDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (_) => const AddAquariumModal(),
  );
}

String _tankTypeLabel(AppLocalizations l10n, TankType type) => switch (type) {
  TankType.freshwater => l10n.freshwater,
  TankType.marine => l10n.saltwater,
  TankType.planted => l10n.plantedTankType,
  TankType.biotope => l10n.biotopeTankType,
  TankType.shrimp => l10n.shrimpTankType,
};

String _formatSetupDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

typedef AquariumLivestockStreamBuilder =
    Stream<List<Map<String, dynamic>>> Function(String aquariumId);

const _screenGap = 16.0;
const _cardGap = 12.0;
const _cardRadius = 18.0;
const _compactControlSize = 40.0;

class TankSwitcher extends StatelessWidget {
  const TankSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AquariumProvider>();
    final activeAquarium = provider.selectedAquarium;
    final l10n = AppLocalizations.of(context)!;
    if (activeAquarium == null) {
      return ActionChip(
        avatar: const Icon(Icons.add, size: 18),
        label: Text(AppLocalizations.of(context)!.addTank),
        onPressed: () => Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const AquariumManagementScreen(),
          ),
        ),
      );
    }
    return PopupMenuButton<String>(
      tooltip: AppLocalizations.of(context)!.changeAquariumTooltip,
      onSelected: provider.selectAquarium,
      itemBuilder: (context) => provider.aquariums
          .map(
            (aquarium) => PopupMenuItem<String>(
              value: aquarium.id,
              child: Row(
                children: [
                  Icon(
                    aquarium.isArchived
                        ? Icons.inventory_2_outlined
                        : aquarium.id == provider.activeAquariumId
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    aquarium.isArchived
                        ? '${aquarium.name} · ${l10n.archivedTank}'
                        : aquarium.name,
                  ),
                ],
              ),
            ),
          )
          .toList(),
      child: Chip(
        avatar: const Icon(Icons.sync, size: 18),
        label: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 150),
          child: Text(activeAquarium.name, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}

class AquariumManagementScreen extends StatelessWidget {
  const AquariumManagementScreen({this.livestockStreamBuilder, super.key});

  final AquariumLivestockStreamBuilder? livestockStreamBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedAquarium = context.watch<AquariumProvider>().selectedAquarium;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        titleSpacing: 4,
        title: Text(
          l10n.tanksAndStockTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: l10n.addTank,
            onPressed: () => _showAddAquarium(context),
            icon: const Icon(Icons.add_business_outlined),
          ),
          _ManagementToolsMenu(l10n: l10n),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: selectedAquarium?.isArchived == true
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showAddInhabitant(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.addSpeciesToStock),
            ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final content = _ManagementContent(
              wide: constraints.maxWidth >= 720,
              onAddAquarium: () => _showAddAquarium(context),
              livestockStreamBuilder: livestockStreamBuilder,
            );
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: content,
              ),
            );
          },
        ),
      ),
    );
  }

  void _showAddAquarium(BuildContext context) {
    showCreateAquariumDialog(context);
  }

  void _showAddInhabitant(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const AddInhabitantModal(),
    );
  }
}

enum _ManagementTool { stocking, atlas, photos }

class _ManagementToolsMenu extends StatelessWidget {
  const _ManagementToolsMenu({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_ManagementTool>(
      tooltip: l10n.aquariumManagementActions,
      icon: const Icon(Icons.more_horiz),
      onSelected: (action) => _open(context, action),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _ManagementTool.stocking,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.pets_outlined),
            title: Text(l10n.aquariumLivestockTitle),
          ),
        ),
        PopupMenuItem(
          value: _ManagementTool.atlas,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(l10n.speciesAtlasTitle),
          ),
        ),
        PopupMenuItem(
          value: _ManagementTool.photos,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.photoJournalTitle),
          ),
        ),
      ],
    );
  }

  void _open(BuildContext context, _ManagementTool action) {
    switch (action) {
      case _ManagementTool.stocking:
        Navigator.push<void>(
          context,
          MaterialPageRoute(builder: (_) => const TankStockingScreen()),
        );
      case _ManagementTool.atlas:
        final tankId = context.read<AquariumProvider>().resolveAquariumId();
        Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => SpeciesAtlasScreen(
              tankId: tankId,
              onCreateAquarium: () => showCreateAquariumDialog(context),
            ),
          ),
        );
      case _ManagementTool.photos:
        final tankId = context.read<AquariumProvider>().resolveAquariumId();
        if (tankId.isEmpty) {
          context.showAppSnackBar(
            SnackBar(content: Text(l10n.addAquariumToStart)),
          );
          return;
        }
        Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => TankPhotoJournalScreen(tankId: tankId),
          ),
        );
    }
  }
}

class _ManagementContent extends StatefulWidget {
  const _ManagementContent({
    required this.wide,
    required this.onAddAquarium,
    required this.livestockStreamBuilder,
  });

  final bool wide;
  final VoidCallback onAddAquarium;
  final AquariumLivestockStreamBuilder? livestockStreamBuilder;

  @override
  State<_ManagementContent> createState() => _ManagementContentState();
}

class _ManagementContentState extends State<_ManagementContent>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  final _search = TextEditingController();
  FirestoreService? _firestoreService;
  String? _streamAquariumId;
  Stream<List<Map<String, dynamic>>>? _livestockStream;

  @override
  void dispose() {
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AquariumProvider>();
    final aquariumId = provider.resolveAquariumId();
    if (_streamAquariumId != aquariumId) {
      _streamAquariumId = aquariumId;
      _livestockStream = aquariumId.isEmpty
          ? Stream<List<Map<String, dynamic>>>.value(const [])
          : widget.livestockStreamBuilder?.call(aquariumId) ??
                (_firestoreService ??= FirestoreService()).getLivestock(
                  aquariumId,
                );
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _livestockStream,
      builder: (context, stockSnapshot) {
        final l10n = AppLocalizations.of(context)!;
        final inhabitants =
            (stockSnapshot.data ?? const <Map<String, dynamic>>[])
                .map((entry) => _inhabitantFromFirestore(entry, aquariumId))
                .toList(growable: false);
        final query = _search.text.toLowerCase();
        final filtered = inhabitants.where((item) {
          return matchesSpeciesText([
            item.name,
            item.latinName,
            item.notes ?? '',
            item.feedingNotes ?? '',
            item.behaviorNotes ?? '',
            item.careNotes ?? '',
            creatureCategoryLabel(l10n, item.category),
          ], query);
        }).toList();
        final fauna = filtered
            .where((item) => item.category != CreatureCategory.plant)
            .toList();
        final flora = filtered
            .where((item) => item.category == CreatureCategory.plant)
            .toList();
        final colorScheme = Theme.of(context).colorScheme;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final activeTabColor = colorScheme.primary;
        final inactiveTabColor = isDark
            ? colorScheme.onSurfaceVariant.withValues(alpha: 0.88)
            : Theme.of(context).textTheme.bodyMedium?.color;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(_screenGap, 18, _screenGap, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (stockSnapshot.hasError)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    AppLocalizations.of(context)!
                        .livestockSyncError('${stockSnapshot.error}'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                )
              else if (stockSnapshot.connectionState ==
                      ConnectionState.waiting &&
                  !stockSnapshot.hasData)
                const LinearProgressIndicator(),
              _TankProfileStrip(
                wide: widget.wide,
                onAdd: widget.onAddAquarium,
                livestockStreamBuilder:
                    widget.livestockStreamBuilder ??
                    (id) => (_firestoreService ??= FirestoreService())
                        .getLivestock(id),
              ),
              const SizedBox(height: _screenGap),
              _StockingSummary(inhabitants: inhabitants),
              const SizedBox(height: _screenGap),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.searchSpeciesOrVar,
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.clearSpeciesFilter,
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                  hintStyle: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Theme.of(context).primaryColor,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: _cardGap),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.58),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant
                        .withValues(alpha: 0.45),
                  ),
                ),
                child: TabBar(
                  controller: _tabs,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerHeight: 0,
                  indicator: BoxDecoration(
                    color: activeTabColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: activeTabColor.withValues(alpha: 0.30),
                    ),
                  ),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 12),
                  labelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  labelColor: activeTabColor,
                  unselectedLabelColor: inactiveTabColor,
                  overlayColor: WidgetStatePropertyAll(
                    activeTabColor.withValues(alpha: 0.08),
                  ),
                  tabs: [
                    Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.phishing_outlined, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            '${AppLocalizations.of(context)!.animalsTabTitle} (${fauna.length})',
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.eco_outlined, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            '${AppLocalizations.of(context)!.plantsTabTitle} (${flora.length})',
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 450,
                child: _ManagementTabView(
                  controller: _tabs,
                  fauna: fauna,
                  flora: flora,
                  query: _search.text.trim(),
                  onClear: () {
                    _search.clear();
                    setState(() {});
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

Inhabitant _inhabitantFromFirestore(
  Map<String, dynamic> data,
  String aquariumId,
) {
  final category = _creatureCategoryFromValue(
    '${data['categoryLabel'] ?? data['category'] ?? ''}',
  );
  final rawDate = data['addedAt'];
  final addedDate = rawDate is Timestamp
      ? rawDate.toDate()
      : rawDate is DateTime
      ? rawDate
      : DateTime.tryParse('${rawDate ?? ''}') ?? DateTime.now();
  return Inhabitant(
    id: '${data['id'] ?? ''}',
    aquariumId: aquariumId,
    name: '${data['namePl'] ?? data['name'] ?? 'Nieznany gatunek'}',
    latinName: '${data['nameLatin'] ?? data['latinName'] ?? ''}',
    category: category,
    count: data['count'] is num ? (data['count'] as num).toInt() : 1,
    addedDate: addedDate,
    status: 'Zdrowe',
    difficulty: data['difficulty']?.toString(),
    notes: data['notes']?.toString(),
    feedingNotes: data['feedingNotes']?.toString(),
    behaviorNotes: data['behaviorNotes']?.toString(),
    careNotes: data['careNotes']?.toString(),
    imagePath: data['photoUrl']?.toString(),
  );
}

CreatureCategory _creatureCategoryFromValue(String value) {
  final normalized = value.trim().toLowerCase();
  if (normalized.contains('plant') ||
      normalized.contains('flora') ||
      normalized.contains('roślin') ||
      normalized.contains('roslin')) {
    return CreatureCategory.plant;
  }
  if (normalized.contains('shrimp') || normalized.contains('krewet')) {
    return CreatureCategory.shrimp;
  }
  if (normalized.contains('snail') || normalized.contains('ślimak')) {
    return CreatureCategory.snail;
  }
  if (normalized.contains('crab') || normalized.contains('krab')) {
    return CreatureCategory.crab;
  }
  if (normalized.contains('coral') || normalized.contains('korale')) {
    return CreatureCategory.coral;
  }
  if (normalized.contains('fish') ||
      normalized.contains('fauna') ||
      normalized.contains('ryb')) {
    return CreatureCategory.fish;
  }
  return CreatureCategory.other;
}

class _ManagementTabView extends StatelessWidget {
  const _ManagementTabView({
    required this.controller,
    required this.fauna,
    required this.flora,
    required this.query,
    required this.onClear,
  });

  final TabController controller;
  final List<Inhabitant> fauna;
  final List<Inhabitant> flora;
  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TabBarView(
      controller: controller,
      children: [
        _InhabitantList(items: fauna, query: query, onClear: onClear),
        _InhabitantList(items: flora, query: query, onClear: onClear),
      ],
    );
  }
}

enum _AquariumCardAction { edit, share, trends, report, delete }

class _TankProfileStrip extends StatelessWidget {
  const _TankProfileStrip({
    required this.wide,
    required this.onAdd,
    required this.livestockStreamBuilder,
  });

  final bool wide;
  final VoidCallback onAdd;
  final AquariumLivestockStreamBuilder livestockStreamBuilder;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AquariumProvider>();
    final iconColor = aquariumManagementIconColor(context);
    final tankCardWidth = wide ? 280.0 : 252.0;
    return SizedBox(
      height: 204,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        itemCount: provider.aquariums.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: _cardGap),
        itemBuilder: (context, index) {
          if (index == provider.aquariums.length) {
            return InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 200,
                padding: const EdgeInsets.all(_screenGap),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(_cardRadius),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: aquariumManagementIconSurface(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.add, color: iconColor),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AppLocalizations.of(context)!.addTank,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          final aquarium = provider.aquariums[index];
          final active = aquarium.id == provider.activeAquariumId;
          final l10n = AppLocalizations.of(context)!;
          return _AquariumProfileCard(
            aquarium: aquarium,
            active: active,
            width: tankCardWidth,
            l10n: l10n,
            livestockStream: livestockStreamBuilder(aquarium.id),
            onSelect: () => provider.selectAquarium(aquarium.id),
            onAction: (action) => _handleAction(
              context,
              provider: provider,
              aquarium: aquarium,
              action: action,
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context, {
    required AquariumProvider provider,
    required AquariumProfile aquarium,
    required _AquariumCardAction action,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    switch (action) {
      case _AquariumCardAction.edit:
        await showDialog<void>(
          context: context,
          builder: (_) => AddAquariumModal(initial: aquarium),
        );
      case _AquariumCardAction.share:
        await _shareAquarium(context, aquarium: aquarium, l10n: l10n);
      case _AquariumCardAction.trends:
        provider.selectAquarium(aquarium.id);
        if (!context.mounted) return;
        Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => WaterParametersChartScreen(
              aquarium: aquariumModelFromProfile(aquarium),
            ),
          ),
        );
      case _AquariumCardAction.report:
        if (!context.mounted) return;
        Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => AquariumDetailsScreen(
              aquarium: aquariumModelFromProfile(aquarium),
              openReportOnLaunch: true,
            ),
          ),
        );
      case _AquariumCardAction.delete:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.deleteAquariumTitle),
            content: Text(l10n.deleteAquariumPrompt(aquarium.name)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(dialogContext).colorScheme.error,
                ),
                child: Text(l10n.deleteAction),
              ),
            ],
          ),
        );
        if (confirmed != true || !context.mounted) return;
        try {
          await provider.deleteAquarium(aquarium.id);
        } on Object catch (error) {
          if (context.mounted) {
            context.showAppSnackBar(SnackBar(content: Text('$error')));
          }
        }
    }
  }

  Future<void> _shareAquarium(
    BuildContext context, {
    required AquariumProfile aquarium,
    required AppLocalizations l10n,
  }) async {
    try {
      final livestock = await FirestoreService()
          .getLivestock(aquarium.id)
          .first;
      final species = <String>{};
      for (final item in livestock) {
        species.add('${item['namePl'] ?? item['nameLatin'] ?? item['id']}');
      }
      if (!context.mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => CommunityScreen(
            initialSnapshot: CommunityTankSnapshot(
              litersNet: aquarium.volumeNetLiters,
              waterType: _tankTypeLabel(l10n, aquarium.type),
              ageDays: aquarium.ageInDays,
              speciesCount: species.length,
            ),
          ),
        ),
      );
    } on FirestoreServiceException catch (error) {
      if (!context.mounted) return;
      context.showAppSnackBar(SnackBar(content: Text(error.message)));
    }
  }

}

class _AquariumProfileCard extends StatelessWidget {
  const _AquariumProfileCard({
    required this.aquarium,
    required this.active,
    required this.width,
    required this.l10n,
    required this.livestockStream,
    required this.onSelect,
    required this.onAction,
  });

  final AquariumProfile aquarium;
  final bool active;
  final double width;
  final AppLocalizations l10n;
  final Stream<List<Map<String, dynamic>>> livestockStream;
  final VoidCallback onSelect;
  final ValueChanged<_AquariumCardAction> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(_cardRadius),
        child: Ink(
          width: width,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: active ? null : theme.cardColor,
            gradient: active
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colors.primary.withValues(alpha: 0.18),
                      theme.cardColor,
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(_cardRadius),
            border: Border.all(
              color: active
                  ? colors.primary.withValues(alpha: 0.82)
                  : colors.outlineVariant.withValues(alpha: 0.50),
              width: active ? 1.6 : 1,
            ),
            boxShadow: [
              if (active)
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.14),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: aquariumManagementIconSurface(context),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      aquarium.isArchived
                          ? Icons.inventory_2_outlined
                          : Icons.water,
                      size: 19,
                      color: aquariumManagementIconColor(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (active)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        l10n.activeAquariumBadge,
                        style: TextStyle(
                          color: colors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  const Spacer(),
                  SizedBox(
                    width: _compactControlSize,
                    height: _compactControlSize,
                    child: PopupMenuButton<_AquariumCardAction>(
                      tooltip: l10n.aquariumOptionsTooltip,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 220),
                      icon: const Icon(Icons.more_vert),
                      onSelected: onAction,
                      itemBuilder: (_) => [
                        _menuItem(
                          value: _AquariumCardAction.edit,
                          icon: Icons.edit_outlined,
                          label: l10n.editAquariumAction,
                        ),
                        _menuItem(
                          value: _AquariumCardAction.share,
                          icon: Icons.ios_share_outlined,
                          label: l10n.shareLink,
                        ),
                        _menuItem(
                          value: _AquariumCardAction.trends,
                          icon: Icons.show_chart_outlined,
                          label: l10n.chartTrendsShort,
                        ),
                        _menuItem(
                          value: _AquariumCardAction.report,
                          icon: Icons.picture_as_pdf_outlined,
                          label: l10n.reportPdfAction,
                        ),
                        _menuItem(
                          value: _AquariumCardAction.delete,
                          icon: Icons.delete_outline,
                          label: l10n.deleteAction,
                          color: colors.error,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                aquarium.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              _CardMetadataRow(
                icon: Icons.water_drop_outlined,
                text:
                    '${l10n.netVolumeShort(aquarium.volumeNetLiters.round())} · ${_tankTypeLabel(l10n, aquarium.type)}',
              ),
              const SizedBox(height: 5),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: livestockStream,
                builder: (context, snapshot) {
                  final count =
                      (snapshot.data ?? const <Map<String, dynamic>>[])
                          .fold<int>(
                            0,
                            (total, item) =>
                                total +
                                (item['count'] is num
                                    ? (item['count'] as num).toInt()
                                    : 1),
                          );
                  final text = aquarium.isArchived
                      ? l10n.archivedEndDate(
                          _formatSetupDate(
                            aquarium.endDate ?? aquarium.setupDate,
                          ),
                        )
                      : '${l10n.daysCount(aquarium.ageInDays)} · ${l10n.inhabitantsCount(count)}';
                  return _CardMetadataRow(
                    icon: aquarium.isArchived
                        ? Icons.history
                        : Icons.pets_outlined,
                    text: text,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<_AquariumCardAction> _menuItem({
    required _AquariumCardAction value,
    required IconData icon,
    required String label,
    Color? color,
  }) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardMetadataRow extends StatelessWidget {
  const _CardMetadataRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 12.5),
          ),
        ),
      ],
    );
  }
}

class _StockingSummary extends StatelessWidget {
  const _StockingSummary({required this.inhabitants});
  final List<Inhabitant> inhabitants;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AquariumProvider>();
    final species = inhabitants.length;
    final animals = inhabitants
        .where((item) => item.category != CreatureCategory.plant)
        .fold<int>(0, (total, item) => total + item.count);
    final activeAquarium = provider.selectedAquarium;
    final litersPerAnimal = animals == 0 || activeAquarium == null
        ? double.infinity
        : activeAquarium.volumeNetLiters / animals;
    final overloaded = litersPerAnimal < 2;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color:
              (overloaded
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.secondary)
                  .withAlpha(90),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetric(
              label: AppLocalizations.of(context)!.speciesCount,
              value: '$species',
              icon: Icons.category_outlined,
            ),
          ),
          Expanded(
            child: _SummaryMetric(
              label: AppLocalizations.of(context)!.itemCount,
              value: '$animals',
              icon: Icons.pets_outlined,
            ),
          ),
          Expanded(
            child: _SummaryMetric(
              label: AppLocalizations.of(context)!.volumePerAnimal,
              value: animals == 0 ? '-' : litersPerAnimal.toStringAsFixed(1),
              icon: overloaded
                  ? Icons.warning_amber
                  : Icons.check_circle_outline,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: aquariumManagementIconSurface(context),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: aquariumManagementIconColor(context),
          size: 20,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        value,
        style: TextStyle(
          color: Theme.of(context).textTheme.bodyLarge?.color,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(
        label,
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Theme.of(context).textTheme.bodyMedium?.color,
          fontSize: 11,
        ),
      ),
    ],
  );
}

class _InhabitantList extends StatelessWidget {
  const _InhabitantList({
    required this.items,
    required this.query,
    required this.onClear,
  });
  final List<Inhabitant> items;
  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                query.isEmpty
                    ? Icons.water_drop_outlined
                    : Icons.search_off_outlined,
                size: 40,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                query.isEmpty
                    ? AppLocalizations.of(context)!.noEntriesInCategory
                    : AppLocalizations.of(context)!
                          .noLivestockSearchResults(query),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
              if (query.isNotEmpty) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onClear,
                  icon: const Icon(Icons.filter_alt_off),
                  label: Text(AppLocalizations.of(context)!.clearSpeciesFilter),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(_screenGap, 8, _screenGap, 96),
      itemCount: items.length,
      itemBuilder: (context, index) => _InhabitantCard(
        item: items[index],
        onTap: () => _showInhabitantDetails(context, items[index]),
      ),
    );
  }
}

class _InhabitantCard extends StatelessWidget {
  const _InhabitantCard({required this.item, required this.onTap});
  final Inhabitant item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = item.status == 'Zdrowe' ? l10n.healthy : item.status;
    final icon = switch (item.category) {
      CreatureCategory.plant => Icons.local_florist,
      CreatureCategory.shrimp => Icons.water_drop_outlined,
      CreatureCategory.snail => Icons.circle_outlined,
      CreatureCategory.crab => Icons.pest_control_outlined,
      CreatureCategory.coral => Icons.bubble_chart,
      CreatureCategory.fish => Icons.pets,
      CreatureCategory.other => Icons.category_outlined,
    };
    final iconColor = aquariumManagementIconColor(context);
    final iconSurface = aquariumManagementIconSurface(context);
    return Card(
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.only(bottom: _cardGap),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant
              .withValues(alpha: 0.36),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        minLeadingWidth: 42,
        leading: CircleAvatar(
          radius: 21,
          backgroundColor: iconSurface,
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          [
            if (item.latinName.isNotEmpty) item.latinName,
            creatureCategoryLabel(l10n, item.category),
            l10n.livestockCount(item.count),
            status,
            if (item.plantPosition != null)
              plantPositionLabel(l10n, item.plantPosition!),
          ].join(' · '),
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: l10n.deleteAction,
          icon: Icon(
            Icons.delete_outline,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          onPressed: () async {
            if (!await confirmLivestockRemoval(context, item.name) ||
                !context.mounted) {
              return;
            }
            try {
              await FirestoreService().deleteLivestockItem(
                item.aquariumId,
                item.id,
              );
            } on Object catch (error) {
              if (context.mounted) {
                context.showAppSnackBar(
                  SnackBar(content: Text(error.toString())),
                );
              }
            }
          },
        ),
      ),
    );
  }
}

Color aquariumManagementIconColor(BuildContext context) =>
    Theme.of(context).colorScheme.primary;

Color aquariumManagementIconSurface(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  return Theme.of(context).brightness == Brightness.dark
      ? colors.primaryContainer.withValues(alpha: 0.48)
      : colors.primaryContainer.withValues(alpha: 0.75);
}

Future<void> _showInhabitantDetails(
  BuildContext context,
  Inhabitant item,
) async {
  final l10n = AppLocalizations.of(context)!;
  final status = item.status == 'Zdrowe' ? l10n.healthy : item.status;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      actionsOverflowDirection: VerticalDirection.down,
      title: Text(item.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.latinName.isNotEmpty)
            Text(
              item.latinName,
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
          const SizedBox(height: 8),
          Text(creatureCategoryLabel(l10n, item.category)),
          Text(l10n.livestockCount(item.count)),
          Text(status),
          if (item.plantPosition != null)
            Text(plantPositionLabel(l10n, item.plantPosition!)),
          if (item.feedingNotes?.trim().isNotEmpty ?? false)
            Text('${l10n.feedingNotes}: ${item.feedingNotes!.trim()}'),
          if (item.behaviorNotes?.trim().isNotEmpty ?? false)
            Text('${l10n.behaviorNotes}: ${item.behaviorNotes!.trim()}'),
          if (item.careNotes?.trim().isNotEmpty ?? false)
            Text('${l10n.careNotes}: ${item.careNotes!.trim()}'),
          if (item.notes?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(item.notes!.trim()),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.closeAction),
        ),
      ],
    ),
  );
}

class AddAquariumModal extends StatefulWidget {
  const AddAquariumModal({this.initial, super.key});

  final AquariumProfile? initial;

  @override
  State<AddAquariumModal> createState() => _AddAquariumModalState();
}

class _AddAquariumModalState extends State<AddAquariumModal> {
  final _name = TextEditingController();
  final _net = TextEditingController();
  final _gross = TextEditingController();
  final _length = TextEditingController();
  final _width = TextEditingController();
  final _height = TextEditingController();
  final _lighting = TextEditingController();
  TankType _type = TankType.freshwater;
  late DateTime _setupDate;
  DateTime? _endDate;
  bool _isArchived = false;
  WaterParameterConfig? _waterParameterConfig;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _setupDate = initial?.setupDate ?? DateTime.now();
    _endDate = initial?.endDate;
    _isArchived = initial?.isArchived ?? false;
    _waterParameterConfig = initial?.waterParameterConfig;
    if (initial != null) {
      _name.text = initial.name;
      _net.text = initial.volumeNetLiters.toString();
      _gross.text = (initial.volumeGrossLiters ?? initial.volumeNetLiters)
          .toString();
      _length.text = initial.lengthCm?.toString() ?? '';
      _width.text = initial.widthCm?.toString() ?? '';
      _height.text = initial.heightCm?.toString() ?? '';
      _lighting.text = initial.lighting ?? '';
      _type = initial.type;
    } else if (!context.read<ExperienceModeController>().isBeginner) {
      _net.text = '100';
      _gross.text = '120';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _net.dispose();
    _gross.dispose();
    _length.dispose();
    _width.dispose();
    _height.dispose();
    _lighting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBeginner = context.watch<ExperienceModeController>().isBeginner;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      scrollable: true,
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      actionsOverflowDirection: VerticalDirection.down,
      actionsOverflowButtonSpacing: 8,
      title: Text(
        widget.initial == null ? l10n.addNewTank : l10n.editAquariumTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l10n.aquariumName),
          ),
          const SizedBox(height: 18),
          if (isBeginner) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.beginnerStepDimensions,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.beginnerDimensionHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: _length,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.tankLength,
              suffixText: 'cm',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _width,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.tankWidth,
              suffixText: 'cm',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _height,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.tankHeight,
              suffixText: 'cm',
            ),
          ),
          if (_calculatedGrossVolume case final volume?) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.beginnerCalculatedCapacity(volume.toStringAsFixed(1)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
          const SizedBox(height: 18),
          TextField(
            controller: _net,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.netVolume,
              suffixText: 'l',
            ),
          ),
          const SizedBox(height: 8),
          FutureBuilder<double?>(
            future: _savedCalculatorCapacity(),
            builder: (context, snapshot) {
              final saved = snapshot.data;
              if (saved == null) return const SizedBox.shrink();
              return Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () =>
                      setState(() => _net.text = saved.toStringAsFixed(1)),
                  icon: const Icon(Icons.calculate_outlined),
                  label: Text(
                    '${l10n.applyCalculatorVolume}: '
                    '${saved.toStringAsFixed(1)} l',
                  ),
                ),
              );
            },
          ),
          if (isBeginner)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.beginnerNetVolumeHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            )
          else ...[
            TextField(
              controller: _gross,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.grossVolume,
                suffixText: 'l',
              ),
            ),
            const SizedBox(height: 16),
          ],
          DropdownButtonFormField<TankType>(
            initialValue: _type,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.tankType),
            items: TankType.values
                .map(
                  (type) => DropdownMenuItem(
                    value: type,
                    child: Text(_tankTypeLabel(l10n, type)),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _type = value!),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _lighting,
            decoration: InputDecoration(
              labelText: isBeginner
                  ? l10n.lightingTime
                  : l10n.equipmentLighting,
              suffixText: isBeginner ? l10n.hoursPerDayShort : null,
              helperText: isBeginner
                  ? l10n.beginnerStepLightingDescription
                  : null,
              helperMaxLines: null,
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.setupDateLabel),
            subtitle: Text(_formatSetupDate(_setupDate)),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: _pickSetupDate,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.archivedTank),
            value: _isArchived,
            onChanged: (value) => setState(() {
              _isArchived = value;
              _endDate = value ? _endDate ?? DateTime.now() : null;
            }),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.science_outlined),
            title: Text(l10n.waterParameterConfigTitle),
            subtitle: Text(
              _waterParameterConfig == null
                  ? l10n.waterParameterConfigDefault
                  : _waterParameterConfig!.testsDisabled
                  ? l10n.waterPresetNone
                  : l10n.waterParameterConfigCount(
                      _waterParameterConfig!.enabled.length,
                    ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final config = await showDialog<WaterParameterConfig>(
                context: context,
                builder: (_) =>
                    WaterParameterConfigDialog(initial: _waterParameterConfig),
              );
              if (config != null) {
                setState(() => _waterParameterConfig = config);
              }
            },
          ),
          if (_isArchived)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.endDateLabel),
              subtitle: Text(_formatSetupDate(_endDate ?? DateTime.now())),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickEndDate,
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(widget.initial == null ? l10n.add : l10n.save),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    final isBeginner = context.read<ExperienceModeController>().isBeginner;
    final netVolume = double.tryParse(_net.text.trim().replaceAll(',', '.'));
    if (netVolume == null || !netVolume.isFinite || netVolume <= 0) {
      context.showAppSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.invalidNetVolume)),
      );
      return;
    }
    if (_hasInvalidDimensions) {
      context.showAppSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.invalidTankDimensions),
        ),
      );
      return;
    }
    final provider = context.read<AquariumProvider>();
    final isProUser = context.read<ProAccessService>().isProUser;
    if (widget.initial == null &&
        !isProUser &&
        provider.aquariums.length >= ProAccessService.freeAquariumLimit) {
      await ProPaywallDialog.show(context, source: PaywallSource.other, headline: 'Nielimitowane akwaria');
      return;
    }
    final profile = AquariumProfile(
      id:
          widget.initial?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      volumeNetLiters: netVolume,
      volumeGrossLiters: isBeginner
          ? _calculatedGrossVolume ?? widget.initial?.volumeGrossLiters
          : double.tryParse(_gross.text.replaceAll(',', '.')),
      setupDate: _setupDate,
      type: _type,
      lengthCm: _optionalNumber(_length),
      widthCm: _optionalNumber(_width),
      heightCm: _optionalNumber(_height),
      substrate: widget.initial?.substrate,
      lighting: _lighting.text.trim().isEmpty ? null : _lighting.text.trim(),
      filtration: widget.initial?.filtration,
      imagePath: widget.initial?.imagePath,
      isActive: widget.initial?.isActive ?? false,
      isArchived: _isArchived,
      endDate: _isArchived ? _endDate ?? DateTime.now() : null,
      waterParameterConfig: _waterParameterConfig,
    );
    try {
      if (widget.initial == null) {
        await provider.addAquarium(profile);
      } else {
        await provider.updateAquarium(profile);
      }
      if (mounted) Navigator.pop(context);
    } on Object catch (error) {
      if (mounted) {
        context.showAppSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  double? get _calculatedGrossVolume {
    final length = _optionalNumber(_length);
    final width = _optionalNumber(_width);
    final height = _optionalNumber(_height);
    if (length == null ||
        width == null ||
        height == null ||
        length <= 0 ||
        width <= 0 ||
        height <= 0) {
      return null;
    }
    return length * width * height / 1000;
  }

  bool get _hasInvalidDimensions =>
      [_length, _width, _height].any((controller) {
        final value = controller.text.trim().replaceAll(',', '.');
        if (value.isEmpty) return false;
        final parsed = double.tryParse(value);
        return parsed == null || !parsed.isFinite || parsed <= 0;
      });

  double? _optionalNumber(TextEditingController controller) {
    final value = controller.text.trim().replaceAll(',', '.');
    return value.isEmpty ? null : double.tryParse(value);
  }

  Future<double?> _savedCalculatorCapacity() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getDouble('aquarium.default_net_liters');
  }

  Future<void> _pickSetupDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _setupDate.isAfter(DateTime.now())
          ? DateTime.now()
          : _setupDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (selected != null && mounted) setState(() => _setupDate = selected);
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _endDate == null || _endDate!.isAfter(now) ? now : _endDate!,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (selected != null && mounted) setState(() => _endDate = selected);
  }
}

class AddInhabitantModal extends StatefulWidget {
  const AddInhabitantModal({super.key});

  @override
  State<AddInhabitantModal> createState() => _AddInhabitantModalState();
}

class _AddInhabitantModalState extends State<AddInhabitantModal> {
  final _latin = TextEditingController();
  final _count = TextEditingController(text: '1');
  final _notes = TextEditingController();
  final _feedingNotes = TextEditingController();
  final _behaviorNotes = TextEditingController();
  final _careNotes = TextEditingController();
  final _picker = ImagePicker();
  CreatureCategory _category = CreatureCategory.fish;
  String _name = '';
  Species? _selectedSpecies;
  PlantPosition? _position;
  String? _image;

  @override
  void dispose() {
    for (final controller in [
      _latin,
      _count,
      _notes,
      _feedingNotes,
      _behaviorNotes,
      _careNotes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      scrollable: true,
      actionsOverflowDirection: VerticalDirection.down,
      actionsOverflowButtonSpacing: 8,
      title: Text(l10n.addSpecies),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpeciesAutocompleteField(
            onChanged: (value) => setState(() {
              _name = value;
              final selected = _selectedSpecies;
              if (selected != null &&
                  value.trim() !=
                      localizedSpeciesDisplayName(context, selected)) {
                if (_latin.text == selected.nameLatin) _latin.clear();
                _selectedSpecies = null;
              }
            }),
            onSelected: (species) => setState(() {
              _selectedSpecies = species;
              _name = localizedSpeciesDisplayName(context, species);
              _latin.text = species.nameLatin;
              _category = creatureCategoryForSpecies(species);
              _position = null;
            }),
            decoration: InputDecoration(labelText: l10n.speciesNameLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _latin,
            decoration: InputDecoration(labelText: l10n.latinNameOptionalLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _count,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.speciesCountLabel),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<CreatureCategory>(
            key: ValueKey(_category),
            initialValue: _category,
            decoration: InputDecoration(labelText: l10n.category),
            items: CreatureCategory.values
                .map(
                  (category) => DropdownMenuItem(
                    value: category,
                    child: Text(creatureCategoryLabel(l10n, category)),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() {
              _category = value!;
              if (_category != CreatureCategory.plant) _position = null;
            }),
          ),
          if (_category == CreatureCategory.plant)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: DropdownButtonFormField<PlantPosition>(
                initialValue: _position,
                decoration: InputDecoration(
                  labelText: l10n.plantPositionFieldLabel,
                ),
                items: PlantPosition.values
                    .map(
                      (position) => DropdownMenuItem(
                        value: position,
                        child: Text(plantPositionLabel(l10n, position)),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _position = value),
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            maxLines: 3,
            decoration: InputDecoration(labelText: l10n.notesOptionalLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _feedingNotes,
            maxLines: 2,
            decoration: InputDecoration(labelText: l10n.feedingNotes),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _behaviorNotes,
            maxLines: 2,
            decoration: InputDecoration(labelText: l10n.behaviorNotes),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _careNotes,
            maxLines: 2,
            decoration: InputDecoration(labelText: l10n.careNotes),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.galleryAction),
              ),
              OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(l10n.cameraAction),
              ),
            ],
          ),
          if (_image != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.photoAdded,
                style: TextStyle(color: Colors.green),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.add)),
      ],
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      imageQuality: scanImageQuality,
      maxWidth: scanImageMaxDimension,
      maxHeight: scanImageMaxDimension,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) {
      setState(
        () => _image =
            'data:image/${file.name.split('.').last};base64,${base64Encode(bytes)}',
      );
    }
  }

  Future<void> _save() async {
    if (_name.trim().isEmpty) return;
    final provider = context.read<AquariumProvider>();
    final aquariumId = provider.resolveAquariumId();
    if (aquariumId.isEmpty) {
      context.showAppSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.selectAquariumFirst),
        ),
      );
      return;
    }
    try {
      await FirestoreService().addLivestockItem(
        aquariumId,
        namePl: _selectedSpecies?.namePl ?? _name.trim(),
        nameLatin: _selectedSpecies?.nameLatin ?? _latin.text.trim(),
        category: _category.name,
        count: int.tryParse(_count.text) ?? 1,
        phRange: _selectedSpecies == null
            ? ''
            : speciesRangeLabel(_selectedSpecies!.phRange),
        tempRange: _selectedSpecies == null
            ? ''
            : speciesRangeLabel(_selectedSpecies!.tempRange),
        minTankVolume: _selectedSpecies?.aquariumMinimumLiters ?? 0,
        addedAt: DateTime.now(),
        notes: _notes.text.trim(),
        feedingNotes: _feedingNotes.text.trim(),
        behaviorNotes: _behaviorNotes.text.trim(),
        careNotes: _careNotes.text.trim(),
        photoUrl: _image,
      );
      if (mounted) Navigator.pop(context);
    } on Object catch (error) {
      if (mounted) {
        context.showAppSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}
