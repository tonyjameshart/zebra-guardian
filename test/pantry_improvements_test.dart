import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/import/document_import.dart';
import 'package:zebra_guardian/features/import/receipt_text.dart';
import 'package:zebra_guardian/features/import/recipe_text.dart';
import 'package:zebra_guardian/features/pantry/pantry.dart';

/// Pantry improvements + receipt/document parsing (Tony, 2026-11-20):
/// use-first ordering and expiry flagging, the derived shopping
/// list, search / category / sort, one-tap Use, the receipt parser,
/// ingredient itemization, and the existing document route. ALL
/// fixtures are synthetic.
void main() {
  final now = DateTime(2026, 11, 20, 12);

  PantryItem item(
    String name, {
    double quantity = 3,
    DateTime? expiry,
    DateTime? addedAt,
    String category = 'Other',
  }) =>
      PantryItem(
        id: name,
        name: name,
        quantity: quantity,
        expiryDate: expiry,
        addedAt: addedAt ?? DateTime(2026, 11, 1),
        category: category,
      );

  group('use-first ordering and expiry flagging', () {
    test('dated items sort soonest-first, undated last', () {
      final items = [
        item('Rice'),
        item('Juice', expiry: DateTime(2026, 12, 20)),
        item('Milk', expiry: DateTime(2026, 11, 22)),
        item('Old yogurt', expiry: DateTime(2026, 11, 19)),
      ];
      expect(
        useFirstOrder(items).map((i) => i.name),
        ['Old yogurt', 'Milk', 'Juice', 'Rice'],
      );
      // The input list is not mutated.
      expect(items.first.name, 'Rice');
    });

    test('expiry states: expired, expiring soon (7 days), ok, no date',
        () {
      expect(
        pantryExpiryState(item('A', expiry: DateTime(2026, 11, 19)), now),
        PantryExpiryState.expired,
      );
      expect(
        pantryExpiryState(item('B', expiry: DateTime(2026, 11, 23)), now),
        PantryExpiryState.expiringSoon,
      );
      expect(
        pantryExpiryState(item('C', expiry: DateTime(2026, 12, 20)), now),
        PantryExpiryState.ok,
      );
      expect(
        pantryExpiryState(item('D'), now),
        PantryExpiryState.noDate,
      );
    });
  });

  group('search, category, sort (applyPantryView)', () {
    final items = [
      item('Rice flour', quantity: 5, category: 'Baking',
          addedAt: DateTime(2026, 11, 2)),
      item('Rice pasta', quantity: 1, category: 'Grains & pasta',
          addedAt: DateTime(2026, 11, 5)),
      item('Oats', quantity: 2, category: 'Grains & pasta',
          addedAt: DateTime(2026, 11, 3)),
    ];

    test('search filters by name as typed, case-insensitive', () {
      expect(
        applyPantryView(items, query: 'RICE').map((i) => i.name),
        ['Rice flour', 'Rice pasta'],
      );
      expect(applyPantryView(items, query: 'quinoa'), isEmpty);
    });

    test('category filter keeps only that category', () {
      expect(
        applyPantryView(items, category: 'Grains & pasta')
            .map((i) => i.name),
        ['Oats', 'Rice pasta'],
      );
    });

    test('sorts: quantity ascending, recently added first', () {
      expect(
        applyPantryView(items, sort: PantrySort.quantity)
            .map((i) => i.name),
        ['Rice pasta', 'Oats', 'Rice flour'],
      );
      expect(
        applyPantryView(items, sort: PantrySort.recentlyAdded)
            .map((i) => i.name),
        ['Rice pasta', 'Oats', 'Rice flour'],
      );
      expect(
        applyPantryView(items, sort: PantrySort.name).map((i) => i.name),
        ['Oats', 'Rice flour', 'Rice pasta'],
      );
    });
  });

  group('repository: category, Use, shopping list, receipts', () {
    late AppDatabase db;
    late LogRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = LogRepository(db);
    });

    tearDown(() async => db.close());

    test('category round-trips and defaults to Other', () async {
      await repo.addPantryItem(name: 'GF flour', category: 'Baking');
      await repo.addPantryItem(name: 'Misc');
      final all = await repo.pantryItems();
      expect(all.firstWhere((i) => i.name == 'GF flour').category,
          'Baking');
      expect(all.firstWhere((i) => i.name == 'Misc').category, 'Other');
    });

    test('old backups without a category restore as Other', () {
      final back = PantryItem.fromJson({
        'id': 'x1',
        'name': 'Honey',
        'quantity': 1.0,
        'barcode': null,
        'expiryDate': null,
        'addedAt': '2026-11-01T09:00:00.000Z',
      });
      expect(back.category, 'Other');
      expect(back.toJson()['category'], 'Other');
    });

    test('Use decrements by one and floors at zero', () async {
      final saved = await repo.addPantryItem(name: 'Oats', quantity: 1);
      await repo.usePantryItem(saved.id);
      expect((await repo.pantryItems()).single.quantity, 0);
      await repo.usePantryItem(saved.id);
      expect((await repo.pantryItems()).single.quantity, 0);
    });

    test('low stock feeds the list; bought restocks off it', () async {
      final saved = await repo.addPantryItem(name: 'Milk', quantity: 2);
      await repo.usePantryItem(saved.id);
      var all = await repo.pantryItems();
      expect(lowStockItems(all).map((i) => i.name), ['Milk']);
      await repo.restockPantryItem(saved.id);
      all = await repo.pantryItems();
      expect(all.single.quantity, 2);
      expect(lowStockItems(all), isEmpty);
      // Restocking an item already above threshold changes nothing.
      await repo.restockPantryItem(saved.id);
      expect((await repo.pantryItems()).single.quantity, 2);
    });

    test('a confirmed receipt line restocks a match, adds a new name',
        () async {
      final saved = await repo.addPantryItem(name: 'Rice Flour', quantity: 1);
      expect(lowStockItems(await repo.pantryItems()), hasLength(1));
      await repo.addReceiptLineToPantry(name: 'rice flour', quantity: 2);
      var all = await repo.pantryItems();
      expect(all, hasLength(1));
      expect(all.single.quantity, 3);
      expect(lowStockItems(all), isEmpty);
      await repo.addReceiptLineToPantry(name: 'Quinoa', quantity: 1);
      all = await repo.pantryItems();
      expect(all.map((i) => i.name), contains('Quinoa'));
      expect(saved.id, isNotEmpty);
    });
  });

  group('receipt parser', () {
    const receipt = [
      'SAFEWAY STORE 1234',
      'GF PASTA PENNE 3.49',
      'RICE FLOUR 2 @ 2.50 5.00',
      'BANANAS 1.18 lb @ 0.69/lb 0.81',
      'EGGS LARGE 12CT 4.29 F',
      'AA BATTERIES 4PK 6.99',
      'PAPER TOWELS 5.49',
      'SUBTOTAL 26.07',
      'TAX 0.84',
      'TOTAL 26.91',
    ];

    test('itemizes priced lines, skips header and money lines', () {
      final lines = parseReceiptLines(receipt);
      expect(lines.map((l) => l.name), [
        'GF PASTA PENNE',
        'RICE FLOUR',
        'BANANAS',
        'EGGS LARGE 12CT',
        'AA BATTERIES 4PK',
        'PAPER TOWELS',
      ]);
    });

    test('quantities and prices parse per line shape', () {
      final lines = parseReceiptLines(receipt);
      expect(lines[0].quantity, 1);
      expect(lines[0].price, 3.49);
      expect(lines[1].quantity, 2);
      expect(lines[1].price, 5.00);
      expect(lines[2].quantity, closeTo(1.18, 0.001));
      expect(lines[2].price, closeTo(0.81, 0.001));
      expect(lines[3].quantity, 1);
      expect(lines[3].price, 4.29);
    });

    test('routing: food lines to pantry, non-food excluded', () {
      final lines = parseReceiptLines(receipt);
      expect(
        lines.where((l) => l.routesToPantry).map((l) => l.name),
        ['GF PASTA PENNE', 'RICE FLOUR', 'BANANAS', 'EGGS LARGE 12CT'],
      );
      expect(
        lines.where((l) => !l.routesToPantry).map((l) => l.name),
        ['AA BATTERIES 4PK', 'PAPER TOWELS'],
      );
    });
  });

  group('recipe ingredient itemization', () {
    test('mixed quantity formats parse out quantity and unit', () {
      var ing = parseIngredientLine('2 cups flour');
      expect(ing.quantity, 2);
      expect(ing.unit, 'cup');
      expect(ing.name, 'flour');

      ing = parseIngredientLine('1/2 tsp salt');
      expect(ing.quantity, 0.5);
      expect(ing.unit, 'tsp');
      expect(ing.name, 'salt');

      ing = parseIngredientLine('1 1/2 cups rice');
      expect(ing.quantity, 1.5);
      expect(ing.unit, 'cup');
      expect(ing.name, 'rice');

      ing = parseIngredientLine('½ cup milk');
      expect(ing.quantity, 0.5);
      expect(ing.unit, 'cup');
      expect(ing.name, 'milk');

      ing = parseIngredientLine('400 g pasta');
      expect(ing.quantity, 400);
      expect(ing.unit, 'g');
      expect(ing.name, 'pasta');

      ing = parseIngredientLine('two cloves garlic');
      expect(ing.quantity, 2);
      expect(ing.unit, 'clove');
      expect(ing.name, 'garlic');
    });

    test('quantity without a unit, and no quantity at all', () {
      final eggs = parseIngredientLine('3 eggs');
      expect(eggs.quantity, 3);
      expect(eggs.unit, isNull);
      expect(eggs.name, 'eggs');

      final salt = parseIngredientLine('Salt to taste');
      expect(salt.quantity, isNull);
      expect(salt.unit, isNull);
      expect(salt.name, 'Salt to taste');
    });

    test('ingredients match against pantry stock', () {
      final stocked = [
        item('Rice pasta (Brand)', quantity: 3),
        item('Milk', quantity: 1),
      ];
      expect(ingredientStockFor('rice', stocked), IngredientStock.inStock);
      expect(ingredientStockFor('milk', stocked), IngredientStock.low);
      expect(ingredientStockFor('quinoa', stocked), IngredientStock.missing);
    });
  });

  group('existing document route (unchanged importers)', () {
    const avsLines = [
      'After Visit Summary',
      'Discharge Medications',
      'TestMed Alpha 10 MG tablet',
      'Take 1 tablet by mouth once daily.',
      'Samplezole 5 MG capsule',
      'Take 1 capsule by mouth twice daily.',
      'Follow Up',
      'See Dr. Robin Demo, MD in 2 weeks.',
      'Robin Demo, MD',
      'Cardiology',
      '401-555-0199',
    ];

    test('a summary document itemizes to medications and care team',
        () {
      expect(classifyDocument(avsLines), DocumentKind.summary);
      final parsed = parseGenericDocument(avsLines);
      // Routing target: the medication list (medications home).
      expect(parsed.medications.map((m) => m.name), [
        'TestMed Alpha',
        'Samplezole',
      ]);
      // Routing target: the care team list.
      expect(parsed.careTeam.map((m) => m.name), ['Robin Demo, MD']);
    });
  });
}
