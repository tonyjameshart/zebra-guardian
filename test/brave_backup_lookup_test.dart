import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/scan/brave_backup_lookup.dart';
import 'package:zebra_guardian/features/scan/open_food_facts.dart';

const _braveFixture = {
  'type': 'search',
  'web': {
    'type': 'web',
    'results': [
      {
        'title': 'Nutella Hazelnut Spread 750g - Ferrero',
        'url': 'https://example.com/nutella',
        'description': 'Hazelnut spread with cocoa.',
      },
      {
        'title': 'Nutella 750g | Amazon',
        'url': 'https://example.com/nutella-amazon',
        'description': 'Buy it here.',
      },
    ],
  },
};

void main() {
  test('parses the first result title into a name-only candidate', () {
    final product = parseBraveSearch('8000500267036', _braveFixture);
    expect(product, isNotNull);
    expect(product!.name, 'Nutella Hazelnut Spread 750g');
    expect(product.brands, 'Ferrero');
    expect(product.barcode, '8000500267036');
    expect(product.isBraveBackup, isTrue);
  });

  test('a Brave result carries no ingredients and no allergen data', () {
    final product = parseBraveSearch('8000500267036', _braveFixture);
    expect(product, isNotNull);
    expect(product!.label.ingredientsText, isEmpty);
    expect(product.label.allergenKeys, isEmpty);
    expect(product.label.traceKeys, isEmpty);
    expect(product.label.hasAllergenData, isFalse);
  });

  test('empty results and a missing web block parse to null', () {
    expect(
      parseBraveSearch('123', {
        'web': {'results': <Map<String, dynamic>>[]},
      }),
      isNull,
    );
    expect(parseBraveSearch('123', {'type': 'search'}), isNull);
  });

  test('a digits-only title is skipped for the next result', () {
    final product = parseBraveSearch('8000500267036', {
      'web': {
        'results': [
          {'title': '8000500267036', 'url': 'https://example.com/x'},
          {
            'title': 'Nutella Hazelnut Spread 750g - Ferrero',
            'url': 'https://example.com/nutella',
          },
        ],
      },
    });
    expect(product, isNotNull);
    expect(product!.name, 'Nutella Hazelnut Spread 750g');
  });

  test('Brave is not called when Open Food Facts succeeds', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    final seenHosts = <String>[];
    final mockClient = MockClient((request) async {
      seenHosts.add(request.url.host);
      if (request.url.host.contains('brave')) {
        fail('Brave must not be called when Open Food Facts succeeds');
      }
      return http.Response(
        '{"status": 1, "product": {"product_name": "Rice Crackers", '
        '"brands": "Acme", "ingredients_text": "rice flour, salt", '
        '"allergens_tags": []}}',
        200,
      );
    });
    final service = ProductLookupService(
      repo,
      client: mockClient,
      braveApiKey: 'test-key',
    );

    final product = await service.lookup('1234567890123');
    expect(product, isNotNull);
    expect(product!.name, 'Rice Crackers');
    expect(product.isBraveBackup, isFalse);
    expect(seenHosts, everyElement(contains('openfoodfacts')));
    await db.close();
  });

  test('Brave is called and returned when Open Food Facts misses', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    String? braveToken;
    String? braveQuery;
    final mockClient = MockClient((request) async {
      if (request.url.host.contains('brave')) {
        braveToken = request.headers['X-Subscription-Token'];
        braveQuery = request.url.queryParameters['q'];
        return http.Response(
          '{"type": "search", "web": {"results": [{"title": '
          '"Nutella Hazelnut Spread 750g - Ferrero", '
          '"url": "https://example.com/nutella"}]}}',
          200,
        );
      }
      return http.Response('{"status": 0}', 404);
    });
    final service = ProductLookupService(
      repo,
      client: mockClient,
      braveApiKey: 'test-key',
    );

    final product = await service.lookup('830028000153');
    expect(product, isNotNull);
    expect(product!.isBraveBackup, isTrue);
    expect(product.name, 'Nutella Hazelnut Spread 750g');
    expect(product.brands, 'Ferrero');
    expect(product.label.ingredientsText, isEmpty);
    expect(product.label.hasAllergenData, isFalse);
    // Only the barcode digits are sent, with the key in its header.
    expect(braveQuery, '830028000153');
    expect(braveToken, 'test-key');
    // The attempt is in the privacy ledger under its own class,
    // and the name-only result was not cached.
    final calls = await repo.networkCalls();
    expect(
      calls.any(
        (c) => c.endpointClass == 'brave_backup_lookup' && c.outcome == 'ok',
      ),
      isTrue,
    );
    expect(await repo.cachedProduct('830028000153'), isNull);
    await db.close();
  });

  test('no Brave call when no key is configured', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    final seenHosts = <String>[];
    final mockClient = MockClient((request) async {
      seenHosts.add(request.url.host);
      return http.Response('{"status": 0}', 404);
    });
    // No braveApiKey: the build-time dart-define is empty in tests.
    final service = ProductLookupService(repo, client: mockClient);

    expect(await service.lookup('830028000153'), isNull);
    expect(seenHosts, everyElement(contains('openfoodfacts')));
    await db.close();
  });

  test('a failing Brave call returns null instead of throwing', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    final mockClient = MockClient((request) async {
      if (request.url.host.contains('brave')) {
        return http.Response('Service unavailable', 500);
      }
      return http.Response('{"status": 0}', 404);
    });
    final service = ProductLookupService(
      repo,
      client: mockClient,
      braveApiKey: 'test-key',
    );

    expect(await service.lookup('830028000153'), isNull);
    await db.close();
  });
}
