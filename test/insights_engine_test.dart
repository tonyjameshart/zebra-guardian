import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/insights_engine.dart';

SymptomEntry symptom(String name, int severity, DateTime at) => SymptomEntry(
      id: '$name-${at.toIso8601String()}',
      timestamp: at,
      symptom: name,
      severity: severity,
      notes: '',
    );

MealEntry meal(List<String> foods, DateTime at,
        {bool glutenFree = true, bool ateOut = false, String notes = ''}) =>
    MealEntry(
      id: 'm-${at.toIso8601String()}-$foods',
      timestamp: at,
      mealType: 'Lunch',
      foods: foods,
      glutenFree: glutenFree,
      ateOut: ateOut,
      notes: notes,
    );

void main() {
  group('exposure confidence scorer (documented GG_PRO weights)', () {
    const scorer = ExposureConfidenceScorer();

    test('full house scores 1.0 and reads high', () {
      final result = scorer.score(
        ingredients: IngredientEvidence.contains,
        hoursToSymptoms: 4,
        mealTags: {'reaction_followed'},
        historyMatched: true,
      );
      expect(result.score, closeTo(1.0, 1e-9));
      expect(result.level, 'high');
    });

    test('timing bands follow the documented points', () {
      double timingOnly(double hours) => scorer
          .score(ingredients: IngredientEvidence.none, hoursToSymptoms: hours)
          .score;
      expect(timingOnly(3), closeTo(0.3, 1e-9));
      expect(timingOnly(1.5), closeTo(0.2, 1e-9));
      expect(timingOnly(10), closeTo(0.15, 1e-9));
      expect(timingOnly(0.5), closeTo(0.1, 1e-9));
      expect(timingOnly(30), closeTo(0.05, 1e-9));
    });

    test('high starts exactly at 0.7', () {
      final result = scorer.score(
        ingredients: IngredientEvidence.contains,
        hoursToSymptoms: 3,
      );
      expect(result.score, closeTo(0.7, 1e-9));
      expect(result.level, 'high');
      final below = scorer.score(
        ingredients: IngredientEvidence.contains,
        hoursToSymptoms: 10,
      );
      expect(below.score, closeTo(0.55, 1e-9));
      expect(below.level, 'medium');
    });

    test('clear ingredients and a safe tag stay low', () {
      final result = scorer.score(
        ingredients: IngredientEvidence.clear,
        hoursToSymptoms: 30,
        mealTags: {'safe'},
      );
      expect(result.level, 'low');
      expect(result.score, lessThan(0.4));
    });

    test('latest episode pairs with the closest preceding meal', () {
      final t = DateTime(2026, 10, 30, 12, 0);
      final result = scorer.latestEpisodeScore(
        symptoms: [symptom('Bloating', 4, t.add(const Duration(hours: 3)))],
        meals: [meal(['bread'], t, glutenFree: false)],
        historyMatched: false,
      );
      expect(result, isNotNull);
      expect(result!.score, closeTo(0.7, 1e-9));
    });
  });

  group('trigger correlation engine', () {
    test('a food followed by symptoms most of the time correlates', () {
      final base = DateTime(2026, 10, 20, 12, 0);
      final meals = <MealEntry>[];
      final symptoms = <SymptomEntry>[];
      for (var i = 0; i < 3; i++) {
        final day = base.add(Duration(days: i * 2));
        meals.add(meal(['quinoa bowl'], day));
        symptoms.add(
          symptom('Fatigue', 3, day.add(const Duration(hours: 2))),
        );
      }
      meals.add(meal(['rice bowl'], base.add(const Duration(days: 8))));
      meals.add(meal(['rice bowl'], base.add(const Duration(days: 10))));

      final results = const TriggerCorrelationEngine()
          .correlate(symptoms: symptoms, meals: meals);
      final quinoa = results.where((r) => r.trigger == 'quinoa bowl');
      expect(quinoa, hasLength(1));
      expect(quinoa.single.strength, 1.0);
      expect(quinoa.single.strengthLabel, 'Strong');
      expect(results.where((r) => r.trigger == 'rice bowl'), isEmpty);
    });
  });

  group('symptom cluster detector (adapted from GG_PRO tests)', () {
    test('three consecutive symptom days form a cluster', () {
      final base = DateTime(2026, 10, 20);
      final clusters = const SymptomClusterDetector().detect([
        symptom('Headache', 3, base),
        symptom('Fatigue', 2, base.add(const Duration(days: 1))),
        symptom('Headache', 4, base.add(const Duration(days: 2))),
      ]);
      expect(clusters, hasLength(1));
      expect(clusters.single.dayCount, 3);
      expect(clusters.single.averageSeverity, closeTo(3.0, 1e-9));
      expect(clusters.single.symptomTypes, contains('Headache'));
    });

    test('a gap day breaks the run; two days is not a cluster', () {
      final base = DateTime(2026, 10, 20);
      final clusters = const SymptomClusterDetector().detect([
        symptom('Headache', 3, base),
        symptom('Fatigue', 2, base.add(const Duration(days: 1))),
        symptom('Headache', 4, base.add(const Duration(days: 3))),
        symptom('Fatigue', 2, base.add(const Duration(days: 4))),
        symptom('Nausea', 2, base.add(const Duration(days: 5))),
      ]);
      expect(clusters, hasLength(1));
      expect(clusters.single.dayCount, 3);
    });

    test('no symptoms, no clusters', () {
      expect(const SymptomClusterDetector().detect(const []), isEmpty);
    });
  });

  group('treatment effectiveness analyzer', () {
    test('compares the two weeks before and after logging starts', () {
      final start = DateTime(2026, 10, 20, 8, 0);
      final meds = [
        for (var i = 0; i < 4; i++)
          MedicationEntry(
            id: 'med$i',
            timestamp: start.add(Duration(days: i * 3)),
            name: 'Midodrine',
            dose: '5 mg',
          ),
      ];
      final symptoms = [
        symptom('Dizziness', 5, start.subtract(const Duration(days: 2))),
        symptom('Dizziness', 5, start.subtract(const Duration(days: 5))),
        symptom('Dizziness', 1, start.add(const Duration(days: 2))),
        symptom('Dizziness', 1, start.add(const Duration(days: 6))),
      ];
      final results = const TreatmentEffectivenessAnalyzer()
          .analyzeMedications(symptoms: symptoms, medications: meds);
      expect(results, hasLength(1));
      expect(results.single.severityBefore, 5.0);
      expect(results.single.severityAfter, 1.0);
      expect(results.single.changePercent, closeTo(-80, 1e-9));
      expect(results.single.summary, contains('candidate pattern'));
    });

    test('fewer than three entries is not analyzed', () {
      final start = DateTime(2026, 10, 20, 8, 0);
      final meds = [
        MedicationEntry(
          id: 'a',
          timestamp: start,
          name: 'One-off',
          dose: '',
        ),
      ];
      final results = const TreatmentEffectivenessAnalyzer()
          .analyzeMedications(symptoms: const [], medications: meds);
      expect(results, isEmpty);
    });
  });
}
