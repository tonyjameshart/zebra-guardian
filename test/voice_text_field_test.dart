import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/voice/speech_service.dart';
import 'package:zebra_guardian/features/voice/voice_text_field.dart';
import 'package:zebra_guardian/theme.dart';

/// In-memory [SpeechInputService]: no plugin, no platform channels.
/// Tests drive recognition by calling [emit].
class FakeSpeechService implements SpeechInputService {
  bool available = true;
  bool _listening = false;
  SpeechResultCallback? _onResult;
  SpeechSessionEndCallback? _onSessionEnd;
  SpeechSessionEndReasonCallback? _onSessionEndReason;
  int startCalls = 0;
  int stopCalls = 0;

  @override
  bool get isListening => _listening;

  @override
  Future<bool> initialize() async => available;

  @override
  Future<bool> start({
    required SpeechResultCallback onResult,
    required SpeechSessionEndCallback onSessionEnd,
    SpeechSessionEndReasonCallback? onSessionEndReason,
    bool continuous = false,
  }) async {
    if (!available) return false;
    startCalls++;
    // Shared service contract: starting a new session ends the
    // previous one (Grok M4), even in the done-grace window.
    final previousEnd = _onSessionEnd;
    final previousReason = _onSessionEndReason;
    _onResult = onResult;
    _onSessionEnd = onSessionEnd;
    _onSessionEndReason = onSessionEndReason;
    if (previousEnd != null) {
      previousReason?.call(SpeechSessionEndReason.replaced);
      previousEnd();
    }
    _listening = true;
    return true;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    _listening = false;
    _onSessionEnd?.call();
  }

  String? localeId;

  @override
  void setLocaleId(String? value) => localeId = value;

  /// Locales the fake pretends the device has, by language code.
  Set<String> availableLocaleCodes = {'en'};

  @override
  Future<bool> hasLocaleFor(String languageCode) async =>
      availableLocaleCodes.contains(languageCode.toLowerCase());

  void emit(String words, {bool isFinal = false}) =>
      _onResult?.call(words, isFinal);

  void endSession() {
    _listening = false;
    _onSessionEnd?.call();
  }

  void endWithReason(SpeechSessionEndReason reason) {
    _listening = false;
    _onSessionEndReason?.call(reason);
    _onSessionEnd?.call();
  }
}

void main() {
  Future<void> pumpField(
    WidgetTester tester, {
    required TextEditingController controller,
    required FakeSpeechService service,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: Scaffold(
          body: VoiceTextField(
            controller: controller,
            labelText: 'Test field',
            service: service,
          ),
        ),
      ),
    );
  }

  testWidgets('mic tap starts dictation and partial results fill the field', (
    tester,
  ) async {
    final controller = TextEditingController();
    final service = FakeSpeechService();
    await pumpField(tester, controller: controller, service: service);

    await tester.tap(find.byIcon(Icons.mic_none_outlined));
    await tester.pump();
    expect(service.startCalls, 1);
    expect(find.byIcon(Icons.stop_circle), findsOneWidget);

    service.emit('rice flour');
    await tester.pump();
    expect(controller.text, 'rice flour');

    service.emit('rice flour and eggs', isFinal: true);
    await tester.pump();
    expect(controller.text, 'rice flour and eggs');

    service.endSession();
    await tester.pump();
    expect(find.byIcon(Icons.mic_none_outlined), findsOneWidget);
  });

  testWidgets('dictation appends after text already in the field', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'brown');
    final service = FakeSpeechService();
    await pumpField(tester, controller: controller, service: service);

    await tester.tap(find.byIcon(Icons.mic_none_outlined));
    await tester.pump();
    service.emit('rice flour');
    await tester.pump();
    expect(controller.text, 'brown rice flour');
  });

  testWidgets('tapping the mic while listening stops the session', (
    tester,
  ) async {
    final controller = TextEditingController();
    final service = FakeSpeechService();
    await pumpField(tester, controller: controller, service: service);

    await tester.tap(find.byIcon(Icons.mic_none_outlined));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('voice-stop-button')));
    await tester.pump();
    expect(service.stopCalls, 1);
    expect(find.byIcon(Icons.mic_none_outlined), findsOneWidget);
  });

  testWidgets('unavailable recognition leaves keyboard entry intact', (
    tester,
  ) async {
    final controller = TextEditingController();
    final service = FakeSpeechService()..available = false;
    await pumpField(tester, controller: controller, service: service);

    await tester.tap(find.byIcon(Icons.mic_none_outlined));
    await tester.pump();
    expect(service.startCalls, 0);
    expect(
      find.text(
        'Voice input is not available right now. Typing works as usual.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'typed instead');
    expect(controller.text, 'typed instead');
  });
  testWidgets('M4 switching fields clears first field Stop state', (
    tester,
  ) async {
    final a = TextEditingController();
    final b = TextEditingController();
    final service = FakeSpeechService();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: Scaffold(
          body: Column(
            children: [
              VoiceTextField(controller: a, labelText: 'A', service: service),
              VoiceTextField(controller: b, labelText: 'B', service: service),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.mic_none_outlined).first);
    await tester.pump();
    expect(find.byIcon(Icons.stop_circle), findsOneWidget);
    expect(find.byTooltip('Stop dictation'), findsOneWidget);
    // Start dictation in field B: A must not stay on Stop.
    await tester.tap(find.byIcon(Icons.mic_none_outlined).first);
    await tester.pump();
    expect(find.byIcon(Icons.stop_circle), findsOneWidget);
    expect(find.byTooltip('Stop dictation'), findsOneWidget);
    expect(find.byTooltip('Dictate'), findsOneWidget);
  });

  testWidgets('time limit ending is announced, not silent', (tester) async {
    final controller = TextEditingController();
    final service = FakeSpeechService();
    await pumpField(tester, controller: controller, service: service);
    await tester.tap(find.byIcon(Icons.mic_none_outlined));
    await tester.pump();
    service.endWithReason(SpeechSessionEndReason.timeLimit);
    await tester.pump();
    expect(
      find.text('Dictation stopped: 5-minute limit. Tap the mic to continue.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.mic_none_outlined), findsOneWidget);
  });
}
