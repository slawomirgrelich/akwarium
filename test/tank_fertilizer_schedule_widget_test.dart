import 'dart:async';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/fertilizer_item.dart';
import 'package:akwarium/models/tank_fertilizer_schedule.dart';
import 'package:akwarium/models/user_data_model.dart';
import 'package:akwarium/screens/fertilizing_today_screen.dart';
import 'package:akwarium/screens/tank_fertilizer_schedule_screen.dart';
import 'package:akwarium/services/aquarium_journal_service.dart';
import 'package:akwarium/services/fertilizer_schedule_engine.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:akwarium/services/tank_fertilizer_schedule_service.dart';
import 'package:akwarium/widgets/fertilizer_schedule_entry_form.dart';
import 'package:akwarium/widgets/pro_paywall_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'tank_fertilizer_schedule_test.dart' show scheduleEntry;

class MemoryScheduleRepository implements TankFertilizerScheduleRepository {
  MemoryScheduleRepository([Iterable<TankFertilizerScheduleEntry> initial = const []])
    : _entries = [...initial];

  final List<TankFertilizerScheduleEntry> _entries;
  final _listeners =
      <String, List<MultiStreamController<List<TankFertilizerScheduleEntry>>>>{};
  final saved = <TankFertilizerScheduleEntry>[];
  final recorded = <List<TankFertilizerScheduleEntry>>[];
  final copies = <(String, String)>[];
  Map<String, List<DateTime>> waterChanges = {};
  var synced = true;
  var _nextId = 0;

  List<TankFertilizerScheduleEntry> entries(String tankId) =>
      _entries.where((entry) => entry.tankId == tankId).toList()
        ..sort(FertilizerScheduleEngine.compareEntries);

  void _emit(String tankId) {
    for (final listener in [...?_listeners[tankId]]) {
      listener.add(entries(tankId));
    }
  }

  @override
  Stream<List<TankFertilizerScheduleEntry>> watch(String tankId) =>
      Stream.multi((controller) {
        _listeners.putIfAbsent(tankId, () => []).add(controller);
        controller.add(entries(tankId));
        controller.onCancel = () => _listeners[tankId]?.remove(controller);
      });

  @override
  Future<List<DateTime>> waterChangeDates(
    String tankId, {
    required DateTime now,
  }) async => waterChanges[tankId] ?? const [];

  @override
  Future<ScheduleWriteResult<TankFertilizerScheduleEntry>> save(
    TankFertilizerScheduleEntry entry,
  ) async {
    final stored = entry.id.isEmpty
        ? entry.copyWith(id: 'new-${_nextId++}')
        : entry;
    saved.add(stored);
    _entries
      ..removeWhere((item) => item.id == stored.id)
      ..add(stored);
    _emit(stored.tankId);
    return ScheduleWriteResult(stored, synced: synced);
  }

  @override
  Future<ScheduleWriteResult<void>> delete(
    TankFertilizerScheduleEntry entry,
  ) async {
    _entries.removeWhere((item) => item.id == entry.id);
    _emit(entry.tankId);
    return ScheduleWriteResult(null, synced: synced);
  }

  @override
  Future<ScheduleWriteResult<JournalEntryModel>> recordApplication({
    required String tankId,
    required List<TankFertilizerScheduleEntry> entries,
    required DateTime appliedAt,
    required String title,
  }) async {
    recorded.add(entries);
    final ids = entries.map((entry) => entry.id).toSet();
    for (var i = 0; i < _entries.length; i++) {
      if (ids.contains(_entries[i].id)) {
        _entries[i] = _entries[i].copyWith(lastAppliedAt: appliedAt);
      }
    }
    _emit(tankId);
    return ScheduleWriteResult(
      buildFertilizingJournalEntry(
        tankId: tankId,
        entries: entries,
        appliedAt: appliedAt,
        title: title,
        calendarDay: DateTime.utc(appliedAt.year, appliedAt.month, appliedAt.day),
      ),
      synced: synced,
    );
  }

  @override
  Future<ScheduleWriteResult<int>> copySchedule({
    required String fromTankId,
    required String toTankId,
  }) async {
    copies.add((fromTankId, toTankId));
    final planned = planScheduleCopy(
      source: entries(fromTankId),
      target: entries(toTankId),
      toTankId: toTankId,
      newId: () => 'copy-${_nextId++}',
      now: DateTime.utc(2025, 3, 10),
    );
    _entries.addAll(planned);
    _emit(toTankId);
    return ScheduleWriteResult(planned.length, synced: synced);
  }
}

Widget app(Widget child, {bool pro = false}) =>
    ChangeNotifierProvider<ProAccessService>(
      create: (_) => pro
          ? ProAccessService(user: UserDataModel(uid: 'pro', isProUser: true))
          : ProAccessService(),
      child: MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );

void main() {
  late FertilizerScheduleEngine engine;
  // Monday 2025-03-10, 12:00 in Warsaw.
  final now = DateTime.utc(2025, 3, 10, 11);
  DateTime clock() => now;
  const tankA = ScheduleTankRef('tank-a', 'Roślinniak');
  const tankB = ScheduleTankRef('tank-b', 'Krewetkarium');

  setUpAll(() {
    tz_data.initializeTimeZones();
    engine = FertilizerScheduleEngine(location: tz.getLocation('Europe/Warsaw'));
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Widget scheduleScreen(MemoryScheduleRepository repository, {bool pro = false}) =>
      app(
        TankFertilizerScheduleScreen(
          tank: tankA,
          otherTanks: const [tankA, tankB],
          repository: repository,
          catalogLoader: () async => const <FertilizerItem>[],
          engine: engine,
          clock: clock,
        ),
        pro: pro,
      );

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('FertilizerScheduleEntryForm', () {
    testWidgets('validates dose, interval and weekdays before saving', (
      tester,
    ) async {
      TankFertilizerScheduleEntry? saved;
      tester.view.physicalSize = const Size(1080, 3200);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          FertilizerScheduleEntryForm(
            entry: scheduleEntry('', fertilizerId: '', name: '', dose: 0),
            catalog: const [],
            onSave: (entry) async => saved = entry,
          ),
        ),
      );
      await tester.enterText(find.byKey(const Key('schedule-name')), ' Mikro ');
      await tester.enterText(find.byKey(const Key('schedule-dose')), '0');
      await tapVisible(tester, find.text('Zapisz'));
      expect(find.text('Podaj dawkę większą od 0 (maks. 10000).'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('schedule-dose')), '2,5');
      await tapVisible(tester, find.text('Co N dni'));
      await tester.enterText(find.byKey(const Key('schedule-interval')), '0');
      await tapVisible(tester, find.text('Zapisz'));
      expect(find.text('Podaj liczbę dni od 1 do 365.'), findsOneWidget);

      await tapVisible(tester, find.text('Wybrane dni tygodnia'));
      await tapVisible(tester, find.text('Zapisz'));
      expect(find.text('Wybierz co najmniej jeden dzień.'), findsOneWidget);
      expect(saved, isNull);

      await tapVisible(tester, find.byKey(const Key('schedule-weekday-3')));
      await tapVisible(tester, find.byKey(const Key('schedule-weekday-1')));
      await tapVisible(tester, find.byKey(const Key('schedule-skip-water-change')));
      await tapVisible(tester, find.text('Zapisz'));
      expect(saved!.fertilizerNameSnapshot, 'Mikro');
      expect(saved!.dose, 2.5);
      expect(saved!.cadence, FertilizerCadence.weekdays);
      expect(saved!.weekdays, [1, 3]);
      expect(saved!.skipOnWaterChangeDay, isTrue);
      expect(tester.takeException(), isNull);
    });

    test('shared validators accept comma decimals and reject limits', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('pl'));
      expect(validateScheduleDose(l10n, '0,5'), isNull);
      expect(validateScheduleDose(l10n, '10001'), isNotNull);
      expect(validateScheduleDose(l10n, 'abc'), isNotNull);
      expect(validateScheduleInterval(l10n, '365'), isNull);
      expect(validateScheduleInterval(l10n, '366'), isNotNull);
      expect(validateScheduleInterval(l10n, '1.5'), isNotNull);
    });

    testWidgets('start date defaults to today and accepts a later day', (
      tester,
    ) async {
      TankFertilizerScheduleEntry? saved;
      tester.view.physicalSize = const Size(1080, 3200);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          FertilizerScheduleEntryForm(
            entry: scheduleEntry('', fertilizerId: '', name: 'Makro'),
            catalog: const [],
            onSave: (entry) async => saved = entry,
          ),
        ),
      );
      final materialL10n = MaterialLocalizations.of(
        tester.element(find.byType(FertilizerScheduleEntryForm)),
      );
      final today = scheduleDateOnly(DateTime.now());
      expect(find.text('Data rozpoczęcia'), findsOneWidget);
      expect(find.text(materialL10n.formatMediumDate(today)), findsOneWidget);

      final inTwoDays = DateTime(today.year, today.month, today.day + 2);
      await tapVisible(tester, find.byKey(const Key('schedule-start-date')));
      await tester.tap(find.byTooltip(materialL10n.inputDateModeButtonLabel));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.byType(TextField),
        ),
        materialL10n.formatCompactDate(inTwoDays),
      );
      await tester.tap(find.text(materialL10n.okButtonLabel));
      await tester.pumpAndSettle();
      expect(
        find.text(materialL10n.formatMediumDate(inTwoDays)),
        findsOneWidget,
      );

      await tapVisible(tester, find.text('Zapisz'));
      expect(saved!.startDate, scheduleDateOnly(inTwoDays));
    });

    testWidgets('editing an older rule keeps it without a start date', (
      tester,
    ) async {
      TankFertilizerScheduleEntry? saved;
      tester.view.physicalSize = const Size(1080, 3200);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          FertilizerScheduleEntryForm(
            entry: scheduleEntry('legacy'),
            catalog: const [],
            onSave: (entry) async => saved = entry,
          ),
        ),
      );
      await tapVisible(tester, find.text('Zapisz'));
      expect(saved!.id, 'legacy');
      expect(saved!.startDate, isNull);
    });
  });

  group('TankFertilizerScheduleScreen', () {
    testWidgets('shows the empty state with add and copy actions', (
      tester,
    ) async {
      await tester.pumpWidget(scheduleScreen(MemoryScheduleRepository()));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('nie ma jeszcze harmonogramu'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('add-schedule-entry')), findsOneWidget);
      expect(find.byKey(const Key('copy-schedule')), findsOneWidget);
    });

    testWidgets('pausing keeps the entry and quick dose updates it', (
      tester,
    ) async {
      final repository = MemoryScheduleRepository([
        scheduleEntry('a', name: 'Makro', dose: 5),
      ]);
      await tester.pumpWidget(scheduleScreen(repository));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('due-a')), findsOneWidget);

      await tapVisible(tester, find.byKey(const Key('schedule-active-a')));
      expect(repository.saved.last.active, isFalse);
      expect(repository.entries('tank-a'), hasLength(1));
      expect(find.byKey(const Key('schedule-entry-a')), findsOneWidget);
      expect(find.byKey(const Key('due-a')), findsNothing);

      await tapVisible(tester, find.byKey(const Key('schedule-active-a')));
      await tapVisible(tester, find.byKey(const Key('quick-dose-a')));
      await tester.enterText(find.byKey(const Key('quick-dose-field')), '-1');
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();
      expect(find.text('Podaj dawkę większą od 0 (maks. 10000).'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('quick-dose-field')), '3,5');
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();
      expect(repository.saved.last.dose, 3.5);
      expect(repository.saved.last.active, isTrue);
      expect(find.byKey(const Key('weekly-total')), findsOneWidget);
      expect(find.text('Razem: 24.5 ml'), findsOneWidget);
    });

    testWidgets('records only checked doses and hides them afterwards', (
      tester,
    ) async {
      final repository = MemoryScheduleRepository([
        scheduleEntry('a', name: 'Makro'),
        scheduleEntry('b', name: 'Mikro', sortOrder: 1),
        scheduleEntry('c', name: 'Węgiel', sortOrder: 2, skipOnWaterChangeDay: true),
      ])..waterChanges = {'tank-a': [now]};
      await tester.pumpWidget(scheduleScreen(repository));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('skipped-c')), findsOneWidget);

      await tapVisible(tester, find.byKey(const Key('due-b')));
      await tapVisible(tester, find.byKey(const Key('record-dosing')));
      expect(repository.recorded.single.map((entry) => entry.id), ['a']);
      expect(find.text('Zapisano podanie w dzienniku.'), findsOneWidget);
      expect(find.byKey(const Key('due-a')), findsNothing);
      expect(find.byKey(const Key('due-b')), findsOneWidget);
    });

    testWidgets('offline recording informs about the sync queue', (
      tester,
    ) async {
      final repository = MemoryScheduleRepository([scheduleEntry('a')])
        ..synced = false;
      await tester.pumpWidget(scheduleScreen(repository));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('record-dosing')));
      expect(
        find.text('Zapisano offline — synchronizacja nastąpi po połączeniu.'),
        findsOneWidget,
      );
    });

    testWidgets('copying from another tank requires PRO', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      try {
        final repository = MemoryScheduleRepository([
          scheduleEntry('b1', tankId: 'tank-b', name: 'Mikro'),
        ]);
        await tester.pumpWidget(scheduleScreen(repository));
        await tester.pumpAndSettle();
        await tapVisible(tester, find.byKey(const Key('copy-schedule')));
        expect(find.byType(ProPaywallDialog), findsOneWidget);
        expect(repository.copies, isEmpty);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('PRO copies the schedule of the picked tank', (tester) async {
      final repository = MemoryScheduleRepository([
        scheduleEntry('b1', tankId: 'tank-b', name: 'Mikro'),
      ]);
      await tester.pumpWidget(scheduleScreen(repository, pro: true));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('copy-schedule')));
      expect(find.text('Wybierz zbiornik źródłowy'), findsOneWidget);
      await tester.tap(find.text('Krewetkarium'));
      await tester.pumpAndSettle();
      expect(repository.copies.single, ('tank-b', 'tank-a'));
      expect(find.text('Skopiowano pozycje: 1'), findsOneWidget);
      expect(find.byKey(const Key('schedule-entry-copy-0')), findsOneWidget);
    });
  });

  group('FertilizingTodayScreen', () {
    testWidgets('groups due doses by tank in the given order', (tester) async {
      final repository = MemoryScheduleRepository([
        scheduleEntry('a1', name: 'Makro'),
        scheduleEntry('b1', tankId: 'tank-b', name: 'Mikro'),
        scheduleEntry('b2', tankId: 'tank-b', name: 'Fe', active: false),
      ]);
      await tester.pumpWidget(
        app(
          FertilizingTodayScreen(
            tanks: const [tankB, tankA],
            repository: repository,
            engine: engine,
            clock: clock,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final groupB = tester.getTopLeft(find.byKey(const ValueKey('group-tank-b')));
      final groupA = tester.getTopLeft(find.byKey(const ValueKey('group-tank-a')));
      expect(groupB.dy, lessThan(groupA.dy));
      expect(find.byKey(const Key('due-b2')), findsNothing);

      await tapVisible(
        tester,
        find.descendant(
          of: find.byKey(const ValueKey('group-tank-b')),
          matching: find.byKey(const Key('record-dosing')),
        ),
      );
      expect(repository.recorded.single.single.id, 'b1');
      expect(find.byKey(const ValueKey('group-tank-b')), findsNothing);
      expect(find.byKey(const ValueKey('group-tank-a')), findsOneWidget);
    });

    testWidgets('shows empty states without tanks or doses', (tester) async {
      await tester.pumpWidget(
        app(
          FertilizingTodayScreen(
            tanks: const [],
            repository: MemoryScheduleRepository(),
            engine: engine,
            clock: clock,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Dodaj akwarium, aby planować nawożenie.'), findsOneWidget);

      await tester.pumpWidget(
        app(
          FertilizingTodayScreen(
            key: const ValueKey('with-tank'),
            tanks: const [tankA],
            repository: MemoryScheduleRepository(),
            engine: engine,
            clock: clock,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Brak dawek do podania dziś.'), findsOneWidget);
    });
  });
}
