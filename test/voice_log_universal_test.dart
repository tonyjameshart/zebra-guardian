import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/log/conversational_capture_parser.dart';
import 'package:zebra_guardian/features/log/quick_note_page.dart';
import 'package:zebra_guardian/features/voice/speech_service.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// A speech service the toggle test can drive: start/stop are
/// recorded, and say() feeds words the way the recognizer would.
class FakeSpeechService implements SpeechInputService {
  bool listening = false;
  SpeechResultCallback? _onResult;
  SpeechSessionEndCallback? _onSessionEnd;

  @override
  bool get isListening => listening;

  @override
  Future<bool> initialize() async => true;

  @override
  Future<bool> start({
    required SpeechResultCallback onResult,
    required SpeechSessionEndCallback onSessionEnd,
  SpeechSessionEndReasonCallback? onSessionEndReason,
  bool continuous = false,
  }) async {
    listening = true;
    _onResult = onResult;
    _onSessionEnd = onSessionEnd;
    return true;
  }

  @override
  Future<void> stop() async {
    listening = false;
    _onSessionEnd?.call();
  }

  @override
  void setLocaleId(String? localeId) {}

  @override
  Future<bool> hasLocaleFor(String languageCode) async => true;

  void say(String words) => _onResult?.call(words, false);
}

/// Universal voice capture (owner amendment, 2026-12-04): ONE
/// voice/transcription flow creates any kind of log entry. The
/// dictation itself lands in the note field (that is what the
/// speech recognizer fills), so these tests drive the field with
/// the words a dictation would produce and assert what the
/// confirm-before-save flow makes of them:
/// - one dictation, two symptom entries ("heartburn and a bad
///   headache" — the multi-select case through voice);
/// - one dictation logging a medication, its name matched against
///   the user's own medication list ("took my vitamin d" finds
///   the scheduled Vitamin D3; no typing the name);
/// - a feeling-well dictation ("I feel fine today");
/// - an unknown word, which must reach the save-as-written offer
///   and save verbatim — never dropped.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  LogRepository newRepo() =>
      LogRepository(AppDatabase(NativeDatabase.memory()));

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> pumpPage(WidgetTester tester, LogRepository repo) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: QuickNotePage(repository: repo),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> dictate(WidgetTester tester, String words) async {
    await tester.enterText(find.byType(TextField).first, words);
    await tester.pumpAndSettle();
  }

  group('parser: universal capture', () {
    test('one dictation parses to two symptoms', () {
      final result = ConversationalCaptureParser.parse(
        'heartburn and a bad headache',
      );
      expect(result.symptoms.map((s) => s.name), ['acid_reflux', 'headache']);
      expect(result.needsReview, isFalse);
    });

    test('feeling well parses when no symptom is present', () {
      final result = ConversationalCaptureParser.parse('I feel fine today');
      expect(result.feelingWell, isTrue);
      expect(result.symptoms, isEmpty);
      expect(result.needsReview, isFalse);
    });

    test('a symptom overrides the feeling-well phrase', () {
      final result = ConversationalCaptureParser.parse(
        'I feel fine but I have a headache',
      );
      expect(result.feelingWell, isFalse);
      expect(result.symptoms.map((s) => s.name), ['headache']);
    });

    test('medication names match the user\'s own list', () {
      expect(
        matchMedicationNames('took my vitamin d', ['Vitamin D3', 'Metformin']),
        ['Vitamin D3'],
      );
      // Two lettered vitamins both fit "vitamin d": ambiguous.
      expect(
        matchMedicationNames('vitamin d', ['Vitamin D', 'Vitamin D3']),
        hasLength(2),
      );
      // A bare partial name is not a match.
      expect(matchMedicationNames('took my vitamin', ['Vitamin D3']), isEmpty);
      // A name that was not said is not a match.
      expect(
        matchMedicationNames('took my metformin', ['Vitamin D3']),
        isEmpty,
      );
    });
  });

  group('page: universal voice log', () {
    testWidgets('one dictation saves two symptom entries', (tester) async {
      final repo = newRepo();
      await pumpPage(tester, repo);
      await dictate(tester, 'heartburn and a bad headache');
      // Both understood chips show before anything is saved.
      expect(find.textContaining('Acid reflux'), findsWidgets);
      expect(find.textContaining('Headache'), findsWidgets);
      await tester.tap(find.widgetWithText(FilledButton, 'Save all (2)'));
      await tester.pumpAndSettle();
      // The recorded-entry confirmation names both entries.
      expect(find.text('Log result'), findsOneWidget);
      expect(find.text('Acid reflux'), findsWidgets);
      expect(find.text('headache'), findsWidgets);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      final saved = await repo.symptoms();
      expect(saved.map((e) => e.symptom).toSet(), {'acid_reflux', 'headache'});
      await unmount(tester);
    });

    testWidgets('one dictation logs a medication by name match', (
      tester,
    ) async {
      final repo = newRepo();
      await repo.addMedicationSchedule(
        name: 'Vitamin D3',
        dose: '1000 IU',
        times: const ['08:00'],
      );
      await pumpPage(tester, repo);
      await dictate(tester, 'took my vitamin d');
      // The chip carries the matched name — nobody typed it.
      expect(find.textContaining('Vitamin D3'), findsWidgets);
      await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
      await tester.pumpAndSettle();
      final meds = await repo.medications();
      expect(meds, hasLength(1));
      expect(meds.single.name, 'Vitamin D3');
      expect(meds.single.status, 'taken');
      await unmount(tester);
    });

    testWidgets('a feeling-well dictation saves the well entry', (
      tester,
    ) async {
      final repo = newRepo();
      await pumpPage(tester, repo);
      await dictate(tester, 'I feel fine today');
      expect(find.text('Feeling well'), findsWidgets);
      await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      final saved = await repo.symptoms();
      expect(saved, hasLength(1));
      expect(saved.single.symptom, kFeelingWellSymptom);
      expect(saved.single.severity, 0);
      await unmount(tester);
    });

    testWidgets('the voice toggle streams dictation into the field', (
      tester,
    ) async {
      final repo = newRepo();
      final fake = FakeSpeechService();
      await tester.pumpWidget(
        MaterialApp(
          home: AppStringsScope(
            language: AppLanguage.english,
            child: QuickNotePage(repository: repo, service: fake),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // The large toggle starts the session.
      await tester.tap(find.text('Tap to dictate'));
      await tester.pumpAndSettle();
      expect(fake.listening, isTrue);
      expect(find.text('Stop — listening… tap Stop when you are done'), findsOneWidget);
      // Dictated words land in the front-and-center field.
      // Parsing waits for stop (owner direction, 2026-12-09:
      // recognize all words, then parse).
      fake.say('heartburn');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'heartburn'), findsOneWidget);
      expect(find.textContaining('Acid reflux'), findsNothing);
      // The same toggle stops the session, and the full
      // transcript parses at once.
      await tester.tap(find.text('Stop — listening… tap Stop when you are done'));
      await tester.pumpAndSettle();
      expect(fake.listening, isFalse);
      expect(find.textContaining('Acid reflux'), findsWidgets);
      await unmount(tester);
    });

    testWidgets('an unknown word is offered save-as-written and saves', (
      tester,
    ) async {
      final repo = newRepo();
      await pumpPage(tester, repo);
      await dictate(tester, 'zanzibar');
      await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
      await tester.pumpAndSettle();
      // The never-vanish offer shows the heard words.
      expect(find.textContaining('zanzibar'), findsWidgets);
      await tester.tap(find.text('Save as written'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      final saved = await repo.symptoms();
      expect(saved, hasLength(1));
      expect(saved.single.symptom, 'zanzibar');
      await unmount(tester);
    });
  });
}
