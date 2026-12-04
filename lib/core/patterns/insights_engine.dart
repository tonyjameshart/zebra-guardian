import '../models/log_entries.dart';

/// The insights engine pack: the GG_PRO correlation suite (trigger
/// correlation, exposure confidence, symptom clusters, treatment
/// effectiveness) reimplemented as pure functions over this app's log
/// entries, following the GG_PRO engines' documented math.
///
/// Everything here produces candidate patterns for discussion with a
/// care team. Nothing here diagnoses, and nothing recommends starting
/// or stopping anything.

// ---------------------------------------------------------------------------
// Trigger correlation engine
// ---------------------------------------------------------------------------

/// A trigger (a food, or a meal flag) and how often symptoms followed it.
class TriggerCorrelation {
  const TriggerCorrelation({
    required this.trigger,
    required this.kind,
    required this.occurrenceCount,
    required this.symptomCount,
    required this.strength,
  });

  final String trigger;

  /// 'food' or 'meal flag'.
  final String kind;
  final int occurrenceCount;
  final int symptomCount;

  /// symptomCount / occurrenceCount, 0.0 to 1.0.
  final double strength;

  String get strengthLabel {
    if (strength >= 0.7) return 'Strong';
    if (strength >= 0.5) return 'Moderate';
    return 'Weak';
  }

  String get summary =>
      '$trigger was followed by symptoms in $symptomCount of '
      '$occurrenceCount logs (${strengthLabel.toLowerCase()} candidate '
      'pattern).';
}

/// Correlates meal contents and meal flags with symptoms that follow
/// within [windowHours]. Ported logic: strength is the share of a
/// trigger's occurrences followed by symptoms; only triggers seen at
/// least [minOccurrences] times with strength at least [minStrength]
/// are reported.
class TriggerCorrelationEngine {
  const TriggerCorrelationEngine();

  static const int windowHours = 24;
  static const int minOccurrences = 2;
  static const double minStrength = 0.3;
  static const int minSeverity = 2;

  List<TriggerCorrelation> correlate({
    required List<SymptomEntry> symptoms,
    required List<MealEntry> meals,
  }) {
    final relevant = symptoms
        .where((s) => s.severity >= minSeverity)
        .toList();

    bool followedBySymptom(MealEntry meal) {
      final end = meal.timestamp.add(const Duration(hours: windowHours));
      return relevant.any(
        (s) => !s.timestamp.isBefore(meal.timestamp) && !s.timestamp.isAfter(end),
      );
    }

    final occurrences = <String, int>{};
    final hits = <String, int>{};
    final kinds = <String, String>{};

    void record(String trigger, String kind, MealEntry meal) {
      occurrences[trigger] = (occurrences[trigger] ?? 0) + 1;
      kinds[trigger] = kind;
      if (followedBySymptom(meal)) hits[trigger] = (hits[trigger] ?? 0) + 1;
    }

    for (final meal in meals) {
      for (final food in meal.foods) {
        final name = food.trim();
        if (name.isNotEmpty) record(name, 'food', meal);
      }
      if (meal.ateOut) record('Ate out', 'meal flag', meal);
      if (!meal.glutenFree) {
        record('Not marked gluten-free', 'meal flag', meal);
      }
    }

    final results = <TriggerCorrelation>[];
    occurrences.forEach((trigger, count) {
      if (count < minOccurrences) return;
      final hitCount = hits[trigger] ?? 0;
      final strength = hitCount / count;
      if (strength < minStrength) return;
      results.add(
        TriggerCorrelation(
          trigger: trigger,
          kind: kinds[trigger]!,
          occurrenceCount: count,
          symptomCount: hitCount,
          strength: strength,
        ),
      );
    });
    results.sort((a, b) => b.strength.compareTo(a.strength));
    return results;
  }
}

// ---------------------------------------------------------------------------
// Exposure confidence scorer
// ---------------------------------------------------------------------------

/// What the ingredient evidence says about one meal.
enum IngredientEvidence { contains, uncertain, clear, none }

/// A scored exposure candidate: how strongly the logged evidence lines
/// up with one meal preceding one symptom episode.
class ExposureConfidence {
  const ExposureConfidence({
    required this.score,
    required this.level,
    required this.factors,
  });

  /// 0.0 to 1.0.
  final double score;

  /// 'high' at 0.7+, 'medium' at 0.4+, otherwise 'low'.
  final String level;

  /// Plain-language notes on what contributed, for the user to weigh.
  final List<String> factors;
}

/// The documented GG_PRO weighting: ingredients 0.4, timing 0.3,
/// tags 0.2, history 0.1. High confidence starts at 0.7.
class ExposureConfidenceScorer {
  const ExposureConfidenceScorer();

  static const double weightIngredients = 0.4;
  static const double weightTiming = 0.3;
  static const double weightTags = 0.2;
  static const double weightHistory = 0.1;
  static const double highThreshold = 0.7;
  static const double mediumThreshold = 0.4;

  ExposureConfidence score({
    required IngredientEvidence ingredients,
    double? hoursToSymptoms,
    Set<String> mealTags = const {},
    bool historyMatched = false,
  }) {
    final factors = <String>[];
    var score = 0.0;

    // Ingredients, up to 0.4.
    switch (ingredients) {
      case IngredientEvidence.contains:
        score += weightIngredients;
        factors.add('The meal was not marked gluten-free.');
      case IngredientEvidence.uncertain:
        score += 0.1;
        factors.add('The ingredients were uncertain.');
      case IngredientEvidence.clear:
        factors.add('The meal was marked gluten-free.');
      case IngredientEvidence.none:
        factors.add('No ingredient information was logged.');
    }

    // Timing, up to 0.3.
    if (hoursToSymptoms != null) {
      final h = hoursToSymptoms;
      if (h >= 2 && h <= 6) {
        score += weightTiming;
        factors.add('Symptoms started 2 to 6 hours after the meal.');
      } else if (h >= 1 && h < 2) {
        score += 0.2;
        factors.add('Symptoms started 1 to 2 hours after the meal.');
      } else if (h > 6 && h <= 24) {
        score += 0.15;
        factors.add('Symptoms started 6 to 24 hours after the meal.');
      } else if (h < 1) {
        score += 0.1;
        factors.add('Symptoms started within an hour of the meal.');
      } else {
        score += 0.05;
        factors.add('Symptoms started more than a day after the meal.');
      }
    }

    // Tags, up to 0.2.
    if (mealTags.contains('reaction_followed')) {
      score += weightTags;
      factors.add('The meal was noted as followed by a reaction.');
    } else if (mealTags.contains('suspected')) {
      score += 0.1;
      factors.add('The meal was noted as suspected.');
    } else if (mealTags.contains('safe')) {
      factors.add('The meal was noted as safe.');
    }

    // History, up to 0.1.
    if (historyMatched) {
      score += weightHistory;
      factors.add('A similar pattern has shown up in the log before.');
    }

    score = score.clamp(0.0, 1.0);
    final level = score >= highThreshold
        ? 'high'
        : score >= mediumThreshold
            ? 'medium'
            : 'low';
    return ExposureConfidence(score: score, level: level, factors: factors);
  }

  /// Scores the most recent significant episode against the meal that
  /// most closely precedes it (within 48 hours), or null when there is
  /// no such pair. [historyMatched] comes from the pattern detector.
  ExposureConfidence? latestEpisodeScore({
    required List<SymptomEntry> symptoms,
    required List<MealEntry> meals,
    required bool historyMatched,
  }) {
    final episodes = symptoms.where((s) => s.severity >= 3).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    if (episodes.isEmpty || meals.isEmpty) return null;
    final episode = episodes.first;
    MealEntry? closest;
    for (final meal in meals) {
      if (meal.timestamp.isAfter(episode.timestamp)) continue;
      final gap = episode.timestamp.difference(meal.timestamp);
      if (gap > const Duration(hours: 48)) continue;
      if (closest == null ||
          meal.timestamp.isAfter(closest.timestamp)) {
        closest = meal;
      }
    }
    if (closest == null) return null;
    final notes = closest.notes.toLowerCase();
    return score(
      ingredients: closest.glutenFree
          ? IngredientEvidence.clear
          : IngredientEvidence.contains,
      hoursToSymptoms:
          episode.timestamp.difference(closest.timestamp).inMinutes / 60.0,
      mealTags: {
        if (notes.contains('reaction')) 'reaction_followed',
        if (notes.contains('suspect')) 'suspected',
        if (notes.contains('safe')) 'safe',
      },
      historyMatched: historyMatched,
    );
  }
}

// ---------------------------------------------------------------------------
// Symptom cluster detector
// ---------------------------------------------------------------------------

/// A run of consecutive days with symptoms (a flare-shaped stretch).
class SymptomCluster {
  const SymptomCluster({
    required this.startDay,
    required this.endDay,
    required this.dayCount,
    required this.averageSeverity,
    required this.symptomTypes,
  });

  final DateTime startDay;
  final DateTime endDay;
  final int dayCount;
  final double averageSeverity;
  final Set<String> symptomTypes;

  String get summary {
    final types = symptomTypes.isEmpty
        ? 'symptoms'
        : (symptomTypes.toList()..sort()).take(3).join(', ');
    return '$dayCount days in a row with $types, average severity '
        '${averageSeverity.toStringAsFixed(1)}.';
  }
}

/// Detects clusters: 3 or more consecutive days that each have at
/// least one ailment entry (severity 1+). Ported from the GG_PRO
/// cluster detector, which worked on per-day logs; here entries
/// are grouped by day. Severity 0 "feeling well" logs (2026-12-04)
/// are not symptom days: they never build or extend a cluster.
class SymptomClusterDetector {
  const SymptomClusterDetector();

  static const int minClusterDays = 3;

  List<SymptomCluster> detect(List<SymptomEntry> symptoms) {
    final ailments = symptoms.where((s) => s.severity > 0).toList();
    if (ailments.isEmpty) return const [];
    final byDay = <DateTime, List<SymptomEntry>>{};
    for (final s in ailments) {
      final day = DateTime(s.timestamp.year, s.timestamp.month, s.timestamp.day);
      byDay.putIfAbsent(day, () => []).add(s);
    }
    final days = byDay.keys.toList()..sort();

    final clusters = <SymptomCluster>[];
    var run = <DateTime>[days.first];
    void closeRun() {
      if (run.length >= minClusterDays) {
        final entries = [for (final d in run) ...byDay[d]!];
        clusters.add(
          SymptomCluster(
            startDay: run.first,
            endDay: run.last,
            dayCount: run.length,
            averageSeverity: entries.fold<int>(0, (sum, e) => sum + e.severity) /
                entries.length,
            symptomTypes: {for (final e in entries) e.symptom},
          ),
        );
      }
    }

    for (var i = 1; i < days.length; i++) {
      if (days[i].difference(days[i - 1]).inDays == 1) {
        run.add(days[i]);
      } else {
        closeRun();
        run = [days[i]];
      }
    }
    closeRun();
    return clusters;
  }
}

// ---------------------------------------------------------------------------
// Treatment effectiveness analyzer
// ---------------------------------------------------------------------------

/// A before/after look at logged symptom severity around the days a
/// medication was being logged. Observational only: a change in a log
/// can have many causes, and this never says a medication works or
/// does not work.
class MedicationEffectiveness {
  const MedicationEffectiveness({
    required this.name,
    required this.entriesLogged,
    required this.severityBefore,
    required this.severityAfter,
  });

  final String name;
  final int entriesLogged;

  /// Mean symptom severity in the two weeks before logging started.
  final double severityBefore;

  /// Mean symptom severity in the two weeks after logging started.
  final double severityAfter;

  double get changePercent => severityBefore == 0
      ? 0
      : (severityAfter - severityBefore) / severityBefore * 100;

  String get summary {
    final direction = changePercent <= -10
        ? 'lower'
        : changePercent >= 10
            ? 'higher'
            : 'about the same';
    return 'Average symptom severity was ${severityBefore.toStringAsFixed(1)} '
        'in the two weeks before $name logging and '
        '${severityAfter.toStringAsFixed(1)} in the two weeks after, which '
        'reads as $direction. Many things can move a log like this, so '
        'treat it as a candidate pattern, not an answer.';
  }
}

/// Compares average symptom severity in the 14 days before a
/// medication's first logged entry with the 14 days after. Needs at
/// least 3 logged entries and symptoms in both windows. Severity 0
/// "feeling well" logs (2026-12-04) are not symptom measurements
/// and are excluded from both windows: a good day is the absence
/// of a symptom, not a zero reading of one.
class TreatmentEffectivenessAnalyzer {
  const TreatmentEffectivenessAnalyzer();

  static const int windowDays = 14;
  static const int minEntries = 3;

  List<MedicationEffectiveness> analyzeMedications({
    required List<SymptomEntry> symptoms,
    required List<MedicationEntry> medications,
  }) {
    final byName = <String, List<MedicationEntry>>{};
    for (final med in medications) {
      byName.putIfAbsent(med.name, () => []).add(med);
    }
    final results = <MedicationEffectiveness>[];
    byName.forEach((name, entries) {
      if (entries.length < minEntries) return;
      final sorted = [...entries]
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
      final start = sorted.first.timestamp;
      final beforeStart = start.subtract(const Duration(days: windowDays));
      final afterEnd = start.add(const Duration(days: windowDays));
      final before = symptoms
          .where((s) =>
              s.severity > 0 &&
              !s.timestamp.isBefore(beforeStart) && s.timestamp.isBefore(start))
          .toList();
      final after = symptoms
          .where((s) =>
              s.severity > 0 &&
              !s.timestamp.isBefore(start) && s.timestamp.isBefore(afterEnd))
          .toList();
      if (before.isEmpty || after.isEmpty) return;
      double mean(List<SymptomEntry> list) =>
          list.fold<int>(0, (sum, e) => sum + e.severity) / list.length;
      results.add(
        MedicationEffectiveness(
          name: name,
          entriesLogged: entries.length,
          severityBefore: mean(before),
          severityAfter: mean(after),
        ),
      );
    });
    results.sort((a, b) => a.name.compareTo(b.name));
    return results;
  }
}
