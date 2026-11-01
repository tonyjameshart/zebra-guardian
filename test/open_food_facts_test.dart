import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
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

  test('ProductLookupService handles HTTP 429 rate limits', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    final mockClient = MockClient((request) async {
      return http.Response('Too many requests', 429);
    });
    final service = ProductLookupService(repo, client: mockClient);

    expect(
      () => service.lookup('123'),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('Rate limit exceeded'),
        ),
      ),
    );
    await db.close();
  });
}
