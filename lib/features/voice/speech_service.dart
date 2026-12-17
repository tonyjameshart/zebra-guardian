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

/// Why a dictation session ended, so the UI can announce the
/// endings the user did not choose (time limit, long silence)
/// instead of the mic just going quiet.
enum SpeechSessionEndReason {
  userStopped,
  timeLimit,
  silenceTimeout,
  recognizerEnded,
  error,
  replaced,
}

typedef SpeechSessionEndReasonCallback =
    void Function(SpeechSessionEndReason reason);

/// How the current recognizer segment reports partials, learned
/// from the segment's own results (Grok review, 2026-12-17).
/// Guessing per result duplicated cumulative revisions
/// ("take two pills" -> "take 2 pills" became both) and dropped
/// legitimately repeated words on word-only recognizers
/// ("no no" -> "no"). Mode is per segment: a restart may switch.
enum _SegmentMode { unknown, cumulative, incremental }

/// Accumulates recognized words across partial results and
/// recognizer restarts without ever dropping a word.
///
/// Recognizers do not all report partials the same way: some send
/// the cumulative hypothesis ("pain" -> "pain in" -> "pain in
/// knee", revising earlier words as they go), some send only the
/// newest word ("pain" -> "in" -> "knee"), and a restarted
/// recognizer may repeat the last word of the previous segment.
/// Overwriting the segment with each partial (the pre-v39
/// behaviour) logged only the last word on the second kind of
/// recognizer (owner report, 2026-12-17).
///
/// The accumulator learns the segment's mode: prefix extensions
/// and same-sentence revisions mark it cumulative (the incoming
/// hypothesis replaces the segment, so a revised word never
/// duplicates); a result that cannot extend the segment marks it
/// incremental (each chunk appends verbatim, so repeated words
/// survive). Shrinking hypotheses never drop held words.
class SpeechTranscriptAccumulator {
  List<String> _committed = const [];
  List<String> _segment = const [];
  _SegmentMode _mode = _SegmentMode.unknown;
  List<String> _lastRaw = const [];

  /// Exact repeats of a lone segment word, held undecided
  /// (Grok v40 N1). One shape, two meanings: a cumulative
  /// recognizer re-sending its one-word hypothesis ("yes" x3
  /// partials + final "yes" is one yes) and a word-only
  /// recognizer reporting a real repetition ("no" -> "no" is
  /// "no no"). The next result disambiguates: a cumulative
  /// extension/revision discards the held repeats as re-sends,
  /// a distinct next word or banking (Stop/restart) flushes
  /// them as spoken words, and a final exact repeat keeps a
  /// single held repeat ("no no") but discards two or more
  /// (re-sent hypothesis). A lone partial + final ("diarrhea"
  /// -> final "diarrhea") dedupes outright. The one shape that
  /// stays ambiguous — two cumulative partials + final vs a
  /// spoken double word + final chunk — resolves toward
  /// never losing a word.
  int _pendingRepeats = 0;

  /// The full transcript so far: banked segments plus the current
  /// segment, including held repeats (shown, never hidden).
  String get text => [
    ..._committed,
    ..._segment,
    if (_pendingRepeats > 0 && _segment.isNotEmpty)
      ...List.filled(_pendingRepeats, _segment.last),
  ].join(' ');

  /// Held repeats were spoken words: commit them to the segment.
  void _flushPendingRepeats() {
    if (_pendingRepeats > 0 && _segment.isNotEmpty) {
      _segment = [..._segment, ...List.filled(_pendingRepeats, _segment.last)];
      _mode = _SegmentMode.incremental;
    }
    _pendingRepeats = 0;
  }

  /// Merges one recognizer result and returns the cumulative
  /// transcript. A final result banks its segment so the next
  /// recognizer restart appends after it.
  String add(String words, {bool isFinal = false}) {
    final incoming = _words(words);
    if (incoming.isEmpty) {
      if (isFinal) bankSegment();
      return text;
    }
    if (_segment.isEmpty) {
      // First result of a segment: a restarted recognizer may
      // repeat the tail of the banked text. Dedupe a multi-word
      // overlap; a lone repeated word is kept (it may be a real
      // repetition, and keeping a word beats losing one).
      final overlap = incoming.length > 1 ? _overlap(_committed, incoming) : 0;
      _segment = incoming.sublist(overlap);
      _lastRaw = incoming;
      if (isFinal) bankSegment();
      return text;
    }
    if (_isPrefix(_segment, incoming)) {
      if (_same(_segment, incoming)) {
        // Exact repeat of the whole segment (diacritics folded,
        // so "si" -> "sí" lands here too). A spelling-only
        // change is a revision: take the newer spelling, never
        // append ("si sí", Grok v40 low). A final repeat is the
        // recognizer restating its hypothesis, not a new word:
        // dedupe it, discarding 2+ held repeats as re-sends
        // while keeping one as a spoken double ("no no").
        // A partial repeat of a lone word is held undecided
        // (see _pendingRepeats); multi-word exact repeats and
        // repeats in a known-cumulative segment dedupe.
        if (_spellingDiffers(_segment, incoming)) {
          _pendingRepeats = 0;
          _mode = _SegmentMode.cumulative;
          _segment = incoming;
        } else if (isFinal) {
          if (_pendingRepeats >= 2) _pendingRepeats = 0;
        } else if (_mode == _SegmentMode.incremental && incoming.length == 1) {
          _segment = [..._segment, ...incoming];
        } else if (_mode != _SegmentMode.cumulative && incoming.length == 1) {
          _pendingRepeats++;
        }
      } else {
        // Cumulative extension: held repeats were re-sends.
        _pendingRepeats = 0;
        _mode = _SegmentMode.cumulative;
        _segment = incoming;
      }
    } else if (_segment.length == 1 &&
        incoming.length == 1 &&
        _isCharGrowth(_segment.single, incoming.single)) {
      // Character-growth cumulative partial: replace, don't
      // append. Restricted (Grok v40 N2) so a word-only stream
      // "no" -> "nothing" -> "helps" keeps every word: growth
      // only counts for spaceless scripts (CJK/kana/hangul/
      // Thai, one growing token) or a fragment growing by at
      // most two letters ("pai" -> "pain"); a short complete
      // word growing into a longer different word appends.
      _pendingRepeats = 0;
      _mode = _SegmentMode.cumulative;
      _segment = incoming;
    } else if (_mode == _SegmentMode.incremental) {
      // Word/chunk stream: append verbatim so repeats survive.
      // Only an exact re-send of a multi-word chunk dedupes.
      _flushPendingRepeats();
      if (!(incoming.length > 1 && _same(incoming, _lastRaw))) {
        _segment = [..._segment, ...incoming];
      }
    } else if (_isPrefix(incoming, _segment) || _isSuffix(incoming, _segment)) {
      // Shrinking or already-held hypothesis: keep longer text.
      if (incoming.length > 1) {
        _pendingRepeats = 0;
        _mode = _SegmentMode.cumulative;
      }
    } else if (_mode == _SegmentMode.cumulative && incoming.length > 1) {
      // Established cumulative segment: incoming is the full
      // revised hypothesis, even if the first word changed.
      _pendingRepeats = 0;
      _segment = incoming;
    } else if (_isRevision(_segment, incoming)) {
      // Same sentence, a word revised ("take two pills" ->
      // "take 2 pills", "pain in nee" -> "pain in knee",
      // cold "my knee hurts" -> "my knees hurt a lot", Grok
      // v40 N4): cumulative hypothesis replaces, never
      // duplicates.
      _pendingRepeats = 0;
      _mode = _SegmentMode.cumulative;
      _segment = incoming;
    } else {
      // A distinct next word/chunk: held repeats were spoken.
      _flushPendingRepeats();
      final overlap = _overlap(_segment, incoming);
      if (overlap > 0 && incoming.length > overlap) {
        // Sliding window ("pain in" -> "in knee"): append only
        // the new tail.
        _segment = [..._segment, ...incoming.sublist(overlap)];
      } else {
        _mode = _SegmentMode.incremental;
        _segment = [..._segment, ...incoming];
      }
    }
    _lastRaw = incoming;
    if (isFinal) bankSegment();
    return text;
  }

  /// Banks the current segment (recognizer restart or session end)
  /// so its words survive even without a final result. The next
  /// segment relearns its mode from scratch.
  String bankSegment() {
    // Banking is Stop/restart: held repeats were spoken words
    // ("no no" with no final), so commit them before banking.
    _flushPendingRepeats();
    if (_segment.isNotEmpty) {
      _committed = [..._committed, ..._segment];
      _segment = const [];
    }
    _mode = _SegmentMode.unknown;
    _lastRaw = const [];
    return text;
  }

  void reset() {
    _committed = const [];
    _segment = const [];
    _mode = _SegmentMode.unknown;
    _lastRaw = const [];
    _pendingRepeats = 0;
  }

  /// True when [incoming] is the same sentence as [held] with a
  /// word revised: most held words still present (exactly or
  /// near-spelled, in order), or a shared first word with at
  /// least one more shared word in a longer hypothesis. The
  /// near-spelling match catches cold two-result revisions
  /// whose words all shift slightly ("my knee hurts" -> "my
  /// knees hurt a lot", Grok v40 N4), which used to append and
  /// double the sentence. A cold multi-word result sharing
  /// that much with the segment is a cumulative hypothesis,
  /// not a new chunk; word-only streams are already known
  /// incremental by then and never reach here.
  static bool _isRevision(List<String> held, List<String> incoming) {
    if (held.isEmpty || incoming.length < 2) return false;
    if (incoming.length < held.length - 1) return false;
    final firstMatches = _similar(held.first, incoming.first);
    if (!firstMatches) return false;
    // One held word revised into a phrase ("knee" -> "knees
    // hurt"), or a two-word segment with its second word
    // revised ("knee hurts" -> "knee aches").
    if (held.length == 1) return true;
    final matched = _matchedInOrder(held, incoming);
    if (matched >= held.length - 1 && matched >= 2) return true;
    if (_norm(held.first) != _norm(incoming.first)) return false;
    if (held.length == 2) return true;
    return matched >= 2 && incoming.length > held.length;
  }

  /// How many held words appear in [incoming] in order, exact
  /// or near-spelled (greedy scan; insertions in the revised
  /// hypothesis are skipped).
  static int _matchedInOrder(List<String> held, List<String> incoming) {
    var matched = 0;
    var at = 0;
    for (final word in held) {
      // Search without consuming on a miss: a replaced word
      // ("two" -> "2") must not eat the rest of the sentence
      // before "pills" can match.
      var found = -1;
      for (var i = at; i < incoming.length; i++) {
        if (_similar(word, incoming[i])) {
          found = i;
          break;
        }
      }
      if (found >= 0) {
        matched++;
        at = found + 1;
      }
    }
    return matched;
  }

  /// Same word, possibly re-spelled by a revising recognizer:
  /// folded-equal, one a prefix of the other ("knee"/"knees",
  /// "hurt"/"hurts"), or a small edit distance ("nee"/"knee",
  /// "their"/"there").
  static bool _similar(String a, String b) {
    final x = _norm(a);
    final y = _norm(b);
    if (x == y) return true;
    final shorter = x.length < y.length ? x : y;
    final longer = x.length < y.length ? y : x;
    if (shorter.length >= 3 && longer.startsWith(shorter)) return true;
    if (shorter.length < 3) return false;
    final allowed = shorter.length >= 5 ? 2 : 1;
    return _editDistance(x, y, allowed) <= allowed;
  }

  static int _editDistance(String a, String b, int cap) {
    if ((a.length - b.length).abs() > cap) return cap + 1;
    var previous = List.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final current = List.filled(b.length + 1, 0)..[0] = i;
      var rowMin = current[0];
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        var best = previous[j] + 1;
        if (current[j - 1] + 1 < best) best = current[j - 1] + 1;
        if (previous[j - 1] + cost < best) best = previous[j - 1] + cost;
        current[j] = best;
        if (best < rowMin) rowMin = best;
      }
      if (rowMin > cap) return cap + 1;
      previous = current;
    }
    return previous[b.length];
  }

  /// One growing token, not two different words: spaceless
  /// scripts grow by characters; Latin fragments grow by at
  /// most two letters from at least three ("pai" -> "pain").
  /// "no" -> "nothing" is two spoken words, not growth.
  static bool _isCharGrowth(String held, String incoming) {
    final x = _norm(held);
    final y = _norm(incoming);
    if (y.length <= x.length || !y.startsWith(x)) return false;
    if (_spacelessScript.hasMatch(held) ||
        _spacelessScript.hasMatch(incoming)) {
      return true;
    }
    return x.length >= 3 && y.length - x.length <= 2;
  }

  static final _spacelessScript = RegExp(
    r'[\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af\u0e00-\u0e7f]',
  );

  /// Folded-equal but spelled differently beyond case and
  /// punctuation ("si" vs "sí"): a revision, not a repeat.
  static bool _spellingDiffers(List<String> a, List<String> b) {
    for (var i = 0; i < a.length; i++) {
      if (_unfolded(a[i]) != _unfolded(b[i])) return true;
    }
    return false;
  }

  static List<String> _words(String text) =>
      text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  /// Comparison form: lowercase letters/numbers in any script,
  /// Latin diacritics folded ("sí" compares as "si", so an
  /// accent revision is not a second word). Words with no
  /// letters/numbers (emoji, symbols) compare as themselves,
  /// so distinct emoji never normalize to the same empty string.
  static String _norm(String word) {
    final stripped = _unfolded(word);
    if (stripped.isEmpty) return word.toLowerCase();
    return stripped.split('').map((c) => _diacriticFold[c] ?? c).join();
  }

  static String _unfolded(String word) => word.toLowerCase().replaceAll(
    RegExp(r'[^\p{L}\p{N}]', unicode: true),
    '',
  );

  static const _diacriticFold = {
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'â': 'a',
    'ã': 'a',
    'å': 'a',
    'ā': 'a',
    'é': 'e',
    'è': 'e',
    'ë': 'e',
    'ê': 'e',
    'ē': 'e',
    'í': 'i',
    'ì': 'i',
    'ï': 'i',
    'î': 'i',
    'ī': 'i',
    'ı': 'i',
    'ó': 'o',
    'ò': 'o',
    'ö': 'o',
    'ô': 'o',
    'õ': 'o',
    'ō': 'o',
    'ø': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'û': 'u',
    'ū': 'u',
    'ý': 'y',
    'ÿ': 'y',
    'ñ': 'n',
    'ç': 'c',
    'ß': 'ss',
    'æ': 'ae',
    'œ': 'oe',
    'đ': 'd',
    'ł': 'l',
    'ş': 's',
    'š': 's',
    'ğ': 'g',
    'ž': 'z',
    'ź': 'z',
    'ż': 'z',
    'č': 'c',
    'ć': 'c',
    'ň': 'n',
    'ř': 'r',
    'ť': 't',
    'ď': 'd',
    'ľ': 'l',
    'ő': 'o',
    'ű': 'u',
    'ą': 'a',
    'ę': 'e',
    'ș': 's',
    'ț': 't',
  };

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
    SpeechSessionEndReasonCallback? onSessionEndReason,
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
  /// point: recognition is on-device only (no network fallback),
  /// so without the pack voice-to-text may not work.
  Future<bool> hasLocaleFor(String languageCode);
}

/// The shared plugin-backed service. One instance serves every voice
/// field in the app: the plugin supports a single recognizer, and
/// fields must not compete for it, so starting a session in one field
/// ends any session another field had open.
final SpeechInputService sharedSpeechService = PluginSpeechInputService();

/// speech_to_text backed [SpeechInputService].
///
/// Recognition is on-device only: if on-device recognition fails
/// the session ends and typing remains available. There is no
/// silent fallback to a network recognizer (foxysteve H7).
class PluginSpeechInputService implements SpeechInputService {
  PluginSpeechInputService([
    SpeechToText? plugin,
    Duration? silenceLimitOverride,
  ]) : _plugin = plugin ?? SpeechToText(),
       _silenceLimit = silenceLimitOverride ?? silenceLimit;

  final SpeechToText _plugin;
  final Duration _silenceLimit;

  bool _ready = false;

  /// A session exists from [start] until its end callbacks fire,
  /// including the grace window after the recognizer reports done
  /// while a final result may still arrive. [_listening] is only
  /// the recognizer itself. Starting a new session must end the
  /// old one even in that grace window, or the old field never
  /// hears its session ended and stays showing "Stop dictation"
  /// (Grok M4, 2026-12-17).
  bool _sessionActive = false;
  bool _listening = false;
  SpeechResultCallback? _onResult;
  SpeechSessionEndCallback? _onSessionEnd;
  SpeechSessionEndReasonCallback? _onSessionEndReason;

  /// Session generation: results/status from a replaced session
  /// are ignored. Restart token: bumped by stop/start so a
  /// restart already in flight can never re-open the microphone
  /// after Stop (Grok M3, 2026-12-17).
  int _generation = 0;
  int _restartToken = 0;

  /// Bumped by every [start] call: a start superseded while it
  /// was still ending the previous session must not set up over
  /// the newer session.
  int _startToken = 0;

  /// The in-flight stop, by session generation, so concurrent
  /// stops share one and a stale stop (Grok v40 N3) can tell it
  /// no longer owns the plugin/session.
  Future<void>? _stopping;
  int _stoppingGeneration = -1;

  bool _sessionGotWords = false;
  DateTime? _sessionStartedAt;
  DateTime? _lastWordsAt;

  /// Grace timer after the recognizer reports done: on Android
  /// the final result for a short utterance ("diarrhea") can
  /// arrive AFTER the done status, and ending the session at
  /// once cleared the callback that would have received it —
  /// the user saw no text at all (owner report, 2026-12-09).
  /// The session now stays open briefly so the final words land.
  Timer? _endGrace;
  Timer? _maxSession;
  Timer? _silenceTimer;

  /// Continuous dictation state (owner direction, 2026-12-09):
  /// keep listening until stop is pressed. Finalized segments
  /// accumulate in [_transcript]; each recognizer restart begins
  /// a fresh segment appended after it.
  bool _continuous = false;
  bool _userStopped = false;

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

  /// Hard cap on one dictation session; announced to the user
  /// when it ends the session (never silent).
  static const maxSessionDuration = Duration(minutes: 5);

  /// A continuous session with no recognized words for this long
  /// ends instead of restarting an open mic forever. Shortened
  /// from 90s (Grok v40 low: restart-boundary checks stretched
  /// it to ~90-100s of open mic); a dedicated timer now ends it
  /// at the limit, announced via
  /// [SpeechSessionEndReason.silenceTimeout], and any recognized
  /// word re-arms it, so thinking pauses under the limit and
  /// the 5-minute cap are unaffected.
  static const silenceLimit = Duration(seconds: 45);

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

  /// True while the session is running, including the restart
  /// gap between recognizer segments (done-grace + restart) in
  /// a continuous session — the mic is coming back, so the UI
  /// must not read it as stopped (Grok v40 low).
  @override
  bool get isListening =>
      _listening ||
      (_sessionActive &&
          !_userStopped &&
          (_restarting || (_continuous && _endGrace != null)));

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
    SpeechSessionEndReasonCallback? onSessionEndReason,
    bool continuous = false,
  }) async {
    final startToken = ++_startToken;
    if (!await initialize()) return false;
    if (startToken != _startToken) return false;
    if (_sessionActive) {
      // End the previous session first — including one sitting in
      // the done-grace window — so its field clears its listening
      // state instead of sticking on "Stop dictation" (Grok M4).
      final replacedGeneration = _generation;
      _restartToken++;
      try {
        await _plugin.stop();
      } catch (_) {
        // Ending the previous session matters more than a clean stop.
      }
      if (startToken != _startToken) return false;
      await _endSession(
        notify: true,
        reason: SpeechSessionEndReason.replaced,
        generation: replacedGeneration,
      );
      // A newer start may have run during those awaits; only
      // the newest start sets up a session.
      if (startToken != _startToken) return false;
    }
    _generation++;
    _restartToken++;
    final generation = _generation;
    _endGrace?.cancel();
    _endGrace = null;
    _onResult = onResult;
    _onSessionEnd = onSessionEnd;
    _onSessionEndReason = onSessionEndReason;
    _sessionActive = true;
    _sessionGotWords = false;
    _sessionStartedAt = DateTime.now();
    _lastWordsAt = null;
    _continuous = continuous;
    _userStopped = false;
    _transcript.reset();
    _wordlessFailures = 0;
    _restarting = false;
    _stopWaiter = null;
    _maxSession?.cancel();
    _maxSession = Timer(maxSessionDuration, () {
      if (_isCurrent(generation)) {
        _stop(SpeechSessionEndReason.timeLimit).ignore();
      }
    });
    _armSilenceTimer(generation);
    return _listen(generation);
  }

  bool _isCurrent(int generation) =>
      generation == _generation && _sessionActive;

  /// Ends a continuous session after [silenceLimit] with no
  /// recognized words, announced as silenceTimeout. Re-armed by
  /// every result with words, so it measures silence, not
  /// session age, and fires on time instead of at the next
  /// recognizer restart boundary.
  void _armSilenceTimer(int generation) {
    _silenceTimer?.cancel();
    _silenceTimer = null;
    if (!_continuous) return;
    _silenceTimer = Timer(_silenceLimit, () {
      _silenceTimer = null;
      if (_isCurrent(generation) && _continuous && !_userStopped) {
        _stop(SpeechSessionEndReason.silenceTimeout).ignore();
      }
    });
  }

  Future<bool> _listen(int generation) async {
    if (!_isCurrent(generation) || _userStopped) return false;
    try {
      _listening = true;
      await _plugin.listen(
        onResult: (result) {
          if (!_isCurrent(generation)) return;
          if (result.recognizedWords.trim().isNotEmpty) {
            _sessionGotWords = true;
            _wordlessFailures = 0;
            _lastWordsAt = DateTime.now();
            _armSilenceTimer(generation);
          }
          final cumulative = _transcript.add(
            result.recognizedWords,
            isFinal: result.finalResult,
          );
          _onResult?.call(cumulative, result.finalResult);
          // The callback may have stopped/replaced the session.
          if (!_isCurrent(generation)) return;
          if (result.finalResult) {
            final waiter = _stopWaiter;
            if (waiter != null && !waiter.isCompleted) waiter.complete();
            if (!_continuous || _userStopped) {
              // The words are in; no need to wait out the grace.
              _endGrace?.cancel();
              _endGrace = null;
              if (!_listening && _stopWaiter == null) {
                _endSession(
                  notify: true,
                  reason: _userStopped
                      ? SpeechSessionEndReason.userStopped
                      : SpeechSessionEndReason.recognizerEnded,
                  generation: generation,
                );
              }
            }
            // Continuous: the segment is banked by the accumulator;
            // the done status that follows restarts the recognizer.
          }
        },
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          // On-device only; no silent network fallback (H7).
          onDevice: true,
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
      if (!_isCurrent(generation) || _userStopped) {
        // Stop landed while listen was starting: close the mic
        // we just opened instead of leaving it live behind a
        // stopped UI (Grok M3). If a newer session replaced
        // this one, it owns the plugin now — touching it would
        // kill the new field's mic (Grok v40 N3).
        if (generation == _generation) {
          _listening = false;
          try {
            await _plugin.stop();
          } catch (_) {}
        }
        return false;
      }
      return true;
    } catch (_) {
      if (generation == _generation) _listening = false;
      if (_isCurrent(generation)) {
        await _endSession(
          notify: true,
          reason: SpeechSessionEndReason.error,
          generation: generation,
        );
      }
      return false;
    }
  }

  /// Restart the recognizer for the next segment of a continuous
  /// session. Gives up after repeated wordless failures or a long
  /// silence so a broken/idle recognizer cannot loop an open mic
  /// forever draining battery.
  Future<void> _restartContinuous() async {
    if (_restarting) return;
    _restarting = true;
    // This restart supersedes the done-grace that may have
    // scheduled it (or an error may have beaten the grace):
    // a leftover grace timer must not restart again and chop
    // the new segment.
    _endGrace?.cancel();
    _endGrace = null;
    final generation = _generation;
    final token = _restartToken;
    bool stale() =>
        token != _restartToken ||
        !_isCurrent(generation) ||
        _userStopped ||
        !_continuous;
    try {
      // Bank any unfinalized words before restarting so nothing
      // recognized is dropped between segments.
      final banked = _transcript.bankSegment();
      if (banked.isNotEmpty && _isCurrent(generation)) {
        _onResult?.call(banked, false);
      }
      if (stale()) return;
      final lastWords = _lastWordsAt ?? _sessionStartedAt;
      if (lastWords != null &&
          DateTime.now().difference(lastWords) > _silenceLimit) {
        await _endSession(
          notify: true,
          reason: SpeechSessionEndReason.silenceTimeout,
          generation: generation,
        );
        return;
      }
      if (!_sessionGotWords) {
        _wordlessFailures++;
        if (_wordlessFailures > 8) {
          await _endSession(
            notify: true,
            reason: SpeechSessionEndReason.error,
            generation: generation,
          );
          return;
        }
      }
      try {
        await _plugin.stop();
      } catch (_) {}
      // Stop may have landed during that await: never re-open
      // the mic after it (Grok M3).
      if (stale()) return;
      await _listen(generation);
    } finally {
      // A replaced session's restart must not clear the new
      // session's restarting flag.
      if (generation == _generation) _restarting = false;
    }
  }

  @override
  Future<void> stop() => _stop(SpeechSessionEndReason.userStopped);

  Future<void> _stop(SpeechSessionEndReason reason) {
    if (!_sessionActive) return Future.value();
    final generation = _generation;
    final inFlight = _stopping;
    if (inFlight != null && _stoppingGeneration == generation) {
      return inFlight;
    }
    final future = _stopSession(generation, reason);
    _stopping = future;
    _stoppingGeneration = generation;
    future.whenComplete(() {
      if (identical(_stopping, future)) _stopping = null;
    }).ignore();
    return future;
  }

  Future<void> _stopSession(
    int generation,
    SpeechSessionEndReason reason,
  ) async {
    // Grok v40 N3: this stop can be in flight for up to ~1.6s
    // waiting for the final result. If the user switches field
    // meanwhile, start() replaces this session and opens the
    // mic for the next field; every step below re-checks the
    // generation so the stale stop never stops the plugin
    // under, or ends, the new session.
    bool stale() => generation != _generation;
    _maxSession?.cancel();
    _maxSession = null;
    _silenceTimer?.cancel();
    _silenceTimer = null;
    _userStopped = true;
    // Invalidate any restart in flight before touching the
    // plugin, so it cannot re-open the mic after this stop.
    _restartToken++;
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
    if (stale()) return;
    await waiter.future.timeout(
      const Duration(milliseconds: 1600),
      onTimeout: () {},
    );
    if (stale()) return;
    if (identical(_stopWaiter, waiter)) _stopWaiter = null;
    // Belt and braces: if a restart slipped a listen in before
    // the token check, close it now — but only while this
    // session still owns the plugin.
    try {
      await _plugin.stop();
    } catch (_) {}
    if (stale()) return;
    await _endSession(notify: true, reason: reason, generation: generation);
  }

  void _handleStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      _listening = false;
      if (_restarting || !_sessionActive) return;
      final generation = _generation;
      final token = _restartToken;
      // Hold the callbacks a moment: the final result may still
      // be in flight behind this status (see _endGrace).
      _endGrace?.cancel();
      _endGrace = Timer(const Duration(milliseconds: 900), () {
        _endGrace = null;
        if (!_isCurrent(generation)) return;
        // A token change with the same generation means Stop
        // landed during the grace: the final had its chance, so
        // release the stop waiter instead of making Stop wait
        // out its full timeout. A token change from a replacing
        // start also changes the generation, handled above.
        if (token != _restartToken && !_userStopped) return;
        if (_continuous && !_userStopped) {
          _restartContinuous().ignore();
        } else {
          final waiter = _stopWaiter;
          if (waiter != null && !waiter.isCompleted) waiter.complete();
          _endSession(
            notify: true,
            reason: _userStopped
                ? SpeechSessionEndReason.userStopped
                : SpeechSessionEndReason.recognizerEnded,
            generation: generation,
          );
        }
      });
    }
  }

  void _handleError(Object error) {
    if (_restarting || !_sessionActive || _userStopped) return;
    final generation = _generation;
    // On-device failure never falls back to a network recognizer
    // (foxysteve H7): with no words yet, the session ends and
    // typing remains available.
    if (!_sessionGotWords && _listening) {
      _listening = false;
      _endSession(
        notify: true,
        reason: SpeechSessionEndReason.error,
        generation: generation,
      ).ignore();
      return;
    }
    if (_continuous) {
      _restartContinuous().ignore();
      return;
    }
    _endSession(
      notify: true,
      reason: SpeechSessionEndReason.error,
      generation: generation,
    );
  }

  Future<void> _endSession({
    required bool notify,
    required SpeechSessionEndReason reason,
    int? generation,
  }) async {
    if (!_sessionActive) return;
    // A stale caller (stop/restart of a replaced session) must
    // never end the session that replaced it (Grok v40 N3).
    if (generation != null && generation != _generation) return;
    _sessionActive = false;
    _endGrace?.cancel();
    _endGrace = null;
    _maxSession?.cancel();
    _maxSession = null;
    _silenceTimer?.cancel();
    _silenceTimer = null;
    _listening = false;
    _continuous = false;
    // Flush the full transcript before clearing callbacks so the
    // field always ends holding every recognized word.
    final result = _onResult;
    final transcript = _transcript.bankSegment();
    if (transcript.isNotEmpty) result?.call(transcript, true);
    final end = _onSessionEnd;
    final endReason = _onSessionEndReason;
    _onResult = null;
    _onSessionEnd = null;
    _onSessionEndReason = null;
    final waiter = _stopWaiter;
    if (waiter != null && !waiter.isCompleted) waiter.complete();
    if (notify) {
      endReason?.call(reason);
      end?.call();
    }
  }
}
