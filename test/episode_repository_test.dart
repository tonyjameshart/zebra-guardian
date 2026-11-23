import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/episode_repository.dart';
import 'package:zebra_guardian/core/models/episode.dart';

/// Episode repository tests (Yao Stripe, schema v11, 2026-11-23):
/// episode CRUD and dismissal tombstones (Q12.3), medication trial
/// responses linked and standalone (Q12.4), and membership overrides
/// keyed by record with the override winning over computed dates
/// (Q12.5).
void main() {
  late AppDatabase db;
  late EpisodeRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = EpisodeRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  FlareEpisode ep(
    String id,
    DateTime start, {
    DateTime? end,
    String status = FlareEpisode.kStatusConfirmed,
  }) => FlareEpisode(
    id: id,
    packId: 'yao',
    startedAt: start,
    endedAt: end,
    status: status,
    origin: FlareEpisode.kOriginApp,
    createdAt: start,
    updatedAt: start,
  );

  group('episodes', () {
    test('upsert then read back by id', () async {
      await repo.upsertEpisode(
        ep('ep-1', DateTime(2026, 1, 1), status: FlareEpisode.kStatusSuggested),
      );
      final fetched = await repo.episodeById('ep-1');
      expect(fetched?.id, 'ep-1');
      expect(fetched?.status, FlareEpisode.kStatusSuggested);
    });

    test('dismissed episodes are excluded by default only', () async {
      await repo.upsertEpisode(ep('e1', DateTime(2026, 1, 1)));
      await repo.upsertEpisode(
        ep('e2', DateTime(2026, 1, 2), status: FlareEpisode.kStatusDismissed),
      );
      final visible = await repo.episodes();
      expect(visible.map((e) => e.id), ['e1']);
      final all = await repo.episodes(includeDismissed: true);
      expect(all.map((e) => e.id), ['e1', 'e2']);
    });
  });

  group('medication trial responses', () {
    test('linked and standalone coexist and filter apart', () async {
      await repo.addMedResponse(
        EpisodeMedResponse(
          id: 'm1',
          episodeId: 'ep-1',
          medicationName: 'Prednisone',
          dose: '20 mg',
          verdict: EpisodeMedResponse.kVerdictHelped,
          recordedAt: DateTime(2026, 1, 3),
          createdAt: DateTime(2026, 1, 3),
        ),
      );
      await repo.addMedResponse(
        EpisodeMedResponse(
          id: 'm2',
          medicationName: 'Colchicine',
          dose: '0.6 mg',
          verdict: EpisodeMedResponse.kVerdictNoEffect,
          recordedAt: DateTime(2026, 1, 4),
          createdAt: DateTime(2026, 1, 4),
        ),
      );
      expect(await repo.medResponses(), hasLength(2));
      final linked = await repo.medResponses(episodeId: 'ep-1');
      expect(linked.map((r) => r.id), ['m1']);
      final standalone = await repo.medResponses(standaloneOnly: true);
      expect(standalone.map((r) => r.id), ['m2']);
      expect(standalone.single.dose, '0.6 mg');
    });

    test('deleteMedResponse removes the row', () async {
      await repo.addMedResponse(
        EpisodeMedResponse(
          id: 'm-del',
          medicationName: 'X',
          verdict: EpisodeMedResponse.kVerdictWorse,
          recordedAt: DateTime(2026, 1, 1),
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      await repo.deleteMedResponse('m-del');
      expect(await repo.medResponses(), isEmpty);
    });
  });

  group('membership overrides', () {
    test('setting an override twice leaves one row, latest wins', () async {
      await repo.setOverride(
        EpisodeFlagOverride(
          id: 'ov-1',
          recordKind: 'symptom',
          recordId: 's-1',
          episodeId: 'ep-old',
          detached: false,
          updatedAt: DateTime(2026, 1, 1),
        ),
      );
      await repo.setOverride(
        EpisodeFlagOverride(
          id: 'ov-1',
          recordKind: 'symptom',
          recordId: 's-1',
          episodeId: 'ep-new',
          detached: true,
          updatedAt: DateTime(2026, 1, 2),
        ),
      );
      final all = await repo.allOverrides();
      expect(all, hasLength(1));
      expect(all.single.episodeId, 'ep-new');
      expect(all.single.detached, isTrue);
    });

    test('clearOverride restores computed membership', () async {
      await repo.setOverride(
        EpisodeFlagOverride(
          id: 'ov-2',
          recordKind: 'meal',
          recordId: 'm-1',
          episodeId: 'ep-x',
          detached: false,
          updatedAt: DateTime(2026, 1, 1),
        ),
      );
      await repo.clearOverride('meal', 'm-1');
      expect(await repo.overrideFor('meal', 'm-1'), isNull);
    });
  });

  group('episodeIdForRecord (pure)', () {
    final jan = ep('e-jan', DateTime(2026, 1, 1), end: DateTime(2026, 1, 31));

    test('inside the window resolves to the episode', () {
      expect(
        episodeIdForRecord(
          at: DateTime(2026, 1, 15),
          recordKind: 'symptom',
          recordId: 'r-1',
          confirmedEpisodes: [jan],
        ),
        'e-jan',
      );
    });

    test('outside the window resolves to null', () {
      expect(
        episodeIdForRecord(
          at: DateTime(2026, 2, 1),
          recordKind: 'symptom',
          recordId: 'r-1',
          confirmedEpisodes: [jan],
        ),
        isNull,
      );
    });

    test('an open episode contains later dates', () {
      final open = ep('e-open', DateTime(2026, 1, 1));
      expect(
        episodeIdForRecord(
          at: DateTime(2030, 6, 1),
          recordKind: 'symptom',
          recordId: 'r-1',
          confirmedEpisodes: [open],
        ),
        'e-open',
      );
    });

    test('a detached override wins over the window', () {
      expect(
        episodeIdForRecord(
          at: DateTime(2026, 1, 15),
          recordKind: 'symptom',
          recordId: 'r-1',
          confirmedEpisodes: [jan],
          override: EpisodeFlagOverride(
            id: 'ov',
            recordKind: 'symptom',
            recordId: 'r-1',
            detached: true,
            updatedAt: DateTime(2026, 1, 15),
          ),
        ),
        isNull,
      );
    });

    test('an attach override wins outside the window', () {
      expect(
        episodeIdForRecord(
          at: DateTime(2026, 6, 1),
          recordKind: 'symptom',
          recordId: 'r-1',
          confirmedEpisodes: [jan],
          override: EpisodeFlagOverride(
            id: 'ov',
            recordKind: 'symptom',
            recordId: 'r-1',
            episodeId: 'e-jan',
            detached: false,
            updatedAt: DateTime(2026, 6, 1),
          ),
        ),
        'e-jan',
      );
    });

    test('overlapping episodes resolve to the earliest start', () {
      final later = ep(
        'e-later',
        DateTime(2026, 1, 10),
        end: DateTime(2026, 1, 31),
      );
      final earlier = ep(
        'e-earlier',
        DateTime(2026, 1, 5),
        end: DateTime(2026, 1, 20),
      );
      expect(
        episodeIdForRecord(
          at: DateTime(2026, 1, 15),
          recordKind: 'symptom',
          recordId: 'r-1',
          confirmedEpisodes: [later, earlier],
        ),
        'e-earlier',
      );
    });
  });

  group('episodeIdForRecordFromDb', () {
    test('only confirmed episodes claim records by date', () async {
      await repo.upsertEpisode(
        ep(
          'e-suggested',
          DateTime(2026, 3, 1),
          end: DateTime(2026, 3, 10),
          status: FlareEpisode.kStatusSuggested,
        ),
      );
      expect(
        await repo.episodeIdForRecordFromDb(
          at: DateTime(2026, 3, 5),
          recordKind: 'symptom',
          recordId: 'r-9',
        ),
        isNull,
      );
      await repo.setEpisodeStatus(
        'e-suggested',
        FlareEpisode.kStatusConfirmed,
        DateTime(2026, 3, 6),
      );
      expect(
        await repo.episodeIdForRecordFromDb(
          at: DateTime(2026, 3, 5),
          recordKind: 'symptom',
          recordId: 'r-9',
        ),
        'e-suggested',
      );
    });
  });
}
