import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/aquarium_model.dart';
import '../models/tank_fertilizer_schedule.dart';
import '../services/care_reminder_sync.dart';
import '../services/fertilizer_widget_service.dart';
import '../services/fertilizer_widget_snapshot.dart';
import '../services/notification_deep_link.dart';
import '../services/tank_fertilizer_schedule_service.dart';
import '../utils/firebase_runtime.dart';

/// Keeps the home screen widget in step with the active tank while the main
/// shell is shown, and forwards widget taps to the deep link controller.
class FertilizerWidgetHost extends StatefulWidget {
  const FertilizerWidgetHost({
    required this.child,
    this.service,
    this.repository,
    this.deepLinks,
    this.isSignedIn,
    this.clock = DateTime.now,
    super.key,
  });

  final Widget child;
  final FertilizerWidgetService? service;
  final TankFertilizerScheduleRepository? repository;
  final NotificationDeepLinkController? deepLinks;
  final bool Function()? isSignedIn;
  final DateTime Function() clock;

  @override
  State<FertilizerWidgetHost> createState() => _FertilizerWidgetHostState();
}

class _FertilizerWidgetHostState extends State<FertilizerWidgetHost>
    with WidgetsBindingObserver {
  static const _debounceDelay = Duration(milliseconds: 500);
  // Gives the aquarium list time to load before reporting that there is none.
  static const _noTankDelay = Duration(seconds: 3);
  static const _linkTimeout = Duration(seconds: 5);

  late final _service = widget.service ?? FertilizerWidgetService.instance;
  late final _deepLinks =
      widget.deepLinks ?? NotificationDeepLinkController.instance;
  TankFertilizerScheduleRepository? _repository;
  AquariumProvider? _provider;
  AppLocalizations? _l10n;

  CareTankRef? _tank;
  StreamSubscription<List<TankFertilizerScheduleEntry>>? _entriesSubscription;
  List<TankFertilizerScheduleEntry>? _entries;
  List<DateTime> _waterChanges = const [];
  Timer? _debounce;
  bool _reloadWaterChanges = false;

  StreamSubscription<Uri?>? _clicks;
  NotificationDeepLink? _pendingLink;
  Timer? _linkTimer;

  bool get _signedIn =>
      widget.isSignedIn?.call() ??
      safeFirebaseCurrentUser('fertilizerWidget') != null;

  @override
  void initState() {
    super.initState();
    if (!_service.isSupported) return;
    WidgetsBinding.instance.addObserver(this);
    CareReminderCoordinator.instance.revision.addListener(_onCareDataChanged);
    _clicks = _service.clicks.listen(
      _openFromWidget,
      onError: (Object error) =>
          debugPrint('Fertilizer widget: click stream failed: $error'),
    );
    unawaited(_service.takeInitialLaunch().then(_openFromWidget));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_service.isSupported) return;
    _l10n = AppLocalizations.of(context);
    final provider = context.read<AquariumProvider?>();
    if (!identical(provider, _provider)) {
      _provider?.removeListener(_onProviderChanged);
      _provider = provider?..addListener(_onProviderChanged);
    }
    _syncActiveTank();
    _schedulePublish();
  }

  void _onProviderChanged() {
    _syncActiveTank();
    _schedulePublish();
    _flushLink();
  }

  void _onCareDataChanged() => _schedulePublish(reloadWaterChanges: true);

  CareTankRef? _activeTank() {
    final provider = _provider;
    if (provider == null) return null;
    var tank = provider.selectedAquarium;
    if (tank == null || tank.isArchived) {
      tank = provider.aquariums.where((item) => !item.isArchived).firstOrNull;
    }
    return tank == null ? null : (id: tank.id, name: tank.name);
  }

  void _syncActiveTank() {
    final next = _activeTank();
    final changed = next?.id != _tank?.id;
    _tank = next;
    if (!changed) return;
    unawaited(_entriesSubscription?.cancel());
    _entriesSubscription = null;
    _entries = null;
    _waterChanges = const [];
    if (next == null || !_signedIn) return;
    final repository = _repository ??=
        widget.repository ?? FirestoreTankFertilizerScheduleRepository();
    // Also covers saved, deleted and recorded doses, online or offline.
    _entriesSubscription = repository.watch(next.id).listen(
      (entries) {
        _entries = entries;
        _schedulePublish();
      },
      onError: (Object error) =>
          debugPrint('Fertilizer widget: schedule unavailable: $error'),
    );
    _reloadWaterChanges = true;
  }

  void _schedulePublish({bool reloadWaterChanges = false}) {
    _reloadWaterChanges |= reloadWaterChanges;
    _debounce?.cancel();
    _debounce = Timer(
      _tank == null ? _noTankDelay : _debounceDelay,
      () => unawaited(_refresh()),
    );
  }

  Future<void> _refresh() async {
    await _publish();
    final tank = _tank;
    final repository = _repository;
    if (!_reloadWaterChanges || tank == null || repository == null) return;
    _reloadWaterChanges = false;
    // Slow offline lookups must not delay the dose list published above.
    final dates = await repository.waterChangeDates(
      tank.id,
      now: widget.clock(),
    );
    if (!mounted || _tank?.id != tank.id) return;
    _waterChanges = dates;
    await _publish();
  }

  Future<void> _publish() async {
    final l10n = _l10n;
    if (!mounted || l10n == null || !_signedIn) return;
    final tank = _tank;
    final entries = _entries;
    if (tank != null && entries == null) return;
    await _service.publish(
      buildFertilizerWidgetSnapshot(
        tank: tank,
        entries: entries ?? const [],
        waterChangeDates: _waterChanges,
        now: widget.clock(),
        l10n: l10n,
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _schedulePublish(reloadWaterChanges: true);
    } else if (state == AppLifecycleState.paused) {
      // The home screen is about to be visible.
      unawaited(_publish());
    }
  }

  void _openFromWidget(Uri? uri) {
    final link = fertilizerWidgetLink(uri);
    if (link == null || !mounted) return;
    _pendingLink = link;
    _linkTimer?.cancel();
    _linkTimer = Timer(_linkTimeout, () => _flushLink(force: true));
    _flushLink();
  }

  /// On a cold start the tank list may still be loading; the target screen
  /// needs it.
  void _flushLink({bool force = false}) {
    final link = _pendingLink;
    if (link == null) return;
    if (!force && (_provider?.aquariums.isEmpty ?? false)) return;
    _pendingLink = null;
    _linkTimer?.cancel();
    _deepLinks.pending.value = link;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    CareReminderCoordinator.instance.revision.removeListener(
      _onCareDataChanged,
    );
    _provider?.removeListener(_onProviderChanged);
    _debounce?.cancel();
    _linkTimer?.cancel();
    unawaited(_clicks?.cancel());
    unawaited(_entriesSubscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
