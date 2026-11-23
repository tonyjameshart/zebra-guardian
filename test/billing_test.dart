import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/billing/billing_service.dart';
import 'package:zebra_guardian/features/billing/entitlement.dart';
import 'package:zebra_guardian/features/billing/plus_page.dart';

class FakeGateway implements BillingGateway {
  FakeGateway({this.available = true, this.products = const []});

  final bool available;
  final List<StoreProduct> products;
  final StreamController<List<OwnedPurchase>> updates =
      StreamController<List<OwnedPurchase>>.broadcast();
  bool restored = false;
  String? boughtId;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<List<StoreProduct>> queryProducts(Set<String> ids) async =>
      products.where((p) => ids.contains(p.id)).toList();

  @override
  Stream<List<OwnedPurchase>> get purchaseUpdates => updates.stream;

  @override
  Future<void> buy(StoreProduct product) async {
    boughtId = product.id;
    updates.add([
      OwnedPurchase(productId: product.id, purchaseId: 'fake-1'),
    ]);
  }

  @override
  Future<void> restorePurchases() async {
    restored = true;
  }
}

const _plusProduct = StoreProduct(
  id: kPlusYearlyProductId,
  title: 'Zebra Guardian Plus (Yearly)',
  description: 'All packs and advanced exports.',
  priceLabel: '\$29.99',
);
const _lifetimeProduct = StoreProduct(
  id: kLifetimeProductId,
  title: 'Zebra Guardian Plus (Lifetime)',
  description: 'Plus forever.',
  priceLabel: '\$99.00',
);

void main() {
  // While kForceLifetimeEntitlement is on (owner override,
  // 2026-11-12), resolution returns Lifetime for every input;
  // the store-truth expectations revive when it flips off.
  group('entitlement resolution', () {
    test('no purchases is free', () {
      final e = resolveEntitlement(const []);
      if (kForceLifetimeEntitlement) {
        expect(e.tier, EntitlementTier.lifetime);
        expect(e.isPlus, isTrue);
      } else {
        expect(e.tier, EntitlementTier.free);
        expect(e.isPlus, isFalse);
      }
    });

    test('yearly subscription is Plus', () {
      final e = resolveEntitlement(const [kPlusYearlyProductId]);
      if (kForceLifetimeEntitlement) {
        expect(e.tier, EntitlementTier.lifetime);
        expect(e.isLifetime, isTrue);
      } else {
        expect(e.tier, EntitlementTier.plus);
        expect(e.isPlus, isTrue);
        expect(e.isLifetime, isFalse);
      }
    });

    test('lifetime wins over yearly', () {
      final e = resolveEntitlement(
        const [kPlusYearlyProductId, kLifetimeProductId],
      );
      expect(e.tier, EntitlementTier.lifetime);
      expect(e.isLifetime, isTrue);
    });

    test('unknown products do not unlock anything', () {
      expect(
        resolveEntitlement(const ['something_else']).tier,
        kForceLifetimeEntitlement
            ? EntitlementTier.lifetime
            : EntitlementTier.free,
      );
    });
  });

  group('gating matches the product plan', () {
    const free = Entitlement();
    const plus = Entitlement(tier: EntitlementTier.plus);

    test('celiac flagship pack is free, other packs are Plus', () {
      expect(packRequiresPlus('celiac'), isFalse);
      expect(packRequiresPlus('pots'), isTrue);
      expect(canUsePack(free, packId: 'celiac'), isTrue);
      expect(canUsePack(free, packId: 'pots'), isFalse);
      expect(canUsePack(plus, packId: 'pots'), isTrue);
    });

    test('long COVID is free by owner ruling (Tony, 2026-11-23)', () {
      expect(packRequiresPlus('long_covid'), isFalse);
      expect(canUsePack(free, packId: 'long_covid'), isTrue);
      expect(canTogglePackOn(free, packId: 'long_covid'), isTrue);
    });

    test('an already-active Plus pack stays usable when free', () {
      expect(
        canUsePack(free, packId: 'pots', activePackId: 'pots'),
        isTrue,
      );
      expect(
        canUsePack(free, packId: 'mcas', activePackId: 'pots'),
        isFalse,
      );
    });

    test('Doctor Report is free, advanced exports are Plus', () {
      expect(
        canUseExport(free, EvidenceExportKind.doctorReport),
        isTrue,
      );
      expect(canUseExport(free, EvidenceExportKind.fhir), isFalse);
      expect(canUseExport(free, EvidenceExportKind.researchCsv), isFalse);
      expect(canUseExport(free, EvidenceExportKind.dataQuality), isFalse);
      expect(canUseExport(plus, EvidenceExportKind.fhir), isTrue);
    });
  });

  test('billing service persists a purchase into the encrypted store',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    final gateway = FakeGateway(products: const [_plusProduct]);
    final service = BillingService(repository: repository, gateway: gateway);
    await service.start();
    expect(
      service.entitlement.tier,
      kForceLifetimeEntitlement
          ? EntitlementTier.lifetime
          : EntitlementTier.free,
    );

    await gateway.buy(_plusProduct);
    // Let the purchase stream deliver.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      service.entitlement.tier,
      kForceLifetimeEntitlement
          ? EntitlementTier.lifetime
          : EntitlementTier.plus,
    );
    expect(
      await repository.getSetting(kEntitlementTierKey),
      kForceLifetimeEntitlement ? 'lifetime' : 'plus',
    );
    expect(
      await repository.getSetting(kEntitlementProductKey),
      kForceLifetimeEntitlement
          ? kLifetimeProductId
          : kPlusYearlyProductId,
    );

    // A fresh service (a new app launch) reloads the entitlement.
    final reloaded = BillingService(repository: repository, gateway: gateway);
    await reloaded.start();
    expect(
      reloaded.entitlement.tier,
      kForceLifetimeEntitlement
          ? EntitlementTier.lifetime
          : EntitlementTier.plus,
    );
    await service.dispose();
    await reloaded.dispose();
    await db.close();
  });

  testWidgets('paywall shows both products and Restore Purchases',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    final gateway = FakeGateway(
      products: const [_plusProduct, _lifetimeProduct],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: PlusPage(repository: repository, gateway: gateway),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Restore Purchases'), findsOneWidget);
    if (kForceLifetimeEntitlement) {
      // Owner override: the page renders its owned state and
      // offers no purchase cards at all.
      expect(find.text('Buy Plus, yearly'), findsNothing);
      expect(find.text('Buy Plus, lifetime'), findsNothing);
    } else {
      expect(find.text('Buy Plus, yearly'), findsOneWidget);
      expect(find.text('Buy Plus, lifetime'), findsOneWidget);
    expect(find.text('\$29.99'), findsOneWidget);
    expect(find.text('\$99.00'), findsOneWidget);
    }
    await db.close();
  });

  testWidgets('paywall is honest when no store is reachable',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    final gateway = FakeGateway(available: false);
    await tester.pumpWidget(
      MaterialApp(
        home: PlusPage(repository: repository, gateway: gateway),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Purchases are only available in the store version'),
      findsOneWidget,
    );
    if (kForceLifetimeEntitlement) {
      // Owned state: no buy button exists to be disabled.
      expect(
        find.widgetWithText(FilledButton, 'Buy Plus, yearly'),
        findsNothing,
      );
    } else {
      final buyButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Buy Plus, yearly'),
      );
      expect(buyButton.onPressed, isNull);
    }
    await db.close();
  });
}
