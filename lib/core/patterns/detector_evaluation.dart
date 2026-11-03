import 'dart:convert';

import '../models/log_entries.dart';
import 'pattern_detector.dart';

/// Detector evaluation harness (BCBI readiness pass, 2026-11-03).
///
/// An evaluation team does not trust a pattern detector because it
/// fires on a demo; they score it against labeled episodes. This file
/// is that scoring instrument, in the app, using the detector's own
/// exposure rule so the numbers a researcher gets from the app match
/// the numbers the app itself would produce:
///
/// - a significant episode is a symptom entry with severity >= 3
///   (the same threshold as [PatternDetector]);
/// - an episode is predicted exposure-positive when a risky meal
///   (not marked gluten-free, or eaten out) falls in the 6 hours
///   before it (the union of the detector's two factors);
/// - ground truth labels are supplied by the evaluator, one bool per
///   episode id: true when the episode is known to be exposure
///   caused. Unlabeled episodes are not scored.
///
/// For the synthetic 90-day dataset, labels come from the generator's
/// construction; for a future clinical set, they would come from the
/// study protocol. Either way the math here does not change.

/// Confusion counts and the standard rates computed from them.
class EpisodeScore {
  const EpisodeScore({
    required this.truePositives,
    required this.falsePositives,
    required this.falseNegatives,
    required this.trueNegatives,
  });

  final int truePositives;
  final int falsePositives;
  final int falseNegatives;
  final int trueNegatives;

  int get total =>
      truePositives + falsePositives + falseNegatives + trueNegatives;

  double get sensitivity => (truePositives + falseNegatives) == 0
      ? 0
      : truePositives / (truePositives + falseNegatives);

  double get specificity => (trueNegatives + falsePositives) == 0
      ? 0
      : trueNegatives / (trueNegatives + falsePositives);

  double get precision => (truePositives + falsePositives) == 0
      ? 0
      : truePositives / (truePositives + falsePositives);

  double get accuracy => total == 0 ? 0 : (truePositives + trueNegatives) / total;

  double get f1 {
    final denom = 2 * truePositives + falsePositives + falseNegatives;
    return denom == 0 ? 0 : 2 * truePositives / denom;
  }

  String get summary =>
      'TP $truePositives, FP $falsePositives, FN $falseNegatives, '
      'TN $trueNegatives. Sensitivity '
      '${(sensitivity * 100).toStringAsFixed(0)}%, specificity '
      '${(specificity * 100).toStringAsFixed(0)}%, precision '
      '${(precision * 100).toStringAsFixed(0)}%, F1 '
      '${f1.toStringAsFixed(2)}.';
}

class DetectorEvaluation {
  const DetectorEvaluation();

  /// The window the detector itself uses, kept in one place.
  static const int windowHours = PatternDetector.windowHours;

  /// Whether [episode] is predicted exposure-positive under the
  /// detector's rule: a risky meal in the [windowHours] before it.
  bool predictedExposed(SymptomEntry episode, List<MealEntry> meals) {
    final windowStart =
        episode.timestamp.subtract(const Duration(hours: windowHours));
    return meals.any(
      (m) =>
          !m.timestamp.isBefore(windowStart) &&
          !m.timestamp.isAfter(episode.timestamp) &&
          (!m.glutenFree || m.ateOut),
    );
  }

  /// Scores the significant episodes in [symptoms] that have a label
  /// in [groundTruthByEpisodeId] against [meals].
  EpisodeScore score({
    required List<SymptomEntry> symptoms,
    required List<MealEntry> meals,
    required Map<String, bool> groundTruthByEpisodeId,
  }) {
    var tp = 0, fp = 0, fn = 0, tn = 0;
    for (final episode in symptoms) {
      if (episode.severity < PatternDetector.minSeverity) continue;
      final truth = groundTruthByEpisodeId[episode.id];
      if (truth == null) continue;
      final predicted = predictedExposed(episode, meals);
      if (predicted && truth) {
        tp++;
      } else if (predicted && !truth) {
        fp++;
      } else if (!predicted && truth) {
        fn++;
      } else {
        tn++;
      }
    }
    return EpisodeScore(
      truePositives: tp,
      falsePositives: fp,
      falseNegatives: fn,
      trueNegatives: tn,
    );
  }
}

/// Parser for the Zebra Evidence synthetic dataset format (the JSON
/// produced by the demo data generator: top-level patient, meals,
/// symptoms, and meds lists using this app's own entry JSON shapes).
/// It exists so an evaluator can load that dataset straight into the
/// app's engines and reproduce, or challenge, its findings.
class SyntheticDataset {
  const SyntheticDataset({
    required this.symptoms,
    required this.meals,
    required this.medications,
  });

  final List<SymptomEntry> symptoms;
  final List<MealEntry> meals;
  final List<MedicationEntry> medications;

  factory SyntheticDataset.fromJson(String jsonText) {
    final decoded = jsonDecode(jsonText) as Map<String, dynamic>;
    List<T> parse<T>(String key, T Function(Map<String, dynamic>) fromJson) {
      final list = decoded[key] as List<dynamic>? ?? const [];
      return [
        for (final item in list)
          fromJson((item as Map).cast<String, dynamic>()),
      ];
    }

    return SyntheticDataset(
      symptoms: parse('symptoms', SymptomEntry.fromJson),
      meals: parse('meals', MealEntry.fromJson),
      medications: parse('meds', MedicationEntry.fromJson),
    );
  }
}
