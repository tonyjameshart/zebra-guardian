/// Data access for the v34 companion tables (schema v16):
/// sleep, custom trackers + logs, spoon/energy, weather.
/// Separate repository behind LogRepository.companionRepository,
/// like episodes/documents — pages never touch Drift directly.
library;

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart' hide CustomTrackerLog;
import '../../core/ids.dart';
import 'companion_models.dart';

class CompanionRepository {
  CompanionRepository(this._db);
  final AppDatabase _db;

  // Sleep ---------------------------------------------------------------
  Future<SleepEntry> logSleep({
    required DateTime startedAt,
    required DateTime endedAt,
    int quality = 3,
    String notes = '',
  }) async {
    final entry = SleepEntry(
      id: newId(),
      startedAt: startedAt,
      endedAt: endedAt,
      quality: quality.clamp(0, 5),
      notes: notes,
    );
    await _db
        .into(_db.sleepLogs)
        .insert(
          SleepLogsCompanion.insert(
            id: entry.id,
            startedAt: entry.startedAt,
            endedAt: entry.endedAt,
            quality: Value(entry.quality),
            notes: Value(entry.notes),
          ),
        );
    return entry;
  }

  Future<List<SleepEntry>> sleepEntries() async {
    final rows = await (_db.select(
      _db.sleepLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.endedAt)])).get();
    return [
      for (final r in rows)
        SleepEntry(
          id: r.id,
          startedAt: r.startedAt,
          endedAt: r.endedAt,
          quality: r.quality,
          notes: r.notes,
        ),
    ];
  }

  Future<void> deleteSleep(String id) =>
      (_db.delete(_db.sleepLogs)..where((t) => t.id.equals(id))).go();

  // Custom trackers -------------------------------------------------------
  Future<CustomTracker> addTracker({
    required String name,
    String unit = '',
    double maxValue = 10,
  }) async {
    final tracker = CustomTracker(
      id: newId(),
      name: name.trim(),
      unit: unit.trim(),
      maxValue: maxValue,
      createdAt: DateTime.now(),
    );
    await _db
        .into(_db.customTrackerRows)
        .insert(
          CustomTrackerRowsCompanion.insert(
            id: tracker.id,
            name: tracker.name,
            unit: Value(tracker.unit),
            maxValue: Value(tracker.maxValue),
            createdAt: tracker.createdAt,
          ),
        );
    return tracker;
  }

  Future<List<CustomTracker>> trackers() async {
    final rows = await (_db.select(
      _db.customTrackerRows,
    )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
    return [
      for (final r in rows)
        CustomTracker(
          id: r.id,
          name: r.name,
          unit: r.unit,
          maxValue: r.maxValue,
          createdAt: r.createdAt,
        ),
    ];
  }

  /// Deleting a tracker keeps its logs (name snapshot on each
  /// row) so exports/history never lose the user's data.
  Future<void> deleteTracker(String id) =>
      (_db.delete(_db.customTrackerRows)..where((t) => t.id.equals(id))).go();

  Future<CustomTrackerLog> logCustom({
    required CustomTracker tracker,
    required double value,
    String notes = '',
    DateTime? at,
  }) async {
    final entry = CustomTrackerLog(
      id: newId(),
      trackerId: tracker.id,
      trackerName: tracker.name,
      timestamp: at ?? DateTime.now(),
      value: value,
      notes: notes,
    );
    await _db
        .into(_db.customTrackerLogs)
        .insert(
          CustomTrackerLogsCompanion.insert(
            id: entry.id,
            trackerId: entry.trackerId,
            trackerName: Value(entry.trackerName),
            timestamp: entry.timestamp,
            value: entry.value,
            notes: Value(entry.notes),
          ),
        );
    return entry;
  }

  Future<List<CustomTrackerLog>> customLogs() async {
    final rows = await (_db.select(
      _db.customTrackerLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).get();
    return [
      for (final r in rows)
        CustomTrackerLog(
          id: r.id,
          trackerId: r.trackerId,
          trackerName: r.trackerName,
          timestamp: r.timestamp,
          value: r.value,
          notes: r.notes,
        ),
    ];
  }

  Future<void> deleteCustomLog(String id) =>
      (_db.delete(_db.customTrackerLogs)..where((t) => t.id.equals(id))).go();

  // Energy / spoons -------------------------------------------------------
  Future<EnergyEntry> logEnergy({
    required String activity,
    required double spoons,
    String notes = '',
    DateTime? at,
  }) async {
    final entry = EnergyEntry(
      id: newId(),
      timestamp: at ?? DateTime.now(),
      activity: activity.trim(),
      spoons: spoons,
      notes: notes,
    );
    await _db
        .into(_db.energyLogs)
        .insert(
          EnergyLogsCompanion.insert(
            id: entry.id,
            timestamp: entry.timestamp,
            activity: entry.activity,
            spoons: entry.spoons,
            notes: Value(entry.notes),
          ),
        );
    return entry;
  }

  Future<List<EnergyEntry>> energyEntries() async {
    final rows = await (_db.select(
      _db.energyLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).get();
    return [
      for (final r in rows)
        EnergyEntry(
          id: r.id,
          timestamp: r.timestamp,
          activity: r.activity,
          spoons: r.spoons,
          notes: r.notes,
        ),
    ];
  }

  Future<void> deleteEnergy(String id) =>
      (_db.delete(_db.energyLogs)..where((t) => t.id.equals(id))).go();

  // Weather ---------------------------------------------------------------
  Future<WeatherEntry> logWeather({
    double? temperatureC,
    double? pressureHpa,
    double? humidityPct,
    String condition = '',
    String source = 'manual',
    DateTime? at,
  }) async {
    final entry = WeatherEntry(
      id: newId(),
      timestamp: at ?? DateTime.now(),
      temperatureC: temperatureC,
      pressureHpa: pressureHpa,
      humidityPct: humidityPct,
      condition: condition,
      source: source,
    );
    await _db
        .into(_db.weatherLogs)
        .insert(
          WeatherLogsCompanion.insert(
            id: entry.id,
            timestamp: entry.timestamp,
            temperatureC: Value(entry.temperatureC),
            pressureHpa: Value(entry.pressureHpa),
            humidityPct: Value(entry.humidityPct),
            condition: Value(entry.condition),
            source: Value(entry.source),
          ),
        );
    return entry;
  }

  Future<List<WeatherEntry>> weatherEntries() async {
    final rows = await (_db.select(
      _db.weatherLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).get();
    return [
      for (final r in rows)
        WeatherEntry(
          id: r.id,
          timestamp: r.timestamp,
          temperatureC: r.temperatureC,
          pressureHpa: r.pressureHpa,
          humidityPct: r.humidityPct,
          condition: r.condition,
          source: r.source,
        ),
    ];
  }

  Future<void> deleteWeather(String id) =>
      (_db.delete(_db.weatherLogs)..where((t) => t.id.equals(id))).go();
}
