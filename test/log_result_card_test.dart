import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/log/log_result_card.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// The log result card (owner spec, 2026-12-04): after any save
/// a card pops up for accuracy review — every entry just
/// logged, the voice transcription it was parsed from, and the
/// ability to correct or remove a wrong entry in place.
void main() {
  LogRepository newRepo() =>
      LogRepository(AppDatabase(NativeDatabase.memory()));

  Widget harness(LogResultCard card) => MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(body: card),
        ),
      );

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('shows every entry type and the voice source text',
      (tester) async {
    final repo = newRepo();
    final at = DateTime(2026, 12, 4, 9, 15);
    await tester.pumpWidget(
      harness(
        LogResultCard(
          repository: repo,
          symptoms: [
            SymptomEntry(
              id: 's1',
              timestamp: at,
              symptom: 'acid_reflux',
              severity: 3,
              notes: 'heartburn and a bad headache',
            ),
          ],
          medications: [
            MedicationEntry(
              id: 'm1',
              timestamp: at,
              name: 'Vitamin D3',
              dose: '',
              status: 'taken',
            ),
          ],
          meals: [
            MealEntry(
              id: 'f1',
              timestamp: at,
              mealType: 'Breakfast',
              foods: const ['eggs', 'toast'],
              glutenFree: true,
              ateOut: false,
            ),
          ],
          sourceText: 'heartburn and a bad headache, took my vitamin d',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Log result'), findsOneWidget);
    expect(find.text('From your voice log'), findsOneWidget);
    expect(
      find.textContaining('heartburn and a bad headache, took my vitamin d'),
      findsOneWidget,
    );
    expect(find.text('Acid reflux'), findsOneWidget);
    expect(find.textContaining('severity 3 of 5'), findsOneWidget);
    expect(find.text('Vitamin D3'), findsOneWidget);
    expect(find.textContaining('Taken'), findsWidgets);
    // The meal row sits below the fold of the card's list.
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.textContaining('eggs, toast'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('editing a severity corrects the stored entry',
      (tester) async {
    final repo = newRepo();
    final saved = await repo.logSymptom(
      symptom: 'Headache',
      severity: 2,
      at: DateTime(2026, 12, 4, 9, 0),
    );
    await tester.pumpWidget(
      harness(LogResultCard(repository: repo, symptoms: [saved])),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Edit entry'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, '5 · Severe'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('severity 5 of 5'), findsOneWidget);
    final stored = await repo.symptoms();
    expect(stored.single.severity, 5);
    await unmount(tester);
  });

  testWidgets('flipping a medication status corrects the stored entry',
      (tester) async {
    final repo = newRepo();
    final saved = await repo.logMedication(
      name: 'Metformin',
      dose: '500 mg',
      status: 'taken',
      at: DateTime(2026, 12, 4, 9, 0),
    );
    await tester.pumpWidget(
      harness(LogResultCard(repository: repo, medications: [saved])),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Skipped'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    final stored = await repo.medications();
    expect(stored.single.status, 'skipped');
    await unmount(tester);
  });

  testWidgets('removing an entry deletes it from the store',
      (tester) async {
    final repo = newRepo();
    final saved = await repo.logSymptom(
      symptom: 'Nausea',
      severity: 4,
      at: DateTime(2026, 12, 4, 9, 0),
    );
    await tester.pumpWidget(
      harness(LogResultCard(repository: repo, symptoms: [saved])),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Remove this entry?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();

    expect(find.text('Nausea'), findsNothing);
    expect(find.text('Nothing is logged here now.'), findsOneWidget);
    expect(await repo.symptoms(), isEmpty);
    await unmount(tester);
  });

  testWidgets('the feeling-well entry offers no severity editing',
      (tester) async {
    final repo = newRepo();
    final saved = await repo.logSymptom(
      symptom: kFeelingWellSymptom,
      severity: 0,
      at: DateTime(2026, 12, 4, 9, 0),
    );
    await tester.pumpWidget(
      harness(LogResultCard(repository: repo, symptoms: [saved])),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('None'), findsWidgets);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    // No severity chips in its edit dialog — severity 0 is what
    // makes it a feeling-well entry.
    expect(find.byType(ChoiceChip), findsNothing);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await unmount(tester);
  });
}
