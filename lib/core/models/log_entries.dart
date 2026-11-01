/// Core log entry models for Zebra Guardian.
///
/// Plain Dart, JSON-serializable, storage-agnostic. Persistence (Drift +
/// SQLCipher, following the GG_PRO pattern) plugs in behind these models.
library;

class SymptomEntry {
  const SymptomEntry({
    required this.id,
    required this.timestamp,
    required this.symptom,
    required this.severity,
    this.notes = '',
  });

  final String id;
  final DateTime timestamp;
  final String symptom;

  /// 0 = none, 5 = worst. Severity >= 3 counts as a significant episode
  /// for pattern detection.
  final int severity;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toUtc().toIso8601String(),
        'symptom': symptom,
        'severity': severity,
        'notes': notes,
      };

  factory SymptomEntry.fromJson(Map<String, dynamic> json) => SymptomEntry(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        symptom: json['symptom'] as String,
        severity: json['severity'] as int,
        notes: (json['notes'] as String?) ?? '',
      );
}

class MealEntry {
  const MealEntry({
    required this.id,
    required this.timestamp,
    required this.mealType,
    required this.foods,
    required this.glutenFree,
    required this.ateOut,
    this.notes = '',
  });

  final String id;
  final DateTime timestamp;
  final String mealType;
  final List<String> foods;
  final bool glutenFree;
  final bool ateOut;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toUtc().toIso8601String(),
        'mealType': mealType,
        'foods': foods,
        'glutenFree': glutenFree,
        'ateOut': ateOut,
        'notes': notes,
      };

  factory MealEntry.fromJson(Map<String, dynamic> json) => MealEntry(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        mealType: json['mealType'] as String,
        foods: (json['foods'] as List).cast<String>(),
        glutenFree: json['glutenFree'] as bool,
        ateOut: json['ateOut'] as bool,
        notes: (json['notes'] as String?) ?? '',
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
      };

  factory VitalsEntry.fromJson(Map<String, dynamic> json) => VitalsEntry(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        position: (json['position'] as String?) ?? 'Sitting',
        heartRate: json['heartRate'] as int?,
        systolic: json['systolic'] as int?,
        diastolic: json['diastolic'] as int?,
        notes: (json['notes'] as String?) ?? '',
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
  });

  final String id;
  final DateTime timestamp;
  final String name;
  final String dose;
  final String notes;

  /// 'taken' or 'skipped' (medication pack). Older entries and other
  /// callers default to 'taken'.
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toUtc().toIso8601String(),
        'name': name,
        'dose': dose,
        'notes': notes,
        'status': status,
      };

  factory MedicationEntry.fromJson(Map<String, dynamic> json) =>
      MedicationEntry(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        name: json['name'] as String,
        dose: json['dose'] as String,
        notes: (json['notes'] as String?) ?? '',
        status: (json['status'] as String?) ?? 'taken',
      );
}
