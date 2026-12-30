import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_model.dart';
import 'package:akwarium/screens/vacation_mode_screen.dart';
import 'package:akwarium/services/vacation_plan_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  VacationInstructionStrings testStrings() => const VacationInstructionStrings(
    title: _title,
    profile: _profile,
    unknownProfile: 'Brak pełnego profilu.',
    stock: _stock,
    beforeLeaving: _before,
    completedTask: _task,
    daily: 'CODZIENNIE',
    feeding: 'KARMIENIE',
    feedLongStay: 'KARMIENIE DŁUGO',
    feedWeek: 'KARMIENIE TYDZIEŃ',
    feedShort: 'KARMIENIE KRÓTKO',
    notes: _notes,
    emergency: 'AWARIA',
    contact: _contact,
  );

  test('builds the common checklist and adds a visit for a long trip', () {
    final week = generateVacationPlan(
      const VacationPlanInput(
        aquariumName: 'Roślinne',
        netVolumeLiters: 120,
        aquariumType: 'Roślinne',
        duration: VacationDuration.week,
      ),
    );
    final long = generateVacationPlan(
      const VacationPlanInput(
        aquariumName: 'Roślinne',
        netVolumeLiters: 120,
        aquariumType: 'Roślinne',
        duration: VacationDuration.long,
      ),
    );

    expect(
      week.checklist.map((item) => item.kind),
      containsAll([
        VacationChecklistKind.inspectWater,
        VacationChecklistKind.checkFilter,
        VacationChecklistKind.prepareFeed,
      ]),
    );
    expect(week.requiresCaretakerVisit, isFalse);
    expect(long.requiresCaretakerVisit, isTrue);
    expect(
      long.checklist.map((item) => item.kind),
      contains(VacationChecklistKind.longVisit),
    );
  });

  test('generates caretaker guidance for each vacation length', () {
    final base = VacationPlanInput(
      aquariumName: 'Akwarium salonowe',
      netVolumeLiters: 120,
      aquariumType: 'Słodkowodne',
      duration: VacationDuration.short,
      temperature: 25,
      stock: const ['Neon Innesa ×8', 'Kirys panda ×6'],
    );

    final short = buildCaretakerInstruction(
      generateVacationPlan(base),
      testStrings(),
    );
    final week = buildCaretakerInstruction(
      generateVacationPlan(
        VacationPlanInput(
          aquariumName: base.aquariumName,
          netVolumeLiters: base.netVolumeLiters,
          aquariumType: base.aquariumType,
          duration: VacationDuration.week,
          temperature: base.temperature,
          stock: base.stock,
        ),
      ),
      testStrings(),
    );
    final long = buildCaretakerInstruction(
      generateVacationPlan(
        VacationPlanInput(
          aquariumName: base.aquariumName,
          netVolumeLiters: base.netVolumeLiters,
          aquariumType: base.aquariumType,
          duration: VacationDuration.long,
          temperature: base.temperature,
          stock: base.stock,
        ),
      ),
      testStrings(),
    );

    expect(short, contains('KARMIENIE KRÓTKO'));
    expect(short, contains('3 dni'));
    expect(week, contains('KARMIENIE TYDZIEŃ'));
    expect(long, contains('KARMIENIE DŁUGO'));
    expect(long, contains('Neon Innesa ×8'));
    expect(long, contains('120 L'));
    expect(long, isNot(contains('PRZED')));
    expect(long, isNot(contains('KONTAKT')));
  });

  test('adds ticked tasks, phone and notes, keeping decimal volume', () {
    final instruction = buildCaretakerInstruction(
      generateVacationPlan(
        const VacationPlanInput(
          aquariumName: 'Nano',
          netVolumeLiters: 62.5,
          aquariumType: 'Roślinne',
          duration: VacationDuration.week,
          temperature: 24,
        ),
      ),
      testStrings(),
      completedIds: {
        VacationChecklistKind.checkFilter.name,
        VacationChecklistKind.prepareFeed.name,
        // Not part of a week-long trip, so it is ignored.
        VacationChecklistKind.longVisit.name,
      },
      contactPhone: ' 600 100 200 ',
      extraNotes: 'Jedna szczypta rano.',
    );

    expect(instruction, contains('62.5 L'));
    expect(instruction, contains('PRZED: checkFilter, prepareFeed\n'));
    expect(instruction, contains('UWAGI: Jedna szczypta rano.'));
    expect(instruction, endsWith('KONTAKT: 600 100 200'));
  });

  test('uses safe fallback text for missing aquarium details', () {
    final instruction = buildCaretakerInstruction(
      generateVacationPlan(
        const VacationPlanInput(
          aquariumName: null,
          netVolumeLiters: double.nan,
          aquariumType: null,
          duration: VacationDuration.week,
          temperature: -1,
        ),
      ),
      testStrings(),
    );

    expect(instruction, contains('Brak pełnego profilu.'));
    expect(instruction, isNot(contains('Obsada')));
    expect(instruction.contains('NaN'), isFalse);
  });

  testWidgets('shows checklist and tracks checked items', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: AquariumProvider(
          aquariums: [
            AquariumProfile(
              id: 'tank-1',
              name: 'Akwarium testowe',
              volumeNetLiters: 120,
              setupDate: DateTime(2026, 1, 1),
              type: TankType.planted,
            ),
          ],
          activeAquariumId: 'tank-1',
          waterTests: [
            WaterTest(
              id: 'test-1',
              aquariumId: 'tank-1',
              date: DateTime(2026, 12, 1),
              temp: 25,
            ),
          ],
        ),
        child: const MaterialApp(
          locale: Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VacationModeScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Wyjazd / Urlop'), findsOneWidget);
    expect(find.text('Lista przed wyjazdem'), findsOneWidget);
    expect(find.text('Ukończono: 0 z 8'), findsOneWidget);

    await tester.tap(
      find.text('Wykonaj lekką podmianę i sprawdź parametry wody.'),
    );
    await tester.pump();
    expect(find.text('Ukończono: 1 z 8'), findsOneWidget);

    await tester.tap(find.text('2 tygodnie'));
    await tester.pump();
    expect(find.text('Ukończono: 1 z 9'), findsOneWidget);
    expect(
      find.text(
        'Ustal osobę, która sprawdzi akwarium w połowie dłuższego wyjazdu.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows a safe empty state without an aquarium provider', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: VacationModeScreen(),
      ),
    );
    await tester.pump();

    expect(find.text('Dodaj akwarium, aby rozpocząć'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

String _title(String name, int days) => 'Akwarium $name, $days dni';
String _profile(String volume, String type, String temperature) =>
    '$volume L, $type, $temperature';
String _stock(String names) => 'Obsada: $names';
String _before(String tasks) => 'PRZED: $tasks';
String _task(VacationChecklistKind kind) => kind.name;
String _notes(String notes) => 'UWAGI: $notes';
String _contact(String phone) => 'KONTAKT: $phone';
