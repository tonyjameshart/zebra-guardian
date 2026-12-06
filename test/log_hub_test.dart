import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/log/daily_report_page.dart';
import 'package:zebra_guardian/features/log/log_hub_page.dart';
import 'package:zebra_guardian/features/log/meal_log_page.dart';
import 'package:zebra_guardian/features/log/medication_log_page.dart';
import 'package:zebra_guardian/features/log/symptom_log_page.dart';
import 'package:zebra_guardian/features/log/vitals_log_page.dart';

/// A page per log type (Tony, 2026-11-07): the Log tab is a hub
/// listing the four log types, and each type opens its own page
/// carrying only that type's form.
void main() {
  Finder fieldByLabel(String label) => find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == label,
      );

  Future<void> pumpHub(WidgetTester tester, LogRepository repository) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: LogHubPage(repository: repository))),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    // Unmount inside the test: the log pages' dispose cancels their
    // drift stream subscriptions, and drift schedules a zero-length
    // cleanup timer at cancel time. Unmounting here lets that timer
    // fire inside the test instead of tripping the binding's
    // pending-timer check after it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('the log hub lists all four log types', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await pumpHub(tester, repository);

    expect(find.text('Log a symptom'), findsOneWidget);
    expect(find.text('Log a meal'), findsOneWidget);
    expect(find.text('Log a medication'), findsOneWidget);
    expect(find.text('Log vitals'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('each hub entry opens a page with only that type\'s form',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await pumpHub(tester, repository);

    // Symptom page: its own form, no meal/vitals fields.
    await tester.tap(find.text('Log a symptom'));
    await tester.pumpAndSettle();
    expect(find.byType(SymptomLogPage), findsOneWidget);
    // The field sits below the feeling-well button (2026-12-04),
    // outside the lazy list's first built window: scroll it in.
    await tester.scrollUntilVisible(
      fieldByLabel('Type a symptom'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      fieldByLabel('Type a symptom'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Log symptom'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.widgetWithText(FilledButton, 'Log symptom'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Log meal'), findsNothing);
    expect(fieldByLabel('Foods (comma separated)'), findsNothing);
    expect(fieldByLabel('Heart rate (bpm)'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(LogHubPage), findsOneWidget);

    // Meal page: its own form, no symptom field.
    await tester.tap(find.text('Log a meal'));
    await tester.pumpAndSettle();
    expect(find.byType(MealLogPage), findsOneWidget);
    expect(fieldByLabel('Foods (comma separated)'), findsOneWidget);
    expect(
      fieldByLabel('Type a symptom'),
      findsNothing,
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Log meal'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.widgetWithText(FilledButton, 'Log meal'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Log symptom'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Medication page: its own form plus the schedules section.
    await tester.tap(find.text('Log a medication'));
    await tester.pumpAndSettle();
    expect(find.byType(MedicationLogPage), findsOneWidget);
    expect(fieldByLabel('Medication name'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Log medication'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.widgetWithText(FilledButton, 'Log medication'),
      findsOneWidget,
    );
    expect(fieldByLabel('Heart rate (bpm)'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Vitals page: its own form, no meal/symptom fields.
    await tester.tap(find.text('Log vitals'));
    await tester.pumpAndSettle();
    expect(find.byType(VitalsLogPage), findsOneWidget);
    expect(fieldByLabel('Heart rate (bpm)'), findsOneWidget);
    expect(fieldByLabel('Foods (comma separated)'), findsNothing);
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Log vitals'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.widgetWithText(FilledButton, 'Log vitals'), findsWidgets);

    await unmount(tester);
  });

  testWidgets('a targeted entry lands directly on that type\'s page',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await pumpHub(tester, repository);

    // The vitals entry goes straight to the vitals form: the entry
    // point that selects a type lands on that type's page, nothing
    // in between.
    await tester.tap(find.text('Log vitals'));
    await tester.pumpAndSettle();
    expect(find.byType(VitalsLogPage), findsOneWidget);
    expect(find.byType(LogHubPage), findsNothing);
    expect(fieldByLabel('Heart rate (bpm)'), findsOneWidget);
    expect(fieldByLabel('Systolic'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('the Episodes entry shows only when Yao is active',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    // Default profile (celiac): no Episodes entry.
    await pumpHub(tester, repository);
    expect(find.text('Episodes'), findsNothing);
    await unmount(tester);

    // Yao as the primary pack: the entry appears (Q12.3). It sits
    // below the Pain and Bristol cards now, outside the first built
    // window: scroll it in.
    final profile = await repository.profile();
    await repository.saveProfile(profile.copyWith(packId: 'yao'));
    await pumpHub(tester, repository);
    await tester.scrollUntilVisible(
      find.text('Episodes'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Episodes'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('the footer names the tab and opens today\'s report',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await pumpHub(tester, repository);

    // The footer sits below the cards: scroll it into the tree.
    await tester.scrollUntilVisible(
      find.text('See today\u2019s report'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('One place for every kind of log'),
      findsOneWidget,
    );

    await tester.tap(find.text('See today\u2019s report'));
    await tester.pumpAndSettle();
    expect(find.byType(DailyReportPage), findsOneWidget);

    await unmount(tester);
  });
}
