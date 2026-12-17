/// Domain models for the Yao Stripe episode layer (schema v11).
///
/// Plain Dart, deliberately free of Drift and Flutter imports: the
/// row-to-model mapping lives in episode_repository.dart so these
/// classes stay usable from pure logic (the pattern model, the
/// suggestion engine) and unit tests without a database.
///
/// The semantics come from Tony's Q12 decisions, 2026-11-23:
/// episodes are stored, user-confirmed records (Q12.3); medication
/// trial responses carry a verdict plus notes and may stand alone
/// outside episodes (Q12.4); episode membership is computed by date
/// with a stored user override that wins (Q12.5).
library;

/// One flare episode: a stored span of days the app suggested from
/// logged symptoms (or the user created), with its confirmation
/// state. [endedAt] is null while the episode is still open.
class FlareEpisode {
  final String id;
  final String packId;
  final DateTime startedAt;
  final DateTime? endedAt;

  /// 'suggested', 'confirmed', or 'dismissed' (see the kStatus*
  /// constants). A dismissed suggestion is kept as a tombstone so
  /// the same range is never proposed twice.
  final String status;

  /// 'app' (suggested), 'user' (created or edited by hand), or
  /// 'auto' (the pack-settings auto-grouping toggle was on).
  final String origin;

  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Flare detail (schema v16): peak severity 0-5, suspected
  /// triggers, what helped — user's own words, never advice.
  final int? severity;
  final String triggers;
  final String whatHelped;

  const FlareEpisode({
    required this.id,
    required this.packId,
    required this.startedAt,
    this.endedAt,
    required this.status,
    required this.origin,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
    this.severity,
    this.triggers = '',
    this.whatHelped = '',
  });

  FlareEpisode copyWith({
    DateTime? endedAt,
    String? status,
    String? notes,
    DateTime? updatedAt,
    int? severity,
    String? triggers,
    String? whatHelped,
  }) => FlareEpisode(
    id: id,
    packId: packId,
    startedAt: startedAt,
    endedAt: endedAt ?? this.endedAt,
    status: status ?? this.status,
    origin: origin,
    notes: notes ?? this.notes,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    severity: severity ?? this.severity,
    triggers: triggers ?? this.triggers,
    whatHelped: whatHelped ?? this.whatHelped,
  );

  static const String kStatusSuggested = 'suggested';
  static const String kStatusConfirmed = 'confirmed';
  static const String kStatusDismissed = 'dismissed';

  static const String kOriginApp = 'app';
  static const String kOriginUser = 'user';
  static const String kOriginAuto = 'auto';
}

/// One recorded medication trial response (Q12.4): the person's own
/// verdict on one medication — helped, no effect, or made it worse —
/// plus optional notes. [episodeId] is null for a standalone trial
/// logged outside any episode; the Doctor Report's trial history
/// covers both kinds.
class EpisodeMedResponse {
  final String id;
  final String? episodeId;
  final String medicationName;

  /// Free-text dose as the person records it ("5 mg", "one tablet").
  final String dose;

  /// 'helped', 'no_effect', or 'worse' (see the kVerdict* constants).
  final String verdict;

  final String notes;
  final DateTime recordedAt;
  final DateTime createdAt;

  const EpisodeMedResponse({
    required this.id,
    this.episodeId,
    required this.medicationName,
    this.dose = '',
    required this.verdict,
    this.notes = '',
    required this.recordedAt,
    required this.createdAt,
  });

  static const String kVerdictHelped = 'helped';
  static const String kVerdictNoEffect = 'no_effect';
  static const String kVerdictWorse = 'worse';
}

/// The user's stored correction to one dated record's episode
/// membership (Q12.5). When an override exists it wins over the
/// date-computed membership: [detached] true means "not in any
/// episode"; a set [episodeId] attaches the record to that episode.
class EpisodeFlagOverride {
  final String id;

  /// 'symptom', 'meal', 'medication', 'vital', 'lab', or
  /// 'med_response'.
  final String recordKind;

  final String recordId;
  final String? episodeId;
  final bool detached;
  final DateTime updatedAt;

  const EpisodeFlagOverride({
    required this.id,
    required this.recordKind,
    required this.recordId,
    this.episodeId,
    required this.detached,
    required this.updatedAt,
  });
}

/// Which confirmed episode a dated record belongs to (Q12.5).
///
/// Pure function, no database: the caller supplies the confirmed
/// episodes and the record's override (if any). The override wins:
/// detached means no episode, and an override episode id is returned
/// even when [at] falls outside that episode's window. Otherwise the
/// episode whose [startedAt, endedAt] span contains [at] wins; an
/// open episode (endedAt null) contains every later date; when spans
/// overlap, the earliest startedAt wins. Returns null when no
/// confirmed episode contains the date.
String? episodeIdForRecord({
  required DateTime at,
  required String recordKind,
  required String recordId,
  required List<FlareEpisode> confirmedEpisodes,
  EpisodeFlagOverride? override,
}) {
  if (override != null) {
    return override.detached ? null : override.episodeId;
  }
  final candidates = confirmedEpisodes.where((e) {
    if (at.isBefore(e.startedAt)) return false;
    final end = e.endedAt;
    return end == null || !at.isAfter(end);
  }).toList();
  if (candidates.isEmpty) return null;
  candidates.sort((a, b) => a.startedAt.compareTo(b.startedAt));
  return candidates.first.id;
}
