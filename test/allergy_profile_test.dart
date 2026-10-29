import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/allergy_profile.dart';
import 'package:zebra_guardian/core/models/product.dart';

void main() {
  late AppDatabase db;
  late LogRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LogRepository(db);
  });

  tearDown(() async => db.close());

  test('profile defaults to celiac with gluten and wheat watched', () async {
    final profile = await repo.profile();
    expect(profile.packId, 'celiac');
    expect(profile.allergenKeys, {'gluten', 'wheat'});
    expect(profile.customAllergens, isEmpty);
  });

  test('profile round-trips through the encrypted store layer', () async {
    const saved = AllergyProfile(
      packId: 'celiac',
      allergenKeys: {'gluten', 'milk', 'sesame'},
      customAllergens: ['malt', 'carrageenan'],
    );
    await repo.saveProfile(saved);
    final loaded = await repo.profile();
    expect(loaded.packId, 'celiac');
    expect(loaded.allergenKeys, {'gluten', 'milk', 'sesame'});
    expect(loaded.customAllergens, ['malt', 'carrageenan']);
  });

  test('profile JSON round-trips', () {
    const profile = AllergyProfile(
      packId: 'celiac',
      allergenKeys: {'peanut'},
      customAllergens: ['malt'],
    );
    final back = AllergyProfile.fromJson(profile.toJson());
    expect(back.allergenKeys, {'peanut'});
    expect(back.customAllergens, ['malt']);
  });

  test('product cache round-trips and serves repeat lookups', () async {
    final product = CachedProduct(
      barcode: '3017620422003',
      name: 'Hazelnut Spread',
      brands: 'Acme',
      label: const LabelData(
        ingredientsText: 'sugar, palm oil, hazelnuts',
        allergenKeys: {'tree_nuts', 'milk'},
        traceKeys: {'soy'},
        hasAllergenData: true,
      ),
      fetchedAt: DateTime.utc(2026, 10, 28),
    );
    expect(await repo.cachedProduct(product.barcode), isNull);
    await repo.cacheProduct(product);
    final loaded = await repo.cachedProduct(product.barcode);
    expect(loaded, isNotNull);
    expect(loaded!.displayName, 'Hazelnut Spread (Acme)');
    expect(loaded.label.allergenKeys, {'tree_nuts', 'milk'});
    expect(loaded.label.traceKeys, {'soy'});
  });

  test('favorites round-trip and delete', () async {
    final item = await repo.addFavorite(
      kind: 'meal',
      label: 'Lunch: rice bowl',
      payload: const {
        'mealType': 'Lunch',
        'foods': ['rice bowl'],
        'glutenFree': true,
        'ateOut': false,
      },
    );
    var all = await repo.favorites();
    expect(all, hasLength(1));
    expect(all.single.kind, 'meal');
    expect(all.single.payload['mealType'], 'Lunch');

    await repo.deleteFavorite(item.id);
    all = await repo.favorites();
    expect(all, isEmpty);
  });
}
