import 'package:drift/drift.dart';

import '../models/episode.dart';
import 'app_database.dart';

/// Row-to-model mapping for the episode tables. The domain models in
/// models/episode.dart stay Drift-free; the mapping lives here, with
/// the only code that knows the generated row classes.
extension FlareEpisodeRowMapping on FlareEpisodeRow {
  FlareEpisode toDomain() => FlareEpisode(
    id: id,
    packId: packId,
    startedAt: startedAt,
    endedAt: endedAt,
    status: status,
    origin: origin,
    notes: notes,
    createdAt: createdAt,
    updatedAt: updatedAt,
    severity: severity,
    triggers: triggers,
    whatHelped: whatHelped,
  );
}

extension EpisodeMedResponseRowMapping on EpisodeMedResponseRow {
  EpisodeMedResponse toDomain() => EpisodeMedResponse(
    id: id,
    episodeId: episodeId,
    medicationName: medicationName,
    dose: dose,
    verdict: verdict,
    notes: notes,
    recordedAt: recordedAt,
    createdAt: createdAt,
  );
}

extension EpisodeFlagOverrideRowMapping on EpisodeFlagOverrideRow {
  EpisodeFlagOverride toDomain() => EpisodeFlagOverride(
    id: id,
    recordKind: recordKind,
    recordId: recordId,
    episodeId: episodeId,
    detached: detached,
    updatedAt: updatedAt,
  );
}

/// Data access for the schema v11 episode tables (flare episodes,
/// medication trial responses, membership overrides).
///
/// A separate repository on purpose: LogRepository is the project's
/// known god file and is being split, not grown. Ids and timestamps
/// are caller-supplied throughout, so behavior is deterministic and
/// testable; this class never calls DateTime.now().
class EpisodeRepository {
  final AppDatabase _db;

  EpisodeRepository(this._db);

  // Episodes (Q12.3)

  /// Insert or replace an episode by id.
  Future<void> upsertEpisode(FlareEpisode e) async {
    await _db
        .into(_db.flareEpisodeRows)
        .insert(
          FlareEpisodeRowsCompanion.insert(
            id: e.id,
            packId: Value(e.packId),
            startedAt: e.startedAt,
            endedAt: Value(e.endedAt),
            status: Value(e.status),
            origin: Value(e.origin),
            notes: Value(e.notes),
            createdAt: e.createdAt,
            updatedAt: e.updatedAt,
            severity: Value(e.severity),
            triggers: Value(e.triggers),
            whatHelped: Value(e.whatHelped),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  /// Episodes for one pack, oldest first. Dismissed suggestions are
  /// excluded unless [includeDismissed] — they are tombstones, not
  /// episodes the user should see.
  Future<List<FlareEpisode>> episodes({
    String packId = 'yao',
    bool includeDismissed = false,
  }) async {
    final rows =
        await (_db.select(_db.flareEpisodeRows)
              ..where(
                (t) => includeDismissed
                    ? t.packId.equals(packId)
                    : t.packId.equals(packId) &
                          t.status
                              .equals(FlareEpisode.kStatusDismissed)
                              .not(),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.startedAt)]))
            .get();
    return rows.map((r) => r.toDomain()).toList();
  }

  /// Live episodes for one pack (dismissed excluded), oldest first —
  /// for surfaces like Insights that stay on screen while the log
  /// changes underneath them.
  Stream<List<FlareEpisode>> watchEpisodes({String packId = 'yao'}) {
    return (_db.select(_db.flareEpisodeRows)
          ..where(
            (t) =>
                t.packId.equals(packId) &
                t.status.equals(FlareEpisode.kStatusDismissed).not(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.startedAt)]))
        .watch()
        .map((rows) => rows.map((r) => r.toDomain()).toList());
  }

  /// Live medication responses, oldest first.
  Stream<List<EpisodeMedResponse>> watchMedResponses() {
    return (_db.select(_db.episodeMedResponseRows)
          ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]))
        .watch()
        .map((rows) => rows.map((r) => r.toDomain()).toList());
  }

  Future<FlareEpisode?> episodeById(String id) async {
    final row = await (_db.select(
      _db.flareEpisodeRows,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row?.toDomain();
  }

  Future<void> setEpisodeStatus(
    String id,
    String status,
    DateTime updatedAt,
  ) async {
    await (_db.update(_db.flareEpisodeRows)..where((t) => t.id.equals(id)))
        .write(
          FlareEpisodeRowsCompanion(
            status: Value(status),
            updatedAt: Value(updatedAt),
          ),
        );
  }

  /// Hard delete, for user-created mistakes. Suggestions are
  /// dismissed (status), never deleted, so they stay tombstoned.
  Future<void> deleteEpisode(String id) async {
    await (_db.delete(_db.flareEpisodeRows)..where((t) => t.id.equals(id)))
        .go();
  }

  // Medication trial responses (Q12.4)

  Future<void> addMedResponse(EpisodeMedResponse r) async {
    await _db
        .into(_db.episodeMedResponseRows)
        .insert(
          EpisodeMedResponseRowsCompanion.insert(
            id: r.id,
            episodeId: Value(r.episodeId),
            medicationName: r.medicationName,
            dose: Value(r.dose),
            verdict: r.verdict,
            notes: Value(r.notes),
            recordedAt: r.recordedAt,
            createdAt: r.createdAt,
          ),
        );
  }

  /// Trial responses, oldest first. With [episodeId], only that
  /// episode's trials; with [standaloneOnly], only trials logged
  /// outside any episode; with neither, all of them.
  Future<List<EpisodeMedResponse>> medResponses({
    String? episodeId,
    bool standaloneOnly = false,
  }) async {
    final query = _db.select(_db.episodeMedResponseRows);
    if (episodeId != null) {
      query.where((t) => t.episodeId.equals(episodeId));
    } else if (standaloneOnly) {
      query.where((t) => t.episodeId.isNull());
    }
    query.orderBy([(t) => OrderingTerm.asc(t.recordedAt)]);
    final rows = await query.get();
    return rows.map((r) => r.toDomain()).toList();
  }

  Future<void> deleteMedResponse(String id) async {
    await (_db.delete(
      _db.episodeMedResponseRows,
    )..where((t) => t.id.equals(id))).go();
  }

  // Membership overrides (Q12.5)

  /// Set the override for one record, keyed by (recordKind,
  /// recordId): an existing override is updated in place, so a
  /// record never carries two.
  Future<void> setOverride(EpisodeFlagOverride o) async {
    final existing = await overrideFor(o.recordKind, o.recordId);
    if (existing != null) {
      await (_db.update(_db.episodeFlagOverrideRows)..where(
            (t) =>
                t.recordKind.equals(o.recordKind) &
                t.recordId.equals(o.recordId),
          ))
          .write(
            EpisodeFlagOverrideRowsCompanion(
              episodeId: Value(o.episodeId),
              detached: Value(o.detached),
              updatedAt: Value(o.updatedAt),
            ),
          );
    } else {
      await _db
          .into(_db.episodeFlagOverrideRows)
          .insert(
            EpisodeFlagOverrideRowsCompanion.insert(
              id: o.id,
              recordKind: o.recordKind,
              recordId: o.recordId,
              episodeId: Value(o.episodeId),
              detached: Value(o.detached),
              updatedAt: o.updatedAt,
            ),
          );
    }
  }

  Future<EpisodeFlagOverride?> overrideFor(
    String recordKind,
    String recordId,
  ) async {
    final row =
        await (_db.select(_db.episodeFlagOverrideRows)..where(
              (t) =>
                  t.recordKind.equals(recordKind) &
                  t.recordId.equals(recordId),
            ))
            .getSingleOrNull();
    return row?.toDomain();
  }

  Future<List<EpisodeFlagOverride>> allOverrides() async {
    final rows = await _db.select(_db.episodeFlagOverrideRows).get();
    return rows.map((r) => r.toDomain()).toList();
  }

  /// Remove a record's override, so date-computed membership applies
  /// to it again.
  Future<void> clearOverride(String recordKind, String recordId) async {
    await (_db.delete(_db.episodeFlagOverrideRows)..where(
          (t) =>
              t.recordKind.equals(recordKind) & t.recordId.equals(recordId),
        ))
        .go();
  }

  // Membership resolution (Q12.5)

  /// The episode one dated record belongs to, resolved against the
  /// database: only CONFIRMED episodes claim records by date, and a
  /// stored override wins over the computed answer. See
  /// episodeIdForRecord in models/episode.dart for the rule itself.
  Future<String?> episodeIdForRecordFromDb({
    required DateTime at,
    required String recordKind,
    required String recordId,
    String packId = 'yao',
  }) async {
    final all = await episodes(packId: packId);
    final confirmed = all
        .where((e) => e.status == FlareEpisode.kStatusConfirmed)
        .toList();
    final override = await overrideFor(recordKind, recordId);
    return episodeIdForRecord(
      at: at,
      recordKind: recordKind,
      recordId: recordId,
      confirmedEpisodes: confirmed,
      override: override,
    );
  }
}
