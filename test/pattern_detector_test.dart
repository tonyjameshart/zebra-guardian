import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';

SymptomEntry symptom(DateTime t, int severity) => SymptomEntry(
      id: 's${t.microsecondsSinceEpoch}',
      timestamp: t,
      symptom: 'Bloating',
      severity: severity,
    );

MealEntry meal(DateTime t, {bool glutenFree = true, bool ateOut = false}) =>
    MealEntry(
      id: 'm${t.microsecondsSinceEpoch}',
      timestamp: t,
      mealType: 'lunch',
      foods: const ['rice'],
      glutenFree: glutenFree,
      ateOut: ateOut,
    );

void main() {
  final detector = PatternDetector();
  final base = DateTime.utc(2026, 10, 20, 12);

  test('restaurant pattern fires when meals precede episodes', () {
    final symptoms = <SymptomEntry>[];
    final meals = <MealEntry>[];
    for (var i = 0; i < 5; i++) {
      final day = base.add(Duration(days: i));
      meals.add(meal(day, glutenFree: true, ateOut: true));
      symptoms.add(symptom(day.add(const Duration(hours: 3)), 4));
    }
    final findings = detector.detect(symptoms: symptoms, meals: meals);
    expect(findings, hasLength(1));
    expect(findings.single.factor, 'Restaurant meals');
    expect(findings.single.hits, 5);
  });

  test('no findings when too few significant episodes', () {
    final symptoms = [symptom(base, 4), symptom(base.add(const Duration(days: 1)), 5)];
    final meals = [meal(base, ateOut: true)];
    expect(detector.detect(symptoms: symptoms, meals: meals), isEmpty);
  });

  test('mild symptoms do not count as episodes', () {
    final symptoms = <SymptomEntry>[];
    final meals = <MealEntry>[];
    for (var i = 0; i < 6; i++) {
      final day = base.add(Duration(days: i));
      meals.add(meal(day, ateOut: true));
      symptoms.add(symptom(day.add(const Duration(hours: 2)), 2));
    }
    expect(detector.detect(symptoms: symptoms, meals: meals), isEmpty);
  });

  test('meals outside the 6 hour window do not count', () {
    final symptoms = <SymptomEntry>[];
    final meals = <MealEntry>[];
    for (var i = 0; i < 5; i++) {
      final day = base.add(Duration(days: i));
      meals.add(meal(day, ateOut: true));
      symptoms.add(symptom(day.add(const Duration(hours: 9)), 4));
    }
    expect(detector.detect(symptoms: symptoms, meals: meals), isEmpty);
  });
}
