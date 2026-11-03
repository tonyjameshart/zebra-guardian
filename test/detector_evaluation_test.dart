import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/detector_evaluation.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';

void main() {
  const evaluation = DetectorEvaluation();

  MealEntry riskyMeal(String id, DateTime ts) => MealEntry(
        id: id,
        timestamp: ts,
        mealType: 'Lunch',
        foods: const ['regular pasta'],
        glutenFree: false,
        ateOut: false,
      );
  MealEntry safeMeal(String id, DateTime ts) => MealEntry(
        id: id,
        timestamp: ts,
        mealType: 'Lunch',
        foods: const ['rice bowl'],
        glutenFree: true,
        ateOut: false,
      );
  SymptomEntry episode(String id, DateTime ts, {int severity = 4}) =>
      SymptomEntry(id: id, timestamp: ts, symptom: 'Bloating', severity: severity);

  group('DetectorEvaluation.predictedExposed', () {
    test('a risky meal within 6 hours predicts exposure', () {
      final meal = riskyMeal('m1', DateTime.utc(2026, 9, 10, 12));
      final ep = episode('e1', DateTime.utc(2026, 9, 10, 15));
      expect(evaluation.predictedExposed(ep, [meal]), isTrue);
    });

    test('a risky meal 7 hours before does not', () {
      final meal = riskyMeal('m1', DateTime.utc(2026, 9, 10, 8));
      final ep = episode('e1', DateTime.utc(2026, 9, 10, 15));
      expect(evaluation.predictedExposed(ep, [meal]), isFalse);
    });

    test('a safe meal within the window does not', () {
      final meal = safeMeal('m1', DateTime.utc(2026, 9, 10, 12));
      final ep = episode('e1', DateTime.utc(2026, 9, 10, 15));
      expect(evaluation.predictedExposed(ep, [meal]), isFalse);
    });

    test('a restaurant meal counts as risky even when marked GF', () {
      final meal = MealEntry(
        id: 'm1',
        timestamp: DateTime.utc(2026, 9, 10, 12),
        mealType: 'Lunch',
        foods: const ['salad'],
        glutenFree: true,
        ateOut: true,
      );
      final ep = episode('e1', DateTime.utc(2026, 9, 10, 14));
      expect(evaluation.predictedExposed(ep, [meal]), isTrue);
    });
  });

  group('DetectorEvaluation.score', () {
    test('computes the confusion counts and rates', () {
      final meals = [
        riskyMeal('m1', DateTime.utc(2026, 9, 10, 12)),
        safeMeal('m2', DateTime.utc(2026, 9, 11, 12)),
      ];
      final symptoms = [
        // TP: predicted (risky m1 in window), truth true.
        episode('tp', DateTime.utc(2026, 9, 10, 15)),
        // FP: predicted (risky m1 still within 6h), truth false.
        episode('fp', DateTime.utc(2026, 9, 10, 17)),
        // FN: not predicted (only safe m2 around), truth true.
        episode('fn', DateTime.utc(2026, 9, 11, 15)),
        // TN: not predicted, truth false.
        episode('tn', DateTime.utc(2026, 9, 12, 15)),
      ];
      final score = evaluation.score(
        symptoms: symptoms,
        meals: meals,
        groundTruthByEpisodeId: const {
          'tp': true,
          'fp': false,
          'fn': true,
          'tn': false,
        },
      );
      expect(score.truePositives, 1);
      expect(score.falsePositives, 1);
      expect(score.falseNegatives, 1);
      expect(score.trueNegatives, 1);
      expect(score.sensitivity, 0.5);
      expect(score.specificity, 0.5);
      expect(score.precision, 0.5);
      expect(score.accuracy, 0.5);
      expect(score.f1, 0.5);
    });

    test('unlabeled and mild episodes are not scored', () {
      final score = evaluation.score(
        symptoms: [
          episode('unlabeled', DateTime.utc(2026, 9, 10, 15)),
          episode('mild', DateTime.utc(2026, 9, 10, 16), severity: 1),
        ],
        meals: const [],
        groundTruthByEpisodeId: const {'mild': true},
      );
      expect(score.total, 0);
    });
  });

  group('SyntheticDataset.fromJson', () {
    const datasetJson = '''
{
  "patient": {"id": "demo", "displayName": "Demo Patient"},
  "meals": [
    {"id": "m1", "timestamp": "2026-07-29T12:03:00.000Z",
     "mealType": "lunch", "foods": ["regular pasta"],
     "glutenFree": false, "ateOut": false, "notes": ""}
  ],
  "symptoms": [
    {"id": "s1", "timestamp": "2026-07-29T15:00:00.000Z",
     "symptom": "Bloating", "severity": 4, "notes": ""}
  ],
  "meds": [
    {"id": "d1", "timestamp": "2026-07-29T12:05:00.000Z",
     "name": "Multivitamin", "dose": "1 tablet", "notes": ""}
  ]
}
''';

    test('parses the generator format into app entries', () {
      final dataset = SyntheticDataset.fromJson(datasetJson);
      expect(dataset.meals.single.foods, ['regular pasta']);
      expect(dataset.symptoms.single.severity, 4);
      expect(dataset.medications.single.name, 'Multivitamin');
      expect(dataset.medications.single.status, 'taken');
    });

    test('the app detector and evaluator run on parsed data', () {
      // Ten significant episodes, each 3h after a risky meal: the
      // detector must report the non-GF factor, and the evaluator
      // must score them all as true positives when labeled true.
      final meals = <MealEntry>[];
      final symptoms = <SymptomEntry>[];
      final labels = <String, bool>{};
      for (var i = 0; i < 10; i++) {
        final day = DateTime.utc(2026, 8, 1 + i, 12);
        meals.add(riskyMeal('m$i', day));
        final ep = episode('e$i', day.add(const Duration(hours: 3)));
        symptoms.add(ep);
        labels[ep.id] = true;
      }
      final findings =
          PatternDetector().detect(symptoms: symptoms, meals: meals);
      expect(findings.map((f) => f.factor),
          contains('Non-gluten-free meals'));
      final score = evaluation.score(
        symptoms: symptoms,
        meals: meals,
        groundTruthByEpisodeId: labels,
      );
      expect(score.truePositives, 10);
      expect(score.sensitivity, 1.0);
    });
  });
}
