import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/time_utils.dart';
import 'package:zebra_guardian/features/billing/entitlement.dart';
import 'package:zebra_guardian/features/care/care_page.dart';
import 'package:zebra_guardian/features/care/visit_prep_page.dart';
import 'package:zebra_guardian/features/evidence/doctor_report.dart';
import 'package:zebra_guardian/features/evidence/doctor_report_pdf.dart';
import 'package:zebra_guardian/features/evidence/symptom_stats.dart';
import 'package:zebra_guardian/features/evidence/visit_summary.dart';
import 'package:zebra_guardian/features/log/symptom_log_page.dart';
import 'package:zebra_guardian/features/packs/condition_pack.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// The Flair borrows (owner order, 2026-12-07: "lets do it"):
/// per-symptom stats in the reports, a severity trend chart in
/// the PDF, report scope controls (window + condition picker),
/// and backfilling a missed day up to 7 days.
void main() {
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

  group('symptomStats', () {
    test('counts, averages, peaks, and lowest per symptom', () {
      final stats = symptomStats([
        symptom('Headache', 4, daysAgo(1)),
        symptom('Headache', 2, daysAgo(2)),
        symptom('Headache', 5, daysAgo(3)),
        symptom('Fatigue', 3, daysAgo(1)),
      ]);
      expect(stats.length, 2);
      // Most logged first.
      expect(stats.first.name, 'Headache');
      expect(stats.first.count, 3);
      expect(stats.first.avg, closeTo(11 / 3, 0.001));
      expect(stats.first.peak, 5);
      expect(stats.first.lowest, 2);
      expect(stats.last.name, 'Fatigue');
      expect(stats.last.count, 1);
    });

    test('feeling-well check-ins are not symptoms', () {
      final stats = symptomStats([
        symptom(kFeelingWellSymptom, 0, daysAgo(1)),
        symptom('Headache', 4, daysAgo(1)),
      ]);
      expect(stats.map((s) => s.name), ['Headache']);
    });

    test('caps at eight, most-logged first', () {
      final stats = symptomStats([
        for (var i = 0; i < 10; i++)
          symptom('Symptom $i', 3, daysAgo(i)),
      ]);
      expect(stats.length, 8);
    });
  });

  group('dailyWorstSeverity', () {
    test('worst per day, gaps read 0, old days ignored', () {
      final points = dailyWorstSeverity(
        [
          symptom('Headache', 4, daysAgo(1)),
          symptom('Headache', 2, daysAgo(1, 15)),
          symptom('Fatigue', 3, daysAgo(3)),
          symptom('Old', 5, daysAgo(40)),
        ],
        days: 5,
        end: now,
      );
      expect(points.length, 5);
      // Index 0 is 5 days ago, index 4 is today.
      expect(points[4], 0);
      expect(points[3], 4);
      expect(points[2], 0);
      expect(points[1], 3);
      expect(points[0], 0);
    });
  });

  group('packsForSymptom', () {
    test('a shared symptom belongs to several packs', () {
      final packs = packsForSymptom('Fatigue');
      expect(packs.length, greaterThan(1));
      expect(packs.map((p) => p.id), contains('celiac'));
    });

    test('a custom symptom belongs to no pack', () {
      expect(packsForSymptom('jaw tightness'), isEmpty);
    });

    test('Bloating is celiac, not POTS; Dizziness is POTS, not celiac', () {
      expect(
        packsForSymptom('Bloating').map((p) => p.id),
        contains('celiac'),
      );
      expect(
        packsForSymptom('Bloating').map((p) => p.id),
        isNot(contains('pots')),
      );
      expect(
        packsForSymptom('Dizziness').map((p) => p.id),
        contains('pots'),
      );
      expect(
        packsForSymptom('Dizziness').map((p) => p.id),
        isNot(contains('celiac')),
      );
    });
  });

  test('the Doctor Report model carries stats and a 30-day trend', () {
    final model = buildDoctorReportModel(
      displayName: 'Me',
      symptoms: [
        symptom('Headache', 4, daysAgo(1)),
        symptom('Headache', 2, daysAgo(2)),
        symptom('Fatigue', 3, daysAgo(1)),
      ],
      meals: const [],
      findings: const [],
      generatedAt: now,
    );
    expect(model.statsTitle, 'Symptom stats');
    expect(model.statLines.first, contains('Headache: 2 logs'));
    expect(model.statLines.first, contains('avg 3.0 of 5'));
    expect(model.statLines.first, contains('peak 4'));
    expect(model.statLines.first, contains('lowest 2'));
    expect(model.trendTitle, 'Severity trend (last 30 days)');
    expect(model.trendPoints.length, 30);
    expect(model.trendPoints.last, 0);
    expect(model.trendStartLabel, '2026-11-08');
    expect(model.trendEndLabel, '2026-12-07');
  });

  test('the markdown report carries the stats section', () {
    final report = buildDoctorReport(
      displayName: 'Me',
      symptoms: [symptom('Headache', 4, daysAgo(1))],
      meals: const [],
      findings: const [],
      generatedAt: now,
    );
    expect(report, contains('## Symptom stats'));
    expect(report, contains('Headache: 1 logs'));
  });

  test('the trend is empty when nothing was logged', () {
    final model = buildDoctorReportModel(
      displayName: 'Me',
      symptoms: const [],
      meals: const [],
      findings: const [],
      generatedAt: now,
    );
    expect(model.statLines, isEmpty);
    expect(model.trendPoints, isEmpty);
    expect(model.trendTitle, '');
  });

  test('the visit summary takes a 30-day window', () {
    final model = buildVisitSummaryModel(
      displayName: 'Me',
      symptoms: [
        symptom('Headache', 4, daysAgo(20)),
        symptom('Headache', 3, daysAgo(2)),
      ],
      medications: const [],
      meals: const [],
      findings: const [],
      questions: const [],
      generatedAt: now,
      now: now,
      windowDays: 30,
    );
    expect(model.title, contains('2026-11-08'));
    expect(model.title, contains('2026-12-07'));
    expect(model.trendPoints.length, 30);
    expect(model.statLines.first, contains('Headache: 2 logs'));
  });

  test('the visit summary PDF renders with the chart', () async {
    final model = buildVisitSummaryModel(
      displayName: 'Me',
      symptoms: [symptom('Headache', 4, daysAgo(1))],
      medications: const [],
      meals: const [],
      findings: const [],
      questions: const [],
      generatedAt: now,
      now: now,
    );
    final bytes = await buildDoctorReportPdf(model);
    expect(bytes.lengthInBytes, greaterThan(1000));
  });

  Future<void> settleStreams(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// Finds [finder] in a page's lazy list by stepping the scroll
  /// position down until the target is built, then brings it into
  /// view. Below-fold targets are never built until the list
  /// scrolls to them, so ensureVisible alone cannot find them.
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

  testWidgets('the Care export narrows by window and by pack',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    final today = DateTime.now();
    DateTime at(int daysAgo, [int hour = 9]) => DateTime(
          today.year,
          today.month,
          today.day - daysAgo,
          hour,
        );
    await repo.setActivePackSet(
      const ActivePackSet(packIds: {'celiac', 'pots'}),
    );
    await repo.logSymptom(symptom: 'Oldache', severity: 4, at: at(40));
    await repo.logSymptom(symptom: 'Headache', severity: 3, at: at(2));
    await repo.logSymptom(symptom: 'Bloating', severity: 2, at: at(1));
    await repo.logSymptom(symptom: 'Dizziness', severity: 3, at: at(1));

    // The page is a bare list in the real app too — the shell's
    // Scaffold is its Material ancestor (the chips need one).
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(body: CarePage(repository: repo)),
        ),
      ),
    );
    await settleStreams(tester);

    // Full history first: everything is in the report.
    final buildFinder =
        find.widgetWithText(FilledButton, 'Build Doctor Report');
    await scrollTo(tester, buildFinder);
    await tester.tap(buildFinder);
    await tester.pumpAndSettle();
    expect(find.textContaining('Oldache'), findsOneWidget);
    expect(find.textContaining('Dizziness'), findsOneWidget);

    // Last 30 days: the 40-day-old entry drops out.
    await scrollTo(tester, find.text('Last 30 days'));
    await tester.tap(find.text('Last 30 days'));
    await tester.pumpAndSettle();
    await scrollTo(tester, buildFinder);
    await tester.tap(buildFinder);
    await tester.pumpAndSettle();
    expect(find.textContaining('Oldache'), findsNothing);
    expect(find.textContaining('Headache'), findsOneWidget);

    // Picking POTS keeps Dizziness and drops Bloating, which is
    // celiac (and Yao), not POTS.
    await scrollTo(tester, find.text('POTS'));
    await tester.tap(find.text('POTS'));
    await tester.pumpAndSettle();
    await scrollTo(tester, buildFinder);
    await tester.tap(buildFinder);
    await tester.pumpAndSettle();
    expect(find.textContaining('Dizziness'), findsOneWidget);
    expect(find.textContaining('Bloating'), findsNothing);

    await unmount(tester);
  });

  testWidgets('the visit prep page offers the 30-day window',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    final today = DateTime.now();
    await repo.logSymptom(
      symptom: 'Headache',
      severity: 4,
      at: DateTime(today.year, today.month, today.day - 20, 9),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: VisitPrepPage(repository: repo),
        ),
      ),
    );
    await settleStreams(tester);

    // 20 days ago is outside the default 14-day window.
    expect(find.textContaining('New: Headache'), findsNothing);
    await scrollTo(tester, find.text('Last 30 days'));
    await tester.tap(find.text('Last 30 days'));
    await tester.pumpAndSettle();
    expect(find.textContaining('New: Headache'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('the symptom log page backfills up to 7 days',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);

    await tester.pumpWidget(
      MaterialApp(home: SymptomLogPage(repository: repo)),
    );
    await tester.pumpAndSettle();

    // Today by default.
    expect(find.textContaining('Logged on:'), findsOneWidget);
    expect(find.textContaining('(Today)'), findsOneWidget);

    // Pick a day 3 days back in the date picker.
    final today = DateTime.now();
    final target = today.subtract(const Duration(days: 3));
    await tester.tap(find.textContaining('Logged on:'));
    await tester.pumpAndSettle();
    expect(find.text('Select date'), findsOneWidget);
    await tester.tap(find.text('${target.day}'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Logged on: ${formatDateYmd(target)}'),
      findsOneWidget,
    );
    expect(find.textContaining('(Today)'), findsNothing);

    await unmount(tester);
  });
}
