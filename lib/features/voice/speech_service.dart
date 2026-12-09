/// Voice dictation for text fields, behind a small injectable
/// abstraction so widget tests can fake it and the rest of the app
/// never touches the plugin directly.
///
/// The app itself never records or stores audio: recognition is done
/// by the platform speech service through the speech_to_text plugin,
/// preferring on-device recognition where the device supports it. All
/// this layer moves around is the recognized text.
library;

import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart';

/// Recognized words so far, and whether this result is final.
typedef SpeechResultCallback = void Function(String words, bool isFinal);

/// Fired once when a dictation session ends for any reason: the user
/// stopped it, the recognizer timed out on a pause, or it errored.
typedef SpeechSessionEndCallback = void Function();

/// The speech input contract the voice text field depends on.
abstract class SpeechInputService {
  /// True while a dictation session is running.
  bool get isListening;

  /// Prepares recognition. Returns false when speech recognition is
  /// unavailable on this device or microphone permission was denied.
  /// Safe to call repeatedly; only the first call does work.
  Future<bool> initialize();

  /// Starts a dictation session. Partial results stream to [onResult]
  /// as (words so far, isFinal). [onSessionEnd] fires exactly once
  /// when the session ends. Returns false when the session could not
  /// be started (recognition unavailable); the caller should then
  /// leave the field as a normal keyboard field.
  Future<bool> start({
    required SpeechResultCallback onResult,
    required SpeechSessionEndCallback onSessionEnd,
  });

  /// Stops the active session, keeping the words recognized so far.
  Future<void> stop();

  /// Sets the recognition locale (e.g. 'es_ES') so dictation follows
  /// the app's language. Called by the app shell when the language
  /// changes; the next session uses it.
  void setLocaleId(String? localeId);

  /// Whether any recognition locale for [languageCode] (e.g. 'es')
  /// is available on this device. The Quick Note sheet uses this to
  /// show its Spanish recognizer card when Spanish is the app
  /// language but no Spanish recognizer is loaded. The plugin's
  /// list reflects the on-device recognizer only, which is the
  /// point: online recognition may still work without the pack, and
  /// the card says so (voice-to-text *may* not work).
  Future<bool> hasLocaleFor(String languageCode);
}

/// The shared plugin-backed service. One instance serves every voice
/// field in the app: the plugin supports a single recognizer, and
/// fields must not compete for it, so starting a session in one field
/// ends any session another field had open.
final SpeechInputService sharedSpeechService = PluginSpeechInputService();

/// speech_to_text backed [SpeechInputService].
class PluginSpeechInputService implements SpeechInputService {
  PluginSpeechInputService([SpeechToText? plugin])
    : _plugin = plugin ?? SpeechToText();

  final SpeechToText _plugin;

  bool _ready = false;
  bool _listening = false;
  SpeechResultCallback? _onResult;
  SpeechSessionEndCallback? _onSessionEnd;

  /// Per-session retry state: the first attempt prefers on-device
  /// recognition; if that errors before producing any words, the
  /// session is retried once with the platform default (which may use
  /// a network recognizer) instead of failing outright.
  bool _sessionGotWords = false;
  bool _sessionRetriedOnline = false;

  /// Grace timer after the recognizer reports done: on Android
  /// the final result for a short utterance ("diarrhea") can
  /// arrive AFTER the done status, and ending the session at
  /// once cleared the callback that would have received it —
  /// the user saw no text at all (owner report, 2026-12-09).
  /// The session now stays open briefly so the final words land.
  Timer? _endGrace;

  /// Recognition locale from the app language; null uses the
  /// device's default locale.
  String? _localeId;

  @override
  void setLocaleId(String? localeId) => _localeId = localeId;

  @override
  Future<bool> hasLocaleFor(String languageCode) async {
    final code = languageCode.toLowerCase();
    try {
      final locales = await _plugin.locales();
      return locales.any((locale) {
        final id = locale.localeId.toLowerCase();
        return id == code || id.startsWith('${code}_');
      });
    } catch (_) {
      // No plugin, no permission, or the platform channel is
      // missing: treat as no recognizer for this language, so the
      // caller can say so instead of failing.
      return false;
    }
  }

  @override
  bool get isListening => _listening;

  @override
  Future<bool> initialize() async {
    if (_ready) return true;
    try {
      _ready = await _plugin.initialize(
        onStatus: _handleStatus,
        onError: _handleError,
      );
    } catch (_) {
      _ready = false;
    }
    return _ready;
  }

  @override
  Future<bool> start({
    required SpeechResultCallback onResult,
    required SpeechSessionEndCallback onSessionEnd,
  }) async {
    if (!await initialize()) return false;
    if (_listening) {
      try {
        await _plugin.stop();
      } catch (_) {
        // Ending the previous session matters more than a clean stop.
      }
      await _endSession(notify: true);
    }
    _endGrace?.cancel();
    _endGrace = null;
    _onResult = onResult;
    _onSessionEnd = onSessionEnd;
    _sessionGotWords = false;
    _sessionRetriedOnline = false;
    return _listen(onDevice: true);
  }

  Future<bool> _listen({required bool onDevice}) async {
    try {
      await _plugin.listen(
        onResult: (result) {
          if (result.recognizedWords.isNotEmpty) _sessionGotWords = true;
          _onResult?.call(result.recognizedWords, result.finalResult);
          if (result.finalResult) {
            // The words are in; no need to wait out the grace.
            _endGrace?.cancel();
            _endGrace = null;
            if (!_listening) _endSession(notify: true);
          }
        },
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          onDevice: onDevice,
          localeId: _localeId,
          partialResults: true,
          cancelOnError: false,
          listenFor: const Duration(minutes: 1),
          pauseFor: const Duration(seconds: 3),
        ),
      );
      _listening = true;
      return true;
    } catch (_) {
      await _endSession(notify: true);
      return false;
    }
  }

  @override
  Future<void> stop() async {
    if (!_listening) return;
    try {
      await _plugin.stop();
    } catch (_) {
      // A failed stop still ends the session from the user's view.
    }
    await _endSession(notify: true);
  }

  void _handleStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      _listening = false;
      // Hold the callbacks a moment: the final result may still
      // be in flight behind this status (see _endGrace).
      _endGrace?.cancel();
      _endGrace = Timer(const Duration(milliseconds: 900), () {
        _endGrace = null;
        _endSession(notify: true);
      });
    }
  }

  void _handleError(Object error) {
    // On-device recognition is not available on every device. If the
    // on-device attempt fails before any words arrive, retry once
    // with the platform default rather than failing the session.
    if (!_sessionGotWords && !_sessionRetriedOnline && _listening) {
      _sessionRetriedOnline = true;
      // Stop the failed session first: calling listen again on a
      // recognizer that has not stopped fails silently on
      // Android, which read as "voice heard nothing".
      () async {
        try {
          await _plugin.stop();
        } catch (_) {}
        await _listen(onDevice: false);
      }().ignore();
      return;
    }
    _endSession(notify: true);
  }

  Future<void> _endSession({required bool notify}) async {
    if (!_listening && _onSessionEnd == null) return;
    _endGrace?.cancel();
    _endGrace = null;
    _listening = false;
    final end = _onSessionEnd;
    _onResult = null;
    _onSessionEnd = null;
    if (notify) end?.call();
  }
}
