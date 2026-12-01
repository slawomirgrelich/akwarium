import 'package:akwarium/ai_scanner_service.dart';
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/ai_diagnostic_case.dart';
import 'package:akwarium/widgets/ai_diagnostic_cases_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final createdAt = DateTime(2026, 12, 1, 10, 30);

  AiDiagnosticCase makeCase({
    AiDiagnosticCaseStatus status = AiDiagnosticCaseStatus.observing,
  }) => AiDiagnosticCase.fromScan(
    id: 'case-1',
    aquariumId: 'tank-1',
    result: const AiDiagnosisResult(
      problemName: 'Zielone glony na szybie',
      category: AiDiagnosisCategory.algae,
      confidence: 87,
      summary: 'Widoczny nalot glonów wzdłuż szyby.',
      actions: [
        'Sprawdź czas świecenia.',
        'Ogranicz nadmiar składników odżywczych.',
      ],
    ),
    createdAt: createdAt,
    nextCheckAt: DateTime(2026, 12, 8, 10, 30),
  ).copyWith(status: status);

  test('serializes and restores an AI diagnostic case with follow-up', () {
    final item = makeCase().copyWith(
      followUps: [
        AiDiagnosticFollowUp(
          id: 'follow-1',
          createdAt: DateTime(2026, 12, 4, 18),
          note: 'Widoczna poprawa po zmianie fotoperiodu.',
          photoUrl: 'https://example.test/follow-up.jpg',
          storagePath: 'users/u/aquariums/tank-1/photos/follow-up.jpg',
        ),
      ],
    );

    final restored = AiDiagnosticCase.fromMap(item.toMap());

    expect(restored.id, item.id);
    expect(restored.aquariumId, 'tank-1');
    expect(restored.problemName, 'Zielone glony na szybie');
    expect(restored.actions, hasLength(2));
    expect(restored.followUps.single.note, contains('poprawa'));
    expect(restored.hasComparison, isTrue);
  });

  test('status transition preserves diagnosis and follow-up history', () {
    final item = makeCase().copyWith(
      followUps: [
        AiDiagnosticFollowUp(
          id: 'follow-1',
          createdAt: DateTime(2026, 12, 4),
          note: 'Kontrola wykonana.',
        ),
      ],
    );

    final updated = item.withStatus(
      AiDiagnosticCaseStatus.resolved,
      updatedAt: DateTime(2026, 12, 8),
    );

    expect(updated.status, AiDiagnosticCaseStatus.resolved);
    expect(updated.problemName, item.problemName);
    expect(updated.actions, item.actions);
    expect(updated.followUps, item.followUps);
  });

  test('unknown stored status falls back to observation', () {
    final restored = AiDiagnosticCase.fromMap({
      ...makeCase().toMap(),
      'status': 'future-status',
    });

    expect(restored.status, AiDiagnosticCaseStatus.observing);
  });

  testWidgets('renders AI case history and readable status', (tester) async {
    AiDiagnosticCaseStatus? selectedStatus;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AiDiagnosticCaseHistory(
            cases: [makeCase()],
            onStatusChanged: (_, status) => selectedStatus = status,
          ),
        ),
      ),
    );

    expect(find.text('Historia kontroli AI'), findsOneWidget);
    expect(find.text('Zielone glony na szybie'), findsOneWidget);
    expect(find.textContaining('W trakcie obserwacji'), findsOneWidget);
    expect(find.text('Planowana kontrola: 08.12.2026'), findsOneWidget);

    await tester.tap(find.text('Zielone glony na szybie'));
    await tester.pumpAndSettle();

    expect(find.text('Status przypadku'), findsOneWidget);
    expect(find.text('Dodaj kontrolę'), findsNothing);
    expect(
      find.text('Ogranicz nadmiar składników odżywczych.'),
      findsOneWidget,
    );

    await tester.tap(
      find.byType(DropdownButtonFormField<AiDiagnosticCaseStatus>),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Poprawa').last);
    await tester.pumpAndSettle();
    expect(selectedStatus, AiDiagnosticCaseStatus.improving);
  });

  testWidgets('shows an explicit empty AI history state', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: AiDiagnosticCaseHistory(cases: [])),
      ),
    );

    expect(
      find.text('Brak zapisanych przypadków AI dla tego akwarium.'),
      findsOneWidget,
    );
  });
}
