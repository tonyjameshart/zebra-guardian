import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/log/conversational_capture_parser.dart';
import 'package:zebra_guardian/features/log/log_result_card.dart';
import 'package:zebra_guardian/features/log/log_shared.dart';
import 'package:zebra_guardian/features/log/quick_note_page.dart';
import 'package:zebra_guardian/features/log/symptom_log_report_page.dart';
import 'package:zebra_guardian/features/voice/speech_service.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

/// In-memory speech service: dictation itself is a platform
/// plugin, but its output is plain text in the note field — the
/// seam these tests exercise, identical to typed text downstream.
class FakeSpeechService implements SpeechInputService {
  @override
  bool get isListening => false;

  @override
  Future<bool> initialize() async => true;

  @override
  Future<bool> start({
    required SpeechResultCallback onResult,
    required SpeechSessionEndCallback onSessionEnd,
  SpeechSessionEndReasonCallback? onSessionEndReason,
  bool continuous = false,
  }) async =>
      false;

  @override
  Future<void> stop() async {}

  @override
  void setLocaleId(String? localeId) {}

  @override
  Future<bool> hasLocaleFor(String languageCode) async => true;
}

/// The symptom reporting fix (owner report, 2026-12-04: "Recording
/// symptoms did not work. Needs better reporting feedback."). The
/// diagnosis: persistence was sound — logSymptom inserts
/// unconditionally and symptoms() reads everything back — but the
/// only save feedback was a 4-second snackbar, no per-day read-back
/// existed outside Today's list, and the save paths had no error
/// handling, so any throw dropped the entry silently. These tests
/// pin the fix: save → read back → the report shows exactly what
/// was entered, severity-0 feeling-well entry included, and the
/// confirmation / failure dialogs show their contents.
void main() {
  SymptomEntry entry({
    required String symptom,
    required int severity,
    String notes = '',
    required DateTime at,
  }) =>
      SymptomEntry(
        id: 'id-$symptom-${at.millisecondsSinceEpoch}',
        timestamp: at,
        symptom: symptom,
        severity: severity,
        notes: notes,
      );

  group('symptomEntrySource', () {
    final at = DateTime(2026, 12, 4, 9);

    test('a hand-logged entry is manual', () {
      expect(
        symptomEntrySource(entry(symptom: 'Headache', severity: 3, at: at)),
        SymptomEntrySource.manual,
      );
    });

    test('a Check-in: note marks a check-in entry', () {
      expect(
        symptomEntrySource(
          entry(
            symptom: 'Fatigue',
            severity: 2,
            notes: 'Check-in: Feeling rough',
            at: at,
          ),
        ),
        SymptomEntrySource.checkIn,
      );
    });

    test('the canonical feeling-well entry is feelingWell', () {
      expect(
        symptomEntrySource(
          entry(symptom: kFeelingWellSymptom, severity: 0, at: at),
        ),
        SymptomEntrySource.feelingWell,
      );
    });

    test('a feeling-well check-in is feelingWell, not checkIn', () {
      expect(
        symptomEntrySource(
          entry(
            symptom: kFeelingWellSymptom,
            severity: 0,
            notes: 'Check-in: Feeling okay',
            at: at,
          ),
        ),
        SymptomEntrySource.feelingWell,
      );
    });
  });

  group('save -> read back -> report rows', () {
    late AppDatabase db;
    late LogRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = LogRepository(db);
    });

    tearDown(() async => db.close());

    test('the day report matches what was entered, well entry included',
        () async {
      final day = DateTime(2026, 12, 4);
      await repo.logSymptom(
        symptom: 'Headache',
        severity: 3,
        notes: 'After lunch',
        at: DateTime(2026, 12, 4, 12, 30),
      );
      await repo.logSymptom(
        symptom: 'Fatigue',
        severity: 2,
        notes: 'Check-in: Feeling rough',
        at: DateTime(2026, 12, 4, 9, 0),
      );
      await repo.logSymptom(
        symptom: kFeelingWellSymptom,
        severity: 0,
        at: DateTime(2026, 12, 4, 18, 45),
      );
      // Another day's entry must not leak into the report.
      await repo.logSymptom(
        symptom: 'Nausea',
        severity: 1,
        at: DateTime(2026, 12, 3, 22, 0),
      );

      final rows = symptomEntriesForDay(await repo.symptoms(), day);

      expect(rows, hasLength(3));
      // Chronological, as recorded.
      expect(rows.map((e) => e.symptom), [
        'Fatigue',
        'Headache',
        kFeelingWellSymptom,
      ]);
      expect(rows.map((e) => e.severity), [2, 3, 0]);
      expect(rows.map(symptomEntrySource), [
        SymptomEntrySource.checkIn,
        SymptomEntrySource.manual,
        SymptomEntrySource.feelingWell,
      ]);
      expect(rows[1].notes, 'After lunch');
      expect(rows[1].timestamp, DateTime(2026, 12, 4, 12, 30));
    });
  });

  // The suite's plain harness: no language scope means the
  // English strings, the same default the other log-page tests use.
  Widget harness(Widget child) => MaterialApp(home: child);

  testWidgets('the report page lists the stored entries with sources',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    final now = DateTime.now();
    await repo.logSymptom(
      symptom: 'Headache',
      severity: 3,
      notes: 'After lunch',
      at: DateTime(now.year, now.month, now.day, 12, 30),
    );
    await repo.logSymptom(
      symptom: 'Fatigue',
      severity: 2,
      notes: 'Check-in: Feeling rough',
      at: DateTime(now.year, now.month, now.day, 9, 0),
    );
    await repo.logSymptom(
      symptom: kFeelingWellSymptom,
      severity: 0,
      at: DateTime(now.year, now.month, now.day, 18, 45),
    );

    await tester.pumpWidget(
      harness(SymptomLogReportPage(repository: repo, day: now)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Symptom log report'), findsOneWidget);
    expect(find.text('Headache'), findsOneWidget);
    expect(find.text('Fatigue'), findsOneWidget);
    // The feeling-well entry shows its localized label, its
    // severity-0 line with the "None" word, and its source.
    expect(find.text('Feeling well — no symptoms'), findsOneWidget);
    expect(find.textContaining('severity 3/5'), findsOneWidget);
    expect(find.textContaining('severity 0/5'), findsOneWidget);
    expect(find.textContaining('None'), findsWidgets);
    expect(find.textContaining('Symptom log'), findsWidgets);
    expect(find.textContaining('Check-in'), findsWidgets);
    expect(find.textContaining('After lunch'), findsOneWidget);

    // Unmount inside the test so the report page's drift watch
    // cleanup timer fires here, not after the test ends.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('the log result card shows exactly what was recorded',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    final saved = entry(
      symptom: 'Headache',
      severity: 3,
      notes: 'After lunch',
      at: DateTime(2026, 12, 4, 14, 30),
    );
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showLogResultCard(
              context,
              repository: repo,
              symptoms: [saved],
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Log result'), findsOneWidget);
    expect(find.text('Headache'), findsOneWidget);
    expect(find.textContaining('2:30 PM'), findsOneWidget);
    expect(find.textContaining('severity 3/5'), findsOneWidget);
    expect(find.textContaining('After lunch'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.text('Log result'), findsNothing);
  });

  group('voice path: conversational capture', () {
    test('a dictated "heartburn" parses to acid reflux', () {
      final result = ConversationalCaptureParser.parse('I have heartburn');
      expect(result.symptoms.map((s) => s.name), ['acid_reflux']);
      expect(result.needsReview, isFalse);
    });

    test('the speech-to-text split "heart burn" parses too', () {
      final result =
          ConversationalCaptureParser.parse('heart burn after dinner');
      expect(result.symptoms.map((s) => s.name), ['acid_reflux']);
      // "after dinner" is a time phrase, never a meal.
      expect(result.meal, isNull);
      expect(result.timeContext, 'after dinner');
    });
  });

  Future<void> pumpQuickNote(
    WidgetTester tester,
    LogRepository repo,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(
            body: QuickNotePage(
              repository: repo,
              service: FakeSpeechService(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets(
      'voice path: "heartburn" ends up stored, confirmed, and in the report',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    await pumpQuickNote(tester, repo);

    // Speech-to-text output lands as text in the note field; from
    // there the path is identical to typing.
    await tester.enterText(find.byType(TextField).first, 'I have heartburn');
    await tester.pumpAndSettle();
    // The understood chip shows what will be saved (the chip's
    // label is composite — name and severity in one text).
    expect(find.textContaining('Acid reflux'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Save voice log'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
    await tester.pumpAndSettle();

    // The recorded-entry confirmation shows what was stored.
    expect(find.text('Log result'), findsOneWidget);
    expect(find.textContaining('Acid reflux'), findsWidgets);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final stored = await repo.symptoms();
    expect(stored, hasLength(1));
    expect(stored.single.symptom, 'acid_reflux');
    // And it appears in the day's report rows.
    final rows = symptomEntriesForDay(stored, DateTime.now());
    expect(rows, hasLength(1));
    expect(symptomEntrySource(rows.single), SymptomEntrySource.manual);

    await unmount(tester);
  });

  testWidgets('voice path: unrecognized words offer save-as-written',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    addTearDown(db.close);
    await pumpQuickNote(tester, repo);

    await tester.enterText(
      find.byType(TextField).first,
      'my elbow feels weird today',
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Save voice log'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
    await tester.pumpAndSettle();

    // The user is shown exactly what was heard — nothing vanishes.
    expect(find.text("I didn't recognize that"), findsOneWidget);
    expect(
      find.textContaining('my elbow feels weird today'),
      findsWidgets,
    );
    await tester.tap(find.text('Save as written'));
    await tester.pumpAndSettle();

    expect(find.text('Log result'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final stored = await repo.symptoms();
    expect(stored, hasLength(1));
    expect(stored.single.symptom, 'my elbow feels weird today');
    expect(stored.single.severity, 3);

    await unmount(tester);
  });

  testWidgets('the failure dialog shows the reason', (tester) async {
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showSymptomSaveErrorDialog(
              context,
              'SqliteException: database is closed',
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('The symptom was not recorded'), findsOneWidget);
    expect(
      find.textContaining('database is closed'),
      findsOneWidget,
    );
  });
}
