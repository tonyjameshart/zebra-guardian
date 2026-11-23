import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/episode.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/episode_summary.dart';

FlareEpisode _ep({
  required String id,
  required DateTime start,
  DateTime? end,
  String status = FlareEpisode.kStatusConfirmed,
}) =>
    FlareEpisode(
      id: id,
      packId: 'yao',
      startedAt: start,
      endedAt: end,
      status: status,
      origin: FlareEpisode.kOriginUser,
      notes: '',
      createdAt: start,
      updatedAt: start,
    );

MealEntry _meal(DateTime at, {bool glutenFree = true, bool ateOut = false}) =>
    MealEntry(
      id: 'm-${at.microsecondsSinceEpoch}',
      timestamp: at,
      mealType: 'Lunch',
      foods: const ['Rice'],
      glutenFree: glutenFree,
      ateOut: ateOut,
    );

EpisodeMedResponse _resp({
  required String id,
  String? episodeId,
  required String name,
  required String verdict,
}) =>
    EpisodeMedResponse(
      id: id,
      episodeId: episodeId,
      medicationName: name,
      dose: '',
      verdict: verdict,
      notes: '',
      recordedAt: DateTime(2026, 1, 2),
      createdAt: DateTime(2026, 1, 2),
    );

void main() {
  group('summarizeEpisodes', () {
    test('empty inputs return zeros and a null mean', () {
      final result = summarizeEpisodes(episodes: [], meals: [], responses: []);
      expect(result.episodeCount, 0);
      expect(result.openCount, 0);
      expect(result.meanDurationDays, isNull);
      expect(result.episodesPrecededByNonGf, 0);
      expect(result.episodesPrecededByRestaurant, 0);
      expect(result.medTallies, isEmpty);
    });

    test('suggested and dismissed episodes are ignored', () {
      final result = summarizeEpisodes(
        episodes: [
          _ep(
            id: 'e1',
            start: DateTime(2026, 1, 1),
            end: DateTime(2026, 1, 3),
            status: FlareEpisode.kStatusSuggested,
          ),
          _ep(
            id: 'e2',
            start: DateTime(2026, 1, 6),
            status: FlareEpisode.kStatusDismissed,
          ),
        ],
        meals: [],
        responses: [],
      );
      expect(result.episodeCount, 0);
      expect(result.openCount, 0);
    });

    test('durations average closed episodes; open ones only count', () {
      final result = summarizeEpisodes(
        episodes: [
          _ep(id: 'e1', start: DateTime(2026, 1, 1), end: DateTime(2026, 1, 1)),
          _ep(id: 'e2', start: DateTime(2026, 1, 5), end: DateTime(2026, 1, 7)),
          _ep(id: 'e3', start: DateTime(2026, 1, 11)),
        ],
        meals: [],
        responses: [],
      );
      expect(result.episodeCount, 3);
      expect(result.openCount, 1);
      expect(result.meanDurationDays, 2.0); // (1 + 3) / 2
    });

    test('the 48-hour window is [start-48h, start)', () {
      final start = DateTime(2026, 2, 1, 12);
      final ep = _ep(id: 'e1', start: start, end: DateTime(2026, 2, 2));

      final exact = summarizeEpisodes(
        episodes: [ep],
        meals: [_meal(start.subtract(const Duration(hours: 48)), glutenFree: false)],
        responses: [],
      );
      expect(exact.episodesPrecededByNonGf, 1);

      final early = summarizeEpisodes(
        episodes: [ep],
        meals: [
          _meal(start.subtract(const Duration(hours: 48, minutes: 1)), glutenFree: false),
        ],
        responses: [],
      );
      expect(early.episodesPrecededByNonGf, 0);

      final atStart = summarizeEpisodes(
        episodes: [ep],
        meals: [_meal(start, glutenFree: false)],
        responses: [],
      );
      expect(atStart.episodesPrecededByNonGf, 0);
    });

    test('the restaurant tally is independent of the non-GF tally', () {
      final start = DateTime(2026, 3, 1, 12);
      final result = summarizeEpisodes(
        episodes: [_ep(id: 'e1', start: start, end: DateTime(2026, 3, 2))],
        meals: [_meal(start.subtract(const Duration(hours: 24)), ateOut: true)],
        responses: [],
      );
      expect(result.episodesPrecededByRestaurant, 1);
      expect(result.episodesPrecededByNonGf, 0);
    });

    test('tallies group by medication, count standalone trials, sort, '
        'and ignore unknown verdicts', () {
      final result = summarizeEpisodes(
        episodes: [],
        meals: [],
        responses: [
          _resp(id: 'r1', episodeId: 'e1', name: 'Febuxostat', verdict: EpisodeMedResponse.kVerdictHelped),
          _resp(id: 'r2', episodeId: 'e1', name: 'Febuxostat', verdict: EpisodeMedResponse.kVerdictNoEffect),
          _resp(id: 'r3', name: 'Febuxostat', verdict: EpisodeMedResponse.kVerdictWorse),
          _resp(id: 'r4', episodeId: 'e1', name: 'Colchicine', verdict: EpisodeMedResponse.kVerdictHelped),
          _resp(id: 'r5', episodeId: 'e1', name: 'Colchicine', verdict: 'bogus'),
        ],
      );
      expect(result.medTallies, hasLength(2));
      expect(result.medTallies[0].medicationName, 'Febuxostat');
      expect(result.medTallies[0].total, 3);
      expect(result.medTallies[0].helped, 1);
      expect(result.medTallies[0].noEffect, 1);
      expect(result.medTallies[0].worse, 1);
      expect(result.medTallies[1].medicationName, 'Colchicine');
      expect(result.medTallies[1].total, 1);
    });
  });
}
