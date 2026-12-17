import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:zebra_guardian/features/voice/speech_service.dart';

/// Fake plugin: captures listeners, lets tests gate stop() to
/// reproduce Grok M3/M4 races deterministically.
class FakePlugin extends SpeechToText {
  FakePlugin() : super.withMethodChannel();

  SpeechStatusListener? capturedStatus;
  SpeechErrorListener? capturedError;
  SpeechResultListener? resultListener;
  int listenCalls = 0;
  int stopCalls = 0;
  bool micLive = false;

  /// When set, stop() waits on this completer (restart in flight).
  Completer<void>? stopGate;

  @override
  Future<bool> initialize({
    SpeechErrorListener? onError,
    SpeechStatusListener? onStatus,
    debugLogging = false,
    Duration finalTimeout = SpeechToText.defaultFinalTimeout,
    List<SpeechConfigOption>? options,
  }) async {
    capturedError = onError;
    capturedStatus = onStatus;
    return true;
  }

  @override
  Future<void> listen({
    SpeechResultListener? onResult,
    Duration? listenFor,
    Duration? pauseFor,
    String? localeId,
    SpeechSoundLevelChange? onSoundLevelChange,
    @Deprecated('Use SpeechListenOptions.cancelOnError instead')
    cancelOnError = false,
    @Deprecated('Use SpeechListenOptions.partialResults instead')
    partialResults = true,
    @Deprecated('Use SpeechListenOptions.onDevice instead') onDevice = false,
    @Deprecated('Use SpeechListenOptions.listenMode instead')
    ListenMode listenMode = ListenMode.confirmation,
    @Deprecated('Use SpeechListenOptions.sampleRate instead') sampleRate = 0,
    SpeechListenOptions? listenOptions,
  }) async {
    listenCalls++;
    micLive = true;
    resultListener = onResult;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    final gate = stopGate;
    if (gate != null) await gate.future;
    micLive = false;
  }

  void emit(String words, {bool isFinal = false}) {
    resultListener?.call(
      SpeechRecognitionResult.init([
        SpeechRecognitionWords(words, null, 1),
      ], isFinal ? ResultType.finalResult : ResultType.partial),
    );
  }

  void status(String value) => capturedStatus?.call(value);
}

void main() {
  group('PluginSpeechInputService races (Grok M3/M4)', () {
    test('M4 starting field B ends field A sitting in done-grace', () async {
      final plugin = FakePlugin();
      final service = PluginSpeechInputService(plugin);
      var aEnded = 0;
      SpeechSessionEndReason? aReason;
      await service.start(
        onResult: (_, _) {},
        onSessionEnd: () => aEnded++,
        onSessionEndReason: (r) => aReason = r,
        continuous: true,
      );
      plugin.emit('pain');
      // Recognizer done: service enters 900ms grace, not listening.
      plugin.status('done');
      expect(service.isListening, isFalse);
      // Field B starts during grace: A must hear session end.
      await service.start(
        onResult: (_, _) {},
        onSessionEnd: () {},
        continuous: true,
      );
      expect(aEnded, 1);
      expect(aReason, SpeechSessionEndReason.replaced);
      await service.stop();
    });

    test('M3 stop during restart never re-opens the mic', () async {
      final plugin = FakePlugin();
      final service = PluginSpeechInputService(plugin);
      var ended = 0;
      await service.start(
        onResult: (_, _) {},
        onSessionEnd: () => ended++,
        continuous: true,
      );
      plugin.emit('pain in knee');
      // Restart begins; its plugin.stop() hangs on the gate.
      plugin.stopGate = Completer<void>();
      plugin.status('done');
      // Let grace timer fire and restart reach the gated stop.
      await Future<void>.delayed(const Duration(milliseconds: 1000));
      final listensBeforeStop = plugin.listenCalls;
      // User presses Stop while restart is in flight.
      final stopFuture = service.stop();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      plugin.stopGate!.complete();
      plugin.stopGate = null;
      await stopFuture.timeout(const Duration(seconds: 5));
      // Give any rogue restart a chance to listen.
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(plugin.listenCalls, listensBeforeStop);
      expect(plugin.micLive, isFalse);
      expect(service.isListening, isFalse);
      expect(ended, 1);
    });

    test('stop delivers final words and userStopped reason', () async {
      final plugin = FakePlugin();
      final service = PluginSpeechInputService(plugin);
      final results = <String>[];
      SpeechSessionEndReason? reason;
      await service.start(
        onResult: (words, _) => results.add(words),
        onSessionEnd: () {},
        onSessionEndReason: (r) => reason = r,
        continuous: true,
      );
      plugin.emit('take two');
      final stopFuture = service.stop();
      plugin.emit('take 2 pills', isFinal: true);
      await stopFuture;
      expect(results.last, 'take 2 pills');
      expect(reason, SpeechSessionEndReason.userStopped);
    });
  });
}
