import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/scan/open_food_facts.dart';

void main() {
  test('parses a found product and maps allergen tags to catalog keys', () {
    final product = parseOpenFoodFacts('1234567890123', {
      'status': 1,
      'product': {
        'product_name': 'Rice Crackers',
        'brands': 'Acme',
        'ingredients_text': 'rice flour, salt',
        'allergens_tags': ['en:milk', 'en:eggs'],
        'traces_tags': ['en:gluten'],
      },
    });
    expect(product, isNotNull);
    expect(product!.name, 'Rice Crackers');
    expect(product.brands, 'Acme');
    expect(product.label.ingredientsText, 'rice flour, salt');
    expect(product.label.allergenKeys, {'milk', 'egg'});
    expect(product.label.traceKeys, {'gluten'});
    expect(product.label.hasAllergenData, isTrue);
  });

  test('status 0 (not found) parses to null', () {
    expect(parseOpenFoodFacts('000', {'status': 0}), isNull);
  });

  test('missing allergen declaration is flagged as absent data', () {
    final product = parseOpenFoodFacts('999', {
      'status': 1,
      'product': {'product_name': 'Mystery Bar'},
    });
    expect(product, isNotNull);
    expect(product!.label.hasAllergenData, isFalse);
    expect(product.label.ingredientsText, isEmpty);
    expect(product.label.allergenKeys, isEmpty);
  });

  test('shellfish tags merge crustaceans and molluscs', () {
    final product = parseOpenFoodFacts('555', {
      'status': 1,
      'product': {
        'product_name': 'Seafood Mix',
        'allergens_tags': ['en:crustaceans', 'en:molluscs', 'en:sesame-seeds'],
        'traces_tags': <String>[],
      },
    });
    expect(product!.label.allergenKeys, {'shellfish', 'sesame'});
  });
}
