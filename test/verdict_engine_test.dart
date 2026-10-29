import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/allergy_profile.dart';
import 'package:zebra_guardian/core/models/product.dart';
import 'package:zebra_guardian/features/scan/verdict_engine.dart';

void main() {
  const engine = VerdictEngine();
  final profile = AllergyProfile.defaults(); // gluten + wheat

  LabelData label({
    String ingredients = '',
    Set<String> allergens = const {},
    Set<String> traces = const {},
    bool hasData = true,
  }) =>
      LabelData(
        ingredientsText: ingredients,
        allergenKeys: allergens,
        traceKeys: traces,
        hasAllergenData: hasData,
      );

  test('structured allergen tag produces a contains verdict', () {
    final verdict = engine.evaluate(
      label(ingredients: 'rice flour, sugar', allergens: {'gluten'}),
      profile,
    );
    expect(verdict.level, VerdictLevel.contains);
    expect(verdict.matches.single.allergenLabel, 'Gluten');
    expect(verdict.headline, contains('Contains'));
  });

  test('ingredient keyword produces a contains verdict with terms', () {
    final verdict = engine.evaluate(
      label(ingredients: 'Wheat flour, water, yeast'),
      profile,
    );
    expect(verdict.level, VerdictLevel.contains);
    expect(verdict.matches.single.allergenLabel, 'Wheat');
    expect(verdict.matches.single.matchedTerms, ['wheat']);
  });

  test('traces produce caution, not contains', () {
    final verdict = engine.evaluate(
      label(ingredients: 'rice, salt', traces: {'gluten'}),
      profile,
    );
    expect(verdict.level, VerdictLevel.caution);
    expect(verdict.matches, isEmpty);
    expect(verdict.cautions.single, contains('traces'));
  });

  test('missing ingredients land on caution, never clean', () {
    final verdict = engine.evaluate(label(), profile);
    expect(verdict.level, VerdictLevel.caution);
    expect(verdict.cautions, isNotEmpty);
  });

  test('no allergen declaration lands on caution', () {
    final verdict = engine.evaluate(
      label(ingredients: 'rice, salt', hasData: false),
      profile,
    );
    expect(verdict.level, VerdictLevel.caution);
  });

  test('a clean label with full data earns the clean verdict', () {
    final verdict = engine.evaluate(
      label(ingredients: 'rice flour, sugar, salt'),
      profile,
    );
    expect(verdict.level, VerdictLevel.noListedFound);
    expect(verdict.matches, isEmpty);
    expect(verdict.cautions, isEmpty);
  });

  test('word boundaries: eggplant is not egg', () {
    final eggProfile = AllergyProfile(
      packId: 'celiac',
      allergenKeys: const {'egg'},
      customAllergens: const [],
    );
    final verdict = engine.evaluate(
      label(ingredients: 'eggplant, tomato, basil'),
      eggProfile,
    );
    expect(verdict.level, VerdictLevel.noListedFound);
  });

  test('custom allergens match as ingredient phrases', () {
    final customProfile = AllergyProfile(
      packId: 'celiac',
      allergenKeys: const {},
      customAllergens: const ['malt'],
    );
    final verdict = engine.evaluate(
      label(ingredients: 'water, barley malt extract'),
      customProfile,
    );
    expect(verdict.level, VerdictLevel.contains);
    expect(verdict.matches.single.allergenLabel, 'malt');
  });
}
