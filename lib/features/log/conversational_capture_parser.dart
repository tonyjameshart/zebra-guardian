// Hard rules:
// - Symptom names are canonical (from symptomMap)
// - A meal is logged only on an explicit pattern: "<mealword>: <foods>"
//   or "<eating verb> <foods> for [a] <mealword>"
// - Bare "after lunch" is NOT a meal
// - Medication tokens: took/tomé->took, late/tarde->late, skipped/salté/omitido->skipped, held/suspendido->held
// - Meal types: breakfast/lunch/dinner/brunch/desayuno/almuerzo/cena -> Meal; snack/merienda/tentempié -> Snack
// - Factors include timeContext if found
// - Severity is never invented: numeric (7/10, 4 out of 10) or a severity
//   word next to the symptom (mild/leve 3, moderate/moderado 6, severe/severo/grave 9);
//   otherwise severity stays null and the text is kept verbatim for review.
// - Pain said with a number ("pain 6/10", "back pain is 6 out of 10",
//   "dolor 6/10") is a pain level on the app's 1-10 pain scale, kept
//   as said — never halved onto the 1-5 symptom severity scale
//   (2026-12-13). Other symptoms' /10 severities still map as before.
// - Feeling well is a draft only when a well phrase appears AND no
//   symptom matched (a well phrase never overrides a symptom).
// - Medication NAMES are matched separately (matchMedicationNames)
//   against the user's own medication list; the parser itself only
//   detects the action. One clear name match fills the chip; zero
//   or several matches ask instead of guessing.

final Map<String, String> symptomMap = {
  'headache': 'headache',
  'nausea': 'nausea',
  'fatigue': 'fatigue',
  'dizziness': 'dizziness',
  'vomiting': 'vomiting',
  'diarrhea': 'diarrhea',
  // Speech-to-text variants (owner report, 2026-12-09: a dictated
  // "diarrhea" produced no text and no chip). The recognizer
  // returns these spellings often enough that the exact-word map
  // must carry them, like 'heart burn' below.
  'diarrhoea': 'diarrhea',
  'diarrea': 'diarrhea',
  'loose stools': 'diarrhea',
  'loose stool': 'diarrhea',
  'watery stool': 'diarrhea',
  'bloated': 'bloating',
  'abdominal pain': 'abdominal_pain',
  'joint pain': 'joint_pain',
  'muscle aches': 'muscle_aches',
  'fever': 'fever',
  'chills': 'chills',
  'cough': 'cough',
  'sore throat': 'sore_throat',
  'runny nose': 'runny_nose',
  'shortness of breath': 'shortness_of_breath',
  'chest pain': 'chest_pain',
  'heart palpitations': 'heart_palpitations',
  'palpitations': 'palpitations',
  'anxiety': 'anxiety',
  'insomnia': 'insomnia',
  'sleepiness': 'sleepiness',
  'confusion': 'confusion',
  'weakness': 'weakness',
  'numbness': 'numbness',
  'tingling': 'tingling',
  'blurred vision': 'blurred_vision',
  'double vision': 'double_vision',
  'eye pain': 'eye_pain',
  'ear pain': 'ear_pain',
  'tinnitus': 'tinnitus',
  'hearing loss': 'hearing_loss',
  'sneezing': 'sneezing',
  'weight gain': 'weight_gain',
  'weight loss': 'weight_loss',
  'appetite changes': 'appetite_changes',
  'constipation': 'constipation',
  'indigestion': 'indigestion',
  'acid reflux': 'acid_reflux',
  // The lay word for acid reflux — the term people actually say
  // into the microphone. It was missing, so a dictated "heartburn"
  // matched nothing and the Quick Note discarded it (owner report,
  // 2026-12-04). 'heart burn' is the common speech-to-text split.
  'heartburn': 'acid_reflux',
  'heart burn': 'acid_reflux',
  'acidez': 'acid_reflux',
  'ardor de estómago': 'acid_reflux',
  'swelling': 'swelling',
  'rash': 'rash',
  'itching': 'itching',
  'dry skin': 'dry_skin',
  'hair loss': 'hair_loss',
  'bleeding': 'bleeding',
  'bruising': 'bruising',
  'infection': 'infection',
  'depression': 'depression',
  'irritability': 'irritability',
  'mood swings': 'mood_swings',
  'head pressure': 'head_pressure',
  'neck pain': 'neck_pain',
  'back pain': 'back_pain',
  'shoulder pain': 'shoulder_pain',
  'arm pain': 'arm_pain',
  'leg pain': 'leg_pain',
  'foot pain': 'foot_pain',
  'joint stiffness': 'joint_stiffness',
  'muscle weakness': 'muscle_weakness',
  'balance issues': 'balance_issues',
  'memory loss': 'memory_loss',
  'difficulty concentrating': 'difficulty_concentrating',
  'slurred speech': 'slurred_speech',
  'seizures': 'seizures',
  'coma': 'coma',
  'dolor de cabeza': 'headache',
  'náuseas': 'nausea',
  'fatiga': 'fatigue',
  'cansancio': 'fatigue',
  'niebla mental': 'brain_fog',
  'brain fog': 'brain_fog',
  'mareo': 'dizziness',
  'hinchazón': 'bloating',
  'bloating': 'bloating',
  'dolor abdominal': 'abdominal_pain',
  'estreñimiento': 'constipation',
  'erupción': 'rash',
  'hives': 'hives',
  'urticaria': 'hives',
  'fiebre': 'fever',
  'ansiedad': 'anxiety',
  'insomnio': 'insomnia',
};

final Map<String, int> severityMap = {
  'mild': 3,
  'moderate': 6,
  'severe': 9,
  'leve': 3,
  'moderado': 6,
  'severo': 9,
  'grave': 9,
};

/// Spoken meal word to the canonical stored meal type. The word
/// the user said wins over any time-of-day default: "lunch: rice"
/// dictated at 7pm is lunch (scenario test, 2026-12-06).
final Map<String, String> mealTypeMap = {
  'breakfast': 'Breakfast',
  'lunch': 'Lunch',
  'dinner': 'Dinner',
  'brunch': 'Breakfast',
  'desayuno': 'Breakfast',
  'almuerzo': 'Lunch',
  'cena': 'Dinner',
  'snack': 'Snack',
  'merienda': 'Snack',
  'tentempié': 'Snack',
};

class ParsedSymptom {
  final String name;
  final int? severity;
  ParsedSymptom(this.name, [this.severity]);
}

class ParsedMeal {
  final String mealType;
  final List<String> foods;
  ParsedMeal(this.mealType, this.foods);
}

/// Feeling-well phrases: the dictation forms of a well check-in
/// ("I feel fine today"). Matched as whole phrases so a symptom
/// sentence that merely contains "fine" ("a fine rash") does not
/// count. Spanish included, like every other map in this file.
final List<String> feelingWellPhrases = [
  'feeling well',
  'feel well',
  'feeling fine',
  'feel fine',
  'feeling good',
  'feel good',
  'feeling great',
  'feel great',
  'feeling okay',
  'feel okay',
  'feeling ok',
  'feel ok',
  'no symptoms',
  'sin síntomas',
  'me siento bien',
  'estoy bien',
];

final RegExp feelingWellRegex = RegExp(
  r'\b(feeling well|feel well|feeling fine|feel fine|feeling good|feel good|feeling great|feel great|feeling okay|feel okay|feeling ok|feel ok|no symptoms|sin síntomas|me siento bien|estoy bien)\b',
  caseSensitive: false,
);

class QuickNoteDraft {
  final String originalText; // ALWAYS the verbatim input
  final List<ParsedSymptom> symptoms;

  /// Pain level 1-10 when the note says pain with a number
  /// ("pain 6/10"); saved on the pain scale as said.
  final int? painLevel;
  final String? medicationAction; // 'took' | 'late' | 'skipped' | 'held' | null
  final ParsedMeal? meal;
  final List<String> factors;
  final String? timeContext;
  final bool feelingWell;
  final bool needsReview;
  final List<String> reviewReasons;

  /// All-at-once multi-log (Tony, 2026-12-17).
  final double? sleepHours;
  final double? spoons;
  final int? moodLevel;
  final int? bristolType;

  /// Body site canonical key (v34), '' when none said.
  final String bodySite;
  // named-parameter constructor with all fields
  QuickNoteDraft({
    required this.originalText,
    required this.symptoms,
    this.painLevel,
    required this.medicationAction,
    required this.meal,
    required this.factors,
    required this.timeContext,
    required this.feelingWell,
    required this.needsReview,
    required this.reviewReasons,
    this.sleepHours,
    this.spoons,
    this.moodLevel,
    this.bristolType,
    this.bodySite = '',
  });
}

/// Body-site extraction (v34): explicit body words only,
/// EN/ES, canonical keys matching kBodySiteKeys. Never
/// inferred from the symptom name alone beyond the word
/// the user actually said.
String extractBodySite(String text) {
  final t = ' ${text.toLowerCase()} ';
  const map = <String, List<String>>{
    'head': ['head', 'cabeza', 'migraine', 'migraña'],
    'neck_shoulders': ['neck', 'shoulder', 'cuello', 'hombro'],
    'chest': ['chest', 'pecho'],
    'abdomen': ['abdomen', 'stomach', 'belly', 'estómago', 'barriga'],
    'back': ['back pain', 'my back', 'espalda'],
    'joints': ['joint', 'knee', 'articulación', 'rodilla'],
    'arms_hands': ['arm', 'hand', 'brazo', 'mano'],
    'legs_feet': ['leg', 'foot', 'feet', 'pierna', 'pie'],
    'skin': ['skin', 'rash', 'piel', 'erupción'],
    'whole_body': ['whole body', 'all over', 'todo el cuerpo'],
  };
  for (final e in map.entries) {
    for (final word in e.value) {
      if (t.contains(word)) return e.key;
    }
  }
  return '';
}

/// Flat result shape used by the conversational-capture tests and the
/// Quick Note confirm-before-save chips: meal is the meal type string
/// (canonical Breakfast/Lunch/Dinner/Snack) and foods is the parsed
/// note is not a meal).
class ConversationalCaptureResult {
  final String originalText;
  final List<ParsedSymptom> symptoms;

  /// Pain level 1-10, when pain was said with a number.
  final int? painLevel;
  final String? medicationAction;
  final String? meal;
  final List<String> foods;
  final String? timeContext;
  final bool feelingWell;
  final bool needsReview;
  final List<String> reviewReasons;
  final double? sleepHours;
  final double? spoons;
  final int? moodLevel;
  final int? bristolType;
  final String bodySite;

  ConversationalCaptureResult({
    required this.originalText,
    required this.symptoms,
    this.painLevel,
    required this.medicationAction,
    required this.meal,
    required this.foods,
    required this.timeContext,
    required this.feelingWell,
    required this.needsReview,
    required this.reviewReasons,
    this.sleepHours,
    this.spoons,
    this.moodLevel,
    this.bristolType,
    this.bodySite = '',
  });
}

/// Facade over [parseQuickNote]: the class entry point the Quick Note
/// sheet and the parser tests call. All parsing rules live in
/// [parseQuickNote]; this only reshapes its draft.
class ConversationalCaptureParser {
  static ConversationalCaptureResult parse(String text) {
    final QuickNoteDraft draft = parseQuickNote(text);
    return ConversationalCaptureResult(
      originalText: draft.originalText,
      symptoms: draft.symptoms,
      painLevel: draft.painLevel,
      medicationAction: draft.medicationAction,
      meal: draft.meal?.mealType,
      foods: draft.meal?.foods ?? const <String>[],
      timeContext: draft.timeContext,
      feelingWell: draft.feelingWell,
      needsReview: draft.needsReview,
      reviewReasons: draft.reviewReasons,
      sleepHours: draft.sleepHours,
      spoons: draft.spoons,
      moodLevel: draft.moodLevel,
      bristolType: draft.bristolType,
      bodySite: draft.bodySite,
    );
  }
}

/// The medication names a dictation refers to, chosen from the
/// user's OWN list ([knownNames]) — the voice flow never invents a
/// medication. A name matches when its token sequence appears
/// consecutively in the text, token by token: equal, or the spoken
/// token is a prefix of the name token (speech-to-text hears
/// "vitamin d" for "Vitamin D3"). Non-final name tokens need a
/// prefix of at least two letters; the final token may be a
/// one-letter prefix, because that is how lettered doses are said
/// ("vitamin d", "vitamin b") — the full-sequence constraint keeps
/// that from matching a different lettered name. Returns matches in
/// [knownNames] order; the caller treats exactly-one as a match
/// and anything else as "ask" (the dose-by-bottle rule: one clear
/// match logs, no clear match asks).
List<String> matchMedicationNames(String text, List<String> knownNames) {
  List<String> tokensOf(String value) => value
      .toLowerCase()
      .split(RegExp(r'[^a-z0-9à-ÿ]+'))
      .where((t) => t.isNotEmpty)
      .toList();
  final textTokens = tokensOf(text);
  final matches = <String>[];
  for (final name in knownNames) {
    final nameTokens = tokensOf(name);
    if (nameTokens.isEmpty || nameTokens.length > textTokens.length) {
      continue;
    }
    var found = false;
    for (
      var start = 0;
      start + nameTokens.length <= textTokens.length && !found;
      start++
    ) {
      var ok = true;
      for (var i = 0; i < nameTokens.length; i++) {
        final spoken = textTokens[start + i];
        final wanted = nameTokens[i];
        final isFinal = i == nameTokens.length - 1;
        final tokenOk =
            spoken == wanted ||
            (wanted.startsWith(spoken) &&
                (isFinal ? spoken.isNotEmpty : spoken.length >= 2));
        if (!tokenOk) {
          ok = false;
          break;
        }
      }
      found = ok;
    }
    if (found) matches.add(name);
  }
  return matches;
}

final List<String> timePhrases = [
  'this morning',
  'esta mañana',
  'after lunch',
  'después del almuerzo',
  'after dinner',
  'después de la cena',
  'this afternoon',
  'esta tarde',
  'this evening',
  'esta noche',
  'yesterday morning',
  'ayer por la mañana',
  'yesterday afternoon',
  'ayer por la tarde',
  'yesterday evening',
  'ayer por la noche',
];

final RegExp timePhraseRegex = RegExp(
  r'\b(this morning|esta mañana|after lunch|después del almuerzo|after dinner|después de la cena|this afternoon|esta tarde|this evening|esta noche|yesterday morning|ayer por la mañana|yesterday afternoon|ayer por la tarde|yesterday evening|ayer por la noche)\b',
  caseSensitive: false,
);

final RegExp numericSeverityRegex = RegExp(
  r'(\d{1,2})\s*/\s*10|(\d{1,2})\s+out of\s+10',
);

/// Pain said with a number: "pain 6/10", "pain level is 6 out
/// of 10", "my back pain was a 6/10", "6/10 pain", and the
/// Spanish "dolor 6/10" / "dolor de 6 de 10". The gap between
/// the pain word and the number is only filler words, so
/// "back pain and nausea 6/10" does not steal nausea's number.
final RegExp painLevelRegex = RegExp(
  r'\b(?:pain|dolor)\b(?:\s+(?:is|was|at|level|of|a|an|de|es|nivel|un|una|:|=))*\s*(\d{1,2})\s*(?:/\s*10|out of\s+10|de\s+10)'
  r'|(\d{1,2})\s*(?:/\s*10|out of\s+10)\s+(?:pain|dolor)\b',
  caseSensitive: false,
);

/// The pain level a note states, clamped to the 1-10 pain
/// scale, or null when pain is not said with a number.
int? parsePainLevel(String text) {
  final match = painLevelRegex.firstMatch(text);
  if (match == null) return null;
  final value = int.tryParse(match.group(1) ?? match.group(2) ?? '');
  if (value == null) return null;
  return value.clamp(1, 10);
}

final RegExp severityWordRegex = RegExp(
  r'\b(mild|moderate|severe|leve|moderado|severo|grave)\b',
  caseSensitive: false,
);

const String _mealWords =
    r'breakfast|lunch|dinner|brunch|desayuno|almuerzo|cena|snack|merienda|tentempié';

// "<mealword>: <foods>" e.g. "logging breakfast: oatmeal and berries",
// "desayuno: huevos y tostadas", "merienda: yogurt".
final RegExp mealColonRegex = RegExp(
  '($_mealWords)\\s*:\\s*(.+)\$',
  caseSensitive: false,
);

// "<eating verb> <foods> for [a] <mealword>" e.g. "had eggs and toast for
// breakfast", "ate a banana for a snack", "had rice and beans for dinner".
final RegExp mealForRegex = RegExp(
  '\\b(?:had|ate|eat|eating|drank|drink|drinking|consumed|consume|consuming|got|having)\\s+(.+?)\\s+for\\s+(?:a\\s+|an\\s+|the\\s+)?($_mealWords)(?![A-Za-zÀ-ÿ])',
  caseSensitive: false,
);

List<String> _splitFoods(String foodsText) {
  final List<String> foods = [];
  for (final item in foodsText.split(RegExp(r'\s+and\s+|\s+y\s+|,'))) {
    String cleanItem = item.trim();
    // Remove a leading article: a, an, the, un, una
    cleanItem = cleanItem.replaceAll(
      RegExp(r'^(a|an|the|un|una)\s+', caseSensitive: false),
      '',
    );
    cleanItem = cleanItem.replaceAll(RegExp(r'[.\s]+$'), '');
    if (cleanItem.isNotEmpty) {
      foods.add(cleanItem);
    }
  }
  return foods;
}

QuickNoteDraft parseQuickNote(String text) {
  final List<ParsedSymptom> symptoms = [];
  final List<String> factors = [];
  String? medicationAction;
  ParsedMeal? meal;
  String? timeContext;

  // Find all symptom matches with positions
  final List<Match> symptomMatches = [];
  for (final entry in symptomMap.entries) {
    final RegExp regExp = RegExp(
      r'\b' + entry.key + r'\b',
      caseSensitive: false,
    );
    final Iterable<Match> matches = regExp.allMatches(text);
    for (final match in matches) {
      symptomMatches.add(match);
    }
  }

  // Sort by position, longest first at the same position, then drop any
  // match that overlaps one already kept (e.g. "palpitations" inside
  // "heart palpitations" must not double-count).
  symptomMatches.sort((a, b) {
    final int byStart = a.start.compareTo(b.start);
    if (byStart != 0) return byStart;
    return b.end.compareTo(a.end);
  });
  final List<Match> keptMatches = [];
  for (final match in symptomMatches) {
    final bool overlaps = keptMatches.any(
      (kept) => match.start < kept.end && match.end > kept.start,
    );
    if (!overlaps) keptMatches.add(match);
  }

  // Match medication tokens using word boundaries
  final Map<String, String> medicationActionMap = {
    'took': 'took',
    'tomé': 'took',
    'late': 'late',
    'tarde': 'late',
    'skipped': 'skipped',
    'salté': 'skipped',
    'omitido': 'skipped',
    'held': 'held',
    'suspendido': 'held',
  };

  for (final token in medicationActionMap.keys) {
    // Letter-boundary match instead of \b: Dart's \b is ASCII-only, so a
    // token ending in an accented letter (salté, tomé) would never match.
    final RegExp regExp = RegExp(
      '(^|[^A-Za-zÀ-ÿ])$token(?![A-Za-zÀ-ÿ])',
      caseSensitive: false,
    );
    if (regExp.hasMatch(text)) {
      medicationAction = medicationActionMap[token];
      break;
    }
  }

  // Extract time context
  final Match? timeMatch = timePhraseRegex.firstMatch(text);
  if (timeMatch != null) {
    timeContext = timeMatch.group(0)!;
    factors.add(timeContext);
  }

  // Check for a meal log: only the two explicit patterns count, so a bare
  // "after lunch" / "after dinner" time phrase is never a meal.
  final Match? colonMatch = mealColonRegex.firstMatch(text);
  if (colonMatch != null) {
    final String mealType =
        mealTypeMap[colonMatch.group(1)!.toLowerCase()] ?? 'Lunch';
    meal = ParsedMeal(mealType, _splitFoods(colonMatch.group(2)!));
  } else {
    final Match? forMatch = mealForRegex.firstMatch(text);
    if (forMatch != null) {
      final String mealType =
          mealTypeMap[forMatch.group(2)!.toLowerCase()] ?? 'Lunch';
      meal = ParsedMeal(mealType, _splitFoods(forMatch.group(1)!));
    }
  }

  // Process symptoms with severity logic
  for (int i = 0; i < keptMatches.length; i++) {
    final Match match = keptMatches[i];
    final String symptomKey = match.group(0)!.toLowerCase();
    final String canonicalName = symptomMap[symptomKey]!;

    int? severity;
    final int start = match.start;
    final int end = match.end;

    // After window
    final int afterStart = end;
    int afterEnd = afterStart + 30;
    if (afterEnd > text.length) afterEnd = text.length;
    final String afterWindow = text.substring(afterStart, afterEnd);

    // Before window
    int beforeStart = start - 16;
    if (beforeStart < 0) beforeStart = 0;
    final int beforeEnd = start;
    final String beforeWindow = text.substring(beforeStart, beforeEnd);

    // Search for numeric severity in afterWindow
    final Match? numericMatch = numericSeverityRegex.firstMatch(afterWindow);
    if (numericMatch != null) {
      severity = int.tryParse(
        numericMatch.group(1) ?? numericMatch.group(2) ?? '',
      );
    }

    // If not found, search for word severity in beforeWindow first, then afterWindow
    if (severity == null) {
      final Match? wordMatch = severityWordRegex.firstMatch(beforeWindow);
      if (wordMatch != null) {
        severity = severityMap[wordMatch.group(0)?.toLowerCase()];
      } else {
        // Search in afterWindow if not found in beforeWindow
        final Match? afterWordMatch = severityWordRegex.firstMatch(afterWindow);
        if (afterWordMatch != null) {
          severity = severityMap[afterWordMatch.group(0)?.toLowerCase()];
        }
      }
    }

    symptoms.add(ParsedSymptom(canonicalName, severity));
  }

  // Pain with a number is a pain level, not a symptom severity:
  // "back pain 6/10" must save/report pain 6, never a halved
  // severity 3 (2026-12-13). The site-pain symptom that carried
  // that same number is dropped so the halved value cannot ride
  // along beside the pain entry; other symptoms keep their own
  // severities exactly as before.
  final int? painLevel = parsePainLevel(text);
  if (painLevel != null) {
    symptoms.removeWhere(
      (s) => s.name.endsWith('_pain') && s.severity == painLevel,
    );
  }

  // All-at-once extras: explicit numbers only, never invented.
  double? numOf(RegExp re) {
    final m = re.firstMatch(text);
    return m == null ? null : double.tryParse(m.group(1)!.replaceAll(',', '.'));
  }

  final sleepHours = numOf(
    RegExp(
      r'\b(?:slept|sleep|dorm[ií]|duermo|sueno|sueño)\D{0,12}?(\d+(?:[.,]\d+)?)\s*(?:hours?|hrs?|horas?)\b'
      r'|\b(\d+(?:[.,]\d+)?)\s*(?:hours?|horas?)\s+(?:of\s+)?(?:sleep|sueño)\b',
      caseSensitive: false,
    ),
  );
  // numOf reads group 1; second alternative handled below.
  double? sleep = sleepHours;
  if (sleep == null) {
    final m = RegExp(
      r'\b(\d+(?:[.,]\d+)?)\s*(?:hours?|horas?)\s+(?:of\s+)?(?:sleep|sueño)\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (m != null) sleep = double.tryParse(m.group(1)!.replaceAll(',', '.'));
  }
  if (sleep != null && (sleep <= 0 || sleep > 24)) sleep = null;
  final spoons = numOf(
    RegExp(
      r'\b(\d+(?:[.,]\d+)?)\s*(?:spoons?|cucharas?)\b'
      r'|\b(?:energy|energ[ií]a|spoons?)\D{0,8}?(\d+(?:[.,]\d+)?)\s*(?:/\s*10|out of\s+10)?\b',
      caseSensitive: false,
    ),
  );
  double? spoonValue = spoons;
  if (spoonValue == null) {
    final m = RegExp(
      r'\b(?:energy|energ[ií]a)\D{0,8}?(\d+(?:[.,]\d+)?)',
      caseSensitive: false,
    ).firstMatch(text);
    if (m != null) {
      spoonValue = double.tryParse(m.group(1)!.replaceAll(',', '.'));
    }
  }
  final moodMatch = RegExp(
    r'\b(?:mood|[aá]nimo)\D{0,8}?(\d{1,2})\s*(?:/\s*10|out of\s+10|de\s+10)?\b',
    caseSensitive: false,
  ).firstMatch(text);
  final moodLevel = moodMatch == null
      ? null
      : int.tryParse(moodMatch.group(1)!)?.clamp(1, 10);
  final bristolMatch = RegExp(
    r'\bbristol\D{0,8}?([1-7])\b',
    caseSensitive: false,
  ).firstMatch(text);
  final bristolType = bristolMatch == null
      ? null
      : int.tryParse(bristolMatch.group(1)!);

  // Feeling well counts only when no symptom was found: "I feel
  // fine but my head hurts" is a symptom log, not a well check-in,
  // and logging both would put a severity-0 "Feeling well" entry
  // next to the headache it contradicts.
  final bool feelingWell =
      symptoms.isEmpty && painLevel == null && feelingWellRegex.hasMatch(text);

  // Determine needsReview
  bool needsReview = false;
  final List<String> reviewReasons = [];
  if (symptoms.isEmpty &&
      painLevel == null &&
      medicationAction == null &&
      meal == null &&
      sleep == null &&
      spoonValue == null &&
      moodLevel == null &&
      bristolType == null &&
      !feelingWell) {
    needsReview = true;
    reviewReasons.add('No symptoms, no medication, and no meal');
  }

  return QuickNoteDraft(
    originalText: text,
    symptoms: symptoms,
    painLevel: painLevel,
    medicationAction: medicationAction,
    meal: meal,
    factors: factors,
    timeContext: timeContext,
    feelingWell: feelingWell,
    needsReview: needsReview,
    reviewReasons: reviewReasons,
    sleepHours: sleep,
    spoons: spoonValue,
    moodLevel: moodLevel,
    bristolType: bristolType,
    bodySite: extractBodySite(text),
  );
}
