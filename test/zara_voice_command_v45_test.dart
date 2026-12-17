import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/log/conversational_capture_parser.dart';
import 'package:zebra_guardian/features/log/quick_note_page.dart';
import 'package:zebra_guardian/features/voice/speech_service.dart';
import 'package:zebra_guardian/features/voice/zara_voice_command.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

class FakeSpeech implements SpeechInputService {
  bool listening = false;
  SpeechResultCallback? _r;
  SpeechSessionEndCallback? _e;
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
    _r = onResult;
    _e = onSessionEnd;
    return true;
  }

  @override
  Future<void> stop() async {
    listening = false;
    _e?.call();
  }

  @override
  void setLocaleId(String? localeId) {}
  @override
  Future<bool> hasLocaleFor(String languageCode) async => true;
  void say(String w) => _r?.call(w, false);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('Zara command parser EN/ES', () {
    test('log it stripped', () {
      final m = parseZaraVoiceCommand('headache and nausea, Zara log it');
      expect(m!.command, ZaraVoiceCommand.save);
      expect(m.cleanedText, 'headache and nausea');
    });
    test('stop/cancel/read Spanish', () {
      expect(
        parseZaraVoiceCommand('dolor, Zara detente')!.command,
        ZaraVoiceCommand.stop,
      );
      expect(
        parseZaraVoiceCommand('dolor Zara cancela')!.command,
        ZaraVoiceCommand.cancel,
      );
      expect(
        parseZaraVoiceCommand('dolor Zara léelo')!.command,
        ZaraVoiceCommand.read,
      );
      expect(
        parseZaraVoiceCommand('dormí mal Zara regístralo')!.command,
        ZaraVoiceCommand.save,
      );
    });
    test('ask prefix and ask+stop', () {
      final a = parseZaraVoiceCommand('Zara ask what changed this week');
      expect(a!.command, ZaraVoiceCommand.ask);
      expect(a.cleanedText, 'what changed this week');
      final b = parseZaraVoiceCommand('Zara pregunta qué cambió, Zara detente');
      expect(b!.command, ZaraVoiceCommand.ask);
      expect(b.cleanedText, contains('qué cambió'));
    });
    test('plain dictation untouched', () {
      expect(parseZaraVoiceCommand('my head hurts'), isNull);
      expect(parseZaraVoiceCommand('zara is my zebra'), isNull);
    });
  });

  test('all-at-once parser: sleep spoons mood bristol', () {
    final r = ConversationalCaptureParser.parse(
      'headache, slept 6.5 hours, mood 4/10, 3 spoons left, bristol 4, '
      'had eggs for breakfast',
    );
    expect(r.sleepHours, 6.5);
    expect(r.moodLevel, 4);
    expect(r.spoons, 3);
    expect(r.bristolType, 4);
    expect(r.meal, 'Breakfast');
    expect(r.symptoms, isNotEmpty);
  });

  testWidgets('sticky Stop visible; Zara log it saves all at once', (
    tester,
  ) async {
    final repo = LogRepository(AppDatabase(NativeDatabase.memory()));
    final fake = FakeSpeech();
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: QuickNotePage(repository: repo, service: fake),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tap to dictate'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('voice-log-stop-button')), findsOneWidget);
    expect(find.text('Stop / Done'), findsOneWidget);
    expect(find.textContaining('Zara log it'), findsWidgets);
    fake.say(
      'headache and nausea, slept 6 hours, mood 4/10, '
      'had eggs for breakfast, Zara log it',
    );
    await tester.pumpAndSettle();
    // Command stripped, multi-log saved, result card shown.
    expect(find.text('Log result'), findsOneWidget);
    final symptoms = await repo.symptoms();
    expect(symptoms.map((e) => e.symptom), contains('headache'));
    expect(symptoms.map((e) => e.symptom), contains('Mood'));
    expect(
      symptoms.every((e) => !e.notes.toLowerCase().contains('zara log')),
      isTrue,
    );
    expect(await repo.meals(), hasLength(1));
    expect(await repo.companionRepository.sleepEntries(), hasLength(1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Zara cancel asks before discarding', (tester) async {
    final repo = LogRepository(AppDatabase(NativeDatabase.memory()));
    final fake = FakeSpeech();
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: QuickNotePage(repository: repo, service: fake),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tap to dictate'));
    await tester.pumpAndSettle();
    fake.say('headache Zara cancel');
    await tester.pumpAndSettle();
    expect(find.text('Discard dictation?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'headache'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
