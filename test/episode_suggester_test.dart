import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/episode_repository.dart';
import 'package:zebra_guardian/core/models/episode.dart';
import 'package:zebra_guardian/core/patterns/episode_suggester.dart';

/// Episode suggestion engine tests (Q12.3, 2026-11-23): symptom days
/// cluster with a 3-free-day gap rule; candidates never overlap an
/// existing episode of any status (dismissed is a tombstone); the
/// auto-grouping toggle stores confirmed episodes instead.
void main() {
  String Function() ids() {
    var n = 0;
    return () => 'id-${n++}';
  }

  FlareEpisode existing(
    String id,
    DateTime start,
    DateTime? end,
    String status,
  ) => FlareEpisode(
    id: id,
    packId: 'yao',
    startedAt: start,
    endedAt: end,
    status: status,
    origin: FlareEpisode.kOriginApp,
    createdAt: DateTime(2026, 1, 10),
    updatedAt: DateTime(2026, 1, 10),
  );

  group('clusterSymptomDays', () {
    test('empty input returns no clusters', () {
      expect(clusterSymptomDays([]), isEmpty);
    });

    test('a single day is one cluster', () {
      final result = clusterSymptomDays([DateTime(2026, 1, 15, 9, 30)]);
      expect(result, hasLength(1));
      expect(result.single.firstDay, DateTime.utc(2026, 1, 15));
      expect(result.single.lastDay, DateTime.utc(2026, 1, 15));
    });

    test('consecutive days form one cluster', () {
      final result = clusterSymptomDays([
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 2),
        DateTime(2026, 1, 3),
      ]);
      expect(result, hasLength(1));
      expect(result.single.firstDay, DateTime.utc(2026, 1, 1));
      expect(result.single.lastDay, DateTime.utc(2026, 1, 3));
    });

    test('a 3-day difference (2 free days) stays in one cluster', () {
      final result = clusterSymptomDays([
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 4),
      ]);
      expect(result, hasLength(1));
      expect(result.single.lastDay, DateTime.utc(2026, 1, 4));
    });

    test('a 4-day difference (3 free days) splits the cluster', () {
      final result = clusterSymptomDays([
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 5),
      ]);
      expect(result, hasLength(2));
    });

    test('multiple logs on one day collapse, unsorted input is fine', () {
      final result = clusterSymptomDays([
        DateTime(2026, 1, 3, 18, 0),
        DateTime(2026, 1, 1, 8, 0),
        DateTime(2026, 1, 1, 21, 30),
        DateTime(2026, 1, 2, 12, 0),
      ]);
      expect(result, hasLength(1));
      expect(result.single.firstDay, DateTime.utc(2026, 1, 1));
      expect(result.single.lastDay, DateTime.utc(2026, 1, 3));
    });
  });

  group('suggestEpisodes', () {
    final now = DateTime(2026, 1, 10);

    test('a fresh cluster becomes suggested/app, day-boundary span', () {
      final result = suggestEpisodes(
        symptomTimestamps: [DateTime(2026, 1, 5, 14, 0)],
        existingEpisodes: [],
        autoGroup: false,
        now: now,
        newId: ids(),
      );
      expect(result, hasLength(1));
      final ep = result.single;
      expect(ep.status, FlareEpisode.kStatusSuggested);
      expect(ep.origin, FlareEpisode.kOriginApp);
      expect(ep.startedAt, DateTime(2026, 1, 5));
      expect(ep.endedAt, DateTime(2026, 1, 5, 23, 59, 59, 999));
    });

    test('autoGroup stores confirmed/auto instead', () {
      final result = suggestEpisodes(
        symptomTimestamps: [DateTime(2026, 1, 5)],
        existingEpisodes: [],
        autoGroup: true,
        now: now,
        newId: ids(),
      );
      expect(result.single.status, FlareEpisode.kStatusConfirmed);
      expect(result.single.origin, FlareEpisode.kOriginAuto);
    });

    test('overlap with an episode of any status drops the candidate', () {
      for (final status in [
        FlareEpisode.kStatusConfirmed,
        FlareEpisode.kStatusDismissed,
        FlareEpisode.kStatusSuggested,
      ]) {
        final result = suggestEpisodes(
          symptomTimestamps: [DateTime(2026, 1, 5)],
          existingEpisodes: [
            existing('ex', DateTime(2026, 1, 4), DateTime(2026, 1, 6), status),
          ],
          autoGroup: false,
          now: now,
          newId: ids(),
        );
        expect(result, isEmpty, reason: 'status $status must block');
      }
    });

    test('an open episode blocks later clusters', () {
      final result = suggestEpisodes(
        symptomTimestamps: [DateTime(2026, 1, 5), DateTime(2026, 1, 20)],
        existingEpisodes: [
          existing(
            'ex',
            DateTime(2026, 1, 5),
            null,
            FlareEpisode.kStatusConfirmed,
          ),
        ],
        autoGroup: false,
        now: now,
        newId: ids(),
      );
      expect(result, isEmpty);
    });

    test('non-overlapping clusters both survive, ids in order', () {
      final result = suggestEpisodes(
        symptomTimestamps: [DateTime(2026, 1, 15), DateTime(2026, 1, 5)],
        existingEpisodes: [],
        autoGroup: false,
        now: now,
        newId: ids(),
      );
      expect(result, hasLength(2));
      expect(result[0].id, 'id-0');
      expect(result[0].startedAt, DateTime(2026, 1, 5));
      expect(result[1].id, 'id-1');
      expect(result[1].startedAt, DateTime(2026, 1, 15));
    });
  });

  group('refreshEpisodeSuggestions', () {
    test('stores suggestions; a second run stores nothing new', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = EpisodeRepository(db);
      final now = DateTime(2026, 1, 10);
      final first = await refreshEpisodeSuggestions(
        repo: repo,
        symptomTimestamps: [DateTime(2026, 1, 5), DateTime(2026, 1, 6)],
        autoGroup: false,
        now: now,
        newId: ids(),
      );
      expect(first, hasLength(1));
      final stored = await repo.episodes();
      expect(stored, hasLength(1));
      expect(stored.single.status, FlareEpisode.kStatusSuggested);
      final second = await refreshEpisodeSuggestions(
        repo: repo,
        symptomTimestamps: [DateTime(2026, 1, 5), DateTime(2026, 1, 6)],
        autoGroup: false,
        now: now,
        newId: ids(),
      );
      expect(second, isEmpty);
    });
  });
}
