import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../models/log_entries.dart';
import 'app_database.dart';

/// The one door between the UI and the store. Pages speak in core model
/// objects (SymptomEntry, MealEntry, MedicationEntry); the repository
/// translates to and from Drift rows.
class LogRepository {
  LogRepository(this._db);

  final AppDatabase _db;
  final Random _random = Random.secure();

  String _newId() =>
      '${DateTime.now().toUtc().microsecondsSinceEpoch}-'
      '${_random.nextInt(1 << 32)}';

  // Symptoms ---------------------------------------------------------------

  Future<SymptomEntry> logSymptom({
    required String symptom,
    required int severity,
    String notes = '',
    DateTime? at,
  }) async {
    final entry = SymptomEntry(
      id: _newId(),
      timestamp: at ?? DateTime.now(),
      symptom: symptom,
      severity: severity,
      notes: notes,
    );
    await _db.into(_db.symptomLogs).insert(
          SymptomLogsCompanion.insert(
            id: entry.id,
            timestamp: entry.timestamp,
            symptom: entry.symptom,
            severity: entry.severity,
            notes: Value(entry.notes),
          ),
        );
    return entry;
  }

  Future<List<SymptomEntry>> symptoms() async {
    final rows = await (_db.select(_db.symptomLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
        .get();
    return rows
        .map((r) => SymptomEntry(
              id: r.id,
              timestamp: r.timestamp,
              symptom: r.symptom,
              severity: r.severity,
              notes: r.notes,
            ))
        .toList();
  }

  Future<void> deleteSymptom(String id) =>
      (_db.delete(_db.symptomLogs)..where((t) => t.id.equals(id))).go();

  // Meals ------------------------------------------------------------------

  Future<MealEntry> logMeal({
    required String mealType,
    required List<String> foods,
    required bool glutenFree,
    required bool ateOut,
    String notes = '',
    DateTime? at,
  }) async {
    final entry = MealEntry(
      id: _newId(),
      timestamp: at ?? DateTime.now(),
      mealType: mealType,
      foods: foods,
      glutenFree: glutenFree,
      ateOut: ateOut,
      notes: notes,
    );
    await _db.into(_db.mealLogs).insert(
          MealLogsCompanion.insert(
            id: entry.id,
            timestamp: entry.timestamp,
            mealType: entry.mealType,
            foods: jsonEncode(entry.foods),
            glutenFree: Value(entry.glutenFree),
            ateOut: Value(entry.ateOut),
            notes: Value(entry.notes),
          ),
        );
    return entry;
  }

  Future<List<MealEntry>> meals() async {
    final rows = await (_db.select(_db.mealLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
        .get();
    return rows
        .map((r) => MealEntry(
              id: r.id,
              timestamp: r.timestamp,
              mealType: r.mealType,
              foods: (jsonDecode(r.foods) as List).cast<String>(),
              glutenFree: r.glutenFree,
              ateOut: r.ateOut,
              notes: r.notes,
            ))
        .toList();
  }

  Future<void> deleteMeal(String id) =>
      (_db.delete(_db.mealLogs)..where((t) => t.id.equals(id))).go();

  // Medications --------------------------------------------------------------

  Future<MedicationEntry> logMedication({
    required String name,
    required String dose,
    String notes = '',
    DateTime? at,
  }) async {
    final entry = MedicationEntry(
      id: _newId(),
      timestamp: at ?? DateTime.now(),
      name: name,
      dose: dose,
      notes: notes,
    );
    await _db.into(_db.medicationLogs).insert(
          MedicationLogsCompanion.insert(
            id: entry.id,
            timestamp: entry.timestamp,
            name: entry.name,
            dose: entry.dose,
            notes: Value(entry.notes),
          ),
        );
    return entry;
  }

  Future<List<MedicationEntry>> medications() async {
    final rows = await (_db.select(_db.medicationLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
        .get();
    return rows
        .map((r) => MedicationEntry(
              id: r.id,
              timestamp: r.timestamp,
              name: r.name,
              dose: r.dose,
              notes: r.notes,
            ))
        .toList();
  }

  Future<void> deleteMedication(String id) =>
      (_db.delete(_db.medicationLogs)..where((t) => t.id.equals(id))).go();
}
