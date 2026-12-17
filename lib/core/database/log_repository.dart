import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../../features/billing/entitlement.dart';
import '../../features/care/appointment.dart';
import '../../features/care/care_team.dart';
import '../../features/medications/medication_schedule.dart';
import '../../features/pantry/pantry.dart';
import '../../features/recipes/recipe.dart';
import '../../features/scan/trusted_product.dart';
import '../ids.dart';
import '../models/allergy_profile.dart';
import '../models/document_record.dart';
import '../models/log_entries.dart';
import '../models/product.dart';
import '../models/stored_photo.dart';
import '../patterns/digest.dart';
import '../patterns/pattern_detector.dart';
import '../patterns/streak.dart';
import '../time_utils.dart';
import 'app_database.dart';
import '../../features/companion/companion_models.dart';
import '../../features/companion/companion_repository.dart';
import 'document_repository.dart';
import 'episode_repository.dart';
import 'watch_combiner.dart';

class TodayData {
  const TodayData({
    required this.todaySymptoms,
    required this.todayMeals,
    required this.todayMedications,
    required this.lastSymptom,
    required this.lastMeal,
    required this.streak,
    required this.findings,
    required this.favorites,
    required this.hasHistory,
    required this.recentVitals,
    required this.dueDoses,
    required this.digest,
    this.glutenFreeDays,
    this.lastMedicationLog,
    this.todayPains = const [],
    this.todayBristols = const [],
  });

  final List<SymptomEntry> todaySymptoms;
  final List<MealEntry> todayMeals;
  final List<MedicationEntry> todayMedications;
  final SymptomEntry? lastSymptom;
  final MealEntry? lastMeal;
  final int streak;
  final List<PatternFinding> findings;
  final List<FavoriteItem> favorites;
  final bool hasHistory;

  /// Most recent vitals readings, newest first (up to 5).
  final List<VitalsEntry> recentVitals;

  /// Today's medication due list (medication pack), in time order.
  final List<DueDose> dueDoses;

  /// Whole days since the last logged gluten slip (a meal logged as
  /// not gluten-free), from [StreakCalculator.daysSinceLastGlutenSlip].
  /// Null when no slip has ever been logged. Drives the Today header
  /// pill (v14 design pass); a count only, never a food or med name.
  final int? glutenFreeDays;

  /// The weekly plain-language digest (v17): last-7-days counts and
  /// the top pattern finding, for the Today digest card and the
  /// Doctor Report's digest section.
  final WeeklyDigest digest;

  /// The most recent medication log entry ever, or null when no
  /// medication has ever been logged. Drives the Today med action
  /// card's "last logged" line (2026-12-06 redesign). The
  /// medications stream is newest-first, so this is [medications]
  /// .first when the list is non-empty.
  final MedicationEntry? lastMedicationLog;

  /// Today's pain-level logs, newest first (schema v13).
  final List<PainEntry> todayPains;

  /// Today's Bristol stool logs, newest first (schema v13).
  final List<BristolEntry> todayBristols;
}

/// One trigger on the user's watchlist (MCAS pack). Watched triggers
/// surface as one-tap factor chips in the Log tab.
class WatchedTrigger {
  const WatchedTrigger({
    required this.name,
    required this.category,
    required this.watchedAt,
  });

  final String name;
  final String category;
  final DateTime watchedAt;
}

class InsightsData {
  const InsightsData({
    required this.findings,
    required this.symptomCount,
    required this.mealCount,
    required this.episodeCount,
    required this.weekCounts,
    this.symptoms = const [],
    this.meals = const [],
    this.medications = const [],
  });

  final List<PatternFinding> findings;
  final int symptomCount;
  final int mealCount;
  final int episodeCount;
  final List<int> weekCounts;

  /// Raw entries for the insights engine pack (correlations, clusters,
  /// exposure confidence, medication effectiveness).
  final List<SymptomEntry> symptoms;
  final List<MealEntry> meals;
  final List<MedicationEntry> medications;
}

/// The one door between the UI and the store. Pages speak in core model
/// objects (SymptomEntry, MealEntry, MedicationEntry); the repository
/// translates to and from Drift rows.
class LogRepository {
  LogRepository(this._db);

  final AppDatabase _db;

  EpisodeRepository? _episodeRepository;

  /// The episode layer (schema v11: FlareEpisode + EpisodeMedResponse,
  /// Q12.3/Q12.4). Its data lives in [EpisodeRepository] — a separate
  /// file, per the god-file rule — and this accessor is the one door
  /// the UI uses, so pages never touch the database directly.
  EpisodeRepository get episodeRepository =>
      _episodeRepository ??= EpisodeRepository(_db);

  DocumentRepository? _documentRepository;

  /// The imported-documents domain (schema v12: DocumentRecord).
  /// Its data lives in [DocumentRepository] — a separate file, per
  /// the god-file rule — behind this accessor, like the episode
  /// layer above.
  DocumentRepository get documentRepository =>
      _documentRepository ??= DocumentRepository(_db);

  CompanionRepository? _companionRepository;

  /// The v34 companion layer (sleep, custom trackers, spoons,
  /// weather) behind its own repository, like episodes.
  CompanionRepository get companionRepository =>
      _companionRepository ??= CompanionRepository(_db);

  // Correction audit trail (schema v15, 2026-12-13) -------------------------
  //
  // Editing a past log updates the row in place — same id, same
  // timestamp — so every reader (History, Daily Report, Doctor
  // Report, patterns) uses the corrected values. The update
  // methods below also diff the stored row against the edited
  // entry and append a LogCorrection recording what changed
  // (plus the user's optional note), which the entry surfaces
  // and the printed reports show beside the entry. A save that
  // changes nothing records nothing, unless the user wrote a
  // note, which is kept on its own.

  List<LogFieldChange> _diff(List<(String, String, String)> fields) => [
    for (final (field, from, to) in fields)
      if (from != to) LogFieldChange(field: field, from: from, to: to),
  ];

  List<LogCorrection> _withCorrection(
    List<LogCorrection> existing,
    List<LogFieldChange> changes,
    String note,
  ) {
    if (changes.isEmpty && note.trim().isEmpty) return existing;
    return [
      ...existing,
      LogCorrection(
        at: DateTime.now(),
        changes: changes,
        note: note.trim(),
      ),
    ];
  }

  // Symptoms ---------------------------------------------------------------

  Future<SymptomEntry> logSymptom({
    required String symptom,
    required int severity,
    String notes = '',
    String? photoId,
    DateTime? at,
    String bodySite = '',
    DateTime? startedAt,
    DateTime? endedAt,
  }) async {
    final entry = SymptomEntry(
      id: newId(),
      timestamp: at ?? DateTime.now(),
      symptom: symptom,
      severity: severity,
      notes: notes,
      photoId: photoId,
      bodySite: bodySite,
      startedAt: startedAt,
      endedAt: endedAt,
    );
    await _db
        .into(_db.symptomLogs)
        .insert(
          SymptomLogsCompanion.insert(
            id: entry.id,
            timestamp: entry.timestamp,
            symptom: entry.symptom,
            severity: entry.severity,
            notes: Value(entry.notes),
            photoId: Value(entry.photoId),
            bodySite: Value(entry.bodySite),
            startedAt: Value(entry.startedAt),
            endedAt: Value(entry.endedAt),
          ),
        );
    return entry;
  }

  Future<List<SymptomEntry>> symptoms() async {
    final rows = await (_db.select(
      _db.symptomLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).get();
    return rows
        .map(
          (r) => SymptomEntry(
            id: r.id,
            timestamp: r.timestamp,
            symptom: r.symptom,
            severity: r.severity,
            notes: r.notes,
            photoId: r.photoId,
            corrections: decodeCorrections(r.corrections),
            bodySite: r.bodySite,
            startedAt: r.startedAt,
            endedAt: r.endedAt,
          ),
        )
        .toList();
  }

  Future<void> deleteSymptom(String id) =>
      (_db.delete(_db.symptomLogs)..where((t) => t.id.equals(id))).go();

  /// Corrects a stored symptom entry in place (log result review,
  /// owner spec 2026-12-04): same id and timestamp, new name,
  /// severity, and notes, with the change recorded in the
  /// correction audit trail (schema v15). Returns the entry as
  /// stored, corrections included.
  Future<SymptomEntry> updateSymptomEntry(
    SymptomEntry entry, {
    String correctionNote = '',
  }) async {
    final old = await (_db.select(
      _db.symptomLogs,
    )..where((t) => t.id.equals(entry.id))).getSingleOrNull();
    final corrections = _withCorrection(
      old == null ? entry.corrections : decodeCorrections(old.corrections),
      old == null
          ? const []
          : _diff([
              ('symptom', old.symptom, entry.symptom),
              ('severity', '${old.severity}', '${entry.severity}'),
              ('notes', old.notes, entry.notes),
            ]),
      correctionNote,
    );
    await (_db.update(_db.symptomLogs)..where((t) => t.id.equals(entry.id)))
        .write(
          SymptomLogsCompanion(
            symptom: Value(entry.symptom),
            severity: Value(entry.severity),
            notes: Value(entry.notes),
            corrections: Value(encodeCorrections(corrections)),
            bodySite: Value(entry.bodySite),
            startedAt: Value(entry.startedAt),
            endedAt: Value(entry.endedAt),
            timestamp: Value(entry.timestamp),
          ),
        );
    return SymptomEntry(
      id: entry.id,
      timestamp: entry.timestamp,
      symptom: entry.symptom,
      severity: entry.severity,
      notes: entry.notes,
      photoId: entry.photoId,
      corrections: corrections,
      bodySite: entry.bodySite,
      startedAt: entry.startedAt,
      endedAt: entry.endedAt,
    );
  }

  // Meals ------------------------------------------------------------------

  Future<MealEntry> logMeal({
    required String mealType,
    required List<String> foods,
    required bool glutenFree,
    required bool ateOut,
    String notes = '',
    String? photoId,
    DateTime? at,
  }) async {
    final entry = MealEntry(
      id: newId(),
      timestamp: at ?? DateTime.now(),
      mealType: mealType,
      foods: foods,
      glutenFree: glutenFree,
      ateOut: ateOut,
      notes: notes,
      photoId: photoId,
    );
    await _db
        .into(_db.mealLogs)
        .insert(
          MealLogsCompanion.insert(
            id: entry.id,
            timestamp: entry.timestamp,
            mealType: entry.mealType,
            foods: jsonEncode(entry.foods),
            glutenFree: Value(entry.glutenFree),
            ateOut: Value(entry.ateOut),
            notes: Value(entry.notes),
            photoId: Value(entry.photoId),
          ),
        );
    return entry;
  }

  Future<List<MealEntry>> meals() async {
    final rows = await (_db.select(
      _db.mealLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).get();
    return rows
        .map(
          (r) => MealEntry(
            id: r.id,
            timestamp: r.timestamp,
            mealType: r.mealType,
            foods: (jsonDecode(r.foods) as List).cast<String>(),
            glutenFree: r.glutenFree,
            ateOut: r.ateOut,
            notes: r.notes,
            photoId: r.photoId,
            corrections: decodeCorrections(r.corrections),
          ),
        )
        .toList();
  }

  Future<void> deleteMeal(String id) =>
      (_db.delete(_db.mealLogs)..where((t) => t.id.equals(id))).go();

  /// Corrects a stored meal entry in place (log result review,
  /// 2026-12-04): same id and timestamp, new meal type, foods,
  /// flags, and notes, with the change recorded (schema v15).
  Future<MealEntry> updateMealEntry(
    MealEntry entry, {
    String correctionNote = '',
  }) async {
    final old = await (_db.select(
      _db.mealLogs,
    )..where((t) => t.id.equals(entry.id))).getSingleOrNull();
    final corrections = _withCorrection(
      old == null ? entry.corrections : decodeCorrections(old.corrections),
      old == null
          ? const []
          : _diff([
              ('mealType', old.mealType, entry.mealType),
              (
                'foods',
                (jsonDecode(old.foods) as List).cast<String>().join(', '),
                entry.foods.join(', '),
              ),
              ('glutenFree', '${old.glutenFree}', '${entry.glutenFree}'),
              ('ateOut', '${old.ateOut}', '${entry.ateOut}'),
              ('notes', old.notes, entry.notes),
            ]),
      correctionNote,
    );
    await (_db.update(_db.mealLogs)..where((t) => t.id.equals(entry.id)))
        .write(
          MealLogsCompanion(
            mealType: Value(entry.mealType),
            foods: Value(jsonEncode(entry.foods)),
            glutenFree: Value(entry.glutenFree),
            ateOut: Value(entry.ateOut),
            notes: Value(entry.notes),
            corrections: Value(encodeCorrections(corrections)),
          ),
        );
    return MealEntry(
      id: entry.id,
      timestamp: entry.timestamp,
      mealType: entry.mealType,
      foods: entry.foods,
      glutenFree: entry.glutenFree,
      ateOut: entry.ateOut,
      notes: entry.notes,
      photoId: entry.photoId,
      corrections: corrections,
    );
  }

  // Medications --------------------------------------------------------------

  /// Logs a medication. [scheduledFor] is the due-list dose the
  /// tap answers, when it was tapped on a scheduled row: the
  /// entry binds to that dose however late the tap is, while
  /// its timestamp stays the actual tap time (2026-12-13).
  /// Tapping the same dose with the same status twice logs
  /// once — the existing entry comes back — so a late dose can
  /// never be duplicated by a second tap.
  Future<MedicationEntry> logMedication({
    required String name,
    required String dose,
    String notes = '',
    String status = 'taken',
    String? photoId,
    DateTime? at,
    DateTime? scheduledFor,
  }) async {
    if (scheduledFor != null) {
      final existing = await medications();
      for (final e in existing) {
        if (e.name.toLowerCase() == name.toLowerCase() &&
            e.status == status &&
            e.scheduledFor != null &&
            e.scheduledFor!.isAtSameMomentAs(scheduledFor)) {
          return e;
        }
      }
    }
    final entry = MedicationEntry(
      id: newId(),
      timestamp: at ?? DateTime.now(),
      name: name,
      dose: dose,
      notes: notes,
      status: status,
      photoId: photoId,
      scheduledFor: scheduledFor,
    );
    await _db
        .into(_db.medicationLogs)
        .insert(
          MedicationLogsCompanion.insert(
            id: entry.id,
            timestamp: entry.timestamp,
            name: entry.name,
            dose: entry.dose,
            notes: Value(entry.notes),
            status: Value(entry.status),
            photoId: Value(entry.photoId),
            scheduledFor: Value(entry.scheduledFor),
          ),
        );
    return entry;
  }

  /// Bulk mark-taken (owner request, 2026-12-04): logs every dose
  /// that is due at [now] — scheduled time reached, no taken or
  /// skipped log yet — as taken, and returns how many were logged.
  /// A dose already logged taken is never duplicated (it computes
  /// as taken, not due), a dose the user marked skipped stays
  /// skipped, and upcoming doses are untouched. Each entry is
  /// stamped at its scheduled time, so the due-list matcher binds
  /// it to that dose and a second press logs nothing.
  Future<int> logAllDueMedicationsTaken({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final schedules = await medicationSchedules();
    final logs = await medications();
    final due = computeDueList(
      schedules: schedules,
      medicationLogs: logs,
      now: at,
    ).where((dose) => dose.state == DoseState.due).toList();
    for (final dose in due) {
      await logMedication(
        name: dose.schedule.name,
        dose: dose.schedule.dose,
        status: 'taken',
        at: dose.scheduledAt,
        scheduledFor: dose.scheduledAt,
      );
    }
    return due.length;
  }

  Future<List<MedicationEntry>> medications() async {
    final rows = await (_db.select(
      _db.medicationLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).get();
    return rows
        .map(
          (r) => MedicationEntry(
            id: r.id,
            timestamp: r.timestamp,
            name: r.name,
            dose: r.dose,
            notes: r.notes,
            status: r.status,
            photoId: r.photoId,
            corrections: decodeCorrections(r.corrections),
            scheduledFor: r.scheduledFor,
          ),
        )
        .toList();
  }

  Future<void> deleteMedication(String id) =>
      (_db.delete(_db.medicationLogs)..where((t) => t.id.equals(id))).go();

  /// Corrects a stored medication entry in place (log result
  /// review, 2026-12-04): same id and timestamp, new name, dose,
  /// status, and notes — e.g. a dose the voice log marked taken
  /// that was actually skipped — with the change recorded
  /// (schema v15). The scheduled-dose binding is kept.
  Future<MedicationEntry> updateMedicationEntry(
    MedicationEntry entry, {
    String correctionNote = '',
  }) async {
    final old = await (_db.select(
      _db.medicationLogs,
    )..where((t) => t.id.equals(entry.id))).getSingleOrNull();
    final corrections = _withCorrection(
      old == null ? entry.corrections : decodeCorrections(old.corrections),
      old == null
          ? const []
          : _diff([
              ('name', old.name, entry.name),
              ('dose', old.dose, entry.dose),
              ('status', old.status, entry.status),
              ('notes', old.notes, entry.notes),
            ]),
      correctionNote,
    );
    await (_db.update(_db.medicationLogs)..where((t) => t.id.equals(entry.id)))
        .write(
          MedicationLogsCompanion(
            name: Value(entry.name),
            dose: Value(entry.dose),
            status: Value(entry.status),
            notes: Value(entry.notes),
            corrections: Value(encodeCorrections(corrections)),
          ),
        );
    return MedicationEntry(
      id: entry.id,
      timestamp: entry.timestamp,
      name: entry.name,
      dose: entry.dose,
      notes: entry.notes,
      status: entry.status,
      photoId: entry.photoId,
      corrections: corrections,
      scheduledFor: entry.scheduledFor ?? old?.scheduledFor,
    );
  }

  // Vitals -----------------------------------------------------------------

  Future<VitalsEntry> logVitals({
    required String position,
    int? heartRate,
    int? systolic,
    int? diastolic,
    String notes = '',
    String? photoId,
    DateTime? at,
  }) async {
    final entry = VitalsEntry(
      id: newId(),
      timestamp: at ?? DateTime.now(),
      position: position,
      heartRate: heartRate,
      systolic: systolic,
      diastolic: diastolic,
      notes: notes,
      photoId: photoId,
    );
    await _db
        .into(_db.vitalLogs)
        .insert(
          VitalLogsCompanion.insert(
            id: entry.id,
            timestamp: entry.timestamp,
            position: Value(entry.position),
            heartRate: Value(entry.heartRate),
            systolic: Value(entry.systolic),
            diastolic: Value(entry.diastolic),
            notes: Value(entry.notes),
            photoId: Value(entry.photoId),
          ),
        );
    return entry;
  }

  Future<List<VitalsEntry>> vitals() async {
    final rows = await (_db.select(
      _db.vitalLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).get();
    return rows.map(_vitalsFromRow).toList();
  }

  Future<void> deleteVitals(String id) =>
      (_db.delete(_db.vitalLogs)..where((t) => t.id.equals(id))).go();

  /// Corrects a stored vitals entry in place (edit logs, owner
  /// request 2026-12-07): same id and timestamp, new position,
  /// readings, and notes, with the change recorded (schema v15).
  Future<VitalsEntry> updateVitalsEntry(
    VitalsEntry entry, {
    String correctionNote = '',
  }) async {
    final old = await (_db.select(
      _db.vitalLogs,
    )..where((t) => t.id.equals(entry.id))).getSingleOrNull();
    String num(int? v) => v?.toString() ?? '';
    final corrections = _withCorrection(
      old == null ? entry.corrections : decodeCorrections(old.corrections),
      old == null
          ? const []
          : _diff([
              ('position', old.position, entry.position),
              ('heartRate', num(old.heartRate), num(entry.heartRate)),
              ('systolic', num(old.systolic), num(entry.systolic)),
              ('diastolic', num(old.diastolic), num(entry.diastolic)),
              ('notes', old.notes, entry.notes),
            ]),
      correctionNote,
    );
    await (_db.update(_db.vitalLogs)..where((t) => t.id.equals(entry.id)))
        .write(
          VitalLogsCompanion(
            position: Value(entry.position),
            heartRate: Value(entry.heartRate),
            systolic: Value(entry.systolic),
            diastolic: Value(entry.diastolic),
            notes: Value(entry.notes),
            corrections: Value(encodeCorrections(corrections)),
          ),
        );
    return VitalsEntry(
      id: entry.id,
      timestamp: entry.timestamp,
      position: entry.position,
      heartRate: entry.heartRate,
      systolic: entry.systolic,
      diastolic: entry.diastolic,
      notes: entry.notes,
      photoId: entry.photoId,
      corrections: corrections,
    );
  }

  VitalsEntry _vitalsFromRow(VitalLog row) => VitalsEntry(
    id: row.id,
    timestamp: row.timestamp,
    position: row.position,
    heartRate: row.heartRate,
    systolic: row.systolic,
    diastolic: row.diastolic,
    notes: row.notes,
    photoId: row.photoId,
    corrections: decodeCorrections(row.corrections),
  );

  Stream<List<VitalsEntry>> watchVitals() {
    return (_db.select(_db.vitalLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
        .watch()
        .map((rows) => rows.map(_vitalsFromRow).toList());
  }

  // Pain scale (schema v13) --------------------------------------------------
  //
  // One tap on the chronic pain scale is one row. The 1–10 level
  // is stored as-is; it is never a symptom severity, so the
  // pattern detector, symptom counts, and severity averages
  // never see it.

  Future<PainEntry> logPain({required int level, DateTime? at}) async {
    assert(level >= 1 && level <= 10);
    final entry = PainEntry(
      id: newId(),
      timestamp: at ?? DateTime.now(),
      level: level,
    );
    await _db
        .into(_db.painLogs)
        .insert(
          PainLogsCompanion.insert(
            id: entry.id,
            timestamp: entry.timestamp,
            level: entry.level,
          ),
        );
    return entry;
  }

  Future<List<PainEntry>> pains() async {
    final rows = await (_db.select(
      _db.painLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).get();
    return rows
        .map(
          (r) => PainEntry(
            id: r.id,
            timestamp: r.timestamp,
            level: r.level,
            corrections: decodeCorrections(r.corrections),
          ),
        )
        .toList();
  }

  Future<void> deletePain(String id) =>
      (_db.delete(_db.painLogs)..where((t) => t.id.equals(id))).go();

  /// Corrects a stored pain entry in place (log result review,
  /// 2026-12-06): same id and timestamp, new level, with the
  /// change recorded (schema v15).
  Future<PainEntry> updatePainEntry(
    PainEntry entry, {
    String correctionNote = '',
  }) async {
    final old = await (_db.select(
      _db.painLogs,
    )..where((t) => t.id.equals(entry.id))).getSingleOrNull();
    final corrections = _withCorrection(
      old == null ? entry.corrections : decodeCorrections(old.corrections),
      old == null
          ? const []
          : _diff([('level', '${old.level}', '${entry.level}')]),
      correctionNote,
    );
    await (_db.update(_db.painLogs)..where((t) => t.id.equals(entry.id)))
        .write(
          PainLogsCompanion(
            level: Value(entry.level),
            corrections: Value(encodeCorrections(corrections)),
          ),
        );
    return PainEntry(
      id: entry.id,
      timestamp: entry.timestamp,
      level: entry.level,
      corrections: corrections,
    );
  }

  Stream<List<PainEntry>> watchPains() {
    return (_db.select(
      _db.painLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).watch().map(
      (rows) => rows
          .map(
            (r) => PainEntry(
            id: r.id,
            timestamp: r.timestamp,
            level: r.level,
            corrections: decodeCorrections(r.corrections),
          ),
          )
          .toList(),
    );
  }

  // Bristol stool scale (schema v13) ------------------------------------------
  //
  // One tap on a Bristol type row is one row, carrying the type
  // and the stool color picked at the time (null when none was
  // picked — a type tap never waits on the color). Like pain,
  // the 1–7 type is stored as-is and never reads as a symptom
  // severity.

  Future<BristolEntry> logBristol({
    required int type,
    String? color,
    DateTime? at,
  }) async {
    assert(type >= 1 && type <= 7);
    final entry = BristolEntry(
      id: newId(),
      timestamp: at ?? DateTime.now(),
      type: type,
      color: color,
    );
    await _db
        .into(_db.bristolLogs)
        .insert(
          BristolLogsCompanion.insert(
            id: entry.id,
            timestamp: entry.timestamp,
            type: entry.type,
            color: Value(entry.color),
          ),
        );
    return entry;
  }

  Future<List<BristolEntry>> bristols() async {
    final rows = await (_db.select(
      _db.bristolLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).get();
    return rows
        .map(
          (r) => BristolEntry(
            id: r.id,
            timestamp: r.timestamp,
            type: r.type,
            color: r.color,
            corrections: decodeCorrections(r.corrections),
          ),
        )
        .toList();
  }

  Future<void> deleteBristol(String id) =>
      (_db.delete(_db.bristolLogs)..where((t) => t.id.equals(id))).go();

  /// Corrects a stored Bristol entry in place (log result review,
  /// 2026-12-06): same id and timestamp, new type and color,
  /// with the change recorded (schema v15).
  Future<BristolEntry> updateBristolEntry(
    BristolEntry entry, {
    String correctionNote = '',
  }) async {
    final old = await (_db.select(
      _db.bristolLogs,
    )..where((t) => t.id.equals(entry.id))).getSingleOrNull();
    final corrections = _withCorrection(
      old == null ? entry.corrections : decodeCorrections(old.corrections),
      old == null
          ? const []
          : _diff([
              ('type', '${old.type}', '${entry.type}'),
              ('color', old.color ?? '', entry.color ?? ''),
            ]),
      correctionNote,
    );
    await (_db.update(_db.bristolLogs)..where((t) => t.id.equals(entry.id)))
        .write(
          BristolLogsCompanion(
            type: Value(entry.type),
            color: Value(entry.color),
            corrections: Value(encodeCorrections(corrections)),
          ),
        );
    return BristolEntry(
      id: entry.id,
      timestamp: entry.timestamp,
      type: entry.type,
      color: entry.color,
      corrections: corrections,
    );
  }

  Stream<List<BristolEntry>> watchBristols() {
    return (_db.select(
      _db.bristolLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).watch().map(
      (rows) => rows
          .map(
            (r) => BristolEntry(
              id: r.id,
              timestamp: r.timestamp,
              type: r.type,
              color: r.color,
              corrections: decodeCorrections(r.corrections),
            ),
          )
          .toList(),
    );
  }

  // Watched triggers (MCAS watchlist) ----------------------------------------

  Future<List<WatchedTrigger>> watchedTriggers() async {
    final rows = await (_db.select(
      _db.watchedTriggerRows,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
    return rows
        .map(
          (r) => WatchedTrigger(
            name: r.name,
            category: r.category,
            watchedAt: r.watchedAt,
          ),
        )
        .toList();
  }

  /// Adds or removes a trigger from the watchlist.
  Future<void> setTriggerWatched({
    required String name,
    required String category,
    required bool watched,
  }) async {
    if (watched) {
      await _db
          .into(_db.watchedTriggerRows)
          .insertOnConflictUpdate(
            WatchedTriggerRowsCompanion.insert(
              name: name,
              category: Value(category),
              watchedAt: DateTime.now(),
            ),
          );
    } else {
      await (_db.delete(
        _db.watchedTriggerRows,
      )..where((t) => t.name.equals(name))).go();
    }
  }

  Stream<List<WatchedTrigger>> watchWatchedTriggers() {
    return (_db.select(
      _db.watchedTriggerRows,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).watch().map(
      (rows) => rows
          .map(
            (r) => WatchedTrigger(
              name: r.name,
              category: r.category,
              watchedAt: r.watchedAt,
            ),
          )
          .toList(),
    );
  }

  // Allergy profile ----------------------------------------------------------

  /// The stored profile, or the celiac default (gluten + wheat) when
  /// the user has not set one up yet.
  Future<AllergyProfile> profile() async {
    final row = await (_db.select(
      _db.allergyProfileRows,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (row == null) return AllergyProfile.defaults();
    return AllergyProfile(
      packId: row.packId,
      allergenKeys: (jsonDecode(row.allergens) as List).cast<String>().toSet(),
      customAllergens: (jsonDecode(row.customAllergens) as List).cast<String>(),
    );
  }

  Future<void> saveProfile(AllergyProfile profile) async {
    await _db
        .into(_db.allergyProfileRows)
        .insertOnConflictUpdate(
          AllergyProfileRowsCompanion.insert(
            id: const Value(1),
            packId: Value(profile.packId),
            allergens: Value(jsonEncode(profile.allergenKeys.toList())),
            customAllergens: Value(jsonEncode(profile.customAllergens)),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  // Product cache --------------------------------------------------------------

  Future<CachedProduct?> cachedProduct(String barcode) async {
    final row = await (_db.select(
      _db.productCacheRows,
    )..where((t) => t.barcode.equals(barcode))).getSingleOrNull();
    if (row == null) return null;
    return CachedProduct(
      barcode: row.barcode,
      name: row.name,
      brands: row.brands,
      label: LabelData(
        ingredientsText: row.ingredientsText,
        allergenKeys: (jsonDecode(row.allergenKeys) as List)
            .cast<String>()
            .toSet(),
        traceKeys: (jsonDecode(row.traceKeys) as List).cast<String>().toSet(),
        hasAllergenData: row.hasAllergenData,
      ),
      fetchedAt: row.fetchedAt,
    );
  }

  Future<void> cacheProduct(CachedProduct product) async {
    await _db
        .into(_db.productCacheRows)
        .insertOnConflictUpdate(
          ProductCacheRowsCompanion.insert(
            barcode: product.barcode,
            name: Value(product.name),
            brands: Value(product.brands),
            ingredientsText: Value(product.label.ingredientsText),
            allergenKeys: Value(
              jsonEncode(product.label.allergenKeys.toList()),
            ),
            traceKeys: Value(jsonEncode(product.label.traceKeys.toList())),
            hasAllergenData: Value(product.label.hasAllergenData),
            fetchedAt: product.fetchedAt,
          ),
        );
  }

  // Trusted products (my-safe-foods, v16) -------------------------------------

  TrustedProduct _trustedFromRow(TrustedProductRow row) => TrustedProduct(
    barcode: row.barcode,
    name: row.name,
    markedAt: row.markedAt,
    verdictLevel: row.verdictLevel,
    fingerprint: row.fingerprint,
  );

  Future<TrustedProduct?> trustedProduct(String barcode) async {
    final row = await (_db.select(
      _db.trustedProductRows,
    )..where((t) => t.barcode.equals(barcode))).getSingleOrNull();
    return row == null ? null : _trustedFromRow(row);
  }

  /// Marks (or re-marks) a product as trusted by the user, bound to
  /// the label data behind the current verdict by its fingerprint.
  Future<TrustedProduct> trustProduct({
    required CachedProduct product,
    required String verdictLevel,
    DateTime? at,
  }) async {
    final trusted = TrustedProduct(
      barcode: product.barcode,
      name: product.displayName,
      markedAt: at ?? DateTime.now(),
      verdictLevel: verdictLevel,
      fingerprint: labelDataFingerprint(product.label),
    );
    await _db
        .into(_db.trustedProductRows)
        .insertOnConflictUpdate(
          TrustedProductRowsCompanion.insert(
            barcode: trusted.barcode,
            name: Value(trusted.name),
            markedAt: trusted.markedAt,
            verdictLevel: Value(trusted.verdictLevel),
            fingerprint: Value(trusted.fingerprint),
          ),
        );
    return trusted;
  }

  Future<void> untrustProduct(String barcode) => (_db.delete(
    _db.trustedProductRows,
  )..where((t) => t.barcode.equals(barcode))).go();

  Future<List<TrustedProduct>> trustedProducts() async {
    final rows = await (_db.select(
      _db.trustedProductRows,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
    return rows.map(_trustedFromRow).toList();
  }

  Stream<List<TrustedProduct>> watchTrustedProducts() {
    return (_db.select(_db.trustedProductRows)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch()
        .map((rows) => rows.map(_trustedFromRow).toList());
  }

  // Care team (v16 change set 3) -----------------------------------------------

  CareTeamMember _careTeamFromRow(CareTeamRow row) => CareTeamMember(
    id: row.id,
    name: row.name,
    role: row.role,
    contact: row.contact,
    createdAt: row.createdAt,
  );

  Future<CareTeamMember> addCareTeamMember({
    required String name,
    String role = '',
    String contact = '',
  }) async {
    final member = CareTeamMember(
      id: newId(),
      name: name,
      role: role,
      contact: contact,
      createdAt: DateTime.now(),
    );
    await _db
        .into(_db.careTeamRows)
        .insert(
          CareTeamRowsCompanion.insert(
            id: member.id,
            name: member.name,
            role: Value(member.role),
            contact: Value(member.contact),
            createdAt: member.createdAt,
          ),
        );
    return member;
  }

  Future<List<CareTeamMember>> careTeamMembers() async {
    final rows = await (_db.select(
      _db.careTeamRows,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
    return rows.map(_careTeamFromRow).toList();
  }

  Future<void> deleteCareTeamMember(String id) =>
      (_db.delete(_db.careTeamRows)..where((t) => t.id.equals(id))).go();

  Stream<List<CareTeamMember>> watchCareTeamMembers() {
    return (_db.select(_db.careTeamRows)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch()
        .map((rows) => rows.map(_careTeamFromRow).toList());
  }

  Future<void> updateCareTeamMember(CareTeamMember member) =>
      (_db.update(
        _db.careTeamRows,
      )..where((t) => t.id.equals(member.id))).write(
        CareTeamRowsCompanion(
          name: Value(member.name),
          role: Value(member.role),
          contact: Value(member.contact),
        ),
      );

  // Appointments (owner request, 2026-12-09) --------------------------------

  Appointment _appointmentFromRow(AppointmentRow row) => Appointment(
    id: row.id,
    title: row.title,
    providerName: row.providerName,
    startsAt: row.startsAt,
    location: row.location,
    notes: row.notes,
    createdAt: row.createdAt,
  );

  Future<Appointment> addAppointment({
    String title = '',
    String providerName = '',
    required DateTime startsAt,
    String location = '',
    String notes = '',
  }) async {
    final appointment = Appointment(
      id: newId(),
      title: title,
      providerName: providerName,
      startsAt: startsAt,
      location: location,
      notes: notes,
      createdAt: DateTime.now(),
    );
    await _db
        .into(_db.appointmentRows)
        .insert(
          AppointmentRowsCompanion.insert(
            id: appointment.id,
            title: Value(appointment.title),
            providerName: Value(appointment.providerName),
            startsAt: appointment.startsAt,
            location: Value(appointment.location),
            notes: Value(appointment.notes),
            createdAt: appointment.createdAt,
          ),
        );
    return appointment;
  }

  Future<void> updateAppointment(Appointment appointment) =>
      (_db.update(
        _db.appointmentRows,
      )..where((t) => t.id.equals(appointment.id))).write(
        AppointmentRowsCompanion(
          title: Value(appointment.title),
          providerName: Value(appointment.providerName),
          startsAt: Value(appointment.startsAt),
          location: Value(appointment.location),
          notes: Value(appointment.notes),
        ),
      );

  Future<void> deleteAppointment(String id) =>
      (_db.delete(_db.appointmentRows)..where((t) => t.id.equals(id))).go();

  Future<List<Appointment>> appointments() async {
    final rows = await (_db.select(
      _db.appointmentRows,
    )..orderBy([(t) => OrderingTerm.asc(t.startsAt)])).get();
    return rows.map(_appointmentFromRow).toList();
  }

  Stream<List<Appointment>> watchAppointments() {
    return (_db.select(_db.appointmentRows)
          ..orderBy([(t) => OrderingTerm.asc(t.startsAt)]))
        .watch()
        .map((rows) => rows.map(_appointmentFromRow).toList());
  }

  // Favorites -------------------------------------------------------------------

  Future<FavoriteItem> addFavorite({
    required String kind,
    required String label,
    required Map<String, dynamic> payload,
  }) async {
    final item = FavoriteItem(
      id: newId(),
      kind: kind,
      label: label,
      payload: payload,
      createdAt: DateTime.now(),
    );
    await _db
        .into(_db.favoriteRows)
        .insert(
          FavoriteRowsCompanion.insert(
            id: item.id,
            kind: item.kind,
            label: item.label,
            payload: jsonEncode(item.payload),
            createdAt: item.createdAt,
          ),
        );
    return item;
  }

  Future<List<FavoriteItem>> favorites() async {
    final rows = await (_db.select(
      _db.favoriteRows,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
    return rows
        .map(
          (r) => FavoriteItem(
            id: r.id,
            kind: r.kind,
            label: r.label,
            payload: (jsonDecode(r.payload) as Map).cast<String, dynamic>(),
            createdAt: r.createdAt,
          ),
        )
        .toList();
  }

  Future<void> deleteFavorite(String id) =>
      (_db.delete(_db.favoriteRows)..where((t) => t.id.equals(id))).go();

  // Pantry -------------------------------------------------------------------

  PantryItem _pantryFromRow(PantryItemRow row) => PantryItem(
    id: row.id,
    name: row.name,
    quantity: row.quantity,
    barcode: row.barcode,
    expiryDate: row.expiryDate,
    addedAt: row.addedAt,
    category: row.category,
  );

  Future<PantryItem> addPantryItem({
    required String name,
    double quantity = 1,
    String? barcode,
    DateTime? expiryDate,
    DateTime? at,
    String category = 'Other',
  }) async {
    final item = PantryItem(
      id: newId(),
      name: name,
      quantity: quantity,
      barcode: barcode,
      expiryDate: expiryDate,
      addedAt: at ?? DateTime.now(),
      category: category,
    );
    await _db
        .into(_db.pantryItemRows)
        .insert(
          PantryItemRowsCompanion.insert(
            id: item.id,
            name: item.name,
            quantity: Value(item.quantity),
            barcode: Value(item.barcode),
            expiryDate: Value(item.expiryDate),
            addedAt: item.addedAt,
            category: Value(item.category),
          ),
        );
    return item;
  }

  /// Adds [delta] to an item's quantity (may go negative in the call;
  /// the stored quantity never drops below zero).
  Future<void> adjustPantryQuantity(String id, double delta) async {
    final row = await (_db.select(
      _db.pantryItemRows,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    final next = (row.quantity + delta).clamp(0, 1e9).toDouble();
    await (_db.update(_db.pantryItemRows)..where((t) => t.id.equals(id))).write(
      PantryItemRowsCompanion(quantity: Value(next)),
    );
  }

  /// One-tap Use: one unit of the item was used. The floor is the
  /// adjustPantryQuantity clamp, so using the last unit lands on
  /// zero, which puts the item on the (derived) shopping list.
  Future<void> usePantryItem(String id) => adjustPantryQuantity(id, -1);

  /// Marks a low-stock item bought from the shopping list: its
  /// quantity goes back above the low-stock threshold, so the
  /// derived shopping list drops it on the next read. Items already
  /// above the threshold, and unknown ids, are left alone.
  Future<void> restockPantryItem(String id) async {
    final row = await (_db.select(
      _db.pantryItemRows,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null || row.quantity > kPantryLowStockThreshold) return;
    await (_db.update(_db.pantryItemRows)..where((t) => t.id.equals(id))).write(
      PantryItemRowsCompanion(quantity: Value(kPantryLowStockThreshold + 1)),
    );
  }

  /// Files one confirmed receipt line into the pantry: an item
  /// whose name matches (trimmed, case-insensitive) gains the
  /// bought quantity — which also clears it from the derived
  /// shopping list — and a new name is added as a new item.
  Future<void> addReceiptLineToPantry({
    required String name,
    required double quantity,
  }) async {
    final wanted = name.trim().toLowerCase();
    if (wanted.isEmpty) return;
    final rows = await _db.select(_db.pantryItemRows).get();
    for (final row in rows) {
      if (row.name.trim().toLowerCase() == wanted) {
        await adjustPantryQuantity(row.id, quantity);
        return;
      }
    }
    await addPantryItem(name: name.trim(), quantity: quantity);
  }

  Future<void> updatePantryItem(PantryItem item) async {
    await (_db.update(
      _db.pantryItemRows,
    )..where((t) => t.id.equals(item.id))).write(
      PantryItemRowsCompanion(
        name: Value(item.name),
        quantity: Value(item.quantity),
        barcode: Value(item.barcode),
        expiryDate: Value(item.expiryDate),
        category: Value(item.category),
      ),
    );
  }

  Future<void> deletePantryItem(String id) =>
      (_db.delete(_db.pantryItemRows)..where((t) => t.id.equals(id))).go();

  Future<List<PantryItem>> pantryItems() async {
    final rows = await (_db.select(
      _db.pantryItemRows,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
    return rows.map(_pantryFromRow).toList();
  }

  /// Whether any pantry item carries [barcode]: the scan
  /// path's membership question, answered with a targeted
  /// select in the cachedProduct/trustedProduct pattern
  /// instead of loading the whole pantry (F5, 2026-11-10).
  Future<bool> pantryContainsBarcode(String barcode) async {
    final row = await (_db.select(
      _db.pantryItemRows,
    )..where((t) => t.barcode.equals(barcode))).getSingleOrNull();
    return row != null;
  }

  Stream<List<PantryItem>> watchPantryItems() {
    return (_db.select(_db.pantryItemRows)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch()
        .map((rows) => rows.map(_pantryFromRow).toList());
  }

  // App settings ---------------------------------------------------------------

  Future<String?> getSetting(String key) async {
    final row = await (_db.select(
      _db.appSettingsRows,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) async {
    await _db
        .into(_db.appSettingsRows)
        .insertOnConflictUpdate(
          AppSettingsRowsCompanion.insert(key: key, value: Value(value)),
        );
  }

  Stream<String?> watchSetting(String key) {
    return (_db.select(_db.appSettingsRows)..where((t) => t.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }

  /// The persisted active-pack set (T1, scope §4.2): the condition
  /// packs the user has toggled on in the real app, under
  /// [kActivePackIdsKey]. [primaryPackId] is the profile's
  /// [AllergyProfile.packId]; on first read for an existing user
  /// the set is `{primaryPackId}`, so nothing the user already had
  /// is lost. Reads and writes here stay in this store's settings
  /// table: in the demo store this is the demo session's own set,
  /// in the real store it is the real set, and neither can leak
  /// into the other.
  Future<ActivePackSet> getActivePackSet(String primaryPackId) async {
    final raw = await getSetting(kActivePackIdsKey);
    return ActivePackSet.fromSettings(
      packIdsRaw: raw,
      primaryPackId: primaryPackId,
    );
  }

  Future<void> setActivePackSet(ActivePackSet set) async {
    await setSetting(kActivePackIdsKey, set.encoded);
  }

  // Stored photos (schema v9) ------------------------------------------------
  //
  // Only the metadata lives here; the bytes are files managed by
  // PhotoStore. The shapes mirror StoredPhoto's JSON so backups carry
  // the same records.

  StoredPhoto _photoFromRow(PhotoRow row) => StoredPhoto(
    id: row.id,
    fileName: row.fileName,
    byteSize: row.byteSize,
    createdAt: row.createdAt,
  );

  Future<void> addPhotoRow(StoredPhoto photo) async {
    await _db
        .into(_db.photoRows)
        .insertOnConflictUpdate(
          PhotoRowsCompanion.insert(
            id: photo.id,
            fileName: photo.fileName,
            byteSize: photo.byteSize,
            createdAt: photo.createdAt,
          ),
        );
  }

  Future<StoredPhoto?> photoRow(String id) async {
    final row = await (_db.select(
      _db.photoRows,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _photoFromRow(row);
  }

  Future<List<StoredPhoto>> photoRows() async {
    final rows = await (_db.select(
      _db.photoRows,
    )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
    return rows.map(_photoFromRow).toList();
  }

  Future<void> deletePhotoRow(String id) =>
      (_db.delete(_db.photoRows)..where((t) => t.id.equals(id))).go();

  // Network-call ledger (privacy receipt, v17) ---------------------------------
  //
  // One row per network call the app makes, written by the code that
  // makes the call. The ledger starts empty at v17 and never claims
  // history from before it existed.

  Future<void> recordNetworkCall({
    required String endpointClass,
    required String detail,
    required String outcome,
    int? responseBytes,
    DateTime? at,
  }) async {
    await _db
        .into(_db.networkCallRows)
        .insert(
          NetworkCallRowsCompanion.insert(
            id: newId(),
            at: at ?? DateTime.now(),
            endpointClass: endpointClass,
            detail: Value(detail),
            outcome: Value(outcome),
            responseBytes: Value(responseBytes),
          ),
        );
  }

  Future<List<NetworkCallRow>> networkCalls() async {
    return (_db.select(
      _db.networkCallRows,
    )..orderBy([(t) => OrderingTerm.desc(t.at)])).get();
  }

  Stream<List<NetworkCallRow>> watchNetworkCalls() {
    return (_db.select(
      _db.networkCallRows,
    )..orderBy([(t) => OrderingTerm.desc(t.at)])).watch();
  }

  // Backup dump and restore --------------------------------------------------
  //
  // Whole-store serialization for the encrypted backup (device
  // transfer). Dump speaks in the core models' JSON shapes, never raw
  // rows, so a backup stays readable across schema versions that keep
  // the model fields.

  Future<Map<String, dynamic>> dumpAllData() async {
    // All reads are independent; run them in parallel for a fast backup
    // export. The profile row is fetched first because its shape affects
    // the dump format; the remaining reads share two typed record waits.
    final profileRow = await (_db.select(
      _db.allergyProfileRows,
    )..where((t) => t.id.equals(1))).getSingleOrNull();

    final batchA = (
      symptoms(),
      meals(),
      medications(),
      vitals(),
      // Raw rows, no model mapping.
      _db.select(_db.productCacheRows).get(),
      favorites(),
      watchedTriggers(),
      pantryItems(),
      medicationSchedules(),
    );
    final batchC = (pains(), bristols());
    final batchB = (
      recipes(),
      trustedProducts(),
      careTeamMembers(),
      photoRows(),
    );
    final (
      symptomList,
      mealList,
      medList,
      vitalList,
      cacheRows,
      favoriteList,
      triggerList,
      pantryList,
      scheduleList,
    ) = await batchA.wait;
    final (painList, bristolList) = await batchC.wait;
    final (recipeList, trustedList, careTeamList, photoList) =
        await batchB.wait;
    final documentList = await documentRepository.documents();

    return {
      'symptoms': [for (final e in symptomList) e.toJson()],
      'meals': [for (final e in mealList) e.toJson()],
      'medications': [for (final e in medList) e.toJson()],
      'vitals': [for (final e in vitalList) e.toJson()],
      'pains': [for (final e in painList) e.toJson()],
      'bristols': [for (final e in bristolList) e.toJson()],
      'profile': profileRow == null
          ? null
          : {
              'packId': profileRow.packId,
              'allergenKeys': (jsonDecode(profileRow.allergens) as List)
                  .cast<String>(),
              'customAllergens':
                  (jsonDecode(profileRow.customAllergens) as List)
                      .cast<String>(),
            },
      'productCache': [
        for (final row in cacheRows)
          CachedProduct(
            barcode: row.barcode,
            name: row.name,
            brands: row.brands,
            label: LabelData(
              ingredientsText: row.ingredientsText,
              allergenKeys: (jsonDecode(row.allergenKeys) as List)
                  .cast<String>()
                  .toSet(),
              traceKeys: (jsonDecode(row.traceKeys) as List)
                  .cast<String>()
                  .toSet(),
              hasAllergenData: row.hasAllergenData,
            ),
            fetchedAt: row.fetchedAt,
          ).toJson(),
      ],
      'favorites': [
        for (final f in favoriteList)
          {
            'id': f.id,
            'kind': f.kind,
            'label': f.label,
            'payload': f.payload,
            'createdAt': f.createdAt.toUtc().toIso8601String(),
          },
      ],
      'watchedTriggers': [
        for (final w in triggerList)
          {
            'name': w.name,
            'category': w.category,
            'watchedAt': w.watchedAt.toUtc().toIso8601String(),
          },
      ],
      'pantryItems': [for (final item in pantryList) item.toJson()],
      'medicationSchedules': [for (final s in scheduleList) s.toJson()],
      'recipes': [for (final r in recipeList) r.toJson()],
      'trustedProducts': [for (final t in trustedList) t.toJson()],
      'careTeam': [for (final m in careTeamList) m.toJson()],
      'appointments': [for (final a in await appointments()) a.toJson()],
      'photos': [for (final p in photoList) p.toJson()],
      'documents': [for (final d in documentList) d.toJson()],
      'sleep': [
        for (final e in await companionRepository.sleepEntries()) e.toJson(),
      ],
      'customTrackers': [
        for (final e in await companionRepository.trackers()) e.toJson(),
      ],
      'customTrackerLogs': [
        for (final e in await companionRepository.customLogs()) e.toJson(),
      ],
      'energy': [
        for (final e in await companionRepository.energyEntries()) e.toJson(),
      ],
      'weather': [
        for (final e in await companionRepository.weatherEntries())
          e.toJson(),
      ],
    };
  }

  /// Replaces the entire store with [data] from a backup dump, in one
  /// transaction: either the whole restore lands or none of it does.
  /// Callers must fully validate and decrypt the backup before calling
  /// this; nothing here prompts or confirms.
  Future<void> restoreAllData(Map<String, dynamic> data) async {
    List<Map<String, dynamic>> rows(String key) => [
      for (final raw in (data[key] as List?) ?? const [])
        (raw as Map).cast<String, dynamic>(),
    ];
    await _db.transaction(() async {
      await _db.delete(_db.symptomLogs).go();
      await _db.delete(_db.mealLogs).go();
      await _db.delete(_db.medicationLogs).go();
      await _db.delete(_db.vitalLogs).go();
      await _db.delete(_db.painLogs).go();
      await _db.delete(_db.bristolLogs).go();
      await _db.delete(_db.allergyProfileRows).go();
      await _db.delete(_db.productCacheRows).go();
      await _db.delete(_db.favoriteRows).go();
      await _db.delete(_db.watchedTriggerRows).go();
      await _db.delete(_db.pantryItemRows).go();
      await _db.delete(_db.medicationScheduleRows).go();
      await _db.delete(_db.recipeRows).go();
      await _db.delete(_db.trustedProductRows).go();
      await _db.delete(_db.careTeamRows).go();
      await _db.delete(_db.appointmentRows).go();
      await _db.delete(_db.photoRows).go();
      await _db.delete(_db.documentRecordRows).go();
      await _db.delete(_db.sleepLogs).go();
      await _db.delete(_db.customTrackerRows).go();
      await _db.delete(_db.customTrackerLogs).go();
      await _db.delete(_db.energyLogs).go();
      await _db.delete(_db.weatherLogs).go();

      for (final json in rows('symptoms')) {
        final e = SymptomEntry.fromJson(json);
        await _db
            .into(_db.symptomLogs)
            .insert(
              SymptomLogsCompanion.insert(
                id: e.id,
                timestamp: e.timestamp,
                symptom: e.symptom,
                severity: e.severity,
                notes: Value(e.notes),
                photoId: Value(e.photoId),
                corrections: Value(encodeCorrections(e.corrections)),
                bodySite: Value(e.bodySite),
                startedAt: Value(e.startedAt),
                endedAt: Value(e.endedAt),
              ),
            );
      }
      for (final json in rows('sleep')) {
        final e = SleepEntry.fromJson(json);
        await _db
            .into(_db.sleepLogs)
            .insert(
              SleepLogsCompanion.insert(
                id: e.id,
                startedAt: e.startedAt,
                endedAt: e.endedAt,
                quality: Value(e.quality),
                notes: Value(e.notes),
              ),
            );
      }
      for (final json in rows('customTrackers')) {
        final e = CustomTracker.fromJson(json);
        await _db
            .into(_db.customTrackerRows)
            .insert(
              CustomTrackerRowsCompanion.insert(
                id: e.id,
                name: e.name,
                unit: Value(e.unit),
                maxValue: Value(e.maxValue),
                createdAt: e.createdAt,
              ),
            );
      }
      for (final json in rows('customTrackerLogs')) {
        final e = CustomTrackerLog.fromJson(json);
        await _db
            .into(_db.customTrackerLogs)
            .insert(
              CustomTrackerLogsCompanion.insert(
                id: e.id,
                trackerId: e.trackerId,
                trackerName: Value(e.trackerName),
                timestamp: e.timestamp,
                value: e.value,
                notes: Value(e.notes),
              ),
            );
      }
      for (final json in rows('energy')) {
        final e = EnergyEntry.fromJson(json);
        await _db
            .into(_db.energyLogs)
            .insert(
              EnergyLogsCompanion.insert(
                id: e.id,
                timestamp: e.timestamp,
                activity: e.activity,
                spoons: e.spoons,
                notes: Value(e.notes),
              ),
            );
      }
      for (final json in rows('weather')) {
        final e = WeatherEntry.fromJson(json);
        await _db
            .into(_db.weatherLogs)
            .insert(
              WeatherLogsCompanion.insert(
                id: e.id,
                timestamp: e.timestamp,
                temperatureC: Value(e.temperatureC),
                pressureHpa: Value(e.pressureHpa),
                humidityPct: Value(e.humidityPct),
                condition: Value(e.condition),
                source: Value(e.source),
              ),
            );
      }
      for (final json in rows('meals')) {
        final e = MealEntry.fromJson(json);
        await _db
            .into(_db.mealLogs)
            .insert(
              MealLogsCompanion.insert(
                id: e.id,
                timestamp: e.timestamp,
                mealType: e.mealType,
                foods: jsonEncode(e.foods),
                glutenFree: Value(e.glutenFree),
                ateOut: Value(e.ateOut),
                notes: Value(e.notes),
                photoId: Value(e.photoId),
                corrections: Value(encodeCorrections(e.corrections)),
              ),
            );
      }
      for (final json in rows('medications')) {
        final e = MedicationEntry.fromJson(json);
        await _db
            .into(_db.medicationLogs)
            .insert(
              MedicationLogsCompanion.insert(
                id: e.id,
                timestamp: e.timestamp,
                name: e.name,
                dose: e.dose,
                notes: Value(e.notes),
                status: Value(e.status),
                photoId: Value(e.photoId),
                corrections: Value(encodeCorrections(e.corrections)),
                scheduledFor: Value(e.scheduledFor),
              ),
            );
      }
      for (final json in rows('vitals')) {
        final e = VitalsEntry.fromJson(json);
        await _db
            .into(_db.vitalLogs)
            .insert(
              VitalLogsCompanion.insert(
                id: e.id,
                timestamp: e.timestamp,
                position: Value(e.position),
                heartRate: Value(e.heartRate),
                systolic: Value(e.systolic),
                diastolic: Value(e.diastolic),
                notes: Value(e.notes),
                photoId: Value(e.photoId),
                corrections: Value(encodeCorrections(e.corrections)),
              ),
            );
      }
      for (final json in rows('pains')) {
        final e = PainEntry.fromJson(json);
        await _db
            .into(_db.painLogs)
            .insert(
              PainLogsCompanion.insert(
                id: e.id,
                timestamp: e.timestamp,
                level: e.level,
                corrections: Value(encodeCorrections(e.corrections)),
              ),
            );
      }
      for (final json in rows('bristols')) {
        final e = BristolEntry.fromJson(json);
        await _db
            .into(_db.bristolLogs)
            .insert(
              BristolLogsCompanion.insert(
                id: e.id,
                timestamp: e.timestamp,
                type: e.type,
                color: Value(e.color),
                corrections: Value(encodeCorrections(e.corrections)),
              ),
            );
      }
      final profileJson = data['profile'];
      if (profileJson is Map) {
        final profile = AllergyProfile.fromJson(
          profileJson.cast<String, dynamic>(),
        );
        await _db
            .into(_db.allergyProfileRows)
            .insert(
              AllergyProfileRowsCompanion.insert(
                id: const Value(1),
                packId: Value(profile.packId),
                allergens: Value(jsonEncode(profile.allergenKeys.toList())),
                customAllergens: Value(jsonEncode(profile.customAllergens)),
                updatedAt: Value(DateTime.now()),
              ),
            );
      }
      for (final json in rows('productCache')) {
        await cacheProduct(CachedProduct.fromJson(json));
      }
      for (final json in rows('favorites')) {
        await _db
            .into(_db.favoriteRows)
            .insert(
              FavoriteRowsCompanion.insert(
                id: json['id'] as String,
                kind: json['kind'] as String,
                label: json['label'] as String,
                payload: jsonEncode(
                  (json['payload'] as Map).cast<String, dynamic>(),
                ),
                createdAt: DateTime.parse(json['createdAt'] as String),
              ),
            );
      }
      for (final json in rows('watchedTriggers')) {
        await _db
            .into(_db.watchedTriggerRows)
            .insert(
              WatchedTriggerRowsCompanion.insert(
                name: json['name'] as String,
                category: Value((json['category'] as String?) ?? ''),
                watchedAt: DateTime.parse(json['watchedAt'] as String),
              ),
            );
      }
      for (final json in rows('pantryItems')) {
        final item = PantryItem.fromJson(json);
        await _db
            .into(_db.pantryItemRows)
            .insert(
              PantryItemRowsCompanion.insert(
                id: item.id,
                name: item.name,
                quantity: Value(item.quantity),
                barcode: Value(item.barcode),
                expiryDate: Value(item.expiryDate),
                addedAt: item.addedAt,
                category: Value(item.category),
              ),
            );
      }
      for (final json in rows('medicationSchedules')) {
        final schedule = MedicationSchedule.fromJson(json);
        await _db
            .into(_db.medicationScheduleRows)
            .insert(
              MedicationScheduleRowsCompanion.insert(
                id: schedule.id,
                name: schedule.name,
                dose: Value(schedule.dose),
                times: Value(jsonEncode(schedule.times)),
                glutenStatus: Value(schedule.glutenStatus.storageKey),
                active: Value(schedule.active),
                createdAt: schedule.createdAt,
                photoId: Value(schedule.photoId),
              ),
            );
      }
      for (final json in rows('photos')) {
        final photo = StoredPhoto.fromJson(json);
        await _db
            .into(_db.photoRows)
            .insert(
              PhotoRowsCompanion.insert(
                id: photo.id,
                fileName: photo.fileName,
                byteSize: photo.byteSize,
                createdAt: photo.createdAt,
              ),
            );
      }
      for (final json in rows('documents')) {
        final doc = DocumentRecord.fromJson(json);
        await _db
            .into(_db.documentRecordRows)
            .insert(
              DocumentRecordRowsCompanion.insert(
                id: doc.id,
                kind: doc.kind,
                title: doc.title,
                sourceName: doc.sourceName,
                fileName: doc.fileName,
                byteSize: doc.byteSize,
                importedAt: doc.importedAt,
                extractedText: Value(doc.extractedText),
                documentDate: Value(doc.documentDate),
                heartRateBpm: Value(doc.heartRateBpm),
                rhythm: Value(doc.rhythm),
                prIntervalMs: Value(doc.prIntervalMs),
                qrsDurationMs: Value(doc.qrsDurationMs),
                qtcIntervalMs: Value(doc.qtcIntervalMs),
                axisDegrees: Value(doc.axisDegrees),
                interpretation: Value(doc.interpretation),
              ),
            );
      }
      for (final json in rows('recipes')) {
        final recipe = Recipe.fromJson(json);
        await _db
            .into(_db.recipeRows)
            .insert(
              RecipeRowsCompanion.insert(
                id: recipe.id,
                title: recipe.title,
                source: Value(recipe.source),
                ingredients: Value(_storeLines(recipe.ingredients)),
                steps: Value(_storeLines(recipe.steps)),
                notes: Value(recipe.notes),
                createdAt: recipe.createdAt,
              ),
            );
      }
      for (final json in rows('trustedProducts')) {
        final trusted = TrustedProduct.fromJson(json);
        await _db
            .into(_db.trustedProductRows)
            .insert(
              TrustedProductRowsCompanion.insert(
                barcode: trusted.barcode,
                name: Value(trusted.name),
                markedAt: trusted.markedAt,
                verdictLevel: Value(trusted.verdictLevel),
                fingerprint: Value(trusted.fingerprint),
              ),
            );
      }
      for (final json in rows('careTeam')) {
        final member = CareTeamMember.fromJson(json);
        await _db
            .into(_db.careTeamRows)
            .insert(
              CareTeamRowsCompanion.insert(
                id: member.id,
                name: member.name,
                role: Value(member.role),
                contact: Value(member.contact),
                createdAt: member.createdAt,
              ),
            );
      }
      for (final json in rows('appointments')) {
        final a = Appointment.fromJson(json);
        await _db
            .into(_db.appointmentRows)
            .insert(
              AppointmentRowsCompanion.insert(
                id: a.id,
                title: Value(a.title),
                providerName: Value(a.providerName),
                startsAt: a.startsAt,
                location: Value(a.location),
                notes: Value(a.notes),
                createdAt: a.createdAt,
              ),
            );
      }
    });
  }

  // Streams ------------------------------------------------------------------

  Stream<List<SymptomEntry>> watchSymptoms() {
    return (_db.select(
      _db.symptomLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).watch().map(
      (rows) => rows
          .map(
            (r) => SymptomEntry(
              id: r.id,
              timestamp: r.timestamp,
              symptom: r.symptom,
              severity: r.severity,
              notes: r.notes,
              photoId: r.photoId,
              corrections: decodeCorrections(r.corrections),
            ),
          )
          .toList(),
    );
  }

  Stream<List<MealEntry>> watchMeals() {
    return (_db.select(
      _db.mealLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).watch().map(
      (rows) => rows
          .map(
            (r) => MealEntry(
              id: r.id,
              timestamp: r.timestamp,
              mealType: r.mealType,
              foods: (jsonDecode(r.foods) as List).cast<String>(),
              glutenFree: r.glutenFree,
              ateOut: r.ateOut,
              notes: r.notes,
              photoId: r.photoId,
              corrections: decodeCorrections(r.corrections),
            ),
          )
          .toList(),
    );
  }

  Stream<List<MedicationEntry>> watchMedications() {
    return (_db.select(
      _db.medicationLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).watch().map(
      (rows) => rows
          .map(
            (r) => MedicationEntry(
              id: r.id,
              timestamp: r.timestamp,
              name: r.name,
              dose: r.dose,
              notes: r.notes,
              status: r.status,
              photoId: r.photoId,
              corrections: decodeCorrections(r.corrections),
              scheduledFor: r.scheduledFor,
            ),
          )
          .toList(),
    );
  }

  // Medication schedules (medication pack) -------------------------------------

  MedicationSchedule _scheduleFromRow(MedicationScheduleRow row) =>
      MedicationSchedule(
        id: row.id,
        name: row.name,
        dose: row.dose,
        times: (jsonDecode(row.times) as List).cast<String>(),
        glutenStatus: MedGlutenStatus.fromStorage(row.glutenStatus),
        active: row.active,
        createdAt: row.createdAt,
        photoId: row.photoId,
      );

  Future<MedicationSchedule> addMedicationSchedule({
    required String name,
    required String dose,
    required List<String> times,
    MedGlutenStatus glutenStatus = MedGlutenStatus.notChecked,
    String? photoId,
  }) async {
    final schedule = MedicationSchedule(
      id: newId(),
      name: name,
      dose: dose,
      times: [...times]..sort(),
      glutenStatus: glutenStatus,
      active: true,
      createdAt: DateTime.now(),
      photoId: photoId,
    );
    await _db
        .into(_db.medicationScheduleRows)
        .insert(
          MedicationScheduleRowsCompanion.insert(
            id: schedule.id,
            name: schedule.name,
            dose: Value(schedule.dose),
            times: Value(jsonEncode(schedule.times)),
            glutenStatus: Value(schedule.glutenStatus.storageKey),
            active: Value(schedule.active),
            createdAt: schedule.createdAt,
            photoId: Value(schedule.photoId),
          ),
        );
    return schedule;
  }

  Future<List<MedicationSchedule>> medicationSchedules() async {
    final rows = await (_db.select(
      _db.medicationScheduleRows,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
    return rows.map(_scheduleFromRow).toList();
  }

  Future<void> deleteMedicationSchedule(String id) => (_db.delete(
    _db.medicationScheduleRows,
  )..where((t) => t.id.equals(id))).go();

  Stream<List<MedicationSchedule>> watchMedicationSchedules() {
    return (_db.select(_db.medicationScheduleRows)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch()
        .map((rows) => rows.map(_scheduleFromRow).toList());
  }

  // Recipes ---------------------------------------------------------------

  Recipe _recipeFromRow(RecipeRow row) => Recipe(
    id: row.id,
    title: row.title,
    source: row.source,
    ingredients: _linesOf(row.ingredients),
    steps: _linesOf(row.steps),
    notes: row.notes,
    createdAt: row.createdAt,
  );

  static List<String> _linesOf(String stored) => [
    for (final line in stored.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];

  static String _storeLines(List<String> lines) => [
    for (final line in lines)
      if (line.trim().isNotEmpty) line.trim(),
  ].join('\n');

  Future<Recipe> addRecipe({
    required String title,
    String source = '',
    List<String> ingredients = const [],
    List<String> steps = const [],
    String notes = '',
    DateTime? at,
  }) async {
    final recipe = Recipe(
      id: newId(),
      title: title,
      source: source,
      ingredients: ingredients,
      steps: steps,
      notes: notes,
      createdAt: at ?? DateTime.now(),
    );
    await _db
        .into(_db.recipeRows)
        .insert(
          RecipeRowsCompanion.insert(
            id: recipe.id,
            title: recipe.title,
            source: Value(recipe.source),
            ingredients: Value(_storeLines(recipe.ingredients)),
            steps: Value(_storeLines(recipe.steps)),
            notes: Value(recipe.notes),
            createdAt: recipe.createdAt,
          ),
        );
    return recipe;
  }

  Future<void> updateRecipe(Recipe recipe) async {
    await (_db.update(
      _db.recipeRows,
    )..where((t) => t.id.equals(recipe.id))).write(
      RecipeRowsCompanion(
        title: Value(recipe.title),
        source: Value(recipe.source),
        ingredients: Value(_storeLines(recipe.ingredients)),
        steps: Value(_storeLines(recipe.steps)),
        notes: Value(recipe.notes),
      ),
    );
  }

  Future<List<Recipe>> recipes() async {
    final rows = await (_db.select(
      _db.recipeRows,
    )..orderBy([(t) => OrderingTerm.asc(t.title)])).get();
    return rows.map(_recipeFromRow).toList();
  }

  Future<void> deleteRecipe(String id) =>
      (_db.delete(_db.recipeRows)..where((t) => t.id.equals(id))).go();

  Stream<List<Recipe>> watchRecipes() {
    return (_db.select(_db.recipeRows)
          ..orderBy([(t) => OrderingTerm.asc(t.title)]))
        .watch()
        .map((rows) => rows.map(_recipeFromRow).toList());
  }

  Stream<AllergyProfile> watchProfile() {
    return (_db.select(
      _db.allergyProfileRows,
    )..where((t) => t.id.equals(1))).watchSingleOrNull().map((row) {
      if (row == null) return AllergyProfile.defaults();
      return AllergyProfile(
        packId: row.packId,
        allergenKeys: (jsonDecode(row.allergens) as List)
            .cast<String>()
            .toSet(),
        customAllergens: (jsonDecode(row.customAllergens) as List)
            .cast<String>(),
      );
    });
  }

  Stream<List<FavoriteItem>> watchFavorites() {
    return (_db.select(
      _db.favoriteRows,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch().map(
      (rows) => rows
          .map(
            (r) => FavoriteItem(
              id: r.id,
              kind: r.kind,
              label: r.label,
              payload: (jsonDecode(r.payload) as Map).cast<String, dynamic>(),
              createdAt: r.createdAt,
            ),
          )
          .toList(),
    );
  }

  Stream<TodayData> watchTodayData() {
    return combineWatch8(
      watchSymptoms(),
      watchMeals(),
      watchMedications(),
      watchFavorites(),
      watchVitals(),
      watchMedicationSchedules(),
      watchPains(),
      watchBristols(),
      (
        symptoms,
        meals,
        medications,
        favorites,
        vitals,
        schedules,
        pains,
        bristols,
      ) {
        final now = DateTime.now();
        bool isToday(DateTime t) => dayOf(t) == dayOf(now);
        final allTimes = [
          for (final e in symptoms) e.timestamp,
          for (final e in meals) e.timestamp,
          for (final e in medications) e.timestamp,
          for (final e in vitals) e.timestamp,
          for (final e in pains) e.timestamp,
          for (final e in bristols) e.timestamp,
        ];
        final findings = PatternDetector().detect(
          symptoms: symptoms,
          meals: meals,
        );
        return TodayData(
          todaySymptoms: symptoms.where((e) => isToday(e.timestamp)).toList(),
          todayMeals: meals.where((e) => isToday(e.timestamp)).toList(),
          todayMedications: medications
              .where((e) => isToday(e.timestamp))
              .toList(),
          lastSymptom: symptoms.isEmpty ? null : symptoms.first,
          lastMeal: meals.isEmpty ? null : meals.first,
          streak: StreakCalculator.currentStreak(allTimes, now: now),
          findings: findings,
          digest: buildWeeklyDigest(
            symptoms: symptoms,
            meals: meals,
            findings: findings,
            now: now,
          ),
          favorites: favorites,
          hasHistory: allTimes.isNotEmpty,
          recentVitals: vitals.take(5).toList(),
          dueDoses: computeDueList(
            schedules: schedules,
            medicationLogs: medications,
            now: now,
          ),
          glutenFreeDays: StreakCalculator.daysSinceLastGlutenSlip(
            meals.where((m) => !m.glutenFree).map((m) => m.timestamp),
            now: now,
          ),
          lastMedicationLog: medications.isEmpty ? null : medications.first,
          todayPains: pains.where((e) => isToday(e.timestamp)).toList(),
          todayBristols: bristols.where((e) => isToday(e.timestamp)).toList(),
        );
      },
    );
  }

  Stream<InsightsData> watchInsightsData() {
    return combineWatch3(watchSymptoms(), watchMeals(), watchMedications(), (
      symptoms,
      meals,
      medications,
    ) {
      final findings = PatternDetector().detect(
        symptoms: symptoms,
        meals: meals,
      );
      final episodes = symptoms
          .where((s) => s.severity >= PatternDetector.minSeverity)
          .length;
      final allTimes = [
        for (final e in symptoms) e.timestamp,
        for (final e in meals) e.timestamp,
        for (final e in medications) e.timestamp,
      ];
      return InsightsData(
        findings: findings,
        // Ailments only: severity 0 "feeling well" logs
        // (2026-12-04) are check-ins, not symptoms.
        symptomCount: symptoms.where((s) => s.severity > 0).length,
        mealCount: meals.length,
        episodeCount: episodes,
        weekCounts: StreakCalculator.countsPerDay(allTimes, days: 7),
        symptoms: symptoms,
        meals: meals,
        medications: medications,
      );
    });
  }
}
