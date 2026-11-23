/// The episode layer of the Yao Stripe's pattern model (Q12.6, Tony
/// Hart 2026-11-23): counts over the person's confirmed flare
/// episodes and their medication trials.
///
/// This layer is strictly tracking-only. It reports counts and what
/// was logged before an episode started; it never claims a factor
/// caused an episode, never scores, and never diagnoses. "Preceded"
/// is the strongest word this layer uses.
///
/// It is computed and displayed SEPARATELY from the background
/// pattern detector (PatternDetector), never merged with it.
library;

import '../models/episode.dart';
import '../models/log_entries.dart';

/// Medication trial counts for one medication, across episode-linked
/// and standalone trials alike (Q12.4: the trial history covers
/// both). Counts are mutable because [summarizeEpisodes] builds them.
class MedTrialTally {
  MedTrialTally({required this.medicationName});

  final String medicationName;
  int helped = 0;
  int noEffect = 0;
  int worse = 0;

  int get total => helped + noEffect + worse;
}

/// The episode layer's summary numbers.
class EpisodeSummary {
  const EpisodeSummary({
    required this.episodeCount,
    required this.openCount,
    required this.meanDurationDays,
    required this.episodesPrecededByNonGf,
    required this.episodesPrecededByRestaurant,
    required this.medTallies,
  });

  /// Confirmed episodes only; suggestions and dismissed episodes
  /// never count.
  final int episodeCount;

  /// Confirmed episodes with no end date yet.
  final int openCount;

  /// Mean length of closed episodes in calendar days (inclusive),
  /// or null when no episode has ended yet.
  final double? meanDurationDays;

  /// How many confirmed episodes were preceded, in the 48 hours
  /// before they started, by at least one meal that was not
  /// gluten-free / eaten out. The same two meal signals the
  /// background detector derives; per-episode presence, like its
  /// hits.
  final int episodesPrecededByNonGf;
  final int episodesPrecededByRestaurant;

  /// Trial tallies per medication, most trials first, then name.
  final List<MedTrialTally> medTallies;
}

/// How far back before an episode's start the pre-episode meal
/// window reaches.
const int kEpisodePreWindowHours = 48;

/// Summarizes the episode layer from stored data. Pure and
/// deterministic: the caller supplies everything.
EpisodeSummary summarizeEpisodes({
  required List<FlareEpisode> episodes,
  required List<MealEntry> meals,
  required List<EpisodeMedResponse> responses,
}) {
  final confirmed = [
    for (final e in episodes)
      if (e.status == FlareEpisode.kStatusConfirmed) e,
  ];

  var durationSumDays = 0;
  var closedCount = 0;
  for (final ep in confirmed) {
    final end = ep.endedAt;
    if (end == null) continue;
    final startDay = DateTime(ep.startedAt.year, ep.startedAt.month, ep.startedAt.day);
    final endDay = DateTime(end.year, end.month, end.day);
    durationSumDays += endDay.difference(startDay).inDays + 1;
    closedCount++;
  }

  var precededNonGf = 0;
  var precededRestaurant = 0;
  const window = Duration(hours: kEpisodePreWindowHours);
  for (final ep in confirmed) {
    final windowStart = ep.startedAt.subtract(window);
    var hasNonGf = false;
    var hasRestaurant = false;
    for (final meal in meals) {
      // Window: [start - 48h, start).
      if (meal.timestamp.isBefore(windowStart) ||
          !meal.timestamp.isBefore(ep.startedAt)) {
        continue;
      }
      if (!meal.glutenFree) hasNonGf = true;
      if (meal.ateOut) hasRestaurant = true;
    }
    if (hasNonGf) precededNonGf++;
    if (hasRestaurant) precededRestaurant++;
  }

  final byName = <String, MedTrialTally>{};
  for (final resp in responses) {
    // Defensive: a stored verdict outside the known set is not
    // counted rather than miscounted.
    if (resp.verdict != EpisodeMedResponse.kVerdictHelped &&
        resp.verdict != EpisodeMedResponse.kVerdictNoEffect &&
        resp.verdict != EpisodeMedResponse.kVerdictWorse) {
      continue;
    }
    final tally = byName.putIfAbsent(
      resp.medicationName,
      () => MedTrialTally(medicationName: resp.medicationName),
    );
    switch (resp.verdict) {
      case EpisodeMedResponse.kVerdictHelped:
        tally.helped++;
      case EpisodeMedResponse.kVerdictNoEffect:
        tally.noEffect++;
      case EpisodeMedResponse.kVerdictWorse:
        tally.worse++;
    }
  }
  final tallies = byName.values.toList()
    ..sort((a, b) {
      final byTotal = b.total.compareTo(a.total);
      return byTotal != 0 ? byTotal : a.medicationName.compareTo(b.medicationName);
    });

  return EpisodeSummary(
    episodeCount: confirmed.length,
    openCount: confirmed.where((e) => e.endedAt == null).length,
    meanDurationDays: closedCount == 0 ? null : durationSumDays / closedCount,
    episodesPrecededByNonGf: precededNonGf,
    episodesPrecededByRestaurant: precededRestaurant,
    medTallies: tallies,
  );
}
