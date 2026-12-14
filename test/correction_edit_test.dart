import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/evidence/daily_report.dart';
import 'package:zebra_guardian/features/evidence/doctor_report.dart';
import 'package:zebra_guardian/features/evidence/doctor_report_pdf.dart';
import 'package:zebra_guardian/features/evidence/report_language.dart';
import 'package:zebra_guardian/features/log/conversational_capture_parser.dart';
import 'package:zebra_guardian/features/log/history_page.dart';
import 'package:zebra_guardian/features/log/quick_note_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// In-place edit of past logs with a visible correction note
/// (2026-12-13), plus the voice-pain fix: "pain 6/10" saves and
/// reports pain level 6, never a halved severity 3.
void main() {
  late AppDatabase db;
  late LogRepository repo;
  final past = DateTime(2026, 12, 10, 9, 30);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LogRepository(db);
  });
  tearDown(() => db.close());

  group('correction audit trail (repository)', () {
    test('editing a past symptom records what changed', () async {
      final saved = await repo.logSymptom(
        symptom: 'Headache',
        severity: 2,
        notes: 'mild',
        at: past,
      );
      final updated = await repo.updateSymptomEntry(
        SymptomEntry(
          id: saved.id,
          timestamp: saved.timestamp,
          symptom: 'Migraine',
          severity: 5,
          notes: 'bad',
        ),
        correctionNote: 'typed the wrong one',
      );
      expect(updated.id, saved.id);
      expect(updated.timestamp, past);
      expect(updated.corrections, hasLength(1));
      final changes = {
        for (final c in updated.corrections.single.changes)
          c.field: (c.from, c.to),
      };
      expect(changes['symptom'], ('Headache', 'Migraine'));
      expect(changes['severity'], ('2', '5'));
      expect(changes['notes'], ('mild', 'bad'));
      expect(updated.corrections.single.note, 'typed the wrong one');

      final stored = (await repo.symptoms()).single;
      expect(stored.symptom, 'Migraine');
      expect(stored.severity, 5);
      expect(stored.corrections, hasLength(1));
    });

    test('a save that changes nothing records no correction', () async {
      final saved = await repo.logPain(level: 7, at: past);
      final updated = await repo.updatePainEntry(saved);
      expect(updated.corrections, isEmpty);
      expect((await repo.pains()).single.corrections, isEmpty);
    });

    test('food, medication, pain, Bristol and vitals edits record',
        () async {
      final meal = await repo.logMeal(
        mealType: 'Lunch',
        foods: ['toast'],
        glutenFree: true,
        ateOut: false,
        at: past,
      );
      final mealFixed = await repo.updateMealEntry(
        MealEntry(
          id: meal.id,
          timestamp: meal.timestamp,
          mealType: 'Dinner',
          foods: ['rice', 'beans'],
          glutenFree: false,
          ateOut: true,
        ),
      );
      expect(
        mealFixed.corrections.single.changes.map((c) => c.field),
        containsAll(['mealType', 'foods', 'glutenFree', 'ateOut']),
      );
      expect((await repo.meals()).single.foods, ['rice', 'beans']);

      final med = await repo.logMedication(
        name: 'Midodrine',
        dose: '5 mg',
        at: past,
      );
      final medFixed = await repo.updateMedicationEntry(
        MedicationEntry(
          id: med.id,
          timestamp: med.timestamp,
          name: 'Midodrine',
          dose: '10 mg',
          status: 'skipped',
        ),
      );
      expect(
        medFixed.corrections.single.changes.map((c) => c.field),
        containsAll(['dose', 'status']),
      );
      expect((await repo.medications()).single.status, 'skipped');

      final pain = await repo.logPain(level: 3, at: past);
      final painFixed = await repo.updatePainEntry(
        PainEntry(id: pain.id, timestamp: pain.timestamp, level: 6),
      );
      expect(painFixed.corrections.single.changes.single.field, 'level');
      expect((await repo.pains()).single.level, 6);

      final bristol = await repo.logBristol(type: 2, at: past);
      final bristolFixed = await repo.updateBristolEntry(
        BristolEntry(
          id: bristol.id,
          timestamp: bristol.timestamp,
          type: 4,
          color: 'classic_brown',
        ),
      );
      expect(
        bristolFixed.corrections.single.changes.map((c) => c.field),
        containsAll(['type', 'color']),
      );

      final vitals = await repo.logVitals(
        position: 'Sitting',
        heartRate: 88,
        at: past,
      );
      final vitalsFixed = await repo.updateVitalsEntry(
        VitalsEntry(
          id: vitals.id,
          timestamp: vitals.timestamp,
          position: 'Standing',
          heartRate: 118,
        ),
      );
      expect(
        vitalsFixed.corrections.single.changes.map((c) => c.field),
        containsAll(['position', 'heartRate']),
      );
    });

    test('a second correction appends, keeping the first', () async {
      final saved = await repo.logPain(level: 3, at: past);
      await repo.updatePainEntry(
        PainEntry(id: saved.id, timestamp: saved.timestamp, level: 5),
      );
      final twice = await repo.updatePainEntry(
        PainEntry(id: saved.id, timestamp: saved.timestamp, level: 6),
      );
      expect(twice.corrections, hasLength(2));
      expect(twice.corrections.first.changes.single.to, '5');
      expect(twice.corrections.last.changes.single.from, '5');
    });

    test('corrections survive a backup export and restore', () async {
      final saved = await repo.logSymptom(
        symptom: 'Headache',
        severity: 2,
        at: past,
      );
      await repo.updateSymptomEntry(
        SymptomEntry(
          id: saved.id,
          timestamp: saved.timestamp,
          symptom: 'Headache',
          severity: 4,
        ),
        correctionNote: 'worse than I said',
      );
      final dump = await repo.dumpAllData();

      final db2 = AppDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final repo2 = LogRepository(db2);
      await repo2.restoreAllData(dump);
      final restored = (await repo2.symptoms()).single;
      expect(restored.severity, 4);
      expect(restored.corrections, hasLength(1));
      expect(restored.corrections.single.note, 'worse than I said');
    });
  });

  group('reports use corrected values and show the note', () {
    Future<void> seedCorrected() async {
      final symptom = await repo.logSymptom(
        symptom: 'Headache',
        severity: 2,
        at: past,
      );
      await repo.updateSymptomEntry(
        SymptomEntry(
          id: symptom.id,
          timestamp: symptom.timestamp,
          symptom: 'Headache',
          severity: 5,
        ),
        correctionNote: 'understated it',
      );
      final pain = await repo.logPain(level: 3, at: past);
      await repo.updatePainEntry(
        PainEntry(id: pain.id, timestamp: pain.timestamp, level: 6),
      );
      final meal = await repo.logMeal(
        mealType: 'Lunch',
        foods: ['toast'],
        glutenFree: true,
        ateOut: false,
        at: past,
      );
      await repo.updateMealEntry(
        MealEntry(
          id: meal.id,
          timestamp: meal.timestamp,
          mealType: 'Lunch',
          foods: ['rice'],
          glutenFree: true,
          ateOut: false,
        ),
      );
    }

    test('daily report EN and ES', () async {
      await seedCorrected();
      for (final language in [ReportLanguage.english, ReportLanguage.spanish]) {
        final model = buildDailyReportModel(
          displayName: '',
          day: past,
          symptoms: await repo.symptoms(),
          medications: const [],
          meals: await repo.meals(),
          vitals: const [],
          pains: await repo.pains(),
          generatedAt: DateTime(2026, 12, 13),
          language: language,
        );
        // Corrected values, not the originals.
        expect(model.symptomRows.single[2], contains('5'));
        expect(model.painLines.single, contains('6'));
        expect(model.mealLines.single, contains('rice'));
        expect(model.mealLines.single, isNot(contains('toast:')));
        // The correction note rides along, in the report language.
        final all = [
          model.symptomRows.single.join(' '),
          model.painLines.single,
          model.mealLines.single,
        ].join('\n');
        if (language == ReportLanguage.english) {
          expect(all, contains('Corrected'));
          expect(all, contains('severity 2/5 -> 5/5'));
          expect(all, contains('pain level 3/10 -> 6/10'));
          expect(all, contains('understated it'));
        } else {
          expect(all, contains('Corregido'));
          expect(all, contains('gravedad 2/5 -> 5/5'));
          expect(all, contains('nivel de dolor 3/10 -> 6/10'));
        }
      }
    });

    test('doctor report model and markdown', () async {
      await seedCorrected();
      final model = buildDoctorReportModel(
        displayName: '',
        symptoms: await repo.symptoms(),
        meals: await repo.meals(),
        findings: const [],
        pains: await repo.pains(),
        generatedAt: DateTime(2026, 12, 13),
      );
      expect(model.symptomRows.single[1], contains('Corrected'));
      expect(model.symptomRows.single[2], contains('5'));
      expect(model.painLines.single, contains('level 6 of 10'));

      final markdown = buildDoctorReport(
        displayName: '',
        symptoms: await repo.symptoms(),
        meals: await repo.meals(),
        findings: const [],
        pains: await repo.pains(),
        generatedAt: DateTime(2026, 12, 13),
      );
      expect(markdown, contains('level 6 of 10'));
      expect(markdown, contains('pain level 3/10 -> 6/10'));
    });
  });

  group('voice pain is not halved', () {
    test('parser: pain 6/10 is pain level 6', () {
      final result = ConversationalCaptureParser.parse('pain 6/10');
      expect(result.painLevel, 6);
      expect(result.symptoms, isEmpty);
    });

    test('parser: back pain 6/10 drops the halved symptom', () {
      final result =
          ConversationalCaptureParser.parse('my back pain is 6 out of 10');
      expect(result.painLevel, 6);
      expect(result.symptoms, isEmpty);
    });

    test('parser: other symptoms keep the severity mapping', () {
      final result = ConversationalCaptureParser.parse('headache 6/10');
      expect(result.painLevel, isNull);
      expect(result.symptoms.single.name, 'headache');
      expect(result.symptoms.single.severity, 6);
    });

    test('parser: Spanish dolor 6/10', () {
      final result = ConversationalCaptureParser.parse('dolor 6/10');
      expect(result.painLevel, 6);
    });

    testWidgets('saving "pain 6/10" logs pain level 6, no symptom',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AppStringsScope(
            language: AppLanguage.english,
            child: Scaffold(body: QuickNotePage(repository: repo)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final field = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == 'Voice log',
      );
      await tester.enterText(field, 'pain 6/10');
      await tester.pumpAndSettle();
      expect(find.textContaining('Pain 6/10'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
      await tester.pumpAndSettle();

      final pains = await repo.pains();
      expect(pains, hasLength(1));
      expect(pains.single.level, 6);
      expect(await repo.symptoms(), isEmpty);
      // The result card reports the same 6.
      expect(find.textContaining('Pain 6'), findsWidgets);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 100));
    });
  });

  group('History edit shows the correction (widget)', () {
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    testWidgets('editing a past symptom in History, EN', (tester) async {
      await repo.logSymptom(symptom: 'Headache', severity: 2, at: past);
      await tester.pumpWidget(
        MaterialApp(
          home: AppStringsScope(
            language: AppLanguage.english,
            child: HistoryPage(repository: repo),
          ),
        ),
      );
      await settle(tester);
      expect(find.textContaining('Headache · 2/5'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Edit entry'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, '5 · Severe'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              w.decoration?.labelText == 'Correction note (optional)',
        ),
        'understated it',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await settle(tester);

      expect(find.textContaining('Headache · 5/5'), findsOneWidget);
      expect(
        find.textContaining('severity 2/5 -> 5/5'),
        findsOneWidget,
      );
      expect(find.textContaining('understated it'), findsOneWidget);
      final stored = (await repo.symptoms()).single;
      expect(stored.severity, 5);
      expect(stored.timestamp, past);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('correction note renders in Spanish', (tester) async {
      final pain = await repo.logPain(level: 3, at: past);
      await repo.updatePainEntry(
        PainEntry(id: pain.id, timestamp: pain.timestamp, level: 6),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          home: AppStringsScope(
            language: AppLanguage.spanish,
            child: HistoryPage(repository: repo),
          ),
        ),
      );
      await settle(tester);
      expect(find.textContaining('Dolor · 6/10'), findsOneWidget);
      expect(
        find.textContaining('nivel de dolor 3/10 -> 6/10'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 100));
    });
  });
}
