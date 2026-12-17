import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/medications/medication_schedule.dart';
import 'package:zebra_guardian/features/v37/assessments_page.dart';
import 'package:zebra_guardian/features/v37/community_lessons_tasks.dart';
import 'package:zebra_guardian/features/v37/insights_widgets.dart';
import 'package:zebra_guardian/features/v37/medication_hub_page.dart';
import 'package:zebra_guardian/features/v37/symptom_groups_page.dart';
import 'package:zebra_guardian/features/v37/v37_core.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

LogRepository _repo() => LogRepository(AppDatabase(NativeDatabase.memory()));

Widget wrap(
  Widget child, {
  bool spanish = false,
  bool dark = false,
  double textScale = 1,
  double width = 360,
}) {
  return MaterialApp(
    theme: dark ? ThemeData.dark() : ThemeData.light(),
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 800),
        textScaler: TextScaler.linear(textScale),
      ),
      child: AppStringsScope(
        language: spanish ? AppLanguage.spanish : AppLanguage.english,
        child: child,
      ),
    ),
  );
}

void main() {
  group('v37 catalogs', () {
    test('at least 2 completable, licensed are catalog-only', () {
      expect(
        kAssessments.where((a) => a.completable).length,
        greaterThanOrEqualTo(2),
      );
      for (final id in [
        'poms',
        'asrs',
        'avpd',
        'bdi',
        'esas',
        'koos',
        'pcs',
        'gsrs',
        'efpt',
      ]) {
        final a = kAssessments.firstWhere((a) => a.id == id);
        expect(a.completable, isFalse, reason: id);
        expect(kAssessmentForms.containsKey(id), isFalse, reason: id);
      }
    });

    test('scoring WHO-5 PHQ-9 GAD-7', () {
      expect(scoreAssessment('who5', [5, 5, 5, 5, 5]), 100);
      expect(scoreAssessment('who5', [0, 0, 0, 0, 0]), 0);
      expect(scoreAssessment('phq9', List.filled(9, 3)), 27);
      expect(scoreAssessment('gad7', List.filled(7, 1)), 7);
      expect(assessmentBand('phq9', 3, false), contains('not a diagnosis'));
      expect(assessmentBand('phq9', 3, true), contains('no un diagnóstico'));
    });

    test('all requested symptom groups present', () {
      final names = kSymptomGroups.map((g) => g.nameEn).join('|');
      for (final n in [
        'Long COVID',
        'Flare-up',
        'Fibromyalgia',
        'ME/CFS',
        'Everyday check-in',
        'Energy & sleep',
        'POTS',
        'Lupus',
        'Pain',
        'Hypermobility',
        'Period',
        'Rheumatoid arthritis',
        'Multiple sclerosis',
        'Mood & mind',
        'Migraine day',
        'Endometriosis',
        'PCOS',
        'Tummy & gut',
        'Cold & flu',
        'IBS',
        'Celiac',
        'MCAS',
        'CVID',
        'Yao syndrome',
        'Gastroparesis',
      ]) {
        expect(names, contains(n), reason: n);
      }
    });

    test('lessons 1-7 with 5/6/7 titles, widgets, quick tasks', () {
      expect(kLessons.length, 7);
      expect(kLessons[4].titleEn, 'Rest Before the Warning Light');
      expect(kLessons[5].titleEn, 'When Good Days Trick You');
      expect(kLessons[6].titleEn, 'Plan the Day You Have');
      expect(
        kWidgetIds,
        containsAll([
          'hrv',
          'mood',
          'heart_rate',
          'weather',
          'air_pressure',
          'steps',
          'sleep',
          'streak',
        ]),
      );
      expect(
        kQuickTasks.map((t) => t.$1),
        containsAll(['water', 'medication', 'teeth', 'meal', 'walk', 'rest']),
      );
    });

    test('copy candidate finds prior day set', () {
      final now = DateTime(2026, 12, 17, 12);
      SymptomEntry e(String s, DateTime t) =>
          SymptomEntry(id: s, timestamp: t, symptom: s, severity: 1);
      final c = copyCandidate([
        e('Fatigue', DateTime(2026, 12, 14, 9)),
        e('Dizziness', DateTime(2026, 12, 14, 10)),
        e('Daily note', DateTime(2026, 12, 16, 9)),
      ], now: now);
      expect(c!.daysAgo, 3);
      expect(c.symptoms, ['Dizziness', 'Fatigue']);
    });

    test('med consistency 30 days', () {
      final now = DateTime(2026, 12, 17, 12);
      final schedule = MedicationSchedule(
        id: 'm1',
        name: 'Magnesium',
        dose: '1 tablet',
        times: const ['08:00'],
        glutenStatus: MedGlutenStatus.notChecked,
        active: true,
        createdAt: DateTime(2026, 11, 1),
      );
      final logs = [
        MedicationEntry(
          id: 'l1',
          timestamp: DateTime(2026, 12, 17, 8, 5),
          name: 'Magnesium',
          dose: '1 tablet',
          status: 'taken',
          scheduledFor: DateTime(2026, 12, 17, 8),
        ),
      ];
      final c = medConsistency30(schedules: [schedule], logs: logs, now: now);
      expect(c.length, 30);
      expect(c.last, 1.0);
      expect(c.first, 0.0);
    });
  });

  group('v37 widgets narrow 2x dark/light EN/ES', () {
    for (final spanish in [false, true]) {
      for (final dark in [false, true]) {
        testWidgets('assessments es=$spanish dark=$dark 320dp 2x', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(320, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            wrap(
              AssessmentsPage(repository: _repo()),
              spanish: spanish,
              dark: dark,
              textScale: 2,
              width: 320,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.text(spanish ? 'Evaluaciones' : 'Assessments'),
            findsWidgets,
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('symptom groups es=$spanish dark=$dark 320dp 2x', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(320, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            wrap(
              SymptomGroupsPage(repository: _repo()),
              spanish: spanish,
              dark: dark,
              textScale: 2,
              width: 320,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.text(spanish ? 'Registrar un síntoma' : 'Log a symptom'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('medication hub es=$spanish dark=$dark 320dp 2x', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(320, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            wrap(
              MedicationHubPage(repository: _repo()),
              spanish: spanish,
              dark: dark,
              textScale: 2,
              width: 320,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Magnesium'), findsWidgets);
          expect(
            find.text(spanish ? 'Registra con Zara' : 'Log with Zara'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('community+lessons es=$spanish dark=$dark 320dp 2x', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(320, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            wrap(
              CommunityRulesPage(repository: _repo()),
              spanish: spanish,
              dark: dark,
              textScale: 2,
              width: 320,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.text(
              spanish
                  ? 'Bienvenido/a a la comunidad'
                  : 'Welcome to the community',
            ),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(
            wrap(
              LessonPathPage(repository: _repo()),
              spanish: spanish,
              dark: dark,
              textScale: 2,
              width: 320,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(spanish ? 'Empezar' : 'Start'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('insights widgets es=$spanish dark=$dark 320dp 2x', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(320, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            wrap(
              Scaffold(
                body: SingleChildScrollView(
                  child: InsightsWidgetsSection(repository: _repo()),
                ),
              ),
              spanish: spanish,
              dark: dark,
              textScale: 2,
              width: 320,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.text(spanish ? 'Añadir widgets +' : 'Add Widgets +'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('your area wording EN/ES', (tester) async {
      await tester.pumpWidget(wrap(YourAreaPage(repository: _repo())));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Used only to look up local weather'),
        findsOneWidget,
      );
      await tester.pumpWidget(
        wrap(YourAreaPage(repository: _repo()), spanish: true),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Solo se usa para buscar el clima local'),
        findsOneWidget,
      );
    });

    testWidgets('assessment take saves result + report note', (tester) async {
      final repo = _repo();
      tester.view.physicalSize = const Size(360, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final def = kAssessments.firstWhere((a) => a.id == 'who5');
      await tester.pumpWidget(
        wrap(AssessmentTakePage(repository: repo, def: def)),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        final chip = find.text('All of the time').at(i);
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pump();
      }
      await tester.ensureVisible(find.text('Save result'));
      await tester.tap(find.text('Save result'));
      await tester.pumpAndSettle();
      expect(find.textContaining('100'), findsWidgets);
      final symptoms = await repo.symptoms();
      expect(symptoms.any((e) => e.notes.contains('Assessment:')), isTrue);
    });

    testWidgets('add task sheet quick add persists', (tester) async {
      final repo = _repo();
      await tester.pumpWidget(
        wrap(
          Scaffold(
            body: Builder(
              builder: (ctx) => FilledButton(
                onPressed: () => showAddTaskSheet(ctx, repo),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Quick Add'), findsOneWidget);
      await tester.tap(find.text('Take my medication'));
      await tester.pump();
      await tester.tap(find.text('+ Add a task'));
      await tester.pumpAndSettle();
      final saved = await V37Store(repo).readList('v37_tasks');
      expect(saved.length, 1);
    });
  });
}
