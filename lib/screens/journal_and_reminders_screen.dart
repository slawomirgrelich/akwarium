import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../aquarium_calculators_service.dart';
import '../local_reminder_service.dart';
import '../aquarium_management_screen.dart';
import '../l10n/app_localizations.dart';
import '../models/ai_diagnostic_case.dart';
import '../models/aquarium_model.dart';
import '../models/aquarium_reminder.dart';
import '../models/journal_preparation.dart';
import '../models/tank_fertilizer_schedule.dart';
import '../services/ai_diagnostic_case_service.dart';
import '../services/aquarium_journal_service.dart';
import '../services/database_service.dart';
import '../services/fertilizer_schedule_engine.dart';
import '../services/firestore_service.dart';
import '../services/module_visibility_controller.dart';
import '../services/plan_limits.dart';
import '../services/pro_access_service.dart';
import '../services/review_prompt_service.dart';
import '../services/maintenance_reminder_scheduler.dart';
import '../services/tank_fertilizer_schedule_service.dart';
import 'tank_fertilizer_schedule_screen.dart';
import '../utils/recurrence_interval.dart';
import '../utils/recurrence_format.dart';
import '../widgets/firestore_reminders_widget.dart' show AquariumReminderDialog;
import '../widgets/pro_paywall_dialog.dart';
import '../models/paywall_telemetry_models.dart';
import '../widgets/ai_diagnostic_cases_section.dart';

import 'package:akwarium/utils/app_snackbar.dart';

import '../utils/firebase_runtime.dart';

String _journalTypeLabel(AppLocalizations l10n, JournalEntryType type) =>
    switch (type) {
      JournalEntryType.waterChange => l10n.filterWaterChange,
      JournalEntryType.filter => l10n.filterFilter,
      JournalEntryType.trimming => l10n.filterTrimming,
      JournalEntryType.medication => l10n.filterMeds,
      JournalEntryType.cleaning => l10n.filterCleaning,
      JournalEntryType.fertilizing => l10n.fertilizersTab,
      JournalEntryType.biological => l10n.biologicalProductsTab,
      JournalEntryType.waterTreatment => l10n.waterTreatmentTab,
      JournalEntryType.waterTest => l10n.waterTestTitle,
      JournalEntryType.ai => l10n.journalTypeAi,
    };

/// Marks timeline cards built from [AiDiagnosticCase] documents, which live
/// outside the journal collection and are opened with their own details.
const _aiCaseTag = 'ai_case';

JournalEntryModel aiCaseJournalEntry(
  AppLocalizations l10n,
  AiDiagnosticCase item,
) => JournalEntryModel(
  id: '${_aiCaseTag}_${item.id}',
  aquariumId: item.aquariumId,
  timestamp: item.createdAt,
  entryType: JournalEntryType.ai,
  title: item.problemName,
  notes: '${aiCaseStatusLabel(l10n, item.status)} · ${item.summary}',
  tags: const [_aiCaseTag],
);

bool _isAiCaseEntry(JournalEntryModel entry) => entry.tags.contains(_aiCaseTag);

Future<bool> showFertilizingJournalEntryDialog(
  BuildContext context, {
  bool repeatLast = false,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final provider = context.read<AquariumProvider>();
  final aquariumId = provider.resolveAquariumId();
  if (aquariumId.isEmpty) {
    context.showAppSnackBar(SnackBar(content: Text(l10n.addAquariumToStart)));
    return false;
  }

  final service = AquariumJournalService();
  JournalEntryModel? previous;
  if (repeatLast) {
    try {
      previous = await service.getLastFertilizingEntry(aquariumId);
    } on AquariumJournalServiceException catch (error) {
      if (!context.mounted) return false;
      context.showAppSnackBar(SnackBar(content: Text(error.message)));
      return false;
    }
    final localCandidates = provider.journalEntries
        .where((entry) => entry.aquariumId == aquariumId)
        .map(
          (entry) => JournalEntryModel(
            id: entry.id,
            aquariumId: entry.aquariumId,
            timestamp: entry.timestamp,
            entryType: switch (entry.type) {
              'fertilizing' => JournalEntryType.fertilizing,
              'biological' => JournalEntryType.biological,
              'waterTreatment' => JournalEntryType.waterTreatment,
              'waterTest' => JournalEntryType.waterTest,
              'waterChange' => JournalEntryType.waterChange,
              'filter' => JournalEntryType.filter,
              'trimming' => JournalEntryType.trimming,
              'medication' => JournalEntryType.medication,
              _ => JournalEntryType.cleaning,
            },
            title: entry.title,
            notes: entry.description,
            attachedWaterParameters: entry.attachedWaterParameters,
            tags: entry.tags,
            category: entry.category.name,
            fertilizerName: entry.fertilizerName,
            fertilizerDose: entry.fertilizerDose,
            fertilizerUnit: entry.fertilizerUnit,
            biologicalProductName: entry.biologicalProductName,
            biologicalDose: entry.biologicalDose,
            biologicalUnit: entry.biologicalUnit,
            preparations: entry.preparations,
            isLocalOnly: true,
          ),
        );
    previous = latestFertilizingEntry([
      ...localCandidates,
      ?previous,
    ], aquariumId);
    if (previous == null) {
      if (!context.mounted) return false;
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.noPreviousFertilizingEntry)),
      );
      return false;
    }
  }

  final initial = previous == null
      ? JournalEntryModel(
          id: '',
          aquariumId: aquariumId,
          timestamp: DateTime.now(),
          entryType: JournalEntryType.fertilizing,
          title: l10n.reminderTaskFertilizer,
          notes: '',
        )
      : previous.copyWith(
          id: '',
          timestamp: DateTime.now(),
          isLocalOnly: false,
        );
  if (!context.mounted) return false;
  final entry = await showDialog<JournalEntryModel>(
    context: context,
    builder: (_) => _JournalEntryFormDialog(initial: initial),
  );
  if (entry == null || !context.mounted) return false;

  final saved = entry.copyWith(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    aquariumId: aquariumId,
    entryType: JournalEntryType.fertilizing,
  );
  try {
    await service.addJournalEntry(saved);
    unawaited(ReviewPromptService.instance.recordPositiveAction());
    if (context.mounted) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.fertilizingEntryAdded)),
      );
    }
    return true;
  } on AquariumJournalServiceException catch (error) {
    if (context.mounted) {
      context.showAppSnackBar(SnackBar(content: Text(error.message)));
    }
    return false;
  }
}

Future<bool> showBiologicalJournalEntryDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final aquariumId = context.read<AquariumProvider>().resolveAquariumId();
  if (aquariumId.isEmpty) {
    context.showAppSnackBar(SnackBar(content: Text(l10n.addAquariumToStart)));
    return false;
  }
  final entry = await showDialog<JournalEntryModel>(
    context: context,
    builder: (_) => _JournalEntryFormDialog(
      initial: JournalEntryModel(
        id: '',
        aquariumId: aquariumId,
        timestamp: DateTime.now(),
        entryType: JournalEntryType.biological,
        title: l10n.biologicalEntryDefaultTitle,
        notes: '',
      ),
    ),
  );
  if (entry == null || !context.mounted) return false;
  try {
    await AquariumJournalService().addJournalEntry(
      entry.copyWith(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        aquariumId: aquariumId,
      ),
    );
    unawaited(ReviewPromptService.instance.recordPositiveAction());
    if (context.mounted) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.biologicalEntryAdded)),
      );
    }
    return true;
  } on AquariumJournalServiceException catch (error) {
    if (context.mounted) {
      context.showAppSnackBar(SnackBar(content: Text(error.message)));
    }
    return false;
  }
}

Future<void> showPreparationsQuickAction(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final action = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.eco_outlined, color: Color(0xFF14B8A6)),
            title: Text(l10n.quickFertilizing),
            subtitle: Text(l10n.quickFertilizingSubtitle),
            onTap: () => Navigator.pop(sheetContext, 'fertilizing'),
          ),
          ListTile(
            leading: const Icon(
              Icons.biotech_outlined,
              color: Color(0xFF22D3EE),
            ),
            title: Text(l10n.biologicalProductsTab),
            subtitle: Text(l10n.biologicalProductsDescription),
            onTap: () => Navigator.pop(sheetContext, 'biological'),
          ),
          ListTile(
            leading: const Icon(
              Icons.water_drop_outlined,
              color: Color(0xFF00E5FF),
            ),
            title: Text(l10n.waterTreatmentTab),
            subtitle: Text(l10n.waterTreatmentDescription),
            onTap: () => Navigator.pop(sheetContext, 'waterTreatment'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  if (action == 'fertilizing') {
    await showFertilizingJournalEntryDialog(context);
  } else if (action == 'biological') {
    await showBiologicalJournalEntryDialog(context);
  } else if (action == 'waterTreatment') {
    await showWaterTreatmentJournalEntryDialog(context);
  }
}

Future<bool> showWaterTreatmentJournalEntryDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final aquariumId = context.read<AquariumProvider>().resolveAquariumId();
  if (aquariumId.isEmpty) {
    context.showAppSnackBar(SnackBar(content: Text(l10n.addAquariumToStart)));
    return false;
  }
  final entry = await showDialog<JournalEntryModel>(
    context: context,
    builder: (_) => _JournalEntryFormDialog(
      initial: JournalEntryModel(
        id: '',
        aquariumId: aquariumId,
        timestamp: DateTime.now(),
        entryType: JournalEntryType.waterTreatment,
        title: l10n.waterTreatmentDefaultTitle,
        notes: '',
      ),
    ),
  );
  if (entry == null || !context.mounted) return false;
  try {
    await AquariumJournalService().addJournalEntry(
      entry.copyWith(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        aquariumId: aquariumId,
      ),
    );
    if (context.mounted) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.waterTreatmentAdded)),
      );
    }
    return true;
  } on AquariumJournalServiceException catch (error) {
    if (context.mounted) {
      context.showAppSnackBar(SnackBar(content: Text(error.message)));
    }
    return false;
  }
}

class JournalAndRemindersScreen extends StatefulWidget {
  const JournalAndRemindersScreen({super.key});

  @override
  State<JournalAndRemindersScreen> createState() =>
      _JournalAndRemindersScreenState();
}

class _JournalAndRemindersScreenState extends State<JournalAndRemindersScreen> {
  static final _emptyDashboardReminders = Stream<List<AquariumReminder>>.value(
    const [],
  ).asBroadcastStream();

  AquariumJournalService? _service;
  DatabaseService? _database;
  final _maintenanceReminderScheduler = MaintenanceReminderScheduler();
  Stream<List<AquariumReminder>>? _dashboardRemindersStream;
  Stream<List<MaintenanceTaskModel>>? _maintenanceTasksStream;
  String? _dashboardRemindersUserId;
  String? _dashboardRemindersAquariumId;
  String? _maintenanceTasksAquariumId;
  TankFertilizerScheduleRepository? _fertilizerRepository;
  Stream<List<TankFertilizerScheduleEntry>>? _fertilizerScheduleStream;
  String? _fertilizerScheduleAquariumId;
  AiDiagnosticCaseService? _aiCaseService;
  Stream<List<AiDiagnosticCase>>? _aiCasesStream;
  String? _aiCasesAquariumId;
  List<AiDiagnosticCase> _aiCases = const [];
  final _pendingWaterChangeMigrations = <String>{};
  JournalEntryType? _entryFilter;
  bool _journalMutationPending = false;
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();

  AquariumJournalService get _journalService =>
      _service ??= AquariumJournalService();

  Stream<List<MaintenanceTaskModel>> _maintenanceTasksFor(String aquariumId) {
    if (_maintenanceTasksAquariumId == aquariumId &&
        _maintenanceTasksStream != null) {
      return _maintenanceTasksStream!;
    }
    _maintenanceTasksAquariumId = aquariumId;
    return _maintenanceTasksStream = _journalService.getMaintenanceTasks(
      aquariumId,
    );
  }

  /// Schedule rules shown as planned doses in the calendar. Failures only
  /// hide the doses; they never break the journal.
  Stream<List<TankFertilizerScheduleEntry>> _fertilizerScheduleFor(
    String aquariumId,
  ) {
    if (_fertilizerScheduleAquariumId == aquariumId &&
        _fertilizerScheduleStream != null) {
      return _fertilizerScheduleStream!;
    }
    _fertilizerScheduleAquariumId = aquariumId;
    Stream<List<TankFertilizerScheduleEntry>> stream;
    try {
      stream =
          (_fertilizerRepository ??=
                  FirestoreTankFertilizerScheduleRepository())
              .watch(aquariumId)
              .handleError((Object error) {
                debugPrint('Journal calendar: fertilizer schedule: $error');
              });
    } on Object catch (error) {
      debugPrint('Journal calendar: fertilizer schedule: $error');
      stream = Stream.value(const <TankFertilizerScheduleEntry>[]);
    }
    return _fertilizerScheduleStream = stream;
  }

  /// Saved AI cases shown among journal events. Failures only hide them.
  Stream<List<AiDiagnosticCase>> _aiCasesFor(String aquariumId) {
    if (_aiCasesAquariumId == aquariumId && _aiCasesStream != null) {
      return _aiCasesStream!;
    }
    _aiCasesAquariumId = aquariumId;
    Stream<List<AiDiagnosticCase>> stream;
    try {
      stream = (_aiCaseService ??= AiDiagnosticCaseService())
          .watchCases(aquariumId)
          .handleError((Object error) {
            debugPrint('Journal: AI cases: $error');
          });
    } on Object catch (error) {
      debugPrint('Journal: AI cases: $error');
      stream = Stream.value(const <AiDiagnosticCase>[]);
    }
    return _aiCasesStream = stream;
  }

  Future<void> _openAiCase(
    BuildContext context,
    JournalEntryModel entry,
  ) async {
    final item = _aiCases
        .where((item) => '${_aiCaseTag}_${item.id}' == entry.id)
        .firstOrNull;
    if (item == null) return;
    await showAiDiagnosticCaseDetails(
      context,
      item,
      onStatusChanged: (item, status) => updateAiCaseStatus(
        this.context,
        _aiCaseService,
        entry.aquariumId,
        item,
        status,
      ),
      onAddFollowUp: (item) => addAiCaseFollowUp(
        this.context,
        _aiCaseService,
        entry.aquariumId,
        item,
      ),
    );
  }

  void _openFertilizerSchedule(
    BuildContext context,
    AquariumProvider provider,
    String aquariumId,
  ) {
    final tanks = provider.aquariums
        .map((tank) => ScheduleTankRef(tank.id, tank.name))
        .toList(growable: false);
    final tank =
        tanks.where((tank) => tank.id == aquariumId).firstOrNull ??
        ScheduleTankRef(aquariumId, '');
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            TankFertilizerScheduleScreen(tank: tank, otherTanks: tanks),
      ),
    );
  }

  Stream<List<AquariumReminder>> _remindersForDashboard(
    String? userId,
    String aquariumId,
  ) {
    if (userId == null || userId.isEmpty) return _emptyDashboardReminders;
    if (_dashboardRemindersUserId == userId &&
        _dashboardRemindersAquariumId == aquariumId &&
        _dashboardRemindersStream != null) {
      return _dashboardRemindersStream!;
    }

    _database ??= DatabaseService();
    _dashboardRemindersUserId = userId;
    _dashboardRemindersAquariumId = aquariumId;
    return _dashboardRemindersStream = _database!.getRemindersStream(
      userId,
      aquariumId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AquariumProvider>();
    final showWaterTests = context
        .watch<ModuleVisibilityController>()
        .isVisible(AppModule.waterTests);
    final aquariumId = provider.resolveAquariumId();
    if (aquariumId.isEmpty) {
      return _JournalScaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.addAquariumToStart, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const AquariumManagementScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addTank),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final dashboardUserId = safeFirebaseCurrentUser('JournalAndRemindersScreen')
        ?.uid;
    if (dashboardUserId == null || dashboardUserId.isEmpty) {
      return _JournalScaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 42),
                const SizedBox(height: 12),
                Text(l10n.firebaseGenericError, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
    }
    final dashboardRemindersStream = _remindersForDashboard(
      dashboardUserId,
      aquariumId,
    );

    return StreamBuilder<List<AiDiagnosticCase>>(
      stream: _aiCasesFor(aquariumId),
      builder: (context, aiSnapshot) => StreamBuilder<List<JournalEntryModel>>(
        stream: _journalService.getJournalEntries(aquariumId),
        builder: (context, journalSnapshot) {
          return StreamBuilder<List<ReminderModel>>(
            stream: _journalService.getReminders(aquariumId),
            builder: (context, reminderSnapshot) {
              return StreamBuilder<List<AquariumReminder>>(
                stream: dashboardRemindersStream,
                builder: (context, dashboardReminderSnapshot) {
                  return StreamBuilder<List<MaintenanceTaskModel>>(
                    stream: _maintenanceTasksFor(aquariumId),
                    builder: (context, maintenanceSnapshot) {
                      if (journalSnapshot.connectionState ==
                              ConnectionState.waiting &&
                          reminderSnapshot.connectionState ==
                              ConnectionState.waiting &&
                          dashboardReminderSnapshot.connectionState ==
                              ConnectionState.waiting &&
                          maintenanceSnapshot.connectionState ==
                              ConnectionState.waiting &&
                          !journalSnapshot.hasData &&
                          !reminderSnapshot.hasData &&
                          !dashboardReminderSnapshot.hasData &&
                          !maintenanceSnapshot.hasData) {
                        return const _JournalScaffold(
                          body: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final journal = _mergeJournalEntries(
                        journalSnapshot.data ?? const <JournalEntryModel>[],
                        provider.journalEntries,
                      );
                      final visibleJournal = showWaterTests
                          ? journal
                          : journal
                                .where(
                                  (entry) =>
                                      entry.entryType !=
                                      JournalEntryType.waterTest,
                                )
                                .toList(growable: false);
                      _migrateJournalWaterChanges(
                        provider,
                        aquariumId,
                        journalSnapshot.data ?? const <JournalEntryModel>[],
                      );
                      _aiCases = [
                        for (final item
                            in aiSnapshot.data ?? const <AiDiagnosticCase>[])
                          if (item.aquariumId == aquariumId) item,
                      ];
                      final events = [
                        ...visibleJournal,
                        for (final item in _aiCases)
                          aiCaseJournalEntry(l10n, item),
                      ]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
                      final reminders =
                          reminderSnapshot.data ?? const <ReminderModel>[];
                      final dashboardReminders =
                          dashboardReminderSnapshot.data ??
                          const <AquariumReminder>[];
                      final maintenanceTasks =
                          maintenanceSnapshot.data ??
                          const <MaintenanceTaskModel>[];
                      if (maintenanceSnapshot.hasData) {
                        unawaited(
                          _maintenanceReminderScheduler.syncTasks(
                            maintenanceTasks,
                            notificationBody: AppLocalizations.of(context)!
                                .scheduledAquariumTaskNotification,
                          ),
                        );
                      }
                      final dashboardReminderIds = dashboardReminders
                          .map((reminder) => reminder.id)
                          .toSet();
                      final uniqueJournalReminders = reminders
                          .where(
                            (reminder) =>
                                !dashboardReminderIds.contains(reminder.id),
                          )
                          .toList(growable: false);
                      final error =
                          journalSnapshot.error ??
                          reminderSnapshot.error ??
                          dashboardReminderSnapshot.error ??
                          maintenanceSnapshot.error;
                      if (error != null &&
                          events.isEmpty &&
                          reminders.isEmpty &&
                          dashboardReminders.isEmpty &&
                          maintenanceTasks.isEmpty) {
                        return _JournalScaffold(
                          body: _JournalError(
                            message: _messageFor(context, error),
                          ),
                        );
                      }

                      return _JournalScaffold(
                        onAdd: () => _openEntryForm(context, aquariumId),
                        body: DefaultTabController(
                          length: 2,
                          child: Column(
                            children: [
                              if (_journalMutationPending)
                                const LinearProgressIndicator(minHeight: 2),
                              TabBar(
                                tabs: [
                                  Tab(
                                    icon: Icon(Icons.timeline),
                                    text: l10n.tabTimeline,
                                  ),
                                  Tab(
                                    icon: Icon(Icons.calendar_month),
                                    text: l10n.tabCalendar,
                                  ),
                                ],
                              ),
                              Expanded(
                                child: TabBarView(
                                  children: [
                                    _TimelineTab(
                                      entries: events,
                                      filter: _entryFilter,
                                      showWaterTests: showWaterTests,
                                      onFilterChanged: (value) =>
                                          setState(() => _entryFilter = value),
                                      onDelete: (entry) =>
                                          _deleteJournalEntry(context, entry),
                                      onOpen: (entry) =>
                                          _openJournalEntryDetails(
                                            context,
                                            entry,
                                          ),
                                    ),
                                    StreamBuilder<
                                      List<TankFertilizerScheduleEntry>
                                    >(
                                      stream: _fertilizerScheduleFor(
                                        aquariumId,
                                      ),
                                      builder: (context, fertilizerSnapshot) =>
                                          _CalendarTab(
                                            entries: events,
                                            reminders: uniqueJournalReminders,
                                            dashboardReminders:
                                                dashboardReminders,
                                            maintenanceTasks: maintenanceTasks,
                                            selectedDay: _selectedDay,
                                            focusedDay: _focusedDay,
                                            onDaySelected:
                                                (selected, focused) =>
                                                    setState(() {
                                                      _selectedDay = selected;
                                                      _focusedDay = focused;
                                                    }),
                                            onAdd: () => _openReminderForm(
                                              context,
                                              aquariumId,
                                              uniqueJournalReminders,
                                            ),
                                            onComplete: (reminder) =>
                                                _completeReminder(
                                                  context,
                                                  reminder,
                                                ),
                                            onDelete: (reminder) =>
                                                _deleteReminder(
                                                  context,
                                                  reminder,
                                                ),
                                            onEdit: (reminder) => _editReminder(
                                              context,
                                              reminder,
                                            ),
                                            onCompleteDashboardReminder:
                                                (reminder) =>
                                                    _completeDashboardReminder(
                                                      context,
                                                      dashboardUserId,
                                                      aquariumId,
                                                      reminder,
                                                    ),
                                            onCompleteMaintenanceTask: (task) =>
                                                _completeMaintenanceTask(
                                                  context,
                                                  task,
                                                ),
                                            onEditDashboardReminder:
                                                (reminder) =>
                                                    _editDashboardReminder(
                                                      context,
                                                      dashboardUserId,
                                                      aquariumId,
                                                      reminder,
                                                    ),
                                            onDeleteDashboardReminder:
                                                (reminder) =>
                                                    _deleteDashboardReminder(
                                                      context,
                                                      dashboardUserId,
                                                      aquariumId,
                                                      reminder,
                                                    ),
                                            isProUser: context
                                                .watch<ProAccessService>()
                                                .isProUser,
                                            onOpenEntry: (entry) =>
                                                _openJournalEntryDetails(
                                                  context,
                                                  entry,
                                                ),
                                            onDeleteEntry: (entry) =>
                                                _deleteJournalEntry(
                                                  context,
                                                  entry,
                                                ),
                                            fertilizerSchedule:
                                                fertilizerSnapshot.data ??
                                                const <
                                                  TankFertilizerScheduleEntry
                                                >[],
                                            onOpenFertilizerSchedule: () =>
                                                _openFertilizerSchedule(
                                                  context,
                                                  provider,
                                                  aquariumId,
                                                ),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  List<JournalEntryModel> _mergeJournalEntries(
    List<JournalEntryModel> cloudEntries,
    List<JournalEntry> localEntries,
  ) {
    final entriesById = <String, JournalEntryModel>{
      for (final entry in cloudEntries) entry.id: entry,
    };
    for (final entry in localEntries) {
      entriesById.putIfAbsent(
        entry.id,
        () => JournalEntryModel(
          id: entry.id,
          aquariumId: entry.aquariumId,
          timestamp: entry.timestamp,
          entryType: switch (entry.type) {
            'waterChange' => JournalEntryType.waterChange,
            'filter' => JournalEntryType.filter,
            'trimming' => JournalEntryType.trimming,
            'medication' => JournalEntryType.medication,
            'fertilizing' => JournalEntryType.fertilizing,
            'biological' => JournalEntryType.biological,
            'waterTreatment' => JournalEntryType.waterTreatment,
            'waterTest' => JournalEntryType.waterTest,
            'ai' => JournalEntryType.ai,
            _ => JournalEntryType.cleaning,
          },
          title: entry.title,
          notes: entry.description,
          attachedWaterParameters: entry.attachedWaterParameters,
          tags: entry.tags,
          category: entry.category.name,
          fertilizerName: entry.fertilizerName,
          fertilizerDose: entry.fertilizerDose,
          fertilizerUnit: entry.fertilizerUnit,
          isLocalOnly: true,
        ),
      );
    }
    return entriesById.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  void _migrateJournalWaterChanges(
    AquariumProvider provider,
    String aquariumId,
    List<JournalEntryModel> entries,
  ) {
    final aquarium = provider.aquariums
        .where((item) => item.id == aquariumId)
        .firstOrNull;
    if (aquarium == null) return;
    final existingIds = provider.waterChanges
        .map((change) => change.id)
        .toSet();
    for (final entry in entries) {
      if (entry.entryType != JournalEntryType.waterChange ||
          entry.id.isEmpty ||
          existingIds.contains(entry.id) ||
          !_pendingWaterChangeMigrations.add(entry.id)) {
        continue;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pendingWaterChangeMigrations.remove(entry.id);
        if (!mounted ||
            provider.waterChanges.any((change) => change.id == entry.id)) {
          return;
        }
        final percentage = entry.percentageWaterChanged;
        if (percentage != null &&
            (!percentage.isFinite || percentage <= 0 || percentage > 100)) {
          debugPrint(
            'Skipping invalid legacy water-change percentage '
            'for journal entry ${entry.id}.',
          );
          return;
        }
        provider.addWaterChange(
          WaterChange(
            id: entry.id,
            aquariumId: aquariumId,
            date: entry.timestamp,
            volumeLiters: percentage == null
                ? null
                : waterChangeVolumeLiters(
                    amount: percentage,
                    netVolumeLiters: aquarium.volumeNetLiters,
                    isPercent: true,
                  ),
            notes: [
              if (percentage != null) '${percentage.toStringAsFixed(0)}%',
              if (entry.notes.trim().isNotEmpty) entry.notes.trim(),
            ].join(' · '),
          ),
        );
      });
    }
  }

  Future<void> _openEntryForm(BuildContext context, String aquariumId) async {
    final provider = context.read<AquariumProvider>();
    aquariumId = provider.resolveAquariumId(aquariumId);
    if (aquariumId.isEmpty) {
      _showMessage(
        context,
        AppLocalizations.of(context)!.addAquariumToStart,
        error: true,
      );
      return;
    }

    final entry = await showDialog<JournalEntryModel>(
      context: context,
      builder: (_) => const _JournalEntryFormDialog(),
    );
    if (entry == null || !context.mounted) return;
    final savedEntry = JournalEntryModel(
      id: entry.id.isEmpty
          ? DateTime.now().microsecondsSinceEpoch.toString()
          : entry.id,
      aquariumId: aquariumId,
      timestamp: entry.timestamp,
      entryType: entry.entryType,
      title: entry.title,
      notes: entry.notes,
      percentageWaterChanged: entry.percentageWaterChanged,
      fertilizerName: entry.fertilizerName,
      fertilizerDose: entry.fertilizerDose,
      fertilizerUnit: entry.fertilizerUnit,
      biologicalProductName: entry.biologicalProductName,
      biologicalDose: entry.biologicalDose,
      biologicalUnit: entry.biologicalUnit,
      preparations: entry.preparations,
    );
    try {
      if (entry.entryType == JournalEntryType.waterChange) {
        final aquarium = provider.selectedAquarium;
        final percentage = entry.percentageWaterChanged;
        if (aquarium == null || aquarium.isArchived) {
          _showMessage(
            context,
            AppLocalizations.of(context)!.addAquariumToStart,
            error: true,
          );
          return;
        }
        if (percentage == null ||
            !percentage.isFinite ||
            percentage <= 0 ||
            percentage > 100) {
          _showMessage(
            context,
            AppLocalizations.of(context)!.invalidWaterChangeAmount,
            error: true,
          );
          return;
        }
        provider.addWaterChange(
          WaterChange(
            id: savedEntry.id,
            aquariumId: aquariumId,
            date: savedEntry.timestamp,
            volumeLiters: waterChangeVolumeLiters(
              amount: percentage,
              netVolumeLiters: aquarium.volumeNetLiters,
              isPercent: true,
            ),
            notes: [
              '${percentage.toStringAsFixed(0)}%',
              if (savedEntry.notes.trim().isNotEmpty) savedEntry.notes.trim(),
            ].join(' · '),
          ),
        );
      } else {
        await _journalService.addJournalEntry(savedEntry);
      }
      unawaited(ReviewPromptService.instance.recordPositiveAction());
      if (context.mounted) {
        _showMessage(context, AppLocalizations.of(context)!.entryAddedMessage);
      }
    } on AquariumJournalServiceException catch (error) {
      ReviewPromptService.instance.markCriticalFailure();
      if (context.mounted) _showMessage(context, error.message, error: true);
    }
  }

  Future<void> _openJournalEntryDetails(
    BuildContext context,
    JournalEntryModel entry,
  ) async {
    if (_isAiCaseEntry(entry)) {
      await _openAiCase(context, entry);
      return;
    }
    final action = await showModalBottomSheet<_JournalEntryAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _JournalEntryDetails(entry: entry),
    );
    if (!context.mounted || action == null) return;
    if (action == _JournalEntryAction.edit) {
      await _editJournalEntry(context, entry);
    } else {
      await _deleteJournalEntry(context, entry);
    }
  }

  Future<void> _editJournalEntry(
    BuildContext context,
    JournalEntryModel entry,
  ) async {
    if (entry.entryType == JournalEntryType.waterTest) return;
    final provider = context.read<AquariumProvider>();
    final edited = await showDialog<JournalEntryModel>(
      context: context,
      builder: (_) => _JournalEntryFormDialog(initial: entry),
    );
    if (edited == null || !context.mounted) return;
    setState(() => _journalMutationPending = true);

    try {
      if (entry.isLocalOnly &&
          entry.entryType != JournalEntryType.waterChange) {
        final original = provider.journalEntries
            .where((item) => item.id == entry.id)
            .firstOrNull;
        if (original == null) {
          throw StateError('Wpis nie jest już dostępny.');
        }
        provider.updateJournalEntry(
          JournalEntry(
            id: original.id,
            aquariumId: original.aquariumId,
            date: edited.timestamp,
            title: edited.title,
            description: edited.notes,
            type: original.type,
            imagePaths: original.imagePaths,
            category: original.category,
            tags: original.tags,
            attachedWaterParameters: original.attachedWaterParameters,
            fertilizerName: edited.fertilizerName,
            fertilizerDose: edited.fertilizerDose,
            fertilizerUnit: edited.fertilizerUnit,
            biologicalProductName: edited.biologicalProductName,
            biologicalDose: edited.biologicalDose,
            biologicalUnit: edited.biologicalUnit,
          ),
        );
      } else {
        await _journalService.updateJournalEntry(edited);
        if (entry.entryType == JournalEntryType.waterChange) {
          final change = provider.waterChanges
              .where((item) => item.id == entry.id)
              .firstOrNull;
          if (change != null) {
            provider.updateWaterChange(
              WaterChange(
                id: change.id,
                aquariumId: change.aquariumId,
                date: edited.timestamp,
                volumeLiters: change.volumeLiters,
                notes: edited.notes,
              ),
            );
          }
        }
      }
      if (context.mounted) {
        _showMessage(
          context,
          AppLocalizations.of(context)!.journalEntryUpdated,
        );
      }
    } on Object catch (error) {
      debugPrint('Journal entry update failed: $error');
      if (context.mounted) {
        _showMessage(
          context,
          AppLocalizations.of(context)!.journalEntryUpdateError,
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _journalMutationPending = false);
    }
  }

  Future<void> _deleteJournalEntry(
    BuildContext context,
    JournalEntryModel entry,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.journalDeleteEntryTitle),
        content: Text(l10n.journalDeleteEntryBody(entry.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    setState(() => _journalMutationPending = true);

    try {
      if (entry.entryType == JournalEntryType.waterTest) {
        await _deleteWaterTest(context, entry, confirm: false);
      } else if (entry.isLocalOnly &&
          entry.entryType != JournalEntryType.waterChange) {
        final provider = context.read<AquariumProvider>();
        final original = provider.journalEntries
            .where((item) => item.id == entry.id)
            .firstOrNull;
        if (original != null) {
          await provider.deleteJournalEntry(original);
        }
      } else if (entry.entryType == JournalEntryType.waterChange) {
        await context.read<AquariumProvider>().deleteWaterChange(
          entry.aquariumId,
          entry.id,
        );
      } else {
        await _journalService.deleteJournalEntry(entry);
      }
      if (context.mounted) {
        _showMessage(context, l10n.journalEntryDeleted);
      }
    } on Object catch (error) {
      debugPrint('Journal entry deletion failed: $error');
      if (context.mounted) {
        _showMessage(context, l10n.journalEntryDeleteError, error: true);
      }
    } finally {
      if (mounted) setState(() => _journalMutationPending = false);
    }
  }

  Future<void> _editReminder(
    BuildContext context,
    ReminderModel existing,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final isPro = context.read<ProAccessService>().isProUser;
    final edited = await showDialog<ReminderModel>(
      context: context,
      builder: (_) => _ReminderFormDialog(initial: existing),
    );
    if (edited == null || !context.mounted) return;
    // Existing PRO reminders stay editable in Free; only newly enabling a PRO
    // option on a reminder is gated.
    if (!isPro && edited.isProFeature && !existing.isProFeature) {
      await ProPaywallDialog.show(context, source: PaywallSource.other);
      return;
    }

    try {
      await _journalService.updateReminder(edited);
      if (edited.isCompleted || !isPro) {
        await LocalReminderService.instance.cancel(edited.notificationId());
      } else {
        await _scheduleReminder(l10n, edited);
      }
    } on AquariumJournalServiceException catch (error) {
      if (context.mounted) _showMessage(context, error.message, error: true);
    }
  }

  Future<void> _completeDashboardReminder(
    BuildContext context,
    String? userId,
    String aquariumId,
    AquariumReminder reminder,
  ) async {
    if (userId == null || userId.isEmpty) {
      _showMessage(
        context,
        AppLocalizations.of(context)!.firebaseGenericError,
        error: true,
      );
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    if (reminder.taskType == ReminderTaskType.waterChange &&
        context.read<AquariumProvider>().selectedAquarium?.isArchived == true) {
      _showMessage(context, l10n.archivedHistoryNotice, error: true);
      return;
    }
    try {
      final AquariumReminder updated;
      if (reminder.isCompleted) {
        return;
      } else {
        final completedAt = DateTime.now();
        updated = await (_database ??= DatabaseService()).completeReminder(
          userId,
          aquariumId,
          reminder,
          completedAt: completedAt,
        );
      }
      if (updated.isCompleted || !updated.isEnabled) {
        await LocalReminderService.instance.cancel(updated.notificationId());
      } else {
        await _scheduleDashboardReminder(updated, l10n);
      }
    } on Object catch (error, stackTrace) {
      debugPrint('Dashboard reminder completion failed: $error\n$stackTrace');
      if (context.mounted) {
        _showMessage(context, l10n.aquariumTaskUpdateFailed, error: true);
      }
    }
  }

  Future<void> _completeMaintenanceTask(
    BuildContext context,
    MaintenanceTaskModel task,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final updated = await _journalService.completeMaintenanceTask(task);
      await _maintenanceReminderScheduler.scheduleTask(
        updated,
        notificationBody: l10n.scheduledAquariumTaskNotification,
      );
    } on AquariumJournalServiceException catch (error) {
      if (context.mounted) {
        _showMessage(context, error.message, error: true);
      }
    }
  }

  Future<void> _editDashboardReminder(
    BuildContext context,
    String? userId,
    String aquariumId,
    AquariumReminder existing,
  ) async {
    if (userId == null || userId.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final edited = await showDialog<AquariumReminder>(
      context: context,
      builder: (_) => AquariumReminderDialog(initial: existing),
    );
    if (edited == null || !context.mounted) return;
    final updated = edited.copyWith(
      id: existing.id,
      tankId: aquariumId,
      isCompleted: existing.isCompleted,
      lastCompletedAt: existing.lastCompletedAt,
      isEnabled: existing.isEnabled,
    );
    try {
      await (_database ??= DatabaseService()).updateReminder(
        userId,
        aquariumId,
        updated,
      );
      if (updated.isCompleted || !updated.isEnabled) {
        await LocalReminderService.instance.cancel(updated.notificationId());
      } else {
        await _scheduleDashboardReminder(updated, l10n);
      }
    } on Object catch (error, stackTrace) {
      debugPrint('Dashboard reminder edit failed: $error\n$stackTrace');
      if (context.mounted) {
        _showMessage(context, l10n.aquariumTaskUpdateFailed, error: true);
      }
    }
  }

  Future<NotificationScheduleResult> _scheduleDashboardReminder(
    AquariumReminder reminder,
    AppLocalizations l10n,
  ) async {
    final result = await LocalReminderService.instance.schedule(
      ScheduledReminder(
        id: reminder.notificationId(),
        title: reminder.title,
        body: l10n.scheduledAquariumTaskNotification,
        date: reminder.dueDate,
      ),
    );
    _showNotificationScheduleResult(result);
    return result;
  }

  Future<void> _openReminderForm(
    BuildContext context,
    String aquariumId,
    List<ReminderModel> reminders,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    aquariumId = context.read<AquariumProvider>().resolveAquariumId(aquariumId);
    if (aquariumId.isEmpty) {
      _showMessage(context, l10n.addAquariumToStart, error: true);
      return;
    }

    final isPro = context.read<ProAccessService>().isProUser;
    final activeCount = reminders.where((item) => !item.isCompleted).length;
    if (!isPro && activeCount >= PlanLimits.freeActiveReminders) {
      await ProPaywallDialog.show(context, source: PaywallSource.other);
      return;
    }

    final reminder = await showDialog<ReminderModel>(
      context: context,
      builder: (_) => const _ReminderFormDialog(),
    );
    if (reminder == null || !context.mounted) return;
    if (!isPro && reminder.isProFeature) {
      await ProPaywallDialog.show(context, source: PaywallSource.other);
      return;
    }

    final saved = reminder.copyWith(aquariumId: aquariumId);
    try {
      await _journalService.addReminder(saved);
      if (isPro) await _scheduleReminder(l10n, saved);
      if (context.mounted) {
        _showMessage(context, l10n.reminderAddedMessage);
      }
    } on AquariumJournalServiceException catch (error) {
      if (context.mounted) _showMessage(context, error.message, error: true);
    }
  }

  Future<void> _completeReminder(
    BuildContext context,
    ReminderModel reminder,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final aquariumId = context.read<AquariumProvider>().resolveAquariumId(
      reminder.aquariumId,
    );
    if (aquariumId.isEmpty) {
      _showMessage(context, l10n.addAquariumToStart, error: true);
      return;
    }

    reminder = reminder.copyWith(aquariumId: aquariumId);
    final isPro = context.read<ProAccessService>().isProUser;
    try {
      final updated = await _journalService.markReminderCompleted(reminder);
      if (updated.isRecurring) {
        if (isPro) {
          await _scheduleReminder(l10n, updated);
        } else {
          await LocalReminderService.instance.cancel(updated.notificationId());
        }
      } else if (!updated.isCompleted) {
        await _scheduleReminder(l10n, updated);
      } else {
        await LocalReminderService.instance.cancel(updated.notificationId());
      }
    } on AquariumJournalServiceException catch (error) {
      if (context.mounted) _showMessage(context, error.message, error: true);
    }
  }

  Future<void> _deleteReminder(
    BuildContext context,
    ReminderModel reminder,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.journalDeleteEntryTitle),
        content: Text(l10n.journalDeleteEntryBody(reminder.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final aquariumId = context.read<AquariumProvider>().resolveAquariumId(
      reminder.aquariumId,
    );
    if (aquariumId.isEmpty) {
      _showMessage(
        context,
        AppLocalizations.of(context)!.addAquariumToStart,
        error: true,
      );
      return;
    }

    try {
      await _journalService.deleteReminder(
        reminder.copyWith(aquariumId: aquariumId),
      );
      await LocalReminderService.instance.cancel(reminder.notificationId());
    } on AquariumJournalServiceException catch (error) {
      if (context.mounted) _showMessage(context, error.message, error: true);
    }
  }

  Future<void> _deleteDashboardReminder(
    BuildContext context,
    String? userId,
    String aquariumId,
    AquariumReminder reminder,
  ) async {
    if (userId == null || userId.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.journalDeleteEntryTitle),
        content: Text(l10n.journalDeleteEntryBody(reminder.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await (_database ??= DatabaseService()).deleteReminder(
        userId,
        aquariumId,
        reminder.id,
      );
      await LocalReminderService.instance.cancel(reminder.notificationId());
    } on Object catch (error) {
      debugPrint('Dashboard reminder deletion failed: $error');
      if (context.mounted) {
        _showMessage(context, l10n.aquariumTaskUpdateFailed, error: true);
      }
    }
  }

  Future<void> _deleteWaterTest(
    BuildContext context,
    JournalEntryModel entry, {
    bool confirm = true,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final aquariumId = context.read<AquariumProvider>().resolveAquariumId(
      entry.aquariumId,
    );
    if (aquariumId.isEmpty) {
      _showMessage(context, l10n.addAquariumToStart, error: true);
      return;
    }

    if (confirm) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.waterTestDeleteTitle),
          content: Text(l10n.waterTestDeletePrompt),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.deleteAction),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }

    try {
      await FirestoreService().deleteWaterParameter(aquariumId, entry.id);
      if (context.mounted) _showMessage(context, l10n.waterTestDeletedMessage);
    } on FirestoreServiceException catch (error) {
      debugPrint('Water-test deletion failed: $error');
      if (!confirm) rethrow;
      if (context.mounted) {
        _showMessage(context, l10n.waterTestDeleteFailed, error: true);
      }
    }
  }

  Future<NotificationScheduleResult> _scheduleReminder(
    AppLocalizations l10n,
    ReminderModel reminder,
  ) async {
    final result = await LocalReminderService.instance.schedule(
      ScheduledReminder(
        id: reminder.notificationId(),
        title: reminder.title,
        body: reminder.isRecurring
            ? formatRecurrenceInterval(
                l10n,
                reminder.repeatCount,
                reminder.intervalUnit,
              )
            : l10n.scheduledAquariumTaskNotification,
        date: reminder.nextDueDate,
      ),
    );
    _showNotificationScheduleResult(result);
    return result;
  }

  void _showNotificationScheduleResult(NotificationScheduleResult result) {
    if (!mounted ||
        result == NotificationScheduleResult.scheduled ||
        result == NotificationScheduleResult.disabled) {
      return;
    }
    _showMessage(
      context,
      AppLocalizations.of(context)!.localNotificationScheduleFailed,
      error: true,
    );
  }

  String _messageFor(BuildContext context, Object error) {
    if (error is AquariumJournalServiceException) return error.message;
    return AppLocalizations.of(context)!.journalLoadError;
  }

  void _showMessage(
    BuildContext context,
    String message, {
    bool error = false,
  }) {
    context.showAppSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : null,
      ),
    );
  }
}

class _JournalScaffold extends StatelessWidget {
  const _JournalScaffold({required this.body, this.onAdd});

  final Widget body;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.journalTitle),
        actions: [
          if (onAdd != null)
            IconButton(
              tooltip: l10n.addEntryTooltip,
              onPressed: onAdd,
              icon: const Icon(Icons.add),
            ),
        ],
      ),
      body: body,
    );
  }
}

class _TimelineTab extends StatelessWidget {
  const _TimelineTab({
    required this.entries,
    required this.filter,
    required this.showWaterTests,
    required this.onFilterChanged,
    required this.onDelete,
    required this.onOpen,
  });

  final List<JournalEntryModel> entries;
  final JournalEntryType? filter;
  final bool showWaterTests;
  final ValueChanged<JournalEntryType?> onFilterChanged;
  final ValueChanged<JournalEntryModel> onDelete;
  final ValueChanged<JournalEntryModel> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filtered = entries
        .where((entry) => filter == null || entry.entryType == filter)
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: Text(l10n.allEntries),
                selected: filter == null,
                onSelected: (_) => onFilterChanged(null),
              ),
              ...JournalEntryType.values
                  .where(
                    (type) =>
                        showWaterTests || type != JournalEntryType.waterTest,
                  )
                  .map(
                    (type) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(_journalTypeLabel(l10n, type)),
                        selected: filter == type,
                        onSelected: (_) => onFilterChanged(type),
                      ),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (filtered.isEmpty)
          _JournalEmpty(icon: Icons.timeline, text: l10n.noEntriesForFilter)
        else
          ...filtered.map(
            (entry) => JournalTimelineCard(
              entry: entry,
              onOpen: () => onOpen(entry),
              onDelete: () => onDelete(entry),
            ),
          ),
      ],
    );
  }
}

class JournalTimelineCard extends StatelessWidget {
  const JournalTimelineCard({
    required this.entry,
    required this.onDelete,
    required this.onOpen,
    super.key,
  });

  final JournalEntryModel entry;
  final VoidCallback onDelete;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final preparations = entry.effectivePreparations;
    final accent = entry.entryType == JournalEntryType.ai
        ? const Color(0xFF22D3EE)
        : Colors.teal;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onOpen,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: accent.withValues(alpha: 0.12),
          child: Icon(_iconFor(entry.entryType), color: accent),
        ),
        title: Text(
          entry.entryType == JournalEntryType.waterTest
              ? l10n.waterTestTitle
              : entry.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          [
            '${_journalTypeLabel(l10n, entry.entryType)} · ${_formatDate(entry.timestamp)}',
            if (entry.taskCompleted)
              entry.nextScheduledDate == null
                  ? l10n.taskCompletedOneTime
                  : l10n.taskCompletionRecurring(
                      _formatDateTime(entry.nextScheduledDate!),
                    ),
            if (preparations.isNotEmpty)
              preparations
                  .map(
                    (item) =>
                        '${item.name}${item.dose == null ? '' : ' · ${_formatDose(item.dose!)} ${item.unit}'}',
                  )
                  .join('  •  '),
            if (entry.notes.trim().isNotEmpty && !entry.taskCompleted)
              entry.notes.trim(),
          ].join('\n'),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (entry.percentageWaterChanged case final percentage?)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text('${percentage.toStringAsFixed(0)}%'),
              ),
            if (!_isAiCaseEntry(entry))
              IconButton(
                tooltip: l10n.deleteAction,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }
}

enum _JournalEntryAction { edit, delete }

class _JournalEntryDetails extends StatelessWidget {
  const _JournalEntryDetails({required this.entry});

  final JournalEntryModel entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.journalEntryDetails,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          const SizedBox(height: 8),
          Text(entry.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Chip(label: Text(_journalTypeLabel(l10n, entry.entryType))),
              Chip(label: Text(_formatDateTime(entry.timestamp))),
            ],
          ),
          const SizedBox(height: 16),
          SelectableText(
            entry.taskCompleted
                ? entry.nextScheduledDate == null
                      ? l10n.taskCompletedOneTime
                      : l10n.taskCompletedNext(
                          _formatDateTime(entry.nextScheduledDate!),
                        )
                : entry.notes.trim().isEmpty
                ? '-'
                : entry.notes,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(height: 1.45),
          ),
          if (entry.percentageWaterChanged case final percentage?) ...[
            const SizedBox(height: 16),
            _DetailValue(
              label: l10n.waterReplaced,
              value: '${percentage.toStringAsFixed(0)}%',
            ),
          ],
          if (entry.effectivePreparations.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              l10n.usedPreparations,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final preparation in entry.effectivePreparations)
              _DetailValue(
                label: preparation.name,
                value: preparation.dose == null
                    ? preparation.unit
                    : '${_formatDose(preparation.dose!)} ${preparation.unit}',
              ),
          ],
          if (entry.attachedWaterParameters?.isNotEmpty == true) ...[
            const SizedBox(height: 18),
            Text(
              l10n.journalEntryParameters,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...entry.attachedWaterParameters!.entries.map(
              (parameter) => _DetailValue(
                label: parameter.key,
                value: parameter.value.toString(),
              ),
            ),
          ],
          const SizedBox(height: 24),
          if (entry.entryType != JournalEntryType.waterTest)
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, _JournalEntryAction.edit),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.journalEditEntry),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(context, _JournalEntryAction.delete),
            icon: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            label: Text(
              l10n.deleteAction,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailValue extends StatelessWidget {
  const _DetailValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _CalendarTab extends StatelessWidget {
  const _CalendarTab({
    required this.entries,
    required this.reminders,
    required this.dashboardReminders,
    required this.maintenanceTasks,
    required this.selectedDay,
    required this.focusedDay,
    required this.onDaySelected,
    required this.onAdd,
    required this.onComplete,
    required this.onDelete,
    required this.onEdit,
    required this.onCompleteDashboardReminder,
    required this.onCompleteMaintenanceTask,
    required this.onEditDashboardReminder,
    required this.onDeleteDashboardReminder,
    required this.isProUser,
    required this.onOpenEntry,
    required this.onDeleteEntry,
    this.fertilizerSchedule = const [],
    this.onOpenFertilizerSchedule,
  }) : fertilizerEngine = const FertilizerScheduleEngine();

  final List<JournalEntryModel> entries;
  final List<ReminderModel> reminders;
  final List<AquariumReminder> dashboardReminders;
  final List<MaintenanceTaskModel> maintenanceTasks;
  final DateTime selectedDay;
  final DateTime focusedDay;
  final void Function(DateTime, DateTime) onDaySelected;
  final VoidCallback onAdd;
  final ValueChanged<ReminderModel> onComplete;
  final ValueChanged<ReminderModel> onDelete;
  final ValueChanged<ReminderModel> onEdit;
  final ValueChanged<AquariumReminder> onCompleteDashboardReminder;
  final ValueChanged<MaintenanceTaskModel> onCompleteMaintenanceTask;
  final ValueChanged<AquariumReminder> onEditDashboardReminder;
  final ValueChanged<AquariumReminder> onDeleteDashboardReminder;
  final bool isProUser;
  final ValueChanged<JournalEntryModel> onOpenEntry;
  final ValueChanged<JournalEntryModel> onDeleteEntry;
  final List<TankFertilizerScheduleEntry> fertilizerSchedule;
  final VoidCallback? onOpenFertilizerSchedule;
  final FertilizerScheduleEngine fertilizerEngine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    List<TankFertilizerScheduleEntry> dosesOn(DateTime day) =>
        fertilizerEngine.plannedOn(fertilizerSchedule, day, now: now);
    final selectedDoses = dosesOn(selectedDay);
    final calendarReminders = <_CalendarReminderItem>[
      ...reminders.map(_CalendarReminderItem.fromJournalReminder),
      ...dashboardReminders.map(_CalendarReminderItem.fromDashboardReminder),
    ]..sort((first, second) => first.dueDate.compareTo(second.dueDate));
    final selected = _calendarRemindersOnDay(
      reminders,
      dashboardReminders,
      selectedDay,
    );
    final selectedMaintenance = _calendarMaintenanceOnDay(
      maintenanceTasks,
      selectedDay,
    );
    final selectedEntries = entries
        .where((entry) => isSameDay(entry.timestamp, selectedDay))
        .toList(growable: false);
    final upcoming = calendarReminders
        .where((reminder) => !reminder.isCompleted)
        .toList();

    Widget reminderTile(_CalendarReminderItem item) {
      if (item.journalReminder case final reminder?) {
        final occurrence = reminder.copyWith(nextDueDate: item.dueDate);
        return _ReminderTile(
          reminder: occurrence,
          canComplete: !_isFutureReminderOccurrence(item.dueDate),
          onComplete: () => onComplete(occurrence),
          onDelete: () => onDelete(occurrence),
          onEdit: () => onEdit(reminder),
        );
      }
      final original = item.dashboardReminder!;
      final reminder = original.copyWith(dueDate: item.dueDate);
      return _DashboardReminderTile(
        reminder: reminder,
        canComplete: !_isFutureReminderOccurrence(item.dueDate),
        onComplete: () => onCompleteDashboardReminder(reminder),
        onEdit: () => onEditDashboardReminder(original),
        onDelete: () => onDeleteDashboardReminder(original),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.upcomingTasks,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            if (!isProUser) const ProBadge(compact: true),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: l10n.addReminderTooltip,
              onPressed: onAdd,
              icon: const Icon(Icons.add_task),
            ),
          ],
        ),
        const SizedBox(height: 8),
        JournalCalendarCard(
          focusedDay: focusedDay,
          selectedDay: selectedDay,
          onDaySelected: onDaySelected,
          eventLoader: (day) => [
            ..._calendarRemindersOnDay(reminders, dashboardReminders, day),
            ..._calendarMaintenanceOnDay(maintenanceTasks, day),
            ...entries.where((entry) => isSameDay(entry.timestamp, day)),
            ...dosesOn(day),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          journalDayHeading(l10n, selectedDay),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (selected.isEmpty &&
            selectedEntries.isEmpty &&
            selectedMaintenance.isEmpty &&
            selectedDoses.isEmpty)
          _JournalEmpty(icon: Icons.event_available, text: l10n.noTasksForDay)
        else ...[
          ...selectedEntries.map(
            (entry) => JournalTimelineCard(
              entry: entry,
              onDelete: () => onDeleteEntry(entry),
              onOpen: () => onOpenEntry(entry),
            ),
          ),
          ...selected.map(reminderTile),
          ...selectedMaintenance.map(
            (item) => _CalendarMaintenanceTile(
              task: item.task,
              occurrenceDate: item.dueDate,
              onComplete: () => onCompleteMaintenanceTask(item.task),
            ),
          ),
          ...selectedDoses.map(
            (entry) => CalendarFertilizerDoseTile(
              entry: entry,
              onOpen: onOpenFertilizerSchedule,
            ),
          ),
        ],
        if (upcoming.isNotEmpty || maintenanceTasks.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            l10n.upcomingTasks,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...upcoming.take(5).map(reminderTile),
          ...maintenanceTasks
              .take(5)
              .map(
                (task) => _CalendarMaintenanceTile(
                  task: task,
                  occurrenceDate: task.nextDueDate,
                  onComplete: () => onCompleteMaintenanceTask(task),
                ),
              ),
        ],
      ],
    );
  }
}

/// Month calendar of the journal. It has no fixed height, so the card always
/// contains every week row of the shown month (up to six).
class JournalCalendarCard extends StatelessWidget {
  const JournalCalendarCard({
    required this.focusedDay,
    required this.selectedDay,
    required this.onDaySelected,
    this.eventLoader,
    super.key,
  });

  final DateTime focusedDay;
  final DateTime selectedDay;
  final void Function(DateTime, DateTime) onDaySelected;
  final List<Object> Function(DateTime day)? eventLoader;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return Card(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Builder(
          builder: (context) {
            try {
              return TableCalendar<Object>(
                locale: languageCode,
                firstDay: DateTime.utc(2020),
                lastDay: DateTime.utc(2035),
                focusedDay: focusedDay,
                startingDayOfWeek: journalStartingDayOfWeek(languageCode),
                selectedDayPredicate: (day) => isSameDay(day, selectedDay),
                onDaySelected: onDaySelected,
                eventLoader: eventLoader,
                calendarStyle: const CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: Colors.teal,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(formatButtonVisible: false),
              );
            } catch (error) {
              return _CalendarFallback(error: error);
            }
          },
        ),
      ),
    );
  }
}

StartingDayOfWeek journalStartingDayOfWeek(String languageCode) =>
    switch (languageCode.toLowerCase()) {
      'de' || 'pl' => StartingDayOfWeek.monday,
      _ => StartingDayOfWeek.sunday,
    };

/// Heading of the day list under the calendar: "today" or the selected date.
String journalDayHeading(
  AppLocalizations l10n,
  DateTime day, {
  DateTime? now,
}) => isSameDay(day, now ?? DateTime.now())
    ? l10n.forToday
    : DateFormat.yMMMMd(l10n.localeName).format(day);

class _CalendarReminderItem {
  const _CalendarReminderItem.fromJournalReminder(this.journalReminder)
    : dashboardReminder = null,
      occurrenceDate = null;

  const _CalendarReminderItem.fromDashboardReminder(this.dashboardReminder)
    : journalReminder = null,
      occurrenceDate = null;

  const _CalendarReminderItem.fromJournalReminderOccurrence(
    this.journalReminder,
    this.occurrenceDate,
  ) : dashboardReminder = null;

  const _CalendarReminderItem.fromDashboardReminderOccurrence(
    this.dashboardReminder,
    this.occurrenceDate,
  ) : journalReminder = null;

  final ReminderModel? journalReminder;
  final AquariumReminder? dashboardReminder;
  final DateTime? occurrenceDate;

  DateTime get dueDate =>
      occurrenceDate ??
      journalReminder?.nextDueDate ??
      dashboardReminder!.dueDate;

  bool get isCompleted =>
      journalReminder?.isCompleted ?? dashboardReminder!.isCompleted;
}

List<_CalendarReminderItem> _calendarRemindersOnDay(
  List<ReminderModel> reminders,
  List<AquariumReminder> dashboardReminders,
  DateTime day,
) {
  final items = <_CalendarReminderItem>[];
  for (final reminder in reminders) {
    if (!calendarReminderOccurrenceVisible(
      isCompleted: reminder.isCompleted,
      occurrenceExists: true,
    )) {
      continue;
    }
    final occurrence = reminder.isRecurring
        ? recurrenceOccurrenceOnDay(
            firstDueDate: reminder.nextDueDate,
            day: day,
            intervalCount: reminder.repeatCount,
            unit: reminder.intervalUnit,
          )
        : isSameDay(reminder.nextDueDate, day)
        ? reminder.nextDueDate
        : null;
    if (occurrence != null) {
      items.add(
        _CalendarReminderItem.fromJournalReminderOccurrence(
          reminder,
          occurrence,
        ),
      );
    }
  }

  for (final reminder in dashboardReminders) {
    if (!calendarReminderOccurrenceVisible(
      isCompleted: reminder.isCompleted,
      occurrenceExists: true,
    )) {
      continue;
    }
    final repeatCount = reminder.repeatCount;
    final occurrence = repeatCount != null
        ? recurrenceOccurrenceOnDay(
            firstDueDate: reminder.dueDate,
            day: day,
            intervalCount: repeatCount,
            unit: reminder.intervalUnit,
          )
        : isSameDay(reminder.dueDate, day)
        ? reminder.dueDate
        : null;
    if (occurrence != null) {
      items.add(
        _CalendarReminderItem.fromDashboardReminderOccurrence(
          reminder,
          occurrence,
        ),
      );
    }
  }
  return items..sort((a, b) => a.dueDate.compareTo(b.dueDate));
}

bool calendarReminderOccurrenceVisible({
  required bool isCompleted,
  required bool occurrenceExists,
}) => !isCompleted && occurrenceExists;

class _CalendarMaintenanceItem {
  const _CalendarMaintenanceItem(this.task, this.dueDate);

  final MaintenanceTaskModel task;
  final DateTime dueDate;
}

List<_CalendarMaintenanceItem> _calendarMaintenanceOnDay(
  List<MaintenanceTaskModel> tasks,
  DateTime day,
) {
  final items = <_CalendarMaintenanceItem>[];
  for (final task in tasks) {
    final occurrence = maintenanceTaskOccurrenceOnDay(task, day);
    if (occurrence != null) {
      items.add(_CalendarMaintenanceItem(task, occurrence));
    }
  }
  return items
    ..sort((first, second) => first.dueDate.compareTo(second.dueDate));
}

class _CalendarMaintenanceTile extends StatelessWidget {
  const _CalendarMaintenanceTile({
    required this.task,
    required this.occurrenceDate,
    required this.onComplete,
  });

  final MaintenanceTaskModel task;
  final DateTime occurrenceDate;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canComplete = !_isFutureReminderOccurrence(occurrenceDate);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.filter_alt_outlined),
        title: Text(task.title),
        subtitle: Text(
          formatRecurrenceInterval(l10n, task.repeatCount, task.intervalUnit),
        ),
        trailing: TextButton(
          onPressed: canComplete ? onComplete : null,
          child: Text(l10n.performTask),
        ),
      ),
    );
  }
}

/// Planned dose from a tank fertilizer schedule shown in the journal calendar.
class CalendarFertilizerDoseTile extends StatelessWidget {
  const CalendarFertilizerDoseTile({
    required this.entry,
    this.onOpen,
    super.key,
  });

  final TankFertilizerScheduleEntry entry;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: ListTile(
        key: ValueKey('calendarFertilizerDose-${entry.id}'),
        leading: const Icon(Icons.science_outlined),
        title: Text(entry.displayName),
        subtitle: Text(
          l10n.fertCalendarPlannedDose(
            '${_formatDose(entry.dose)} ${entry.unit}',
          ),
        ),
        trailing: onOpen == null ? null : const Icon(Icons.chevron_right),
        onTap: onOpen,
      ),
    );
  }
}

class _CalendarFallback extends StatelessWidget {
  const _CalendarFallback({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          AppLocalizations.of(context)!.calendarLoadError,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade700),
        ),
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.reminder,
    required this.canComplete,
    required this.onComplete,
    required this.onDelete,
    required this.onEdit,
  });

  final ReminderModel reminder;
  final bool canComplete;
  final VoidCallback onComplete;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final overdue =
        reminder.nextDueDate.isBefore(DateTime.now()) && !reminder.isCompleted;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          reminder.isCompleted
              ? Icons.check_circle
              : Icons.notifications_active_outlined,
          color: reminder.isCompleted
              ? Colors.teal
              : overdue
              ? Colors.red
              : Colors.orange,
        ),
        title: Text(reminder.title),
        subtitle: Text(
          '${_formatDate(reminder.nextDueDate)}'
          '${reminder.isRecurring ? ' · ${formatRecurrenceInterval(l10n, reminder.repeatCount, reminder.intervalUnit)}' : ''}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: reminder.isCompleted
                  ? l10n.routineCompleted
                  : l10n.markReminderComplete,
              onPressed: canComplete && !reminder.isCompleted
                  ? onComplete
                  : null,
              icon: Icon(
                reminder.isCompleted
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: reminder.isCompleted ? Colors.teal : Colors.orange,
              ),
            ),
            PopupMenuButton<String>(
              tooltip: l10n.reminderOptionsTooltip,
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(l10n.editAction)),
                PopupMenuItem(value: 'delete', child: Text(l10n.deleteAction)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardReminderTile extends StatelessWidget {
  const _DashboardReminderTile({
    required this.reminder,
    required this.canComplete,
    required this.onComplete,
    required this.onEdit,
    required this.onDelete,
  });

  final AquariumReminder reminder;
  final bool canComplete;
  final VoidCallback onComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repeatCount = reminder.repeatCount;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          reminder.isCompleted ? Icons.check_circle : Icons.schedule,
          color: reminder.isCompleted ? Colors.teal : Colors.orange,
        ),
        title: Text(reminder.title),
        subtitle: Text(
          '${_formatDate(reminder.dueDate)} · '
          '${repeatCount == null ? l10n.oneTime : formatRecurrenceInterval(l10n, repeatCount, reminder.intervalUnit)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l10n.editReminder,
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: reminder.isCompleted
                  ? l10n.routineCompleted
                  : l10n.markReminderComplete,
              onPressed: canComplete && !reminder.isCompleted
                  ? onComplete
                  : null,
              icon: Icon(
                reminder.isCompleted ? Icons.check_circle : Icons.check,
              ),
            ),
            IconButton(
              tooltip: l10n.deleteAction,
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}

bool _isFutureReminderOccurrence(DateTime date) {
  final now = DateTime.now();
  return DateTime(
    date.year,
    date.month,
    date.day,
  ).isAfter(DateTime(now.year, now.month, now.day));
}

class _JournalEntryFormDialog extends StatefulWidget {
  const _JournalEntryFormDialog({this.initial});

  final JournalEntryModel? initial;

  @override
  State<_JournalEntryFormDialog> createState() =>
      _JournalEntryFormDialogState();
}

class _PreparationDraft {
  _PreparationDraft({String name = '', String dose = '', String unit = 'ml'})
    : name = TextEditingController(text: name),
      dose = TextEditingController(text: dose),
      unit = TextEditingController(text: unit);

  final TextEditingController name;
  final TextEditingController dose;
  final TextEditingController unit;

  void dispose() {
    name.dispose();
    dose.dispose();
    unit.dispose();
  }
}

class _AdditionalPreparationField extends StatelessWidget {
  const _AdditionalPreparationField({
    required this.draft,
    required this.index,
    required this.onRemove,
    super.key,
  });

  final _PreparationDraft draft;
  final int index;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF112938),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.preparationNumber(index),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: l10n.deleteAction,
                onPressed: onRemove,
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ],
          ),
          TextField(
            controller: draft.name,
            decoration: InputDecoration(
              labelText: l10n.preparationProductLabel,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: draft.dose,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.fertilizerDoseLabel,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 110,
                child: TextField(
                  controller: draft.unit,
                  decoration: InputDecoration(
                    labelText: l10n.fertilizerUnitLabel,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JournalEntryFormDialogState extends State<_JournalEntryFormDialog>
    with ReviewPromptFormGuard {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _percentage = TextEditingController();
  final _fertilizerName = TextEditingController();
  final _fertilizerDose = TextEditingController();
  final _fertilizerUnit = TextEditingController(text: 'ml');
  final _biologicalName = TextEditingController();
  final _biologicalDose = TextEditingController();
  final _biologicalUnit = TextEditingController(text: 'ml');
  final List<_PreparationDraft> _additionalPreparations = [];
  String? _fertilizerError;
  JournalEntryType _type = JournalEntryType.waterChange;
  bool _waterChangeAsPercent = true;
  String? _waterChangeError;
  late DateTime _timestamp;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _timestamp = initial?.timestamp ?? DateTime.now();
    if (initial != null) {
      _title.text = initial.title;
      _notes.text = initial.notes;
      _type = initial.entryType;
      _fertilizerName.text = initial.fertilizerName ?? '';
      _fertilizerDose.text = initial.fertilizerDose?.toString() ?? '';
      _biologicalName.text = initial.biologicalProductName ?? '';
      _biologicalDose.text = initial.biologicalDose?.toString() ?? '';
      final effectivePreparations = initial.effectivePreparations;
      if (effectivePreparations.isNotEmpty) {
        final first = effectivePreparations.first;
        if (initial.entryType == JournalEntryType.fertilizing) {
          if (_fertilizerName.text.isEmpty) _fertilizerName.text = first.name;
          if (_fertilizerDose.text.isEmpty && first.dose != null) {
            _fertilizerDose.text = first.dose.toString();
          }
          if (initial.fertilizerUnit == null) _fertilizerUnit.text = first.unit;
        } else {
          if (_biologicalName.text.isEmpty) _biologicalName.text = first.name;
          if (_biologicalDose.text.isEmpty && first.dose != null) {
            _biologicalDose.text = first.dose.toString();
          }
          if (initial.biologicalUnit == null) _biologicalUnit.text = first.unit;
        }
      }
      if (initial.biologicalUnit?.trim().isNotEmpty == true) {
        _biologicalUnit.text = initial.biologicalUnit!;
      }
      for (final preparation in effectivePreparations.skip(1)) {
        _additionalPreparations.add(
          _PreparationDraft(
            name: preparation.name,
            dose: preparation.dose?.toString() ?? '',
            unit: preparation.unit,
          ),
        );
      }
      if (initial.fertilizerUnit?.trim().isNotEmpty == true) {
        _fertilizerUnit.text = initial.fertilizerUnit!;
      }
      if (initial.percentageWaterChanged case final percentage?) {
        _percentage.text = percentage.toString();
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _percentage.dispose();
    _fertilizerName.dispose();
    _fertilizerDose.dispose();
    _fertilizerUnit.dispose();
    _biologicalName.dispose();
    _biologicalDose.dispose();
    _biologicalUnit.dispose();
    for (final draft in _additionalPreparations) {
      draft.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(
        widget.initial?.id.isNotEmpty == true
            ? l10n.journalEditEntry
            : l10n.newActivity,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              decoration: InputDecoration(labelText: l10n.title),
            ),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(l10n.journalEntryDate),
              subtitle: Text(_formatDateTime(_timestamp)),
              onTap: _pickTimestamp,
            ),
            DropdownButtonFormField<JournalEntryType>(
              initialValue: _type,
              decoration: InputDecoration(labelText: l10n.activityType),
              items: JournalEntryType.values
                  // AI entries come from analyses, not from manual input.
                  .where((type) => type != JournalEntryType.ai || _type == type)
                  .map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Text(_journalTypeLabel(l10n, type)),
                    ),
                  )
                  .toList(),
              onChanged: widget.initial?.id.isEmpty != false
                  ? (value) => setState(() => _type = value ?? _type)
                  : null,
            ),
            if (_type == JournalEntryType.fertilizing) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _fertilizerName,
                onChanged: (_) => setState(() => _fertilizerError = null),
                decoration: InputDecoration(
                  labelText: l10n.fertilizerProductLabel,
                  errorText: _fertilizerError,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _fertilizerDose,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.fertilizerDoseLabel,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 120,
                    child: TextField(
                      controller: _fertilizerUnit,
                      decoration: InputDecoration(
                        labelText: l10n.fertilizerUnitLabel,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (_type == JournalEntryType.biological) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _biologicalName,
                onChanged: (_) => setState(() => _fertilizerError = null),
                decoration: InputDecoration(
                  labelText: l10n.biologicalProductLabel,
                  errorText: _fertilizerError,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _biologicalDose,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.biologicalDoseLabel,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 120,
                    child: TextField(
                      controller: _biologicalUnit,
                      decoration: InputDecoration(
                        labelText: l10n.biologicalUnitLabel,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (_type == JournalEntryType.waterTreatment) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _biologicalName,
                onChanged: (_) => setState(() => _fertilizerError = null),
                decoration: InputDecoration(
                  labelText: l10n.waterTreatmentProductLabel,
                  errorText: _fertilizerError,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _biologicalDose,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.biologicalDoseLabel,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 120,
                    child: TextField(
                      controller: _biologicalUnit,
                      decoration: InputDecoration(
                        labelText: l10n.biologicalUnitLabel,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (_type == JournalEntryType.fertilizing ||
                _type == JournalEntryType.biological ||
                _type == JournalEntryType.waterTreatment) ...[
              for (
                var index = 0;
                index < _additionalPreparations.length;
                index++
              )
                _AdditionalPreparationField(
                  key: ValueKey(_additionalPreparations[index]),
                  draft: _additionalPreparations[index],
                  index: index + 2,
                  onRemove: () => setState(() {
                    final removed = _additionalPreparations.removeAt(index);
                    removed.dispose();
                  }),
                ),
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: () => setState(
                  () => _additionalPreparations.add(_PreparationDraft()),
                ),
                icon: const Icon(Icons.add),
                label: Text(l10n.addAnotherPreparation),
              ),
            ],
            if (_type == JournalEntryType.waterChange) ...[
              const SizedBox(height: 10),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(l10n.waterChangeLiters),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(l10n.waterChangePercent),
                  ),
                ],
                selected: {_waterChangeAsPercent},
                onSelectionChanged: (selection) =>
                    setState(() => _waterChangeAsPercent = selection.single),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _percentage,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() => _waterChangeError = null),
                decoration: InputDecoration(
                  labelText: l10n.waterReplaced,
                  suffixText: _waterChangeAsPercent ? '%' : l10n.liters,
                  errorText: _waterChangeError,
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: InputDecoration(labelText: l10n.note),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }

  void _save() {
    if (_title.text.trim().isEmpty) return;
    if (_type == JournalEntryType.fertilizing &&
        _fertilizerName.text.trim().isEmpty) {
      setState(
        () =>
            _fertilizerError = AppLocalizations.of(context)!
                .fertilizerProductRequired,
      );
      return;
    }
    if (_type == JournalEntryType.biological &&
        _biologicalName.text.trim().isEmpty) {
      setState(
        () =>
            _fertilizerError = AppLocalizations.of(context)!
                .biologicalProductRequired,
      );
      return;
    }
    if (_type == JournalEntryType.waterTreatment &&
        _biologicalName.text.trim().isEmpty) {
      setState(
        () =>
            _fertilizerError = AppLocalizations.of(context)!
                .waterTreatmentProductRequired,
      );
      return;
    }
    double? percentageWaterChanged;
    if (_type == JournalEntryType.waterChange) {
      final l10n = AppLocalizations.of(context)!;
      final amount = double.tryParse(
        _percentage.text.trim().replaceAll(',', '.'),
      );
      final aquarium = context.read<AquariumProvider>().selectedAquarium;
      if (aquarium == null ||
          aquarium.isArchived ||
          amount == null ||
          !amount.isFinite ||
          amount <= 0 ||
          (_waterChangeAsPercent && amount > 100) ||
          (!_waterChangeAsPercent && amount > aquarium.volumeNetLiters)) {
        setState(() => _waterChangeError = l10n.invalidWaterChangeAmount);
        return;
      }
      percentageWaterChanged = _waterChangeAsPercent
          ? amount
          : amount / aquarium.volumeNetLiters * 100;
    }
    final preparations = _buildPreparations();
    Navigator.pop(
      context,
      JournalEntryModel(
        id: widget.initial?.id ?? '',
        aquariumId: widget.initial?.aquariumId ?? '',
        timestamp: _timestamp,
        entryType: _type,
        title: _title.text.trim(),
        notes: _notes.text.trim(),
        percentageWaterChanged: percentageWaterChanged,
        attachedWaterParameters: widget.initial?.attachedWaterParameters,
        tags: widget.initial?.tags ?? const [],
        category: widget.initial?.category,
        fertilizerName:
            _type == JournalEntryType.fertilizing &&
                _fertilizerName.text.trim().isNotEmpty
            ? _fertilizerName.text.trim()
            : null,
        fertilizerDose: _type == JournalEntryType.fertilizing
            ? double.tryParse(_fertilizerDose.text.trim().replaceAll(',', '.'))
            : null,
        fertilizerUnit:
            _type == JournalEntryType.fertilizing &&
                _fertilizerUnit.text.trim().isNotEmpty
            ? _fertilizerUnit.text.trim()
            : null,
        biologicalProductName:
            _type == JournalEntryType.biological &&
                _biologicalName.text.trim().isNotEmpty
            ? _biologicalName.text.trim()
            : null,
        biologicalDose: _type == JournalEntryType.biological
            ? double.tryParse(_biologicalDose.text.trim().replaceAll(',', '.'))
            : null,
        biologicalUnit:
            _type == JournalEntryType.biological &&
                _biologicalUnit.text.trim().isNotEmpty
            ? _biologicalUnit.text.trim()
            : null,
        preparations: preparations,
        isLocalOnly: widget.initial?.isLocalOnly ?? false,
      ),
    );
  }

  List<JournalPreparation> _buildPreparations() {
    final isPreparation =
        _type == JournalEntryType.fertilizing ||
        _type == JournalEntryType.biological ||
        _type == JournalEntryType.waterTreatment;
    if (!isPreparation) return const [];
    final first = switch (_type) {
      JournalEntryType.fertilizing => JournalPreparation(
        name: _fertilizerName.text.trim(),
        dose: double.tryParse(_fertilizerDose.text.trim().replaceAll(',', '.')),
        unit: _fertilizerUnit.text.trim().isEmpty
            ? 'ml'
            : _fertilizerUnit.text.trim(),
      ),
      _ => JournalPreparation(
        name: _biologicalName.text.trim(),
        dose: double.tryParse(_biologicalDose.text.trim().replaceAll(',', '.')),
        unit: _biologicalUnit.text.trim().isEmpty
            ? 'ml'
            : _biologicalUnit.text.trim(),
      ),
    };
    return [
      first,
      ..._additionalPreparations
          .where((item) => item.name.text.trim().isNotEmpty)
          .map(
            (item) => JournalPreparation(
              name: item.name.text.trim(),
              dose: double.tryParse(item.dose.text.trim().replaceAll(',', '.')),
              unit: item.unit.text.trim().isEmpty
                  ? 'ml'
                  : item.unit.text.trim(),
            ),
          ),
    ];
  }

  Future<void> _pickTimestamp() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _timestamp,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (selectedDate == null || !mounted) return;
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_timestamp),
    );
    if (selectedTime == null || !mounted) return;
    setState(() {
      _timestamp = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );
    });
  }
}

class _ReminderFormDialog extends StatefulWidget {
  const _ReminderFormDialog({this.initial});

  final ReminderModel? initial;

  @override
  State<_ReminderFormDialog> createState() => _ReminderFormDialogState();
}

class _ReminderFormDialogState extends State<_ReminderFormDialog>
    with ReviewPromptFormGuard {
  final _customTitle = TextEditingController();
  final _interval = TextEditingController(text: '7');
  DateTime _nextDueDate = DateTime.now().add(const Duration(days: 1));
  bool _recurring = false;
  RecurrenceUnit _intervalUnit = RecurrenceUnit.weeks;
  _ReminderTaskPreset _preset = _ReminderTaskPreset.waterChange;
  String? _customTitleError;
  String? _intervalError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) {
      _customTitle.text = initial.title;
      _interval.text = initial.repeatCount.toString();
      _intervalUnit = initial.intervalUnit;
      _nextDueDate = initial.nextDueDate;
      _recurring = initial.isRecurring;
      _preset = switch (initial.taskType) {
        'waterChange' => _ReminderTaskPreset.waterChange,
        'filterClean' || 'filter' => _ReminderTaskPreset.filter,
        'waterTest' => _ReminderTaskPreset.waterTest,
        'fertilizer' || 'fertilizing' => _ReminderTaskPreset.fertilizer,
        _ => _ReminderTaskPreset.custom,
      };
    }
  }

  @override
  void dispose() {
    _customTitle.dispose();
    _interval.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(
        widget.initial == null
            ? l10n.newReminder
            : l10n.editReminderDialogTitle,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<_ReminderTaskPreset>(
              initialValue: _preset,
              decoration: InputDecoration(labelText: l10n.reminderTaskPreset),
              items: [
                DropdownMenuItem(
                  value: _ReminderTaskPreset.waterChange,
                  child: Text(l10n.reminderTaskWaterChange),
                ),
                DropdownMenuItem(
                  value: _ReminderTaskPreset.filter,
                  child: Text(l10n.reminderTaskFilter),
                ),
                DropdownMenuItem(
                  value: _ReminderTaskPreset.waterTest,
                  child: Text(l10n.reminderTaskWaterTest),
                ),
                DropdownMenuItem(
                  value: _ReminderTaskPreset.fertilizer,
                  child: Text(l10n.reminderTaskFertilizer),
                ),
                DropdownMenuItem(
                  value: _ReminderTaskPreset.custom,
                  child: Text(l10n.reminderTaskCustom),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _preset = value;
                    _customTitleError = null;
                  });
                }
              },
            ),
            if (_preset == _ReminderTaskPreset.custom) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _customTitle,
                decoration: InputDecoration(
                  labelText: l10n.taskName,
                  prefixIcon: const Icon(Icons.edit_note),
                  errorText: _customTitleError,
                ),
                onChanged: (_) => setState(() => _customTitleError = null),
              ),
            ],
            const SizedBox(height: 10),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(l10n.dueDate),
              subtitle: Text(
                '${_formatDate(_nextDueDate)} · ${_formatTime(_nextDueDate)}',
              ),
              trailing: IconButton(
                tooltip: MaterialLocalizations.of(context)
                    .timePickerDialHelpText,
                icon: const Icon(Icons.schedule_outlined),
                onPressed: _selectTime,
              ),
              onTap: _selectDate,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.repeatCyclically),
              subtitle: Text(l10n.autoScheduleNextDate),
              value: _recurring,
              onChanged: (value) => setState(() => _recurring = value),
            ),
            if (_recurring) ...[
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _interval,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.repeatEveryLabel,
                        errorText: _intervalError,
                      ),
                      onChanged: (_) => setState(() => _intervalError = null),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<RecurrenceUnit>(
                      initialValue: _intervalUnit,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.intervalUnitLabel,
                      ),
                      items: RecurrenceUnit.values
                          .map(
                            (unit) => DropdownMenuItem(
                              value: unit,
                              child: Text(formatRecurrenceUnit(l10n, 2, unit)),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _intervalUnit = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: _nextDueDate.isAfter(DateTime(2100))
          ? DateTime(2100)
          : _nextDueDate.isBefore(DateTime(2000))
          ? now
          : _nextDueDate,
    );
    if (date != null && mounted) {
      setState(
        () => _nextDueDate = DateTime(
          date.year,
          date.month,
          date.day,
          _nextDueDate.hour,
          _nextDueDate.minute,
        ),
      );
    }
  }

  Future<void> _selectTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_nextDueDate),
    );
    if (selected != null && mounted) {
      setState(
        () => _nextDueDate = DateTime(
          _nextDueDate.year,
          _nextDueDate.month,
          _nextDueDate.day,
          selected.hour,
          selected.minute,
        ),
      );
    }
  }

  void _save() {
    final interval = int.tryParse(_interval.text) ?? 0;
    if (_preset == _ReminderTaskPreset.custom &&
        _customTitle.text.trim().isEmpty) {
      setState(
        () =>
            _customTitleError = AppLocalizations.of(context)!
                .reminderCustomNameRequired,
      );
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    if (_recurring && interval < 1) {
      setState(() => _intervalError = l10n.reminderInvalidInterval);
      return;
    }
    Navigator.pop(
      context,
      ReminderModel(
        id: widget.initial?.id ?? '',
        aquariumId: widget.initial?.aquariumId ?? '',
        title: _preset == _ReminderTaskPreset.custom
            ? _customTitle.text.trim()
            : switch (_preset) {
                _ReminderTaskPreset.waterChange => l10n.reminderTaskWaterChange,
                _ReminderTaskPreset.filter => l10n.reminderTaskFilter,
                _ReminderTaskPreset.waterTest => l10n.reminderTaskWaterTest,
                _ReminderTaskPreset.fertilizer => l10n.reminderTaskFertilizer,
                _ReminderTaskPreset.custom => _customTitle.text.trim(),
              },
        intervalDays: _recurring
            ? recurrenceIntervalDays(interval, _intervalUnit)
            : 1,
        intervalCount: _recurring ? interval : 1,
        intervalUnit: _intervalUnit,
        nextDueDate: _nextDueDate,
        isRecurring: _recurring,
        isCompleted: widget.initial?.isCompleted ?? false,
        isProFeature: _recurring,
        taskType: _reminderTaskType(_preset).name,
        isEnabled: true,
      ),
    );
  }
}

ReminderTaskType _reminderTaskType(_ReminderTaskPreset preset) =>
    switch (preset) {
      _ReminderTaskPreset.waterChange => ReminderTaskType.waterChange,
      _ReminderTaskPreset.filter => ReminderTaskType.filterClean,
      _ReminderTaskPreset.waterTest => ReminderTaskType.waterTest,
      _ReminderTaskPreset.fertilizer => ReminderTaskType.fertilizer,
      _ReminderTaskPreset.custom => ReminderTaskType.custom,
    };

enum _ReminderTaskPreset { waterChange, filter, waterTest, fertilizer, custom }

class _JournalEmpty extends StatelessWidget {
  const _JournalEmpty({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Icon(icon, size: 42, color: Colors.teal.shade300),
          const SizedBox(height: 10),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _JournalError extends StatelessWidget {
  const _JournalError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}

IconData _iconFor(JournalEntryType type) {
  switch (type) {
    case JournalEntryType.waterChange:
      return Icons.water_drop_outlined;
    case JournalEntryType.filter:
      return Icons.filter_alt_outlined;
    case JournalEntryType.trimming:
      return Icons.content_cut;
    case JournalEntryType.medication:
      return Icons.medication_outlined;
    case JournalEntryType.cleaning:
      return Icons.cleaning_services_outlined;
    case JournalEntryType.fertilizing:
      return Icons.eco_outlined;
    case JournalEntryType.biological:
      return Icons.biotech_outlined;
    case JournalEntryType.waterTreatment:
      return Icons.water_drop_outlined;
    case JournalEntryType.waterTest:
      return Icons.science_outlined;
    case JournalEntryType.ai:
      return Icons.auto_awesome;
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}

String _formatDose(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value
          .toStringAsFixed(2)
          .replaceFirst(RegExp(r'0+$'), '')
          .replaceFirst(RegExp(r'\.$'), '');

String _formatTime(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

String _formatDateTime(DateTime date) =>
    '${_formatDate(date)} · ${_formatTime(date)}';
