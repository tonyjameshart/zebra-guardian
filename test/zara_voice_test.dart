import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/companion/zara_bubble.dart';
import 'package:zebra_guardian/features/voice/speech_service.dart';
import 'package:zebra_guardian/features/voice/tts_service.dart';
import 'package:zebra_guardian/features/voice/zara_speak_button.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

class FakeTts implements ZaraTtsService {
  FakeTts({this.available = true});
  final bool available;
  String? spoken;
  bool? spanish;
  int stops = 0;
  @override
  Future<bool> speak(String text, {required bool spanish}) async {
    spoken = text;
    this.spanish = spanish;
    return available;
  }

  @override
  Future<void> stop() async => stops++;
}

class FakeSpeech implements SpeechInputService {
  bool listening = false;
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
    onResult('what changed', false);
    return true;
  }

  @override
  Future<void> stop() async => listening = false;
  @override
  void setLocaleId(String? localeId) {}
  @override
  Future<bool> hasLocaleFor(String languageCode) async => true;
}

void main() {
  late AppDatabase db;
  late LogRepository repository;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = LogRepository(db);
  });
  tearDown(() async => db.close());

  Widget sheet(FakeTts tts, {AppLanguage language = AppLanguage.english}) {
    return MaterialApp(
      theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
      builder: (context, child) =>
          AppStringsScope(language: language, child: child!),
      home: Scaffold(
        body: ZaraSheet(
          repository: repository,
          pageContext: kZaraContexts[ZaraContextId.general]!,
          speechService: FakeSpeech(),
          ttsService: tts,
        ),
      ),
    );
  }

  testWidgets('Ask Zara sheet: mic dictation + read answer aloud', (
    tester,
  ) async {
    final tts = FakeTts();
    await tester.pumpWidget(sheet(tts));
    await tester.pump();
    expect(find.byIcon(Icons.mic_none_outlined), findsOneWidget);
    expect(find.textContaining('Tap the mic'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.mic_none_outlined));
    await tester.pump();
    expect(find.text('what changed'), findsOneWidget);

    await tester.tap(find.text('Ask'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('zara-speak-button')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('zara-speak-button')));
    await tester.tap(find.byKey(const ValueKey('zara-speak-button')));
    await tester.pump();
    expect(tts.spoken, isNotNull);
    expect(tts.spanish, isFalse);
  });

  testWidgets('Spanish sheet: voice hint and Spanish TTS', (tester) async {
    final tts = FakeTts();
    await tester.pumpWidget(sheet(tts, language: AppLanguage.spanish));
    await tester.pump();
    expect(find.textContaining('Toca el micrófono'), findsOneWidget);
    await tester.tap(find.text('¿Qué cambió?'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(find.byKey(const ValueKey('zara-speak-button')));
    await tester.tap(find.byKey(const ValueKey('zara-speak-button')));
    await tester.pump();
    expect(tts.spanish, isTrue);
    expect(tts.spoken, isNotEmpty);
  });

  testWidgets('unavailable phone voice is honest, text stays', (tester) async {
    final tts = FakeTts(available: false);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ZaraSpeakButton(
            text: 'Answer text',
            spanish: false,
            service: tts,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('zara-speak-button')));
    await tester.pump();
    expect(find.textContaining('Phone voice is not available'), findsOneWidget);
  });

  test('bubble strings EN/ES parity incl voice hint', () {
    expect(ZaraBubbleStrings.en.all.length, ZaraBubbleStrings.es.all.length);
    for (var i = 0; i < ZaraBubbleStrings.en.all.length; i++) {
      expect(ZaraBubbleStrings.en.all[i], isNotEmpty);
      expect(ZaraBubbleStrings.es.all[i], isNotEmpty);
      expect(ZaraBubbleStrings.es.all[i], isNot(ZaraBubbleStrings.en.all[i]));
    }
  });
}
