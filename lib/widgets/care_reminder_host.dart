import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../local_reminder_service.dart';
import '../models/aquarium_model.dart';
import '../models/reactivation_models.dart';
import '../models/tank_fertilizer_schedule.dart';
import '../screens/fertilizing_today_screen.dart';
import '../screens/tank_fertilizer_schedule_screen.dart';
import '../screens/water_change_simulator_screen.dart';
import '../services/care_reminder_sync.dart';
import '../services/care_schedule_engine.dart';
import '../services/notification_deep_link.dart';
import '../services/pro_access_service.dart';
import '../services/reactivation_reminder_service.dart';
import '../services/tank_care_schedule_service.dart';
import '../utils/firebase_runtime.dart';

/// Screen a notification deep link should open, or null when the tank no
/// longer exists (the app then simply stays on the dashboard).
Widget? resolveCareDeepLink(
  NotificationDeepLink link,
  List<ScheduleTankRef> tanks,
) {
  ScheduleTankRef? tank;
  for (final candidate in tanks) {
    if (candidate.id == link.tankId) tank = candidate;
  }
  switch (link.kind) {
    case NotificationDeepLinkKind.fertilizingToday:
      // A link naming a tank (home screen widget) lists that tank first.
      return FertilizingTodayScreen(
        tanks: [
          ?tank,
          for (final other in tanks)
            if (other.id != tank?.id) other,
        ],
      );
    case NotificationDeepLinkKind.fertilizerSchedule:
      if (tank == null) return FertilizingTodayScreen(tanks: tanks);
      return TankFertilizerScheduleScreen(
        tank: tank,
        otherTanks: [
          for (final other in tanks)
            if (other.id != tank.id) other,
        ],
      );
    case NotificationDeepLinkKind.waterChange:
      if (tank == null) return null;
      return WaterChangeSimulatorScreen(aquariumId: tank.id);
  }
}

/// Keeps grouped care notifications in sync while the main shell is shown
/// and opens the screen behind a tapped notification.
class CareReminderHost extends StatefulWidget {
  const CareReminderHost({required this.child, super.key});

  final Widget child;

  @override
  State<CareReminderHost> createState() => _CareReminderHostState();
}

class _CareReminderHostState extends State<CareReminderHost>
    with WidgetsBindingObserver {
  final _data = _LazyFirestoreData();
  late final _sync = CareReminderSync(
    loadSchedule: (tankId) =>
        TankCareScheduleStore.instance.load(tankId, refresh: true),
    data: _data,
  );
  final _deepLinks = NotificationDeepLinkController.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(ReactivationReminderService.instance.recordAppOpen());
    _attachIfSignedIn();
    _deepLinks.pending.addListener(_openPendingLink);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openPendingLink();
      if (CareReminderCoordinator.instance.isAttached) unawaited(_safeRun());
    });
  }

  /// Without Firebase (tests, signed-out) nothing is attached, so screens
  /// requesting a sync do not start timers.
  void _attachIfSignedIn() {
    if (safeFirebaseCurrentUser('careReminders') == null) return;
    CareReminderCoordinator.instance.attach(_run);
  }

  Future<void> _safeRun() async {
    try {
      await _run();
    } on Object catch (error) {
      debugPrint('Care reminders: initial sync failed: $error');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ReactivationReminderService.instance.recordAppOpen());
      if (!CareReminderCoordinator.instance.isAttached) _attachIfSignedIn();
      CareReminderCoordinator.instance.requestSync();
    } else if (state == AppLifecycleState.paused) {
      _planReactivation();
    }
  }

  void _planReactivation() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;
    final provider = context.read<AquariumProvider?>();
    final changes = provider?.waterChanges ?? const <WaterChange>[];
    DateTime? lastChange(String tankId) {
      DateTime? latest;
      for (final change in changes) {
        if (change.aquariumId != tankId) continue;
        if (latest == null || change.date.isAfter(latest)) {
          latest = change.date;
        }
      }
      return latest;
    }

    DateTime? lastCare;
    for (final entry in provider?.journalEntries ?? const <JournalEntry>[]) {
      if (lastCare == null || entry.date.isAfter(lastCare)) {
        lastCare = entry.date;
      }
    }
    unawaited(
      ReactivationReminderService.instance.planOnLeave(
        tanks: <ReactivationTank>[
          for (final tank in _tanks())
            (
              id: tank.id,
              name: tank.name,
              lastWaterChange: lastChange(tank.id),
            ),
        ],
        activeTankId: provider?.resolveAquariumId(),
        lastCareActivityAt: lastCare,
        texts: ReactivationTexts(
          title: l10n.reactivationNotificationTitle,
          bodyWithWaterChange: l10n.reactivationNotificationBodyWaterChange,
          bodyGeneric: l10n.reactivationNotificationBodyGeneric,
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    CareReminderCoordinator.instance.detach(_run);
    _deepLinks.pending.removeListener(_openPendingLink);
    super.dispose();
  }

  List<ScheduleTankRef> _tanks() {
    final provider = context.read<AquariumProvider?>();
    return [
      for (final tank in provider?.aquariums ?? const <AquariumProfile>[])
        if (!tank.isArchived) ScheduleTankRef(tank.id, tank.name),
    ];
  }

  Future<void> _run() async {
    if (!mounted) return;
    final userId = safeFirebaseCurrentUser('careReminders')?.uid;
    // Without an account there is no schedule data to remind about.
    if (userId == null) return;
    if (!await LocalReminderService.instance.taskRemindersEnabled()) return;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<AquariumProvider?>();
    final isPro = context.read<ProAccessService?>()?.isProUser ?? false;
    final activeTankId = provider?.resolveAquariumId();
    final localChanges = provider?.waterChanges ?? const <WaterChange>[];
    _data.current = FirestoreCareReminderDataSource(
      userId: userId,
      localLastWaterChange: (tankId) {
        DateTime? latest;
        for (final change in localChanges) {
          if (change.aquariumId != tankId) continue;
          if (latest == null || change.date.isAfter(latest)) {
            latest = change.date;
          }
        }
        return latest;
      },
    );
    await _sync.sync(
      tanks: [for (final tank in _tanks()) (id: tank.id, name: tank.name)],
      isPro: isPro,
      activeTankId: activeTankId,
      texts: CareNotificationTexts(
        fertilizerTitle: l10n.careFertilizerNotificationTitle,
        waterChangeTitle: l10n.careWaterNotificationTitle,
        waterChangeBody: l10n.careWaterNotificationBody,
      ),
    );
  }

  void _openPendingLink() {
    if (!mounted) return;
    final link = _deepLinks.take();
    if (link == null) return;
    final screen = resolveCareDeepLink(link, _tanks());
    if (screen == null) return;
    unawaited(
      Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => screen)),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Resolves the Firestore data source per run so a changed account is used.
class _LazyFirestoreData implements CareReminderDataSource {
  FirestoreCareReminderDataSource? current;

  FirestoreCareReminderDataSource get _data =>
      current ?? (throw StateError('Care reminder data not configured'));

  @override
  Future<List<TankFertilizerScheduleEntry>> fertilizerEntries(String tankId) =>
      _data.fertilizerEntries(tankId);

  @override
  Future<DateTime?> lastWaterChange(String tankId) =>
      _data.lastWaterChange(tankId);

  @override
  Future<List<DateTime>> recentWaterChanges(String tankId, DateTime now) =>
      _data.recentWaterChanges(tankId, now);
}
