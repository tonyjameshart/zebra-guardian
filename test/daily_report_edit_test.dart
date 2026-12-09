import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/log/daily_report_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// Edit logs from history (owner request, 2026-12-07: "need to
/// be able to edit logs if mistake is made"). The post-save
/// result card could already correct an entry; the daily report
/// — where a mistake is found later — was display-only. Every
/// row now carries the same edit/remove actions, vitals gained
/// the update path they were missing, and the page's repository
/// streams show the fix at once.
void main() {
  Widget harness(LogRepository repo, DateTime day) => MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: DailyReportPage(repository: repo, day: day),
        ),
      );

  Future<void> settleStreams(WidgetTester tester) async {
    // The page listens to repository streams; let the real event
    // loop deliver their values.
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

  testWidgets('editing a symptom from the daily report corrects it',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    final now = DateTime.now();
    await repo.logSymptom(
      symptom: 'Headache',
      severity: 2,
      at: DateTime(now.year, now.month, now.day, 9),
    );

    await tester.pumpWidget(harness(repo, now));
    await settleStreams(tester);
    expect(find.text('Headache'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Edit entry'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, '5 · Severe'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settleStreams(tester);

    expect(find.textContaining('severity 5 of 5'), findsOneWidget);
    final stored = await repo.symptoms();
    expect(stored.single.severity, 5);
    await unmount(tester);
  });

  testWidgets('editing vitals from the daily report corrects them',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    final now = DateTime.now();
    await repo.logVitals(
      position: 'Standing',
      heartRate: 88,
      systolic: 122,
      diastolic: 78,
      at: DateTime(now.year, now.month, now.day, 9),
    );

    await tester.pumpWidget(harness(repo, now));
    await settleStreams(tester);
    expect(find.textContaining('88 bpm'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Edit entry'), findsOneWidget);
    // Heart rate is the first numeric field; the mistyped 88 was
    // really 118.
    await tester.enterText(
      find.widgetWithText(TextField, 'Heart rate (bpm)'),
      '118',
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Sitting'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settleStreams(tester);

    expect(find.textContaining('118 bpm'), findsOneWidget);
    final stored = await repo.vitals();
    expect(stored.single.heartRate, 118);
    expect(stored.single.position, 'Sitting');
    expect(stored.single.systolic, 122);
    await unmount(tester);
  });

  testWidgets('removing an entry from the daily report deletes it',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    final now = DateTime.now();
    await repo.logPain(
      level: 7,
      at: DateTime(now.year, now.month, now.day, 9),
    );

    await tester.pumpWidget(harness(repo, now));
    await settleStreams(tester);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await settleStreams(tester);

    expect(await repo.pains(), isEmpty);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    await unmount(tester);
  });

  test('updateVitalsEntry keeps id and timestamp, replaces readings',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    final at = DateTime(2026, 12, 4, 9, 30);
    final saved = await repo.logVitals(
      position: 'Lying',
      heartRate: 70,
      at: at,
    );

    await repo.updateVitalsEntry(
      VitalsEntry(
        id: saved.id,
        timestamp: saved.timestamp,
        position: 'Standing',
        heartRate: 104,
        systolic: 118,
        diastolic: 76,
        notes: 'after standing a minute',
        photoId: saved.photoId,
      ),
    );

    final stored = await repo.vitals();
    expect(stored.single.id, saved.id);
    expect(stored.single.timestamp, at);
    expect(stored.single.position, 'Standing');
    expect(stored.single.heartRate, 104);
    expect(stored.single.systolic, 118);
    expect(stored.single.diastolic, 76);
    expect(stored.single.notes, 'after standing a minute');
  });
}
