import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';
import 'package:zebra_guardian/features/care/visit_prep_page.dart';
import 'package:zebra_guardian/features/evidence/doctor_report_pdf.dart';
import 'package:zebra_guardian/features/evidence/report_language.dart';
import 'package:zebra_guardian/features/evidence/visit_summary.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// The visit summary (owner order, 2026-12-07: "let's borrow" —
/// Novellia's appointment-prep flow): what changed in the last
/// 14 days plus the patient's own questions, as a one-page
/// summary through the Doctor Report's model and PDF.
void main() {
  /// Finds [finder] in the page's lazy list by stepping the
  /// scroll position down from the top until the target is built,
  /// then brings it into view. (scrollUntilVisible's drag gesture
  /// is unreliable for mid-list targets, and a target below the
  /// fold is never built until the list scrolls to it — the
  /// window toggle and the stats block pushed the share button
  /// and the question field below the fold, 2026-12-07.)
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    position.jumpTo(0);
    await tester.pump();
    for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
      position.jumpTo(position.pixels + 300);
      await tester.pump();
    }
    if (finder.evaluate().isNotEmpty) {
      await tester.ensureVisible(finder);
    }
    await tester.pumpAndSettle();
  }

  final now = DateTime(2026, 12, 7, 10);
  DateTime daysAgo(int days, [int hour = 9]) =>
      DateTime(2026, 12, 7 - days, hour);

  SymptomEntry symptom(String name, int severity, DateTime at) =>
      SymptomEntry(
        id: 's-$name-${at.day}-${at.hour}',
        timestamp: at,
        symptom: name,
        severity: severity,
      );

  test('the summary names what is new, ranks what is most logged, '
      'and carries the questions', () {
    final model = buildVisitSummaryModel(
      displayName: 'Me',
      symptoms: [
        symptom('Bloating', 3, daysAgo(20)),
        symptom('Headache', 4, daysAgo(10)),
        symptom('Headache', 3, daysAgo(2)),
        symptom('Fatigue', 2, daysAgo(1)),
        symptom(kFeelingWellSymptom, 0, daysAgo(1, 18)),
      ],
      medications: [
        MedicationEntry(
          id: 'm1',
          timestamp: daysAgo(0, 8),
          name: 'Vitamin D3',
          dose: '1000 IU',
          status: 'taken',
        ),
        MedicationEntry(
          id: 'm2',
          timestamp: daysAgo(0, 20),
          name: 'Metformin',
          dose: '500 mg',
          status: 'skipped',
        ),
      ],
      meals: [
        MealEntry(
          id: 'f1',
          timestamp: daysAgo(0, 12),
          mealType: 'Lunch',
          foods: const ['rice'],
          glutenFree: true,
          ateOut: false,
        ),
      ],
      findings: const [],
      questions: const ['Should I change my dose?'],
      generatedAt: now,
      now: now,
    );

    expect(model.title, contains('Visit summary'));
    expect(model.title, contains('2026-11-24'));
    expect(model.title, contains('2026-12-07'));
    // New means first logged inside the window: Bloating was
    // logged 20 days ago, so it is not new; Headache and Fatigue
    // are. The feeling-well check-in is not a symptom.
    expect(
      model.digestLines.join('\n'),
      contains('New: Headache'),
    );
    expect(model.digestLines.join('\n'), contains('New: Fatigue'));
    expect(model.digestLines.join('\n'), isNot(contains('Bloating')));
    // Most logged first, with the worst severity.
    expect(model.digestLines.join('\n'), contains('Headache ×2'));
    expect(model.digestLines.join('\n'), contains('worst 4 of 5'));
    expect(model.symptomRows.first[1], 'Headache');
    // Overview counts the window only.
    expect(model.overviewLines.join('\n'), contains('Symptoms logged: 3'));
    expect(
      model.overviewLines.join('\n'),
      contains('Medications: 1 taken, 1 skipped'),
    );
    // No findings: the page says so honestly, it invents none.
    expect(model.patternLines.single, contains('No pattern found'));
    // Questions ride as typed, once.
    expect(model.questionsTitle, 'Questions to ask');
    expect(model.questionLines, ['Should I change my dose?']);
  });

  test('a top finding is carried with its evidence', () {
    final model = buildVisitSummaryModel(
      displayName: 'Me',
      symptoms: [symptom('Headache', 4, daysAgo(1))],
      medications: const [],
      meals: const [],
      findings: const [
        PatternFinding(factor: 'Restaurant meals', hits: 2, episodes: 3),
      ],
      questions: const [],
      generatedAt: now,
      now: now,
    );
    expect(
      model.patternLines.join('\n'),
      contains('Restaurant meals preceded 2 of your last 3'),
    );
    expect(model.questionLines, isEmpty);
  });

  test('both languages join headings and keep questions singular', () {
    final model = buildVisitSummaryModel(
      displayName: 'Me',
      symptoms: [symptom('Headache', 4, daysAgo(1))],
      medications: const [],
      meals: const [],
      findings: const [],
      questions: const ['Should I change my dose?'],
      generatedAt: now,
      now: now,
      language: ReportLanguage.both,
    );
    expect(model.title, contains(' / '));
    expect(model.questionsTitle, contains(' / '));
    expect(model.questionLines, ['Should I change my dose?']);
  });

  test('the summary renders to PDF bytes through the shared builder',
      () async {
    final model = buildVisitSummaryModel(
      displayName: 'Me',
      symptoms: [symptom('Headache', 4, daysAgo(1))],
      medications: const [],
      meals: const [],
      findings: const [],
      questions: const ['Should I change my dose?'],
      generatedAt: now,
      now: now,
    );
    final bytes = await buildDoctorReportPdf(model);
    expect(bytes.lengthInBytes, greaterThan(1000));
  });

  testWidgets('the visit prep page shows what changed and keeps '
      'questions', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    final today = DateTime.now();
    DateTime todayAt(int hour, {int daysAgo = 0}) => DateTime(
          today.year,
          today.month,
          today.day - daysAgo,
          hour,
        );
    await repo.logSymptom(
      symptom: 'Headache',
      severity: 4,
      at: todayAt(9, daysAgo: 2),
    );
    await repo.logSymptom(
      symptom: 'Fatigue',
      severity: 2,
      at: todayAt(10, daysAgo: 1),
    );
    await repo.logMedication(
      name: 'Vitamin D3',
      dose: '1000 IU',
      status: 'taken',
      at: todayAt(8),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: VisitPrepPage(repository: repo),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('Visit prep'), findsOneWidget);
    expect(find.textContaining('New: Headache'), findsOneWidget);
    expect(find.textContaining('New: Fatigue'), findsOneWidget);
    expect(find.textContaining('Headache ×1'), findsOneWidget);
    // The share button is live once there is anything to share.
    // It sits below the fold, so scroll it into the tree first.
    final shareFinder =
        find.widgetWithText(FilledButton, 'Share visit summary');
    await scrollTo(tester, shareFinder);
    final share = shareFinder;
    expect(share, findsOneWidget);
    expect(tester.widget<FilledButton>(share).onPressed, isNotNull);

    // A question is added from the field and survives in settings.
    final questionField =
        find.widgetWithText(TextField, 'Type a question for your care team');
    await scrollTo(tester, questionField);
    await tester.enterText(
      questionField,
      'Should I change my dose?',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add a question'));
    await tester.pumpAndSettle();
    expect(find.text('Should I change my dose?'), findsOneWidget);
    // A watch stream's first event never arrives inside the
    // test's fake-async zone; read the setting directly instead
    // (same lesson as repo.watchSymptoms().first in the log
    // tests — use the direct read).
    final stored = await tester.runAsync(
      () => repo.getSetting(kVisitPrepQuestionsKey),
    );
    expect(
      jsonDecode(stored!),
      ['Should I change my dose?'],
    );

    // And it can be removed again.
    await scrollTo(tester, find.byIcon(Icons.delete_outline));
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Should I change my dose?'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
