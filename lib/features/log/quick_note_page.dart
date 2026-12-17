import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../companion/zara_bubble.dart';
import '../medications/medication_schedule.dart';
import '../packs/condition_pack.dart';
import '../voice/speech_service.dart';
import '../voice/tts_service.dart';
import '../voice/zara_voice_command.dart';
import 'conversational_capture_parser.dart';
import 'log_result_card.dart';
import 'log_shared.dart';

/// The parser's 10-point severity mapped onto the app's 1-5
/// severity scale: ceil(value / 2), clamped to 1-5. 7/10 becomes 4,
/// 9/10 becomes 5, 3/10 becomes 2. A severity above the parser's
/// own range (e.g. "99/10") clamps to 5 instead of breaking the
/// scale the rest of the app reads ("severity 3+", report bands).
int quickNoteSeverityToAppScale(int severity10) {
  final mapped = (severity10 + 1) ~/ 2;
  return mapped.clamp(1, 5);
}

/// The parser's medication action mapped onto the statuses the
/// store knows ('taken' / 'skipped', schema v6). 'took' and 'late'
/// both count as taken; 'skipped' and 'held' both count as skipped.
/// The verbatim note is saved into the entry's notes, so which word
/// the user actually said is never lost.
String quickNoteMedicationStatus(String action) {
  switch (action) {
    case 'skipped':
    case 'held':
      return 'skipped';
    default:
      return 'taken';
  }
}

/// Display label for a parsed medication action, in the app
/// language. 'took' and 'skipped' reuse the manual log page's
/// Taken / Skipped chips.
String quickNoteMedicationLabel(AppStrings strings, String action) {
  switch (action) {
    case 'took':
      return strings.takenChip;
    case 'late':
      return strings.quickNoteMedLate;
    case 'skipped':
      return strings.skippedChip;
    case 'held':
      return strings.quickNoteMedHeld;
    default:
      return action;
  }
}

/// One symptom chip on the confirm screen: the canonical name the
/// parser found, and the 1-5 severity that will be saved.
class _SymptomChipState {
  _SymptomChipState(this.name, this.severity);

  final String name;
  int severity;
}

/// Voice log (the page formerly called Quick Note): THE one
/// voice-capture entry for logging (owner amendment, 2026-12-04).
/// Type or dictate one plain sentence and the conversational-
/// capture parser pulls out whatever it holds — several symptoms
/// in one dictation, each with its severity where stated, a
/// medication action, a meal, or a feeling-well check-in. Before
/// anything is saved, the page shows what was understood as
/// confirm-before-save chips — the verbatim text stays in the
/// field above them, editable — and the user can remove a chip or
/// adjust it before saving. (Tony, 2026-11-21: wire up the
/// parser.)
///
/// Rules the page keeps:
/// - The verbatim text is always saved into each entry's notes, so
///   nothing the user said is lost.
/// - Severity is never invented: when the note states no severity
///   the chip starts at 3, the manual log page's default, and
///   tapping the chip cycles 1-5.
/// - A meal chip saves with the meal type the user picks (the parser
///   only knows Meal vs Snack); gluten-free / ate-out default to the
///   manual page's defaults.
/// - A medication action needs a name. The dictation is matched
///   against the user's own medication list: exactly one clear
///   match fills the name in (shown on the chip, still editable);
///   no match or several matches ask instead of guessing — the
///   dose-by-bottle rule. Without a name that chip is not saved.
/// - Feeling well is offered only when a well phrase parses and no
///   symptom did; it saves as the severity-0 Feeling well entry.
/// - A note the parser cannot log anything from is shown with its
///   review notice and the save-as-written offer, never silently
///   dropped.
class QuickNotePage extends StatefulWidget {
  const QuickNotePage({
    super.key,
    required this.repository,
    this.service,
    this.autoStartVoice = false,
  });

  final LogRepository repository;

  /// Open already listening (owner direction, 2026-12-09): the
  /// voice log button lands here with dictation running, and it
  /// keeps listening until the stop button is pressed.
  final bool autoStartVoice;

  /// Test hook: the speech service to check for a Spanish
  /// recognizer. Defaults to the shared plugin-backed service.
  final SpeechInputService? service;

  @override
  State<QuickNotePage> createState() => _QuickNotePageState();
}

class _QuickNotePageState extends State<QuickNotePage> {
  static const List<String> _mealTypes = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
  ];

  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _medNameController = TextEditingController();

  SpeechInputService get _service => widget.service ?? sharedSpeechService;

  /// Chips derived from the latest parse, after the user's edits.
  List<_SymptomChipState> _symptoms = const [];

  /// Pain level 1-10 from "pain 6/10" (2026-12-13): saved on
  /// the pain scale exactly as said, never halved onto the
  /// 1-5 symptom severity scale.
  int? _painLevel;
  List<String>? _mealFoods;
  String _mealType = 'Lunch';
  // Never default ON (scenario test, 2026-12-06): an untouched
  // toggle must not print a gluten-free claim nobody made.
  bool _glutenFree = false;
  bool _ateOut = false;
  String? _medAction;
  String? _timeContext;
  bool _needsReview = false;
  bool _feelingWell = false;
  double? _sleepHours;
  double? _spoons;
  int? _moodLevel;
  int? _bristolType;
  final Set<String> _removedExtras = {};
  String _lastExtrasKey = '';

  /// The user's own medication names (schedules + anything ever
  /// logged), for matching a dictation against real medications.
  List<String> _knownMedNames = const [];

  /// The names the current text matches, when a medication action
  /// parsed: exactly one fills the name field automatically; more
  /// than one renders as "which one?" suggestion chips.
  List<String> _medMatches = const [];

  /// The name the matcher last auto-filled, so a name the user
  /// typed themselves is never overwritten or cleared.
  String? _autoMedName;
  StreamSubscription<List<MedicationEntry>>? _medEntriesSub;
  StreamSubscription<List<MedicationSchedule>>? _medSchedulesSub;
  final Set<String> _medNamesLower = {};

  /// User edits that survive re-parsing while the text changes:
  /// removed chips, and severity overrides from tapping a chip.
  /// An edit is forgotten once its item no longer parses from the
  /// text, so re-typing the word brings the chip back.
  final Set<String> _removedSymptoms = {};
  final Map<String, int> _severityOverrides = {};
  bool _mealRemoved = false;
  bool _medRemoved = false;
  bool _feelingWellRemoved = false;
  bool _painRemoved = false;
  int? _painOverride;

  /// The Spanish recognizer card: null while the device is still
  /// being checked, true/false once the check lands. Dismissal is
  /// sticky for the session.
  bool? _spanishRecognizerAvailable;
  bool _cardDismissed = false;
  AppLanguage? _checkedLanguage;

  AllergyProfile _profile = AllergyProfile.defaults();
  StreamSubscription<AllergyProfile>? _profileSub;

  /// Voice capture state (owner UI spec, 2026-12-04): the page's
  /// large toggle button owns the dictation session, and the
  /// transcription lands in the front-and-center field below it.
  bool _listening = false;
  bool _commandFired = false;
  ZaraVoiceCommand? _pendingCommand;
  String? _pendingAsk;

  /// The text the field held when dictation started. Partial
  /// results describe the current utterance only, so they are
  /// appended after this prefix instead of replacing typed text —
  /// the same rule the voice text fields follow.
  String _voicePrefix = '';

  @override
  void initState() {
    super.initState();
    _profileSub = widget.repository.watchProfile().listen((p) {
      if (mounted) setState(() => _profile = p);
    });
    _noteController.addListener(_onNoteChanged);
    // The medication-name matcher works from the user's own list:
    // standing schedules plus anything ever logged. Names are
    // unioned case-insensitively; the display form is whichever
    // was seen first.
    void absorb(Iterable<String> names) {
      var changed = false;
      for (final name in names) {
        if (name.trim().isEmpty) continue;
        if (_medNamesLower.add(name.trim().toLowerCase())) {
          _knownMedNames = [..._knownMedNames, name.trim()];
          changed = true;
        }
      }
      if (changed && mounted) {
        // A name list arriving after text was typed can complete
        // a match, so re-run the parse.
        _onNoteChanged();
      }
    }

    _medSchedulesSub = widget.repository.watchMedicationSchedules().listen((
      schedules,
    ) {
      absorb(schedules.map((s) => s.name));
    });
    _medEntriesSub = widget.repository.watchMedications().listen((entries) {
      absorb(entries.map((e) => e.name));
    });
    // A name the user types or edits themselves ends the
    // auto-fill: the matcher only ever touches its own fill.
    if (widget.autoStartVoice) {
      // After the first frame, so the listening state is what
      // the user sees the page open with.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_listening) _toggleVoice();
      });
    }
    _medNameController.addListener(() {
      if (_autoMedName != null &&
          _medNameController.text.trim() != _autoMedName) {
        _autoMedName = null;
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = context.appLanguage;
    if (_checkedLanguage != language) {
      _checkedLanguage = language;
      if (language == AppLanguage.spanish) {
        _checkSpanishRecognizer();
      } else {
        // The card only ever renders in Spanish mode.
        _spanishRecognizerAvailable = true;
      }
    }
  }

  Future<void> _checkSpanishRecognizer() async {
    final available = await _service.hasLocaleFor('es');
    if (!mounted) return;
    setState(() => _spanishRecognizerAvailable = available);
  }

  /// The large voice toggle: start or stop dictation. Starting
  /// streams partial results into the transcription field live
  /// and keeps listening across pauses; only pressing stop (or
  /// leaving the page) ends the session.
  Future<void> _toggleVoice() async {
    if (_listening) {
      await _service.stop();
      return;
    }
    if (!await _service.initialize()) {
      _showVoiceUnavailable();
      return;
    }
    _voicePrefix = _noteController.text;
    _commandFired = false;
    _pendingCommand = null;
    _pendingAsk = null;
    final started = await _service.start(
      onResult: _applyVoiceResult,
      onSessionEnd: _voiceSessionEnded,
      onSessionEndReason: _voiceSessionEndReason,
      // Keep listening across pauses until stop is pressed
      // (owner direction, 2026-12-09).
      continuous: true,
    );
    if (!mounted) return;
    if (started) {
      setState(() => _listening = true);
    } else {
      _showVoiceUnavailable();
    }
  }

  void _applyVoiceResult(String words, bool isFinal) {
    if (!mounted) return;
    final match = parseZaraVoiceCommand(words);
    final cleaned = match?.cleanedText ?? words;
    final prefix = _voicePrefix.trimRight();
    final text = cleaned.isEmpty
        ? _voicePrefix
        : (prefix.isEmpty ? cleaned : '$prefix $cleaned');
    _noteController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    if (match == null || _commandFired) return;
    if (match.command == ZaraVoiceCommand.ask) {
      _pendingAsk = match.cleanedText;
      return;
    }
    _commandFired = true;
    _pendingCommand = match.command;
    // Stop first: the session-end handler runs the command
    // after the final transcript lands and parsing has run.
    _service.stop().ignore();
  }

  void _voiceSessionEnded() {
    if (!mounted) return;
    final heardNothing =
        _listening && _noteController.text.trim() == _voicePrefix.trim();
    setState(() => _listening = false);
    // All words are in: parse the full transcript now.
    _onNoteChanged();
    final command = _pendingCommand;
    final ask = _pendingAsk;
    _pendingCommand = null;
    _pendingAsk = null;
    if (ask != null && ask.trim().isNotEmpty) {
      _openAskZara(ask.trim());
      return;
    }
    switch (command) {
      case ZaraVoiceCommand.save:
        _save();
        return;
      case ZaraVoiceCommand.cancel:
        _confirmDiscardDictation();
        return;
      case ZaraVoiceCommand.read:
        _readAloud();
        return;
      case ZaraVoiceCommand.stop:
      case ZaraVoiceCommand.ask:
      case null:
        break;
    }
    // A session that produced no words must say so — silence
    // reads as "the app ignored me" (owner report, 2026-12-09).
    if (heardNothing) {
      showLogSnack(context, context.strings.quickNoteHeardNothing);
    }
  }

  Future<void> _confirmDiscardDictation() async {
    final spanish = context.appLanguage == AppLanguage.spanish;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(spanish ? '¿Descartar dictado?' : 'Discard dictation?'),
        content: Text(
          spanish
              ? 'Se quitará lo dictado. Nada se guardará.'
              : 'The dictated words will be removed. Nothing will be saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(spanish ? 'Seguir editando' : 'Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(spanish ? 'Descartar' : 'Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      _noteController.value = TextEditingValue(
        text: _voicePrefix,
        selection: TextSelection.collapsed(offset: _voicePrefix.length),
      );
      _onNoteChanged();
    }
  }

  Future<void> _readAloud() async {
    final spanish = context.appLanguage == AppLanguage.spanish;
    final text = _noteController.text.trim();
    if (text.isEmpty) return;
    final ok = await sharedZaraTts.speak(text, spanish: spanish);
    if (!ok && mounted) {
      showLogSnack(
        context,
        spanish
            ? 'No hay voz disponible para leer en este teléfono.'
            : 'No voice is available to read aloud on this phone.',
      );
    }
  }

  void _openAskZara(String question) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ZaraSheet(
        repository: widget.repository,
        pageContext: kZaraContexts[ZaraContextId.logSymptom]!,
        initialQuestion: question,
      ),
    );
  }

  /// Cap/silence endings are announced (EN/ES), never silent.
  void _voiceSessionEndReason(SpeechSessionEndReason reason) {
    if (!mounted) return;
    final spanish = context.appLanguage == AppLanguage.spanish;
    final message = switch (reason) {
      SpeechSessionEndReason.timeLimit =>
        spanish
            ? 'Dictado detenido: límite de 5 minutos. Toca para seguir.'
            : 'Dictation stopped: 5-minute limit. Tap to continue.',
      SpeechSessionEndReason.silenceTimeout =>
        spanish
            ? 'Dictado detenido tras una pausa larga. Toca para seguir.'
            : 'Dictation stopped after a long pause. Tap to continue.',
      _ => null,
    };
    if (message != null) showLogSnack(context, message);
  }

  void _showVoiceUnavailable() {
    if (!mounted) return;
    showLogSnack(context, context.strings.quickNoteVoiceUnavailable);
  }

  @override
  void dispose() {
    if (_listening) {
      _service.stop().ignore();
    }
    _profileSub?.cancel();
    _medEntriesSub?.cancel();
    _medSchedulesSub?.cancel();
    _noteController.dispose();
    _medNameController.dispose();
    super.dispose();
  }

  bool get _showRecognizerCard =>
      context.appLanguage == AppLanguage.spanish &&
      _spanishRecognizerAvailable == false &&
      !_cardDismissed;

  bool get _hasAnythingToSave =>
      _symptoms.isNotEmpty ||
      _painLevel != null ||
      _mealFoods != null ||
      _medAction != null ||
      _sleepHours != null ||
      _spoons != null ||
      _moodLevel != null ||
      _bristolType != null ||
      _feelingWell;

  /// Save is also live when the field holds words the parser
  /// could not match (2026-12-04): those words get the
  /// save-as-written offer instead of a dead button.
  int get _reviewCount =>
      _symptoms.length +
      (_painLevel != null ? 1 : 0) +
      (_mealFoods != null ? 1 : 0) +
      (_medAction != null ? 1 : 0) +
      (_feelingWell ? 1 : 0) +
      (_sleepHours != null ? 1 : 0) +
      (_spoons != null ? 1 : 0) +
      (_moodLevel != null ? 1 : 0) +
      (_bristolType != null ? 1 : 0);

  bool get _canSave =>
      _hasAnythingToSave || _noteController.text.trim().isNotEmpty;

  /// Parse: runs on every typed text change, but NOT while voice
  /// is listening — owner direction, 2026-12-09: recognize all
  /// the words first, then parse the whole transcript once when
  /// stop is pressed. Parsing partials mid-sentence misread
  /// half-heard words. The page rebuilds only when the derived
  /// chip state actually changes (v17 keystroke rule).
  void _onNoteChanged() {
    if (_listening) return;
    final result = ConversationalCaptureParser.parse(_noteController.text);
    final parsedNames = result.symptoms.map((s) => s.name).toSet();
    _removedSymptoms.removeWhere((name) => !parsedNames.contains(name));
    _severityOverrides.removeWhere((name, _) => !parsedNames.contains(name));

    final nextSymptoms = <_SymptomChipState>[];
    for (final parsed in result.symptoms) {
      if (_removedSymptoms.contains(parsed.name)) continue;
      final severity =
          _severityOverrides[parsed.name] ??
          (parsed.severity == null
              ? 3
              : quickNoteSeverityToAppScale(parsed.severity!));
      nextSymptoms.add(_SymptomChipState(parsed.name, severity));
    }

    if (result.painLevel == null) {
      _painRemoved = false;
      _painOverride = null;
    }
    final nextPainLevel = result.painLevel == null || _painRemoved
        ? null
        : (_painOverride ?? result.painLevel);

    final hasMeal = result.meal != null;
    if (!hasMeal) _mealRemoved = false;
    final nextMealFoods = hasMeal && !_mealRemoved ? result.foods : null;
    // The parser carries the meal word the user said; the first
    // time a meal appears, that word sets the type.
    if (hasMeal && _mealFoods == null) {
      _mealType = result.meal!;
    }

    final hasMed = result.medicationAction != null;
    if (!hasMed) _medRemoved = false;
    final nextMedAction = hasMed && !_medRemoved
        ? result.medicationAction
        : null;

    // Feeling well: offered only while the parse says so and the
    // user has not removed the chip; the removal is forgotten
    // once the phrase leaves the text, like the other edits.
    if (!result.feelingWell) _feelingWellRemoved = false;
    final nextFeelingWell = result.feelingWell && !_feelingWellRemoved;

    // Medication name matching (the dose-by-bottle rule): with an
    // action parsed, match the text against the user's own
    // medication names. Exactly one match auto-fills the name
    // field — but only into an empty field or over the matcher's
    // own previous fill, never over the user's typing. When the
    // match stops holding, the auto-fill (only the auto-fill) is
    // cleared.
    var nextMedMatches = const <String>[];
    if (nextMedAction != null) {
      nextMedMatches = matchMedicationNames(
        _noteController.text,
        _knownMedNames,
      );
      if (nextMedMatches.length == 1) {
        final only = nextMedMatches.single;
        final current = _medNameController.text.trim();
        if (current.isEmpty || current == _autoMedName) {
          if (current != only) _medNameController.text = only;
          _autoMedName = only;
        }
      } else if (_autoMedName != null &&
          _medNameController.text.trim() == _autoMedName) {
        _medNameController.clear();
        _autoMedName = null;
      }
    } else if (_autoMedName != null &&
        _medNameController.text.trim() == _autoMedName) {
      _medNameController.clear();
      _autoMedName = null;
    }

    final nextKey = _chipKey(
      nextSymptoms,
      nextMealFoods,
      _mealType,
      nextMedAction,
      result.timeContext,
      result.needsReview,
      nextFeelingWell,
      nextMedMatches,
      nextPainLevel,
    );
    final currentKey = _chipKey(
      _symptoms,
      _mealFoods,
      _mealType,
      _medAction,
      _timeContext,
      _needsReview,
      _feelingWell,
      _medMatches,
      _painLevel,
    );
    if (result.sleepHours == null) _removedExtras.remove('sleep');
    if (result.spoons == null) _removedExtras.remove('spoons');
    if (result.moodLevel == null) _removedExtras.remove('mood');
    if (result.bristolType == null) _removedExtras.remove('bristol');
    final extrasKey =
        '${result.sleepHours}|${result.spoons}|${result.moodLevel}|'
        '${result.bristolType}|$_removedExtras';
    if (nextKey == currentKey && extrasKey == _lastExtrasKey) return;
    _lastExtrasKey = extrasKey;
    setState(() {
      _symptoms = nextSymptoms;
      _painLevel = nextPainLevel;
      _mealFoods = nextMealFoods;
      _medAction = nextMedAction;
      _timeContext = result.timeContext;
      _needsReview = result.needsReview;
      _feelingWell = nextFeelingWell;
      _medMatches = nextMedMatches;
      _sleepHours = _removedExtras.contains('sleep') ? null : result.sleepHours;
      _spoons = _removedExtras.contains('spoons') ? null : result.spoons;
      _moodLevel = _removedExtras.contains('mood') ? null : result.moodLevel;
      _bristolType = _removedExtras.contains('bristol')
          ? null
          : result.bristolType;
    });
  }

  static String _chipKey(
    List<_SymptomChipState> symptoms,
    List<String>? mealFoods,
    String mealType,
    String? medAction,
    String? timeContext,
    bool needsReview,
    bool feelingWell,
    List<String> medMatches,
    int? painLevel,
  ) {
    final symptomPart = symptoms
        .map((s) => '${s.name}:${s.severity}')
        .join(',');
    return '$symptomPart|${mealFoods?.join(',')}|$mealType|'
        '$medAction|$timeContext|$needsReview|$feelingWell|'
        '${medMatches.join(',')}|$painLevel';
  }

  /// Display name for a canonical symptom: the pack's Spanish label
  /// in Spanish mode, otherwise the canonical name humanized
  /// ('abdominal_pain' -> 'Abdominal pain'). The value saved stays
  /// the canonical English name either way. The pack lookup
  /// normalizes case and underscores: the parser returns lowercase
  /// snake_case ('abdominal_pain') while the pack lists Title Case
  /// ('Abdominal pain').
  String _symptomDisplay(String canonical) {
    final normalized = canonical.toLowerCase().replaceAll('_', ' ');
    if (context.appLanguage == AppLanguage.spanish) {
      final pack = packById(_profile.packId);
      final index = pack.symptomOptions.indexWhere(
        (option) => option.toLowerCase().replaceAll('_', ' ') == normalized,
      );
      if (index >= 0) return pack.symptomLabelEs(index);
    }
    final words = canonical.replaceAll('_', ' ');
    if (words.isEmpty) return canonical;
    return words[0].toUpperCase() + words.substring(1);
  }

  /// The never-vanish confirmation (2026-12-04): shows the user
  /// the exact words that were heard when the parser matched
  /// nothing, and offers to save them as a symptom as written.
  Future<bool?> _confirmSaveAsWritten(String heard) {
    final s = context.strings;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.quickNoteUnrecognizedTitle),
        content: Text(s.quickNoteUnrecognizedBody(heard)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.quickNoteSaveAsWrittenAction),
          ),
        ],
      ),
    );
  }

  /// The post-save landing (owner spec, 2026-12-04): the log
  /// result card pops up with everything this save recorded — symptoms,
  /// a medication, a meal — together with the dictated words
  /// they were parsed from, ready to review, correct, or remove.
  Future<void> _showSaved({
    required List<SymptomEntry> symptoms,
    List<MedicationEntry> medications = const [],
    List<MealEntry> meals = const [],
    List<PainEntry> pains = const [],
    String? sourceText,
  }) async {
    await showLogResultCard(
      context,
      repository: widget.repository,
      symptoms: symptoms,
      medications: medications,
      meals: meals,
      pains: pains,
      sourceText: sourceText,
    );
  }

  /// The post-save reset both save paths share: clear the fields
  /// and the confirm-chip state.
  void _clearAfterSave() {
    _noteController.clear();
    _medNameController.clear();
    _autoMedName = null;
    setState(() {
      _removedSymptoms.clear();
      _severityOverrides.clear();
      _mealRemoved = false;
      _medRemoved = false;
      _feelingWellRemoved = false;
      _painRemoved = false;
      _painOverride = null;
      _painLevel = null;
      _feelingWell = false;
      _sleepHours = null;
      _spoons = null;
      _moodLevel = null;
      _bristolType = null;
      _removedExtras.clear();
      _lastExtrasKey = '';
      _medMatches = const [];
      _glutenFree = true;
      _ateOut = false;
    });
  }

  Future<void> _save() async {
    final s = context.strings;
    if (!_hasAnythingToSave) {
      final heard = _noteController.text.trim();
      if (heard.isEmpty) {
        showLogSnack(context, s.quickNoteNothingToSave);
        return;
      }
      // Never vanish (2026-12-04): the parser matched nothing in
      // the user's words. The old flow left Save disabled and the
      // words had nowhere to go — a dictated "heartburn"
      // disappeared exactly this way. Now the user sees what was
      // heard and can save it as a symptom exactly as written;
      // cancelling keeps the text in the field for editing.
      final saveAsWritten = await _confirmSaveAsWritten(heard);
      if (saveAsWritten != true || !mounted) return;
      try {
        final entry = await widget.repository.logSymptom(
          symptom: heard,
          severity: 3,
          notes: heard,
        );
        if (!mounted) return;
        _clearAfterSave();
        await _showSaved(symptoms: [entry], sourceText: heard);
      } catch (e) {
        if (!mounted) return;
        await showSymptomSaveErrorDialog(context, '$e');
      }
      return;
    }
    if (_medAction != null && _medNameController.text.trim().isEmpty) {
      showLogSnack(context, s.quickNoteMedNameNeeded);
      return;
    }
    final repo = widget.repository;
    // The verbatim note goes into every entry's notes, so the
    // words the user actually said travel with the log.
    final notes = _noteController.text.trim();
    final savedSymptoms = <SymptomEntry>[];
    final savedMedications = <MedicationEntry>[];
    final savedMeals = <MealEntry>[];
    final savedPains = <PainEntry>[];
    // A failure shows its reason (2026-12-04) instead of leaving
    // the note half-saved with no message.
    try {
      if (_feelingWell) {
        // The well check-in rides the symptom entries: it is a
        // severity-0 Feeling well entry, and the result page
        // reads its severity back as "None".
        savedSymptoms.add(
          await repo.logSymptom(
            symptom: kFeelingWellSymptom,
            severity: 0,
            notes: notes,
          ),
        );
      }
      for (final symptom in _symptoms) {
        savedSymptoms.add(
          await repo.logSymptom(
            symptom: symptom.name,
            severity: symptom.severity,
            notes: notes,
            bodySite: extractBodySite(notes),
          ),
        );
      }
      if (_painLevel != null) {
        // As said, on the 1-10 pain scale: "pain 6/10" saves
        // level 6, never a halved severity 3 (2026-12-13).
        savedPains.add(await repo.logPain(level: _painLevel!));
      }
      if (_mealFoods != null) {
        savedMeals.add(
          await repo.logMeal(
            mealType: _mealType,
            foods: _mealFoods!,
            glutenFree: _glutenFree,
            ateOut: _ateOut,
            notes: notes,
          ),
        );
      }
      if (_medAction != null) {
        savedMedications.add(
          await repo.logMedication(
            name: _medNameController.text.trim(),
            dose: '',
            status: quickNoteMedicationStatus(_medAction!),
            notes: notes,
          ),
        );
      }
      if (_moodLevel != null) {
        savedSymptoms.add(
          await repo.logSymptom(
            symptom: 'Mood',
            severity: quickNoteSeverityToAppScale(_moodLevel!),
            notes: notes,
          ),
        );
      }
      if (_bristolType != null) {
        await repo.logBristol(type: _bristolType!);
      }
      if (_sleepHours != null) {
        final ended = DateTime.now();
        await repo.companionRepository.logSleep(
          startedAt: ended.subtract(
            Duration(minutes: (_sleepHours! * 60).round()),
          ),
          endedAt: ended,
          notes: notes,
        );
      }
      if (_spoons != null) {
        await repo.companionRepository.logEnergy(
          activity: 'Voice log',
          spoons: _spoons!,
          notes: notes,
        );
      }
    } catch (e) {
      if (!mounted) return;
      await showSymptomSaveErrorDialog(context, '$e');
      return;
    }
    if (!mounted) return;
    _clearAfterSave();
    // Every save pops up the log result card for accuracy
    // review (owner spec, 2026-12-04) — symptoms, medication and
    // meal alike, with the words they were parsed from.
    await _showSaved(
      symptoms: savedSymptoms,
      medications: savedMedications,
      meals: savedMeals,
      pains: savedPains,
      sourceText: notes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final noteEmpty = _noteController.text.trim().isEmpty;
    final spanish = context.appLanguage == AppLanguage.spanish;
    return Scaffold(
      appBar: AppBar(title: Text(s.quickNoteTitle)),
      // Sticky Stop/Done + Log it while listening: always
      // visible without scrolling (Tony, 2026-12-17).
      bottomNavigationBar: _listening
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const ValueKey('voice-log-stop-button'),
                        onPressed: _toggleVoice,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 64),
                          backgroundColor: theme.colorScheme.errorContainer,
                          foregroundColor: theme.colorScheme.onErrorContainer,
                          textStyle: theme.textTheme.titleMedium,
                        ),
                        icon: const Icon(Icons.stop, size: 28),
                        label: Text(
                          spanish ? 'Detener / Listo' : 'Stop / Done',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        key: const ValueKey('voice-log-log-it-button'),
                        onPressed: () {
                          _pendingCommand = ZaraVoiceCommand.save;
                          _service.stop().ignore();
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 64),
                          textStyle: theme.textTheme.titleMedium,
                        ),
                        icon: const Icon(Icons.check, size: 28),
                        label: Text(spanish ? 'Regístralo' : 'Log it'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      body: ListView(
        padding: EdgeInsets.fromLTRB(24, 24, 24, pageBottomInset(context, 24)),
        children: [
          if (_showRecognizerCard) ...[
            _SpanishRecognizerCard(
              onClose: () => setState(() => _cardDismissed = true),
            ),
            const SizedBox(height: 12),
          ],
          // The voice toggle (owner UI spec, 2026-12-04): one
          // large start/stop button for dictation, first on the
          // page. While listening it reads as recording — tinted,
          // filled mic, "listening" label.
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _toggleVoice,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 72),
                // The label size rides in textStyle, NOT a style on
                // the Text itself: an explicit Text style carries the
                // theme's ink color and overrode the button's
                // foreground, rendering dark text on the red button
                // (seen on-glass, 2026-12-04).
                textStyle: theme.textTheme.titleMedium,
                backgroundColor: _listening
                    ? theme.colorScheme.errorContainer
                    : null,
                foregroundColor: _listening
                    ? theme.colorScheme.onErrorContainer
                    : null,
              ),
              icon: Icon(
                _listening ? Icons.stop : Icons.mic_none_outlined,
                size: 28,
              ),
              label: Text(
                _listening
                    ? s.quickNoteStopDictation
                    : s.quickNoteStartDictation,
              ),
            ),
          ),
          if (_listening) ...[
            const SizedBox(height: 8),
            Text(
              context.appLanguage == AppLanguage.spanish
                  ? 'O di «Zara detente», «Zara regístralo», '
                        '«Zara cancela», «Zara léelo» o '
                        '«Zara pregunta …»'
                  : 'Or say "Zara stop", "Zara log it", '
                        '"Zara cancel", "Zara read it", or '
                        '"Zara ask …"',
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 16),
          // The transcription, front and center: the dictated
          // words land here live, big enough to read at a glance,
          // and stay fully editable before anything is saved.
          // (A plain TextField, not the voice field: this page's
          // toggle owns the one dictation session.)
          TextField(
            controller: _noteController,
            maxLines: 6,
            minLines: 4,
            style: theme.textTheme.titleMedium,
            decoration: InputDecoration(
              labelText: s.quickNoteTitle,
              hintText: s.quickNoteHint,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            spanish
                ? 'Revisa cada registro — toca para editar, × para quitar'
                : 'Review each log — tap to edit, × to remove',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (noteEmpty) ...[
            // Empty state (UI assessment, 2026-12-06): the page
            // reads as unfinished blank space with a disabled
            // Save and no reason why. Say what the page is for
            // and why Save is off until there is something to save.
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(child: ZebraMascot(size: 64)),
                    const SizedBox(height: AppSpacing.sm),
                    Text(s.quickNoteHint),
                    const SizedBox(height: AppSpacing.xs),
                    Text(s.quickNoteSaveHint, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ] else if (!_hasAnythingToSave) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _needsReview
                          ? s.quickNoteNeedsReview
                          : s.quickNoteNothingUnderstood,
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            if (_symptoms.isNotEmpty) ...[
              Text(s.quickNoteSeverityHint),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final symptom in _symptoms)
                    InputChip(
                      label: Text(
                        '${_symptomDisplay(symptom.name)} · '
                        '${symptom.severity} · '
                        '${s.severityWord(symptom.severity)}',
                      ),
                      onPressed: () => setState(() {
                        _severityOverrides[symptom.name] =
                            symptom.severity % 5 + 1;
                        symptom.severity = symptom.severity % 5 + 1;
                      }),
                      onDeleted: () => setState(() {
                        _removedSymptoms.add(symptom.name);
                        _symptoms.remove(symptom);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (_painLevel != null) ...[
              InputChip(
                avatar: const Icon(Icons.bolt_outlined, size: 18),
                label: Text(
                  '${s.painAction} $_painLevel/10 · '
                  '${s.painLevelLabel(_painLevel!)}',
                ),
                onPressed: () => setState(() {
                  _painOverride = _painLevel! % 10 + 1;
                  _painLevel = _painOverride;
                }),
                onDeleted: () => setState(() {
                  _painRemoved = true;
                  _painLevel = null;
                }),
              ),
              const SizedBox(height: 12),
            ],
            if (_feelingWell) ...[
              InputChip(
                avatar: const Icon(Icons.check_circle_outline, size: 18),
                label: Text(s.quickNoteFeelingWellChip),
                onDeleted: () => setState(() {
                  _feelingWellRemoved = true;
                  _feelingWell = false;
                }),
              ),
              const SizedBox(height: 12),
            ],
            // All-at-once review cards: tap cycles/edits, x removes.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (_sleepHours != null)
                  InputChip(
                    avatar: const Icon(Icons.bedtime_outlined, size: 18),
                    label: Text(
                      spanish
                          ? 'Sueño ${_sleepHours!.toStringAsFixed(1)} h'
                          : 'Sleep ${_sleepHours!.toStringAsFixed(1)} h',
                    ),
                    onPressed: () => setState(
                      () => _sleepHours = _sleepHours! >= 12
                          ? 4
                          : _sleepHours! + 0.5,
                    ),
                    onDeleted: () => setState(() {
                      _removedExtras.add('sleep');
                      _sleepHours = null;
                    }),
                  ),
                if (_spoons != null)
                  InputChip(
                    avatar: const Icon(Icons.bolt_outlined, size: 18),
                    label: Text(
                      spanish
                          ? 'Energía/cucharas ${_spoons!.toStringAsFixed(0)}'
                          : 'Energy/spoons ${_spoons!.toStringAsFixed(0)}',
                    ),
                    onPressed: () => setState(
                      () => _spoons = _spoons! >= 10 ? 1 : _spoons! + 1,
                    ),
                    onDeleted: () => setState(() {
                      _removedExtras.add('spoons');
                      _spoons = null;
                    }),
                  ),
                if (_moodLevel != null)
                  InputChip(
                    avatar: const Icon(Icons.sentiment_neutral, size: 18),
                    label: Text(
                      spanish ? 'Ánimo $_moodLevel/10' : 'Mood $_moodLevel/10',
                    ),
                    onPressed: () =>
                        setState(() => _moodLevel = _moodLevel! % 10 + 1),
                    onDeleted: () => setState(() {
                      _removedExtras.add('mood');
                      _moodLevel = null;
                    }),
                  ),
                if (_bristolType != null)
                  InputChip(
                    avatar: const Icon(Icons.wc_outlined, size: 18),
                    label: Text('Bristol $_bristolType'),
                    onPressed: () =>
                        setState(() => _bristolType = _bristolType! % 7 + 1),
                    onDeleted: () => setState(() {
                      _removedExtras.add('bristol');
                      _bristolType = null;
                    }),
                  ),
              ],
            ),
            if (_sleepHours != null ||
                _spoons != null ||
                _moodLevel != null ||
                _bristolType != null)
              const SizedBox(height: 12),
            if (_mealFoods != null) ...[
              InputChip(
                avatar: const Icon(Icons.restaurant, size: 18),
                label: Text(
                  '${s.mealTypes[_mealTypes.indexOf(_mealType)]}: '
                  '${_mealFoods!.join(', ')}',
                ),
                onDeleted: () => setState(() {
                  _mealRemoved = true;
                  _mealFoods = null;
                }),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(s.quickNoteMealType),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: _mealType,
                    items: [
                      for (var i = 0; i < _mealTypes.length; i++)
                        DropdownMenuItem(
                          value: _mealTypes[i],
                          child: Text(s.mealTypes[i]),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => _mealType = value ?? _mealType),
                  ),
                ],
              ),
              SwitchListTile(
                title: Text(s.glutenFree),
                value: _glutenFree,
                onChanged: (value) => setState(() => _glutenFree = value),
                contentPadding: EdgeInsets.zero,
              ),
              SwitchListTile(
                title: Text(s.ateOut),
                value: _ateOut,
                onChanged: (value) => setState(() => _ateOut = value),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 4),
            ],
            if (_medAction != null) ...[
              InputChip(
                avatar: const Icon(Icons.medication_outlined, size: 18),
                label: Text(
                  _medNameController.text.trim().isEmpty
                      ? quickNoteMedicationLabel(s, _medAction!)
                      : '${quickNoteMedicationLabel(s, _medAction!)}: '
                            '${_medNameController.text.trim()}',
                ),
                onDeleted: () => setState(() {
                  _medRemoved = true;
                  _medAction = null;
                }),
              ),
              const SizedBox(height: 8),
              if (_medMatches.length > 1 &&
                  _medNameController.text.trim().isEmpty) ...[
                Text(s.quickNoteMedWhichOne),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final match in _medMatches)
                      ActionChip(
                        label: Text(match),
                        onPressed: () => setState(() {
                          _medNameController.text = match;
                          _autoMedName = match;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              TextField(
                controller: _medNameController,
                decoration: InputDecoration(labelText: s.quickNoteMedName),
              ),
              const SizedBox(height: 12),
            ],
            if (_timeContext != null) ...[
              Chip(
                avatar: const Icon(Icons.schedule, size: 18),
                label: Text('${s.quickNoteWhen}: $_timeContext'),
              ),
              const SizedBox(height: 12),
            ],
          ],
          FilledButton(
            onPressed: _canSave ? _save : null,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
            child: Text(
              _reviewCount > 1
                  ? (spanish
                        ? 'Guardar todo ($_reviewCount)'
                        : 'Save all ($_reviewCount)')
                  : s.quickNoteSave,
            ),
          ),
        ],
      ),
    );
  }
}

/// The Spanish recognizer card: shown in the Quick Note sheet when
/// Spanish is the app language and no Spanish voice recognizer is
/// loaded on the device. The copy is intentionally Spanish-only —
/// the card only ever renders in Spanish mode — and it states, in
/// Tony's words, that voice-to-text *may* not work without the
/// recognizer loaded (online recognition may still work). Closable;
/// dismissal lasts the session.
class _SpanishRecognizerCard extends StatelessWidget {
  const _SpanishRecognizerCard({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber, color: theme.colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'La entrada por voz en español no está instalada',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sin el reconocedor de voz en español, es posible que '
                  'la entrada por voz no funcione. Para instalarlo: '
                  'Ajustes → Administración general → Idioma y entrada → '
                  'Teclado en pantalla → Escritura por voz de Google → '
                  'Reconocimiento de voz sin conexión → pestaña Todos → '
                  'Español → Descargar. Usa wifi; los paquetes son grandes.',
                  style: TextStyle(color: theme.colorScheme.onErrorContainer),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Cerrar',
            color: theme.colorScheme.onErrorContainer,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
