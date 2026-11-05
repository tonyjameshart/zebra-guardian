import '../models/log_entries.dart';
import 'symptom_categorizer.dart';

/// How much evidence stands behind a finding, in words a patient
/// and a clinician both read the same way (v17 shown work). The
/// bands are fixed and mechanical, so the label can never drift
/// from the counts it describes.
enum FindingConfidence { strong, moderate, early }

/// A candidate pattern: a meal factor that preceded a notable share of the
/// user's recent significant symptom episodes.
class PatternFinding {
  const PatternFinding({
    required this.factor,
    required this.hits,
    required this.episodes,
    this.symptomCategory,
  });

  /// Human-readable factor name, e.g. "Restaurant meals".
  final String factor;

  /// Episodes (of [episodes] examined) preceded by the factor.
  final int hits;
  final int episodes;

  /// Optional predominant category of symptoms (e.g. "gastrointestinal").
  final String? symptomCategory;

  String get summary {
    if (symptomCategory != null && symptomCategory != 'other') {
      return '$factor preceded $hits of your last $episodes significant $symptomCategory symptom episodes.';
    }
    return '$factor preceded $hits of your last $episodes significant symptom episodes.';
  }

  /// Share of examined episodes the factor preceded, 0.0 to 1.0.
  double get share => episodes == 0 ? 0 : hits / episodes;

  /// The shown-work confidence band for this finding: strong when
  /// the factor preceded at least half of 8+ episodes, moderate
  /// from 4+ hits at a 35%+ share, early otherwise (which includes
  /// every finding at the detector's minimum reporting threshold).
  FindingConfidence get confidence {
    if (episodes >= 8 && share >= 0.5) return FindingConfidence.strong;
    if (hits >= 4 && share >= 0.35) return FindingConfidence.moderate;
    return FindingConfidence.early;
  }
}

/// On-device pattern detection, generalized from the GG_PRO / Zebra Evidence
/// engine whose behavior was characterized by tests on 2026-10-26:
///
/// - A significant episode is a symptom entry with severity >= 3.
/// - Only the 10 most recent episodes are examined.
/// - A meal counts when it falls in the 6 hours before the episode.
/// - A factor is reported when it precedes at least 3 of those episodes.
///
/// Detection is deterministic and runs entirely on the device. Findings are
/// candidate patterns for the user and their care team to consider, never a
/// diagnosis.
class PatternDetector {
  static const int windowHours = 6;
  static const int minSeverity = 3;
  static const int recentEpisodes = 10;
  static const int minHits = 3;

  List<PatternFinding> detect({
    required List<SymptomEntry> symptoms,
    required List<MealEntry> meals,
  }) {
    final episodes = symptoms.where((s) => s.severity >= minSeverity).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final recent = episodes.take(recentEpisodes).toList();
    if (recent.length < minHits) return const [];

    final categorizer = SymptomCategorizer();
    final categoryCounts = <String, int>{};
    for (final episode in recent) {
      final category = categorizer.categorize(episode.symptom);
      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;
    }
    String? predominantCategory;
    categoryCounts.forEach((cat, count) {
      if (count / recent.length >= 0.6 && cat != 'other') {
        predominantCategory = cat;
      }
    });

    var nonGfHits = 0;
    var restaurantHits = 0;
    for (final episode in recent) {
      final windowStart = episode.timestamp.subtract(
        const Duration(hours: windowHours),
      );
      final inWindow = meals.where(
        (m) =>
            !m.timestamp.isBefore(windowStart) &&
            !m.timestamp.isAfter(episode.timestamp),
      );
      if (inWindow.any((m) => !m.glutenFree)) nonGfHits++;
      if (inWindow.any((m) => m.ateOut)) restaurantHits++;
    }

    final findings = <PatternFinding>[];
    if (nonGfHits >= minHits) {
      findings.add(
        PatternFinding(
          factor: 'Non-gluten-free meals',
          hits: nonGfHits,
          episodes: recent.length,
          symptomCategory: predominantCategory,
        ),
      );
    }
    if (restaurantHits >= minHits) {
      findings.add(
        PatternFinding(
          factor: 'Restaurant meals',
          hits: restaurantHits,
          episodes: recent.length,
          symptomCategory: predominantCategory,
        ),
      );
    }
    findings.sort((a, b) => b.hits.compareTo(a.hits));
    return findings;
  }
}
