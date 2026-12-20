import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

/// Number of tiles in the dashboard "Szybkie akcje" grid. Divisible by both
/// 2 and 3 so neither the phone (2 columns) nor the wide (3 columns) layout
/// leaves an orphan tile.
const int dashboardQuickTileCount = 6;

/// Fixed tiles of the grid (some depend on module visibility).
enum DashboardQuickTile {
  measure,
  trends,
  waterChange,
  preparations,
  aiScanner,
}

/// Existing screens that can occupy the customizable 6th slot or pad the grid
/// when optional modules are hidden. [storageKey] is persisted and must stay
/// stable.
enum DashboardQuickSlotAction {
  fertilizingToday('fertilizing_today'),
  calculators('calculators'),
  fertilizerCatalog('fertilizer_catalog'),
  photoJournal('photo_journal'),
  reminders('reminders'),
  vacationMode('vacation_mode'),
  aquarium('aquarium');

  const DashboardQuickSlotAction(this.storageKey);

  final String storageKey;

  /// Safe default shortcut available in the Free plan.
  static const DashboardQuickSlotAction freeDefault = fertilizingToday;

  /// Shortcuts that never depend on module visibility.
  static const Set<DashboardQuickSlotAction> alwaysAvailable = {
    photoJournal,
    reminders,
    vacationMode,
    aquarium,
  };

  static DashboardQuickSlotAction? fromStorageKey(Object? key) {
    if (key is! String) return null;
    final normalized = key.trim();
    for (final action in values) {
      if (action.storageKey == normalized) return action;
    }
    return null;
  }
}

/// One tile of the grid: either a fixed tile or a shortcut.
@immutable
class DashboardQuickEntry {
  const DashboardQuickEntry.fixed(DashboardQuickTile this.fixed)
    : shortcut = null,
      customizable = false;

  const DashboardQuickEntry.shortcut(
    DashboardQuickSlotAction this.shortcut, {
    this.customizable = false,
  }) : fixed = null;

  final DashboardQuickTile? fixed;
  final DashboardQuickSlotAction? shortcut;

  /// True only for the user-selectable 6th tile.
  final bool customizable;

  @override
  bool operator ==(Object other) =>
      other is DashboardQuickEntry &&
      other.fixed == fixed &&
      other.shortcut == shortcut &&
      other.customizable == customizable;

  @override
  int get hashCode => Object.hash(fixed, shortcut, customizable);
}

/// Resolves which shortcut the 6th slot shows. Free users always get the safe
/// default; a saved PRO choice is kept in storage but ignored after a
/// downgrade. Unavailable options fall back to the first available one.
DashboardQuickSlotAction resolveDashboardQuickSlot({
  required DashboardQuickSlotAction? saved,
  required bool isPro,
  required Set<DashboardQuickSlotAction> available,
}) {
  final pool = {...available, ...DashboardQuickSlotAction.alwaysAvailable};
  final preferred = isPro && saved != null
      ? saved
      : DashboardQuickSlotAction.freeDefault;
  if (pool.contains(preferred)) return preferred;
  if (pool.contains(DashboardQuickSlotAction.freeDefault)) {
    return DashboardQuickSlotAction.freeDefault;
  }
  for (final action in DashboardQuickSlotAction.values) {
    if (pool.contains(action)) return action;
  }
  return DashboardQuickSlotAction.aquarium;
}

/// Builds the ordered tile list. Hidden optional modules are replaced with
/// extra shortcuts so the grid always has [dashboardQuickTileCount] tiles and
/// the customizable slot is always the last one.
List<DashboardQuickEntry> buildDashboardQuickLayout({
  required bool showWaterTests,
  required bool showAiScanner,
  required DashboardQuickSlotAction slot,
  required Set<DashboardQuickSlotAction> available,
}) {
  final entries = <DashboardQuickEntry>[
    if (showWaterTests)
      const DashboardQuickEntry.fixed(DashboardQuickTile.measure),
    if (showWaterTests)
      const DashboardQuickEntry.fixed(DashboardQuickTile.trends),
    const DashboardQuickEntry.fixed(DashboardQuickTile.waterChange),
    const DashboardQuickEntry.fixed(DashboardQuickTile.preparations),
    if (showAiScanner)
      const DashboardQuickEntry.fixed(DashboardQuickTile.aiScanner),
  ];
  final pool = {...available, ...DashboardQuickSlotAction.alwaysAvailable};
  final fillers = [
    for (final action in DashboardQuickSlotAction.values)
      if (action != slot && pool.contains(action)) action,
  ];
  var fillerIndex = 0;
  while (entries.length < dashboardQuickTileCount - 1 &&
      fillerIndex < fillers.length) {
    entries.add(DashboardQuickEntry.shortcut(fillers[fillerIndex++]));
  }
  // Never leave an orphan tile, even in unexpected configurations.
  if (entries.length.isEven && entries.last.shortcut != null) {
    entries.removeLast();
  }
  entries.add(DashboardQuickEntry.shortcut(slot, customizable: true));
  return entries;
}

/// Local persistence of the 6th-slot choice (no Firestore schema change).
class DashboardQuickSlotStore {
  const DashboardQuickSlotStore({Future<SharedPreferences>? preferences})
    : _preferences = preferences;

  static const String prefsKey = 'dashboard_quick_slot_v1';

  final Future<SharedPreferences>? _preferences;

  Future<SharedPreferences> get _prefs =>
      _preferences ?? SharedPreferences.getInstance();

  /// Returns null for missing, legacy or corrupted values.
  Future<DashboardQuickSlotAction?> load() async {
    try {
      final prefs = await _prefs;
      return DashboardQuickSlotAction.fromStorageKey(prefs.get(prefsKey));
    } catch (_) {
      return null;
    }
  }

  Future<void> save(DashboardQuickSlotAction action) async {
    try {
      final prefs = await _prefs;
      await prefs.setString(prefsKey, action.storageKey);
    } catch (_) {
      // Preference writes are best effort; the tile still updates in memory.
    }
  }
}

String dashboardQuickSlotLabel(
  AppLocalizations l10n,
  DashboardQuickSlotAction action,
) => switch (action) {
  DashboardQuickSlotAction.fertilizingToday => l10n.quickSlotFertilizingToday,
  DashboardQuickSlotAction.calculators => l10n.quickSlotCalculators,
  DashboardQuickSlotAction.fertilizerCatalog => l10n.quickSlotFertilizerCatalog,
  DashboardQuickSlotAction.photoJournal => l10n.quickSlotPhotoJournal,
  DashboardQuickSlotAction.reminders => l10n.quickSlotReminders,
  DashboardQuickSlotAction.vacationMode => l10n.quickSlotVacationMode,
  DashboardQuickSlotAction.aquarium => l10n.quickSlotAquarium,
};

IconData dashboardQuickSlotIcon(DashboardQuickSlotAction action) =>
    switch (action) {
      DashboardQuickSlotAction.fertilizingToday => Icons.event_repeat_outlined,
      DashboardQuickSlotAction.calculators => Icons.calculate_outlined,
      DashboardQuickSlotAction.fertilizerCatalog => Icons.inventory_2_outlined,
      DashboardQuickSlotAction.photoJournal => Icons.photo_library_outlined,
      DashboardQuickSlotAction.reminders => Icons.notifications_none_outlined,
      DashboardQuickSlotAction.vacationMode => Icons.luggage_outlined,
      DashboardQuickSlotAction.aquarium => Icons.water_outlined,
    };

const Color _accent = Color(0xFF22D3EE);

/// Dashboard "Szybkie akcje" grid with a customizable 6th tile.
class DashboardQuickActions extends StatefulWidget {
  const DashboardQuickActions({
    required this.showWaterTests,
    required this.showAiScanner,
    required this.isPro,
    required this.availableShortcuts,
    required this.onTest,
    required this.onTrends,
    required this.onWaterChange,
    required this.onFertilizing,
    required this.onAiScanner,
    required this.onShortcut,
    required this.onRequestPro,
    this.store = const DashboardQuickSlotStore(),
    super.key,
  });

  final bool showWaterTests;
  final bool showAiScanner;
  final bool isPro;
  final Set<DashboardQuickSlotAction> availableShortcuts;
  final VoidCallback onTest;
  final VoidCallback onTrends;
  final VoidCallback onWaterChange;
  final VoidCallback onFertilizing;
  final VoidCallback onAiScanner;
  final ValueChanged<DashboardQuickSlotAction> onShortcut;
  final Future<void> Function() onRequestPro;
  final DashboardQuickSlotStore store;

  @override
  State<DashboardQuickActions> createState() => _DashboardQuickActionsState();
}

class _DashboardQuickActionsState extends State<DashboardQuickActions> {
  DashboardQuickSlotAction? _saved;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await widget.store.load();
    if (!mounted || saved == null) return;
    setState(() => _saved = saved);
  }

  DashboardQuickSlotAction get _slot => resolveDashboardQuickSlot(
    saved: _saved,
    isPro: widget.isPro,
    available: widget.availableShortcuts,
  );

  Future<void> _customize() async {
    final l10n = AppLocalizations.of(context)!;
    final current = _slot;
    final picked = await showModalBottomSheet<DashboardQuickSlotAction>(
      context: context,
      backgroundColor: const Color(0xFF0B1F2C),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => _QuickSlotPickerSheet(
        current: current,
        isPro: widget.isPro,
        options: [
          for (final action in DashboardQuickSlotAction.values)
            if (widget.availableShortcuts.contains(action) ||
                DashboardQuickSlotAction.alwaysAvailable.contains(action))
              action,
        ],
      ),
    );
    if (!mounted || picked == null || picked == current) return;
    if (!widget.isPro && picked != DashboardQuickSlotAction.freeDefault) {
      await widget.onRequestPro();
      return;
    }
    setState(() => _saved = picked);
    await widget.store.save(picked);
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.quickSlotSaved(dashboardQuickSlotLabel(l10n, picked)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = buildDashboardQuickLayout(
      showWaterTests: widget.showWaterTests,
      showAiScanner: widget.showAiScanner,
      slot: _slot,
      available: widget.availableShortcuts,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.quickActions,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            IconButton(
              key: const Key('quickSlotCustomizeButton'),
              tooltip: l10n.quickSlotCustomize,
              visualDensity: VisualDensity.compact,
              onPressed: _customize,
              icon: const Icon(Icons.tune, color: Colors.white70, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 520 ? 3 : 2;
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final actionHeight =
                82.0 + (textScale > 1 ? (textScale - 1) * 30 : 0);
            return GridView.count(
              crossAxisCount: columns,
              mainAxisExtent: actionHeight,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              children: [for (final entry in layout) _buildTile(l10n, entry)],
            );
          },
        ),
      ],
    );
  }

  Widget _buildTile(AppLocalizations l10n, DashboardQuickEntry entry) {
    final fixed = entry.fixed;
    if (fixed != null) {
      final (icon, label, onTap) = switch (fixed) {
        DashboardQuickTile.measure => (
          const Icon(Icons.biotech_outlined, color: _accent, size: 24),
          l10n.dashboardQuickMeasure,
          widget.onTest,
        ),
        DashboardQuickTile.trends => (
          const Icon(Icons.show_chart_outlined, color: _accent, size: 24),
          l10n.chartTrendsShort,
          widget.onTrends,
        ),
        DashboardQuickTile.waterChange => (
          const _WaterChangeActionIcon(),
          l10n.dashboardQuickWaterChange,
          widget.onWaterChange,
        ),
        DashboardQuickTile.preparations => (
          const Icon(Icons.science_outlined, color: _accent, size: 24),
          l10n.quickPreparations,
          widget.onFertilizing,
        ),
        DashboardQuickTile.aiScanner => (
          const Icon(Icons.auto_awesome_outlined, color: _accent, size: 24),
          l10n.dashboardQuickAi,
          widget.onAiScanner,
        ),
      };
      return DashboardQuickActionTile(
        key: ValueKey('quickTile-${fixed.name}'),
        icon: icon,
        label: label,
        onTap: onTap,
      );
    }
    final action = entry.shortcut!;
    return DashboardQuickActionTile(
      key: ValueKey(
        entry.customizable
            ? 'quickTile-slot'
            : 'quickTile-shortcut-${action.storageKey}',
      ),
      icon: Icon(dashboardQuickSlotIcon(action), color: _accent, size: 24),
      label: dashboardQuickSlotLabel(l10n, action),
      onTap: () => widget.onShortcut(action),
      onLongPress: entry.customizable ? _customize : null,
      showCustomizeMark: entry.customizable,
    );
  }
}

class DashboardQuickActionTile extends StatelessWidget {
  const DashboardQuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.showCustomizeMark = false,
    super.key,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool showCustomizeMark;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF0B1F2C),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    icon,
                    const SizedBox(height: 7),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (showCustomizeMark)
                const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(Icons.tune, color: Colors.white38, size: 14),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickSlotPickerSheet extends StatelessWidget {
  const _QuickSlotPickerSheet({
    required this.current,
    required this.isPro,
    required this.options,
  });

  final DashboardQuickSlotAction current;
  final bool isPro;
  final List<DashboardQuickSlotAction> options;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.quickSlotSheetTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isPro ? l10n.quickSlotSheetSubtitle : l10n.quickSlotFreeHint,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 8),
            for (final action in options)
              _QuickSlotOption(
                action: action,
                selected: action == current,
                locked:
                    !isPro && action != DashboardQuickSlotAction.freeDefault,
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickSlotOption extends StatelessWidget {
  const _QuickSlotOption({
    required this.action,
    required this.selected,
    required this.locked,
  });

  final DashboardQuickSlotAction action;
  final bool selected;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDefault = action == DashboardQuickSlotAction.freeDefault;
    return ListTile(
      key: ValueKey('quickSlotOption-${action.storageKey}'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(dashboardQuickSlotIcon(action), color: _accent),
      title: Text(
        dashboardQuickSlotLabel(l10n, action),
        style: const TextStyle(color: Colors.white),
      ),
      subtitle: isDefault
          ? Text(
              l10n.quickSlotDefaultBadge,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            )
          : null,
      trailing: selected
          ? const Icon(Icons.check_circle, color: Color(0xFF14B8A6))
          : locked
          ? const _ProBadge()
          : const Icon(Icons.radio_button_unchecked, color: Colors.white38),
      onTap: () => Navigator.of(context).pop(action),
    );
  }
}

class _ProBadge extends StatelessWidget {
  const _ProBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFFF59E0B).withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.lock_outline, size: 12, color: Color(0xFFF59E0B)),
        SizedBox(width: 4),
        Text(
          'PRO',
          style: TextStyle(
            color: Color(0xFFF59E0B),
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _WaterChangeActionIcon extends StatelessWidget {
  const _WaterChangeActionIcon();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 28,
    height: 26,
    child: Stack(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Icon(Icons.water_drop_outlined, color: _accent, size: 22),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Icon(Icons.sync, color: Color(0xFF14B8A6), size: 15),
        ),
      ],
    ),
  );
}
