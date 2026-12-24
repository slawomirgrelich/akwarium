import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_model.dart';
import 'package:akwarium/models/tank_fertilizer_schedule.dart';
import 'package:akwarium/screens/journal_and_reminders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:akwarium/services/aquarium_journal_service.dart';
import 'package:akwarium/services/module_visibility_controller.dart';

void main() {
  testWidgets('journal does not query Firestore without an active aquarium', (
    tester,
  ) async {
    final provider = AquariumProvider();
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider(create: (_) => ModuleVisibilityController()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const JournalAndRemindersScreen(),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('timeline delete control does not open entry details', (
    tester,
  ) async {
    var opened = 0;
    var deleted = 0;
    final entry = JournalEntryModel(
      id: 'entry',
      aquariumId: 'tank',
      timestamp: DateTime(2026, 11, 29, 9),
      entryType: JournalEntryType.cleaning,
      title: 'Pełny wpis',
      notes: 'Treść',
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: JournalTimelineCard(
            entry: entry,
            onOpen: () => opened++,
            onDelete: () => deleted++,
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();
    expect(deleted, 1);
    expect(opened, 0);

    await tester.tap(find.text('Pełny wpis'));
    await tester.pump();
    expect(opened, 1);
  });

  testWidgets('completed recurring task shows its next date in the timeline', (
    tester,
  ) async {
    final entry = JournalEntryModel(
      id: 'completion',
      aquariumId: 'tank',
      timestamp: DateTime(2026, 11, 30, 10),
      entryType: JournalEntryType.fertilizing,
      title: 'Nawozy',
      notes: 'Przypomnienie wykonane',
      taskCompleted: true,
      scheduledDate: DateTime(2026, 11, 30, 10),
      nextScheduledDate: DateTime(2026, 12, 7, 10),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: JournalTimelineCard(
            entry: entry,
            onOpen: () {},
            onDelete: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Wykonano · następny termin:'), findsOneWidget);
    expect(find.textContaining('07.12.2026 · 10:00'), findsOneWidget);
    expect(find.textContaining('Przypomnienie wykonane'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calendar dose tile shows the planned dose and opens schedule', (
    tester,
  ) async {
    var opened = 0;
    final entry = TankFertilizerScheduleEntry(
      id: 'dose',
      tankId: 'tank',
      fertilizerId: 'npk',
      fertilizerNameSnapshot: 'Makro NPK',
      dose: 2.5,
      unit: 'ml',
      startDate: DateTime(2026, 12, 26),
      updatedAt: DateTime.utc(2026, 12, 24),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CalendarFertilizerDoseTile(
            entry: entry,
            onOpen: () => opened++,
          ),
        ),
      ),
    );

    expect(find.text('Makro NPK'), findsOneWidget);
    expect(find.text('Zaplanowane nawożenie: 2.5 ml'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('calendarFertilizerDose-dose')));
    expect(opened, 1);
  });
}
