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

/// Accumulates recognized words across partial results and
/// recognizer restarts without ever dropping a word.
///
/// Recognizers do not all report partials the same way: some send
/// the cumulative hypothesis ("pain" -> "pain in" -> "pain in
/// knee"), some send only the newest word ("pain" -> "in" ->
/// "knee"), and a restarted recognizer may repeat the last word of
/// the previous segment. Overwriting the segment with each partial
/// (the pre-v39 behaviour) logged only the last word on the second
/// kind of recognizer (owner report, 2026-12-17). This accumulator
/// merges instead: extensions replace, duplicates and shrinking
/// hypotheses keep the longer text, overlaps dedupe, and anything
/// else appends. The transcript only ever grows.
class SpeechTranscriptAccumulator {
  List<String> _committed = const [];
  List<String> _segment = const [];

  /// The full transcript so far: banked segments plus the current
  /// segment.
  String get text => [..._committed, ..._segment].join(' ');

  /// Merges one recognizer result and returns the cumulative
  /// transcript. A final result banks its segment so the next
  /// recognizer restart appends after it.
  String add(String words, {bool isFinal = false}) {
    final incoming = _words(words);
    if (incoming.isEmpty) {
      if (isFinal) bankSegment();
      return text;
    }
    final full = [..._committed, ..._segment];
    if (_same(incoming, full) ||
        _isPrefix(incoming, full) ||
        _isSuffix(incoming, full)) {
      // Duplicate, shrinking, or already-banked hypothesis: keep
      // the longer text already held.
    } else if (_isPrefix(full, incoming)) {
      _segment = incoming.sublist(_committed.length);
    } else if (_committed.isNotEmpty && _isPrefix(_committed, incoming)) {
      _mergeSegment(incoming.sublist(_committed.length));
    } else {
      _mergeSegment(incoming);
    }
    if (isFinal) bankSegment();
    return text;
  }

  /// Banks the current segment (recognizer restart or session end)
  /// so its words survive even without a final result.
  String bankSegment() {
    if (_segment.isNotEmpty) {
      _committed = [..._committed, ..._segment];
      _segment = const [];
    }
    return text;
  }

  void reset() {
    _committed = const [];
    _segment = const [];
  }

  void _mergeSegment(List<String> incoming) {
    if (incoming.isEmpty) return;
    if (_segment.isEmpty) {
      final overlap = _overlap(_committed, incoming);
      _segment = incoming.sublist(overlap);
      return;
    }
    if (_same(incoming, _segment) ||
        _isPrefix(incoming, _segment) ||
        _isSuffix(incoming, _segment)) {
      return;
    }
    if (_isPrefix(_segment, incoming)) {
      _segment = incoming;
      return;
    }
    final common = _commonPrefix(_segment, incoming);
    if (common > 0 &&
        common >= _segment.length - 1 &&
        incoming.length >= _segment.length - 1) {
      // Hypothesis correction ("pain in nee" -> "pain in knee"):
      // same sentence, tail revised.
      _segment = incoming;
      return;
    }
    final overlap = _overlap(_segment, incoming);
    _segment = [..._segment, ...incoming.sublist(overlap)];
  }

  static List<String> _words(String text) =>
      text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  static String _norm(String word) =>
      word.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\u00e0-\u00ff]'), '');

  static bool _same(List<String> a, List<String> b) =>
      a.length == b.length && _isPrefix(a, b);

  static bool _isPrefix(List<String> prefix, List<String> words) {
    if (prefix.length > words.length) return false;
    for (var i = 0; i < prefix.length; i++) {
      if (_norm(prefix[i]) != _norm(words[i])) return false;
    }
    return true;
  }

  static bool _isSuffix(List<String> suffix, List<String> words) {
    if (suffix.isEmpty || suffix.length > words.length) return false;
    final offset = words.length - suffix.length;
    for (var i = 0; i < suffix.length; i++) {
      if (_norm(suffix[i]) != _norm(words[offset + i])) return false;
    }
    return true;
  }

  static int _commonPrefix(List<String> a, List<String> b) {
    var i = 0;
    while (i < a.length && i < b.length && _norm(a[i]) == _norm(b[i])) {
      i++;
    }
    return i;
  }

  /// Largest k < incoming.length where the last k words of [held]
  /// equal the first k words of [incoming] (restart overlap).
  static int _overlap(List<String> held, List<String> incoming) {
    final maxK = held.length < incoming.length - 1
        ? held.length
        : incoming.length - 1;
    for (var k = maxK; k > 0; k--) {
      var matches = true;
      for (var i = 0; i < k; i++) {
        if (_norm(held[held.length - k + i]) != _norm(incoming[i])) {
          matches = false;
          break;
        }
      }
      if (matches) return k;
    }
    return 0;
  }
}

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
  /// With [continuous] (owner direction, 2026-12-09) the session
  /// keeps listening across pauses — the recognizer is restarted
  /// behind the scenes and [onResult] delivers the cumulative
  /// text — until [stop] is pressed. Without it, one utterance
  /// ends the session as before.
  Future<bool> start({
    required SpeechResultCallback onResult,
    required SpeechSessionEndCallback onSessionEnd,
    bool continuous = false,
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

  /// Grace timer after the recognizer reports done: on Android
  /// the final result for a short utterance ("diarrhea") can
  /// arrive AFTER the done status, and ending the session at
  /// once cleared the callback that would have received it —
  /// the user saw no text at all (owner report, 2026-12-09).
  /// The session now stays open briefly so the final words land.
  Timer? _endGrace;
  Timer? _maxSession;

  /// Continuous dictation state (owner direction, 2026-12-09):
  /// keep listening until stop is pressed. Finalized segments
  /// accumulate in [_committedText]; each recognizer restart
  /// begins a fresh segment appended after it.
  bool _continuous = false;
  bool _userStopped = false;
  bool _onDeviceUsed = true;

  /// Every recognized word of the session, merged across partials
  /// and restarts so nothing is overwritten (owner report,
  /// 2026-12-17: only the last word was logged).
  final SpeechTranscriptAccumulator _transcript = SpeechTranscriptAccumulator();
  int _wordlessFailures = 0;

  /// True while a continuous restart is in flight, so the done
  /// status / error from stopping the old recognizer cannot queue
  /// a second restart that chops the new segment.
  bool _restarting = false;

  /// Completed when the final result lands after [stop], so stop
  /// waits for the full transcript instead of clearing the
  /// callback before it arrives.
  Completer<void>? _stopWaiter;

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
    bool continuous = false,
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
    _continuous = continuous;
    _userStopped = false;
    _transcript.reset();
    _wordlessFailures = 0;
    _restarting = false;
    _stopWaiter = null;
    _maxSession?.cancel();
    _maxSession = Timer(const Duration(minutes: 5), () {
      stop().ignore();
    });
    return _listen(onDevice: true);
  }

  Future<bool> _listen({required bool onDevice}) async {
    _onDeviceUsed = onDevice;
    try {
      _listening = true;
      await _plugin.listen(
        onResult: (result) {
          if (result.recognizedWords.isNotEmpty) {
            _sessionGotWords = true;
            _wordlessFailures = 0;
          }
          final cumulative = _transcript.add(
            result.recognizedWords,
            isFinal: result.finalResult,
          );
          _onResult?.call(cumulative, result.finalResult);
          if (result.finalResult) {
            final waiter = _stopWaiter;
            if (waiter != null && !waiter.isCompleted) waiter.complete();
            if (!_continuous || _userStopped) {
              // The words are in; no need to wait out the grace.
              _endGrace?.cancel();
              _endGrace = null;
              if (!_listening && _stopWaiter == null) {
                _endSession(notify: true);
              }
            }
            // Continuous: the segment is banked by the accumulator;
            // the done status that follows restarts the recognizer.
          }
        },
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          onDevice: onDevice,
          localeId: _localeId,
          partialResults: true,
          cancelOnError: false,
          // Continuous sessions run long and tolerate pauses;
          // the restart loop covers recognizers that still end
          // on their own schedule.
          listenFor: _continuous
              ? const Duration(minutes: 10)
              : const Duration(minutes: 1),
          pauseFor: _continuous
              ? const Duration(seconds: 10)
              : const Duration(seconds: 3),
        ),
      );
      return true;
    } catch (_) {
      _listening = false;
      await _endSession(notify: true);
      return false;
    }
  }

  /// Restart the recognizer for the next segment of a continuous
  /// session. Gives up after repeated wordless failures so a
  /// broken recognizer cannot loop forever draining battery.
  Future<void> _restartContinuous() async {
    if (_restarting) return;
    _restarting = true;
    try {
      // Bank any unfinalized words before restarting so nothing
      // recognized is dropped between segments.
      final banked = _transcript.bankSegment();
      if (banked.isNotEmpty) _onResult?.call(banked, false);
      if (!_continuous || _userStopped) {
        await _endSession(notify: true);
        return;
      }
      if (!_sessionGotWords) {
        _wordlessFailures++;
        if (_wordlessFailures > 8) {
          await _endSession(notify: true);
          return;
        }
      }
      try {
        await _plugin.stop();
      } catch (_) {}
      if (_userStopped) {
        await _endSession(notify: true);
        return;
      }
      await _listen(onDevice: _onDeviceUsed);
    } finally {
      _restarting = false;
    }
  }

  @override
  Future<void> stop() async {
    _maxSession?.cancel();
    _maxSession = null;
    _userStopped = true;
    if (!_listening && _onSessionEnd == null) return;
    // Pressing Stop makes the recognizer deliver its final result;
    // wait for it (bounded) instead of clearing the callback first,
    // which left only the last partial word in the field.
    final waiter = Completer<void>();
    _stopWaiter = waiter;
    try {
      await _plugin.stop();
    } catch (_) {
      // A failed stop still ends the session from the user's view.
    }
    await waiter.future.timeout(
      const Duration(milliseconds: 1600),
      onTimeout: () {},
    );
    _stopWaiter = null;
    await _endSession(notify: true);
  }

  void _handleStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      _listening = false;
      if (_restarting) return;
      // Hold the callbacks a moment: the final result may still
      // be in flight behind this status (see _endGrace).
      _endGrace?.cancel();
      _endGrace = Timer(const Duration(milliseconds: 900), () {
        _endGrace = null;
        if (_continuous && !_userStopped) {
          _restartContinuous().ignore();
        } else {
          final waiter = _stopWaiter;
          if (waiter != null && !waiter.isCompleted) waiter.complete();
          _endSession(notify: true);
        }
      });
    }
  }

  void _handleError(Object error) {
    if (_restarting) return;
    // Foxysteve H7: never silently fall back to a network recognizer.
    // On-device failure ends the session; typing remains available.
    if (!_sessionGotWords && _listening) {
      _listening = false;
      _endSession(notify: true).ignore();
      return;
    }
    if (_continuous && !_userStopped) {
      _restartContinuous().ignore();
      return;
    }
    _endSession(notify: true);
  }

  Future<void> _endSession({required bool notify}) async {
    if (!_listening && _onSessionEnd == null) return;
    _endGrace?.cancel();
    _endGrace = null;
    _maxSession?.cancel();
    _maxSession = null;
    _listening = false;
    _continuous = false;
    // Flush the full transcript before clearing callbacks so the
    // field always ends holding every recognized word.
    final result = _onResult;
    final transcript = _transcript.bankSegment();
    if (transcript.isNotEmpty) result?.call(transcript, true);
    final end = _onSessionEnd;
    _onResult = null;
    _onSessionEnd = null;
    final waiter = _stopWaiter;
    if (waiter != null && !waiter.isCompleted) waiter.complete();
    if (notify) end?.call();
  }
}
