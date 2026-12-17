/// Core log entry models for Zebra Guardian.
///
/// Plain Dart, JSON-serializable, storage-agnostic. Persistence (Drift +
/// SQLCipher, following the GG_PRO pattern) plugs in behind these models.
library;

import 'dart:convert';

/// One field's before/after in a correction (schema v15,
/// 2026-12-13). Values are canonical stored strings (the same
/// rule as every other stored value: 'taken', 'Breakfast',
/// 'classic_brown', 'true'), so the note can render in either
/// app language from the same record; free text (foods, notes,
/// names) is kept verbatim. [field] is one of the keys the
/// repository diffs: symptom, severity, notes, mealType, foods,
/// glutenFree, ateOut, name, dose, status, level, type, color,
/// position, heartRate, systolic, diastolic.
class LogFieldChange {
  const LogFieldChange({
    required this.field,
    required this.from,
    required this.to,
  });

  final String field;
  final String from;
  final String to;

  Map<String, dynamic> toJson() => {'field': field, 'from': from, 'to': to};

  factory LogFieldChange.fromJson(Map<String, dynamic> json) =>
      LogFieldChange(
        field: json['field'] as String,
        from: (json['from'] as String?) ?? '',
        to: (json['to'] as String?) ?? '',
      );
}

/// One in-place correction of a past log entry: when it was
/// made, what changed, and the user's own optional note about
/// why. The entry itself always carries the corrected values
/// (reports read the entry, so they use the correction); this
/// record is the visible audit trail shown beside it in
/// History, the Daily Report, and the printed reports.
class LogCorrection {
  const LogCorrection({
    required this.at,
    required this.changes,
    this.note = '',
  });

  final DateTime at;
  final List<LogFieldChange> changes;

  /// The user's own words about the correction, verbatim.
  final String note;

  Map<String, dynamic> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'changes': [for (final c in changes) c.toJson()],
    'note': note,
  };

  factory LogCorrection.fromJson(Map<String, dynamic> json) => LogCorrection(
    at: DateTime.parse(json['at'] as String),
    changes: [
      for (final raw in (json['changes'] as List?) ?? const [])
        LogFieldChange.fromJson((raw as Map).cast<String, dynamic>()),
    ],
    note: (json['note'] as String?) ?? '',
  );
}

/// Corrections as the JSON list stored in each log table's
/// `corrections` column (schema v15) and in backup exports.
String encodeCorrections(List<LogCorrection> corrections) =>
    jsonEncode([for (final c in corrections) c.toJson()]);

/// Reads [encodeCorrections] output back. Anything unreadable
/// (an old backup, a hand-edited export) reads as no
/// corrections rather than failing the entry it rides on.
List<LogCorrection> decodeCorrections(Object? raw) {
  try {
    final list = raw is String ? jsonDecode(raw) : raw;
    if (list is! List) return const [];
    return [
      for (final item in list)
        LogCorrection.fromJson((item as Map).cast<String, dynamic>()),
    ];
  } catch (_) {
    return const [];
  }
}

/// Canonical stored name for a "feeling well" log entry: the user
/// felt no pain and no ailments, and logged the good day itself
/// (owner request, 2026-12-04). Always stored at severity 0 — the
/// model's documented "none" — so ailment readers (the severity
/// >= 3 pattern episodes, cluster detection, severity averages,
/// symptom counts) never mistake a good day for a symptom, while
/// history, logging streaks and the Doctor Report still show the
/// day was recorded.
const String kFeelingWellSymptom = 'Feeling well';

/// Where a symptom entry came from, derived from the stored entry
/// itself (no schema change, so every entry ever logged classifies
/// the same way): the feeling-well entry by its canonical name,
/// a flare check-in by the canonical 'Check-in: ' prefix it writes
/// into its notes, and everything else the symptom log page (typed
/// or tapped by hand). The symptom log report (2026-12-04) labels
/// each entry with its source so what was recorded can be checked
/// against what was entered.
enum SymptomEntrySource { manual, checkIn, feelingWell }

/// Classifies [entry] by source. The feeling-well test runs first:
/// a feeling-well check-in carries BOTH marks (the canonical name
/// and a 'Check-in: ' note), and it is a feeling-well log.
SymptomEntrySource symptomEntrySource(SymptomEntry entry) {
  if (entry.symptom == kFeelingWellSymptom) {
    return SymptomEntrySource.feelingWell;
  }
  if (entry.notes.startsWith('Check-in: ')) {
    return SymptomEntrySource.checkIn;
  }
  return SymptomEntrySource.manual;
}

/// The entries recorded on [day] (local calendar day), oldest
/// first — the per-day symptom log report's rows, in the order
/// they were recorded.
List<SymptomEntry> symptomEntriesForDay(
  List<SymptomEntry> entries,
  DateTime day,
) {
  final result =
      entries
          .where(
            (e) =>
                e.timestamp.year == day.year &&
                e.timestamp.month == day.month &&
                e.timestamp.day == day.day,
          )
          .toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  return result;
}

class SymptomEntry {
  const SymptomEntry({
    required this.id,
    required this.timestamp,
    required this.symptom,
    required this.severity,
    this.notes = '',
    this.photoId,
    this.corrections = const [],
    this.bodySite = '',
    this.startedAt,
    this.endedAt,
  });

  final String id;
  final DateTime timestamp;
  final String symptom;

  /// 0 = none, 5 = worst. Severity >= 3 counts as a significant episode
  /// for pattern detection.
  final int severity;
  final String notes;

  /// Attached photo id (schema v9), e.g. a skin or symptom photo from
  /// the flare check-in. Null for the overwhelming majority of entries.
  final String? photoId;

  /// In-place corrections made to this entry (schema v15),
  /// oldest first. Empty until the entry is edited.
  final List<LogCorrection> corrections;

  /// Body site canonical key (schema v16), '' when not recorded.
  final String bodySite;

  /// Symptom span (schema v16): when it began/ended, distinct
  /// from [timestamp] (when logged; backdating moves that).
  final DateTime? startedAt;
  final DateTime? endedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'symptom': symptom,
    'severity': severity,
    'notes': notes,
    'photoId': photoId,
    'corrections': [for (final c in corrections) c.toJson()],
    'bodySite': bodySite,
    'startedAt': startedAt?.toUtc().toIso8601String(),
    'endedAt': endedAt?.toUtc().toIso8601String(),
  };

  factory SymptomEntry.fromJson(Map<String, dynamic> json) => SymptomEntry(
    id: json['id'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    symptom: json['symptom'] as String,
    severity: json['severity'] as int,
    notes: (json['notes'] as String?) ?? '',
    photoId: json['photoId'] as String?,
    corrections: decodeCorrections(json['corrections']),
  );
}

/// Canonical body-site keys (v34). Stored values are these
/// keys; display names localize in the companion strings.
const List<String> kBodySiteKeys = [
  'head',
  'neck_shoulders',
  'chest',
  'abdomen',
  'back',
  'joints',
  'arms_hands',
  'legs_feet',
  'skin',
  'whole_body',
];

/// Sensation keys (v34 body-map adapt).
const List<String> kSensationKeys = [
  'aching',
  'burning',
  'sharp',
  'shooting',
  'stabbing',
  'throbbing',
  'numb',
  'tingling',
];

class MealEntry {
  const MealEntry({
    required this.id,
    required this.timestamp,
    required this.mealType,
    required this.foods,
    required this.glutenFree,
    required this.ateOut,
    this.notes = '',
    this.photoId,
    this.corrections = const [],
  });

  final String id;
  final DateTime timestamp;
  final String mealType;
  final List<String> foods;
  final bool glutenFree;
  final bool ateOut;
  final String notes;

  /// Attached photo id (schema v9): a plate or label photo the user
  /// attached to the meal. Display-only evidence; never parsed into
  /// the entry's data after the fact.
  final String? photoId;

  /// In-place corrections (schema v15), oldest first.
  final List<LogCorrection> corrections;

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'mealType': mealType,
    'foods': foods,
    'glutenFree': glutenFree,
    'ateOut': ateOut,
    'notes': notes,
    'photoId': photoId,
    'corrections': [for (final c in corrections) c.toJson()],
  };

  factory MealEntry.fromJson(Map<String, dynamic> json) => MealEntry(
    id: json['id'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    mealType: json['mealType'] as String,
    foods: (json['foods'] as List).cast<String>(),
    glutenFree: json['glutenFree'] as bool,
    ateOut: json['ateOut'] as bool,
    notes: (json['notes'] as String?) ?? '',
    photoId: json['photoId'] as String?,
    corrections: decodeCorrections(json['corrections']),
  );
}

/// A vitals reading: heart rate and blood pressure captured with the
/// body position at the time, so positional changes (lying, sitting,
/// standing) can be compared. Any single value may be missing; a
/// reading is whatever the user measured.
class VitalsEntry {
  const VitalsEntry({
    required this.id,
    required this.timestamp,
    required this.position,
    this.heartRate,
    this.systolic,
    this.diastolic,
    this.notes = '',
    this.photoId,
    this.corrections = const [],
  });

  final String id;
  final DateTime timestamp;

  /// Body position when measured: 'Lying', 'Sitting', or 'Standing'.
  final String position;

  /// Beats per minute, when measured.
  final int? heartRate;

  /// Blood pressure, mmHg, when measured.
  final int? systolic;
  final int? diastolic;
  final String notes;

  /// Attached photo id (schema v9): the cuff display photo the
  /// reading was taken from, when it was. Evidence for the reading.
  final String? photoId;

  /// In-place corrections (schema v15), oldest first.
  final List<LogCorrection> corrections;

  /// One-line display, e.g. "Standing: 104 bpm, 118/76".
  String get summary {
    final extras = <String>[
      if (heartRate != null) '$heartRate bpm',
      if (systolic != null && diastolic != null) '$systolic/$diastolic',
    ];
    return extras.isEmpty ? position : '$position: ${extras.join(', ')}';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'position': position,
    'heartRate': heartRate,
    'systolic': systolic,
    'diastolic': diastolic,
    'notes': notes,
    'photoId': photoId,
    'corrections': [for (final c in corrections) c.toJson()],
  };

  factory VitalsEntry.fromJson(Map<String, dynamic> json) => VitalsEntry(
    id: json['id'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    position: (json['position'] as String?) ?? 'Sitting',
    heartRate: json['heartRate'] as int?,
    systolic: json['systolic'] as int?,
    diastolic: json['diastolic'] as int?,
    notes: (json['notes'] as String?) ?? '',
    photoId: json['photoId'] as String?,
    corrections: decodeCorrections(json['corrections']),
  );
}

class MedicationEntry {
  const MedicationEntry({
    required this.id,
    required this.timestamp,
    required this.name,
    required this.dose,
    this.notes = '',
    this.status = 'taken',
    this.photoId,
    this.corrections = const [],
    this.scheduledFor,
  });

  final String id;
  final DateTime timestamp;
  final String name;
  final String dose;
  final String notes;

  /// 'taken' or 'skipped' (medication pack). Older entries and other
  /// callers default to 'taken'.
  final String status;

  /// Attached photo id (schema v9): the bottle-label photo the dose
  /// was logged from, when it was logged by showing the bottle.
  final String? photoId;

  /// In-place corrections (schema v15), oldest first.
  final List<LogCorrection> corrections;

  /// The scheduled dose this log answers (schema v15,
  /// 2026-12-13), set when Taken/Skip was tapped on a due-list
  /// row. The log's [timestamp] stays the actual tap time; this
  /// is what binds a tap made hours late to the dose it was
  /// tapped on, instead of guessing by closeness — a guess that
  /// could bind the tap to the next dose and leave the tapped
  /// dose due (and tappable again as a duplicate). Null for
  /// logs with no scheduled dose behind them (manual, voice).
  final DateTime? scheduledFor;

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'name': name,
    'dose': dose,
    'notes': notes,
    'status': status,
    'photoId': photoId,
    'corrections': [for (final c in corrections) c.toJson()],
    'scheduledFor': scheduledFor?.toUtc().toIso8601String(),
  };

  factory MedicationEntry.fromJson(Map<String, dynamic> json) =>
      MedicationEntry(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        name: json['name'] as String,
        dose: json['dose'] as String,
        notes: (json['notes'] as String?) ?? '',
        status: (json['status'] as String?) ?? 'taken',
        photoId: json['photoId'] as String?,
        corrections: decodeCorrections(json['corrections']),
        scheduledFor: json['scheduledFor'] == null
            ? null
            : DateTime.parse(json['scheduledFor'] as String),
      );
}

/// A pain-level log: one tap on the chronic pain scale
/// (Center for Complex Neurology, EDS & POTS, 1–10), logged
/// from the Log hub's Pain card (2026-12-06).
///
/// Pain lives in its own table on purpose: the 1–10 scale does
/// not fit the symptom severity 0–5 contract, and a pain level
/// must never read as a symptom severity to the pattern
/// detector (severity >= 3 episodes), severity averages, or
/// symptom counts.
class PainEntry {
  const PainEntry({
    required this.id,
    required this.timestamp,
    required this.level,
    this.corrections = const [],
  }) : assert(level >= 1 && level <= 10);

  final String id;
  final DateTime timestamp;

  /// 1–10 on the chronic pain scale (1 = no pain).
  final int level;

  /// In-place corrections (schema v15), oldest first.
  final List<LogCorrection> corrections;

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'level': level,
    'corrections': [for (final c in corrections) c.toJson()],
  };

  factory PainEntry.fromJson(Map<String, dynamic> json) => PainEntry(
    id: json['id'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    level: json['level'] as int,
    corrections: decodeCorrections(json['corrections']),
  );
}

/// The stool-color spectrum (Stool Color Spectrum & Bristol
/// Stool Scale Guide, 2026-12-06), in spectrum order. Stored
/// as these keys — canonical English, like every other stored
/// value — and displayed through AppStrings.stoolColorName, so
/// the UI language never changes what is stored.
const List<String> kStoolColorKeys = [
  'khaki',
  'yellowish',
  'light_brown',
  'classic_brown',
  'dark_brown',
  'olive',
  'deep_green',
  'red',
  'black',
];

/// The flag colors: the ones the guide pairs with clinical
/// guidance (khaki/clay — consult a physician; red/maroon —
/// seek medical evaluation; black — seek prompt medical
/// evaluation). The other colors carry no note; classic brown
/// is the healthy baseline.
const Set<String> kStoolFlagColorKeys = {'khaki', 'red', 'black'};

/// A Bristol stool log: one tap on the Bristol Stool Scale
/// (Types 1–7), optionally paired with a stool color from the
/// guide's spectrum, logged from the Log hub's Bristol card
/// (2026-12-06). Color and type are one entry because the
/// guide records them together as a complete digestive
/// observation; a type tap with no color picked still logs
/// the type on its own.
///
/// Like pain, Bristol lives in its own table: the 1–7 type
/// is not a symptom severity, and the color has no home in
/// the symptom model.
class BristolEntry {
  const BristolEntry({
    required this.id,
    required this.timestamp,
    required this.type,
    this.color,
    this.corrections = const [],
  }) : assert(type >= 1 && type <= 7);

  final String id;
  final DateTime timestamp;

  /// 1–7 on the Bristol Stool Scale.
  final int type;

  /// A [kStoolColorKeys] key, or null when no color was picked.
  final String? color;

  /// In-place corrections (schema v15), oldest first.
  final List<LogCorrection> corrections;

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'type': type,
    'color': color,
    'corrections': [for (final c in corrections) c.toJson()],
  };

  factory BristolEntry.fromJson(Map<String, dynamic> json) => BristolEntry(
    id: json['id'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    type: json['type'] as int,
    color: json['color'] as String?,
    corrections: decodeCorrections(json['corrections']),
  );
}
