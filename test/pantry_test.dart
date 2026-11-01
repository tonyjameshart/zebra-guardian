import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/pantry/pantry.dart';

void main() {
  late AppDatabase db;
  late LogRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LogRepository(db);
  });

  tearDown(() async => db.close());

  test('pantry items round-trip with barcode and expiry', () async {
    final saved = await repo.addPantryItem(
      name: 'Rice pasta (Brand)',
      quantity: 3,
      barcode: '8076800195057',
      expiryDate: DateTime(2027, 3, 1),
      at: DateTime(2026, 11, 1, 10),
    );
    expect(saved.quantityLabel, '3');

    final all = await repo.pantryItems();
    expect(all, hasLength(1));
    expect(all.single.name, 'Rice pasta (Brand)');
    expect(all.single.barcode, '8076800195057');
    expect(all.single.quantity, 3);
    expect(all.single.expiryDate, DateTime(2027, 3, 1));
  });

  test('quantity adjusts up and down, never below zero', () async {
    final item = await repo.addPantryItem(name: 'Oats', quantity: 2);
    await repo.adjustPantryQuantity(item.id, 1);
    expect((await repo.pantryItems()).single.quantity, 3);
    await repo.adjustPantryQuantity(item.id, -5);
    expect((await repo.pantryItems()).single.quantity, 0);
  });

  test('items come back sorted by name and can be edited and deleted',
      () async {
    final beans = await repo.addPantryItem(name: 'Beans', quantity: 1);
    await repo.addPantryItem(name: 'Applesauce', quantity: 4);
    var all = await repo.pantryItems();
    expect(all.map((i) => i.name), ['Applesauce', 'Beans']);

    await repo.updatePantryItem(
      beans.copyWith(name: 'Black beans', quantity: 2.5),
    );
    all = await repo.pantryItems();
    expect(all.last.name, 'Black beans');
    expect(all.last.quantityLabel, '2.5');

    await repo.deletePantryItem(beans.id);
    all = await repo.pantryItems();
    expect(all.map((i) => i.name), ['Applesauce']);
  });

  test('pantry items survive a backup dump and restore', () async {
    await repo.addPantryItem(
      name: 'GF flour blend',
      quantity: 2,
      barcode: '1234567890123',
      expiryDate: DateTime(2027, 1, 15),
    );
    final dump = await repo.dumpAllData();
    expect(dump['pantryItems'], hasLength(1));

    final db2 = AppDatabase(NativeDatabase.memory());
    final repo2 = LogRepository(db2);
    await repo2.restoreAllData(dump);
    final restored = await repo2.pantryItems();
    expect(restored, hasLength(1));
    expect(restored.single.name, 'GF flour blend');
    expect(restored.single.barcode, '1234567890123');
    final expiry = restored.single.expiryDate!;
    expect((expiry.year, expiry.month, expiry.day), (2027, 1, 15));
    await db2.close();
  });

  test('PantryItem JSON round-trips a manual item', () {
    final item = PantryItem(
      id: 'x1',
      name: 'Honey',
      quantity: 1.5,
      addedAt: DateTime.utc(2026, 11, 1, 9),
    );
    final back = PantryItem.fromJson(item.toJson());
    expect(back.name, 'Honey');
    expect(back.quantity, 1.5);
    expect(back.barcode, isNull);
    expect(back.expiryDate, isNull);
  });
}
