import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/product.dart';
import 'package:zebra_guardian/features/pantry/pantry_page.dart';
import 'package:zebra_guardian/features/scan/trusted_product.dart';

/// My-safe-foods layer (v16 change set 2): user trust for products
/// whose app verdict is Caution from missing data, bound to a
/// fingerprint of the label data. Marking persists; unmarking
/// removes; a data change makes the trust stale; the household safe
/// list renders in Pantry with per-entry removal.
void main() {
  const noDataLabel = LabelData(
    ingredientsText: '',
    allergenKeys: {},
    traceKeys: {},
    hasAllergenData: false,
  );

  CachedProduct product(LabelData label) => CachedProduct(
        barcode: '3017620422003',
        name: 'Test Cookies',
        brands: 'TestBrand',
        label: label,
        fetchedAt: DateTime(2026, 11, 1),
      );

  group('fingerprint', () {
    test('is stable for the same label data', () {
      expect(
        labelDataFingerprint(noDataLabel),
        labelDataFingerprint(noDataLabel),
      );
    });

    test('changes when any verdict-relevant field changes', () {
      final base = labelDataFingerprint(noDataLabel);
      const withIngredients = LabelData(
        ingredientsText: 'rice flour, sugar',
        allergenKeys: {},
        traceKeys: {},
        hasAllergenData: false,
      );
      const withAllergen = LabelData(
        ingredientsText: '',
        allergenKeys: {'gluten'},
        traceKeys: {},
        hasAllergenData: true,
      );
      const withDeclaration = LabelData(
        ingredientsText: '',
        allergenKeys: {},
        traceKeys: {},
        hasAllergenData: true,
      );
      expect(labelDataFingerprint(withIngredients), isNot(base));
      expect(labelDataFingerprint(withAllergen), isNot(base));
      expect(labelDataFingerprint(withDeclaration), isNot(base));
    });

    test('trust state follows the fingerprint', () {
      final trusted = TrustedProduct(
        barcode: '3017620422003',
        name: 'Test Cookies (TestBrand)',
        markedAt: DateTime(2026, 11, 1),
        verdictLevel: 'caution',
        fingerprint: labelDataFingerprint(noDataLabel),
      );
      expect(trustStateFor(null, noDataLabel), TrustState.none);
      expect(trustStateFor(trusted, noDataLabel), TrustState.current);
      const changed = LabelData(
        ingredientsText: 'now with ingredients',
        allergenKeys: {},
        traceKeys: {},
        hasAllergenData: false,
      );
      expect(trustStateFor(trusted, changed), TrustState.stale);
    });
  });

  group('repository', () {
    late AppDatabase db;
    late LogRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = LogRepository(db);
    });

    tearDown(() async => db.close());

    test('mark, persistence across reload, and unmark', () async {
      // Whole-second timestamp: the store keeps DateTime at second
      // precision, like every other dated row in the app.
      final trusted = await repo.trustProduct(
        product: product(noDataLabel),
        verdictLevel: 'caution',
        at: DateTime(2026, 11, 1, 10, 30),
      );
      expect(trusted.name, 'Test Cookies (TestBrand)');
      expect(trusted.verdictLevel, 'caution');
      expect(
        trusted.fingerprint,
        labelDataFingerprint(noDataLabel),
      );

      // A fresh repository over the same store sees the trust: the
      // mark persisted, it is not in-memory state.
      final repo2 = LogRepository(db);
      final reloaded = await repo2.trustedProduct('3017620422003');
      expect(reloaded, isNotNull);
      expect(reloaded!.markedAt, trusted.markedAt);
      expect(await repo2.trustedProducts(), hasLength(1));
      expect(
        trustStateFor(reloaded, noDataLabel),
        TrustState.current,
      );

      await repo2.untrustProduct('3017620422003');
      expect(await repo2.trustedProduct('3017620422003'), isNull);
      expect(await repo2.trustedProducts(), isEmpty);
    });

    test('trust goes stale when the stored label data changes', () async {
      await repo.trustProduct(
        product: product(noDataLabel),
        verdictLevel: 'caution',
      );
      final trusted = await repo.trustedProduct('3017620422003');
      // Open Food Facts later fills in the product: new ingredients
      // text and a declaration. Same barcode, different data.
      const updated = LabelData(
        ingredientsText: 'wheat flour, sugar',
        allergenKeys: {'gluten'},
        traceKeys: {},
        hasAllergenData: true,
      );
      expect(trustStateFor(trusted, updated), TrustState.stale);
      expect(trusted!.isCurrentFor(updated), isFalse);
    });

    test('trusted products survive a backup dump and restore', () async {
      await repo.trustProduct(
        product: product(noDataLabel),
        verdictLevel: 'caution',
      );
      final dump = await repo.dumpAllData();
      expect(dump['trustedProducts'], hasLength(1));

      final db2 = AppDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final repo2 = LogRepository(db2);
      await repo2.restoreAllData(dump);
      final restored = await repo2.trustedProduct('3017620422003');
      expect(restored, isNotNull);
      expect(restored!.name, 'Test Cookies (TestBrand)');
    });
  });

  testWidgets('Pantry safe list renders trusted products, removable',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);
    await repository.trustProduct(
      product: product(noDataLabel),
      verdictLevel: 'caution',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PantryPage(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Test Cookies (TestBrand)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Trusted by you'), findsWidgets);
    expect(find.text('Test Cookies (TestBrand)'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove my trust'));
    await tester.pumpAndSettle();
    expect(await repository.trustedProducts(), isEmpty);
    expect(find.text('Test Cookies (TestBrand)'), findsNothing);

    // Unmount inside the test (drift stream cleanup timers).
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
