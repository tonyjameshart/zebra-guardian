import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';

/// Schema smoke test (episode layer added in v11, 2026-11-23;
/// the version pin moves with the schema — v13, pain and Bristol
/// scale logs, 2026-12-06): the
/// three new tables exist, accept rows, and read them back — including
/// a medication trial response with no episode (Q12.4: trials can
/// stand alone) and a detached membership override (Q12.5).
void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('schema v14 round-trips the episode tables', () async {
    expect(db.schemaVersion, 14);

    const episodeId = 'ep-001';
    final now = DateTime(2026, 11, 20, 9, 30);

    await db
        .into(db.flareEpisodeRows)
        .insert(
          FlareEpisodeRowsCompanion.insert(
            id: episodeId,
            startedAt: now,
            status: const Value('confirmed'),
            createdAt: now,
            updatedAt: now,
          ),
        );

    // Standalone trial: no episode link.
    await db
        .into(db.episodeMedResponseRows)
        .insert(
          EpisodeMedResponseRowsCompanion.insert(
            id: 'med-standalone',
            medicationName: 'Colchicine',
            verdict: 'no_effect',
            recordedAt: now,
            createdAt: now,
          ),
        );

    // Episode-linked trial.
    await db
        .into(db.episodeMedResponseRows)
        .insert(
          EpisodeMedResponseRowsCompanion.insert(
            id: 'med-linked',
            episodeId: const Value(episodeId),
            medicationName: 'Prednisone',
            verdict: 'helped',
            recordedAt: now,
            createdAt: now,
          ),
        );

    await db
        .into(db.episodeFlagOverrideRows)
        .insert(
          EpisodeFlagOverrideRowsCompanion.insert(
            id: 'ov-001',
            recordKind: 'symptom',
            recordId: 'rec-001',
            detached: const Value(true),
            updatedAt: now,
          ),
        );

    final episodes = await db.select(db.flareEpisodeRows).get();
    expect(episodes, hasLength(1));
    expect(episodes.single.id, episodeId);
    expect(episodes.single.status, 'confirmed');
    expect(episodes.single.packId, 'yao');
    expect(episodes.single.endedAt, isNull);

    final responses = await db.select(db.episodeMedResponseRows).get();
    expect(responses, hasLength(2));
    final byId = {for (final r in responses) r.id: r};
    expect(byId['med-standalone']!.episodeId, isNull);
    expect(byId['med-standalone']!.verdict, 'no_effect');
    expect(byId['med-linked']!.episodeId, episodeId);
    expect(byId['med-linked']!.verdict, 'helped');

    final overrides = await db.select(db.episodeFlagOverrideRows).get();
    expect(overrides, hasLength(1));
    expect(overrides.single.detached, isTrue);
    expect(overrides.single.recordKind, 'symptom');
    expect(overrides.single.episodeId, isNull);
  });
}
