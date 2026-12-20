import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/tank_fertilizer_schedule.dart';
import '../services/fertilizer_schedule_engine.dart';
import '../services/tank_fertilizer_schedule_service.dart';
import '../widgets/fertilizer_due_doses_card.dart';
import '../widgets/fertilizer_schedule_style.dart';
import 'tank_fertilizer_schedule_screen.dart';

/// "Do podania dzisiaj" across all tanks, grouped by tank.
class FertilizingTodayScreen extends StatefulWidget {
  const FertilizingTodayScreen({
    required this.tanks,
    this.repository,
    this.engine = const FertilizerScheduleEngine(),
    this.clock = DateTime.now,
    super.key,
  });

  final List<ScheduleTankRef> tanks;
  final TankFertilizerScheduleRepository? repository;
  final FertilizerScheduleEngine engine;
  final DateTime Function() clock;

  @override
  State<FertilizingTodayScreen> createState() => _FertilizingTodayScreenState();
}

class _FertilizingTodayScreenState extends State<FertilizingTodayScreen> {
  late final TankFertilizerScheduleRepository _repository =
      widget.repository ?? FirestoreTankFertilizerScheduleRepository();
  final _subscriptions = <StreamSubscription<List<TankFertilizerScheduleEntry>>>[];
  final _entries = <String, List<TankFertilizerScheduleEntry>>{};
  final _waterChanges = <String, List<DateTime>>{};
  final _errors = <String, Object>{};

  List<ScheduleTankRef> get _tanks =>
      widget.tanks.where((tank) => tank.id.isNotEmpty).toList();

  @override
  void initState() {
    super.initState();
    for (final tank in _tanks) {
      _subscriptions.add(
        _repository
            .watch(tank.id)
            .listen(
              (entries) => setState(() {
                _entries[tank.id] = entries;
                _errors.remove(tank.id);
              }),
              onError: (Object error) =>
                  setState(() => _errors[tank.id] = error),
            ),
      );
      unawaited(_loadWaterChanges(tank.id));
    }
  }

  Future<void> _loadWaterChanges(String tankId) async {
    final dates = await _repository.waterChangeDates(
      tankId,
      now: widget.clock(),
    );
    if (mounted) setState(() => _waterChanges[tankId] = dates);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  Future<void> _record(
    ScheduleTankRef tank,
    List<TankFertilizerScheduleEntry> entries,
  ) async {
    final appliedAt = widget.clock();
    final recorded = await recordFertilizingWithFeedback(
      context,
      repository: _repository,
      tankId: tank.id,
      entries: entries,
      appliedAt: appliedAt,
    );
    final current = _entries[tank.id];
    if (!recorded || !mounted || current == null) return;
    final ids = entries.map((entry) => entry.id).toSet();
    setState(() {
      _entries[tank.id] = [
        for (final item in current)
          ids.contains(item.id) ? item.copyWith(lastAppliedAt: appliedAt) : item,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tanks = _tanks;
    final names = {for (final tank in tanks) tank.id: tank};
    final loading = tanks.any(
      (tank) => !_entries.containsKey(tank.id) && !_errors.containsKey(tank.id),
    );
    final groups = widget.engine.dueToday(
      entries: _entries.values.expand((entries) => entries),
      now: widget.clock(),
      waterChangeDates: _waterChanges,
      tankOrder: tanks.map((tank) => tank.id).toList(),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.fertScheduleAllTanksTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              Text(
                l10n.fertScheduleTodayTitle,
                style: TextStyle(
                  color: theme.textTheme.headlineSmall?.color,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              if (loading) const LinearProgressIndicator(),
              for (final MapEntry(:key, :value) in _errors.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '${names[key]?.name ?? key}: $value',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              if (tanks.isEmpty)
                ScheduleGlassCard(
                  child: ScheduleEmptyState(
                    icon: Icons.water_outlined,
                    message: l10n.fertScheduleNoTanks,
                  ),
                )
              else if (!loading && groups.isEmpty)
                ScheduleGlassCard(
                  child: ScheduleEmptyState(
                    icon: Icons.check_circle_outline,
                    message: l10n.fertScheduleNothingToday,
                  ),
                )
              else
                for (final group in groups)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: FertilizerDueDosesCard(
                      key: ValueKey('group-${group.tankId}'),
                      title: names[group.tankId]?.name ?? group.tankId,
                      subtitle: l10n.fertScheduleTodayDueCount(
                        group.due.length,
                      ),
                      doses: group.doses,
                      emptyMessage: l10n.fertScheduleTodayAllDone,
                      onRecord: (entries) => _record(
                        names[group.tankId] ??
                            ScheduleTankRef(group.tankId, group.tankId),
                        entries,
                      ),
                    ),
                  ),
              if (tanks.isNotEmpty) ...[
                const SizedBox(height: 4),
                for (final tank in tanks)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.eco_outlined,
                      color: fertilizerScheduleAccent,
                    ),
                    title: Text(tank.name),
                    subtitle: Text(l10n.fertScheduleOpen),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => TankFertilizerScheduleScreen(
                          tank: tank,
                          otherTanks: tanks,
                          repository: widget.repository,
                          engine: widget.engine,
                          clock: widget.clock,
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
