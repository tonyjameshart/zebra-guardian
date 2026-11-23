import '../database/episode_repository.dart';
import '../models/episode.dart';

/// The episode suggestion engine for the Yao Stripe (Q12.3, Tony,
/// 2026-11-23): episodes are stored records the app SUGGESTS from
/// logged symptoms; the user confirms or fixes them. A pack-settings
/// toggle switches to fully automatic grouping, in which suggestions
/// are stored already-confirmed.
///
/// The clustering and candidate logic here is pure and deterministic
/// — time and ids are injected — so it is unit-tested without a
/// database. [refreshEpisodeSuggestions] is the thin async glue.

/// Consecutive symptom-free days that close an episode: two log days
/// belong to the same episode while the gap between them is at most
/// this many free days. Named and tunable on purpose; changing it
/// changes suggestion behavior everywhere at once.
const int kEpisodeGapDays = 3;

/// One run of symptom-log days close enough together to be a single
/// candidate episode. Days are UTC-normalized calendar days (time
/// zeroed) so gap arithmetic is never skewed by daylight-saving
/// shifts; consumers use the year/month/day components.
class EpisodeCluster {
  final DateTime firstDay;
  final DateTime lastDay;

  const EpisodeCluster({required this.firstDay, required this.lastDay});
}

/// Reduce [timestamps] to unique calendar days and group them into
/// clusters: consecutive log days stay in one cluster while the gap
/// between them is at most [kEpisodeGapDays] symptom-free days (a
/// day difference of kEpisodeGapDays + 1 or more splits).
List<EpisodeCluster> clusterSymptomDays(List<DateTime> timestamps) {
  if (timestamps.isEmpty) return const [];
  final days =
      timestamps
          .map((t) => DateTime.utc(t.year, t.month, t.day))
          .toSet()
          .toList()
        ..sort();
  final clusters = <EpisodeCluster>[];
  var start = days.first;
  var last = days.first;
  for (final day in days.skip(1)) {
    if (day.difference(last).inDays > kEpisodeGapDays) {
      clusters.add(EpisodeCluster(firstDay: start, lastDay: last));
      start = day;
    }
    last = day;
  }
  clusters.add(EpisodeCluster(firstDay: start, lastDay: last));
  return clusters;
}

/// Build the candidate episodes for [symptomTimestamps].
///
/// Each cluster becomes one candidate spanning its first day at
/// 00:00 through its last day at 23:59:59.999 (local day boundaries,
/// so every record logged on those days falls inside the membership
/// window). A candidate is dropped when its span overlaps ANY
/// existing episode — suggested, confirmed, or dismissed: a
/// dismissed suggestion is a tombstone whose range must never be
/// proposed again (Q12.3), and an open episode (endedAt null)
/// overlaps everything after its start.
///
/// With [autoGroup] the candidates are stored-ready as confirmed
/// with origin 'auto'; otherwise suggested with origin 'app'.
List<FlareEpisode> suggestEpisodes({
  required List<DateTime> symptomTimestamps,
  required List<FlareEpisode> existingEpisodes,
  required bool autoGroup,
  required DateTime now,
  required String Function() newId,
  String packId = 'yao',
}) {
  final status = autoGroup
      ? FlareEpisode.kStatusConfirmed
      : FlareEpisode.kStatusSuggested;
  final origin = autoGroup ? FlareEpisode.kOriginAuto : FlareEpisode.kOriginApp;
  final candidates = <FlareEpisode>[];
  for (final cluster in clusterSymptomDays(symptomTimestamps)) {
    final startedAt = DateTime(
      cluster.firstDay.year,
      cluster.firstDay.month,
      cluster.firstDay.day,
    );
    final endedAt = DateTime(
      cluster.lastDay.year,
      cluster.lastDay.month,
      cluster.lastDay.day,
      23,
      59,
      59,
      999,
    );
    final overlaps = existingEpisodes.any((ep) {
      final existingEnd = ep.endedAt ?? DateTime(9999, 12, 31);
      return startedAt.isBefore(existingEnd) && !endedAt.isBefore(ep.startedAt);
    });
    if (overlaps) continue;
    candidates.add(
      FlareEpisode(
        id: newId(),
        packId: packId,
        startedAt: startedAt,
        endedAt: endedAt,
        status: status,
        origin: origin,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }
  return candidates;
}

/// Refresh the stored suggestions for one pack: load every episode
/// (dismissed included, so tombstones block re-proposal), build the
/// candidates, store them, and return what was stored. Running it
/// twice over the same logs stores nothing the second time.
Future<List<FlareEpisode>> refreshEpisodeSuggestions({
  required EpisodeRepository repo,
  required List<DateTime> symptomTimestamps,
  required bool autoGroup,
  required DateTime now,
  required String Function() newId,
  String packId = 'yao',
}) async {
  final existing = await repo.episodes(
    packId: packId,
    includeDismissed: true,
  );
  final suggestions = suggestEpisodes(
    symptomTimestamps: symptomTimestamps,
    existingEpisodes: existing,
    autoGroup: autoGroup,
    now: now,
    newId: newId,
    packId: packId,
  );
  for (final ep in suggestions) {
    await repo.upsertEpisode(ep);
  }
  return suggestions;
}
