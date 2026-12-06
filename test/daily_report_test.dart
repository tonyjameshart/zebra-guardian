import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/evidence/daily_report.dart';
import 'package:zebra_guardian/features/log/daily_report_page.dart';
import 'package:zebra_guardian/features/log/log_hub_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// The daily report (owner request, 2026-12-04): one day's
/// entries pulled on demand — symptoms with severities,
/// medications, meals, check-ins including feeling-well — with a
/// simple day summary, and a shareable model rendered through the
/// Doctor Report's machinery (one report format, not two).
void main() {
  final day = DateTime(2026, 12, 4);
  DateTime at(int hour) => DateTime(2026, 12, 4, hour);

  SymptomEntry symptom(String name, int severity, int hour) => SymptomEntry(
        id: 's-$name-$hour',
        timestamp: at(hour),
        symptom: name,
        severity: severity,
      );

  test('the daily model summarizes the day and lists every entry type',
      () {
    final model = buildDailyReportModel(
      displayName: 'Me',
      day: day,
      symptoms: [
        symptom('Headache', 4, 9),
        symptom('Fatigue', 2, 10),
        symptom(kFeelingWellSymptom, 0, 18),
      ],
      medications: [
        MedicationEntry(
          id: 'm1',
          timestamp: at(8),
          name: 'Vitamin D3',
          dose: '1000 IU',
          status: 'taken',
        ),
        MedicationEntry(
          id: 'm2',
          timestamp: at(20),
          name: 'Metformin',
          dose: '500 mg',
          status: 'skipped',
        ),
      ],
      meals: [
        MealEntry(
          id: 'f1',
          timestamp: at(12),
          mealType: 'Lunch',
          foods: const ['rice', 'beans'],
          glutenFree: true,
          ateOut: false,
        ),
      ],
      vitals: [
        VitalsEntry(
          id: 'v1',
          timestamp: at(9),
          position: 'Standing',
          heartRate: 88,
          systolic: 122,
          diastolic: 78,
        ),
      ],
      generatedAt: at(21),
    );

    expect(model.title, contains('Daily log report'));
    expect(model.title, contains('2026-12-04'));
    // Summary counts ailments only; the well check-in is its own line.
    expect(model.overviewLines.join('\n'), contains('Symptoms logged: 2'));
    expect(model.overviewLines.join('\n'), contains('Meals logged: 1'));
    expect(
      model.overviewLines.join('\n'),
      contains('Medications: 1 taken, 1 skipped'),
    );
    expect(
      model.overviewLines.join('\n'),
      contains('Feeling-well check-in: yes'),
    );
    expect(model.overviewLines.join('\n'), contains('88 bpm'));
    // The symptom table carries all three entries, well included.
    expect(model.symptomRows, hasLength(3));
    expect(model.symptomRows[2][1], kFeelingWellSymptom);
    // Medications get their own section lines.
    expect(model.digestTitle, 'Medications');
    expect(model.digestLines.join('\n'), contains('Vitamin D3'));
    expect(model.digestLines.join('\n'), contains('skipped'));
    // No patterns are computed from a single day.
    expect(model.patternLines.single, contains('Doctor'));
    expect(model.mealLines.single, contains('rice, beans'));
  });

  testWidgets('the daily page shows the day with its summary',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    final now = DateTime.now();
    DateTime todayAt(int hour) =>
        DateTime(now.year, now.month, now.day, hour);
    await repo.logSymptom(
      symptom: 'Headache',
      severity: 4,
      at: todayAt(9),
    );
    await repo.logSymptom(
      symptom: kFeelingWellSymptom,
      severity: 0,
      at: todayAt(18),
    );
    await repo.logMedication(
      name: 'Vitamin D3',
      dose: '1000 IU',
      status: 'taken',
      at: todayAt(8),
    );
    await repo.logMeal(
      mealType: 'Lunch',
      foods: const ['rice'],
      glutenFree: true,
      ateOut: false,
      at: todayAt(12),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: DailyReportPage(repository: repo, day: now),
        ),
      ),
    );
    // The page listens to repository streams; let the real event
    // loop deliver their first values.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('Daily report'), findsOneWidget);
    expect(find.text('Day summary'), findsOneWidget);
    expect(find.text('Headache'), findsOneWidget);
    expect(find.text('Feeling well — no symptoms'), findsWidgets);
    expect(find.textContaining('Vitamin D3'), findsOneWidget);
    // The meals section sits below the fold of the day list.
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Lunch'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('an empty day says what the screen is for and offers '
      'a first log', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    final now = DateTime.now();

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: DailyReportPage(repository: repo, day: now),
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

    // A purposeful empty state (UI assessment, 2026-12-06,
    // suggestion 2), not a bare "Nothing was logged this day"
    // on a tall empty screen.
    expect(find.text('Nothing was logged this day.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Make your first log'));
    await tester.pumpAndSettle();
    expect(find.byType(LogHubPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
