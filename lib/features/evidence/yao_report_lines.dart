/// Shared line building for the Doctor Report's Yao sections, so
/// the markdown report and the PDF model render the same words
/// (Q12.6: the episode layer appears in the Doctor Report as well as
/// in Insights, separate from the background patterns).
///
/// Dates use the report's ISO date format, like the rest of the
/// report. Medication names, doses, and notes are the patient's
/// stored words and are never translated; only the report's own
/// framing follows the report language.
library;

import '../../core/models/episode.dart';
import '../../core/patterns/episode_summary.dart';
import '../../core/time_utils.dart';
import 'report_language.dart';

/// Whole numbers print without a decimal; anything else gets one
/// decimal place.
String _days(double value) =>
    value == value.roundToDouble()
        ? '${value.round()}'
        : value.toStringAsFixed(1);

int _episodeDays(FlareEpisode ep) {
  final end = ep.endedAt;
  if (end == null) return 0;
  final startDay = DateTime(ep.startedAt.year, ep.startedAt.month, ep.startedAt.day);
  final endDay = DateTime(end.year, end.month, end.day);
  return endDay.difference(startDay).inDays + 1;
}

String _episodeRange(ReportStrings s, FlareEpisode ep) {
  // Plain ASCII separators, like the report's own date range: the
  // PDF renders in Helvetica, which has no en dash.
  final start = formatDateYmd(ep.startedAt);
  final end = ep.endedAt;
  if (end == null) return '$start to ${s.yaoOngoing}';
  return '$start to ${formatDateYmd(end)} (${s.yaoDaysLabel(_episodeDays(ep))})';
}

/// The episode section's lines: the summary counts first, then one
/// line per confirmed episode, oldest first. [episodes] may carry
/// suggestions too; only confirmed episodes are listed.
List<String> yaoEpisodeLines(
  ReportStrings s, {
  required List<FlareEpisode> episodes,
  required EpisodeSummary summary,
}) {
  final confirmed = [
    for (final e in episodes)
      if (e.status == FlareEpisode.kStatusConfirmed) e,
  ]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  return [
    s.yaoEpisodeCountLine(summary.episodeCount, summary.openCount),
    if (summary.meanDurationDays != null)
      s.yaoMeanDurationLine(_days(summary.meanDurationDays!)),
    if (summary.episodesPrecededByNonGf > 0)
      s.yaoPrecededLine(
        s.yaoFactorNonGf,
        summary.episodesPrecededByNonGf,
        summary.episodeCount,
      ),
    if (summary.episodesPrecededByRestaurant > 0)
      s.yaoPrecededLine(
        s.yaoFactorRestaurant,
        summary.episodesPrecededByRestaurant,
        summary.episodeCount,
      ),
    for (final ep in confirmed)
      '${_episodeRange(s, ep)}${ep.notes.isEmpty ? '' : ' — ${ep.notes}'}',
  ];
}

/// The medication trial history (Q12.4): every recorded trial,
/// oldest first. A trial linked to an episode is marked with the
/// episode's dates; a standalone trial is marked as outside
/// episodes, so the history covers both kinds without blurring
/// them.
List<String> yaoTrialLines(
  ReportStrings s, {
  required List<FlareEpisode> episodes,
  required List<EpisodeMedResponse> responses,
}) {
  final byId = {for (final e in episodes) e.id: e};
  final sorted = [...responses]
    ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
  return [
    for (final r in sorted)
      '${r.medicationName}${r.dose.isEmpty ? '' : ' ${r.dose}'}'
          ' — ${s.yaoVerdictLabel(r.verdict)}'
          ' — ${formatDateYmd(r.recordedAt)}'
          ' — ${r.episodeId != null && byId[r.episodeId] != null ? _episodeRange(s, byId[r.episodeId]!) : s.yaoOutsideEpisodes}'
          '${r.notes.isEmpty ? '' : ' — ${r.notes}'}',
  ];
}
