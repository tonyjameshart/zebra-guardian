import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/billing/billing_service.dart';
import 'package:zebra_guardian/features/billing/entitlement.dart';
import 'package:zebra_guardian/features/packs/condition_pack.dart';

/// Minimal store seam: no products, no purchase stream activity.
class _FakeGateway implements BillingGateway {
  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<List<StoreProduct>> queryProducts(Set<String> ids) async => const [];

  @override
  Stream<List<OwnedPurchase>> get purchaseUpdates =>
      const Stream<List<OwnedPurchase>>.empty();

  @override
  Future<void> buy(StoreProduct product) async {}

  @override
  Future<void> restorePurchases() async {}
}

void main() {
  const free = Entitlement();
  const plus = Entitlement(tier: EntitlementTier.plus);

  group('demo mode defaults (a)', () {
    test('demo off, active set empty, no demo access to any pack', () {
      const demo = PackDemoState();
      expect(demo.enabled, isFalse);
      expect(demo.activePackIds, isEmpty);
      for (final pack in allPacks) {
        expect(demo.grantsAccessTo(pack.id), isFalse, reason: pack.id);
        expect(
          packAccessIsDemoOnly(free, packId: pack.id, demo: demo),
          isFalse,
          reason: pack.id,
        );
      }
      // A free user still cannot open a Plus pack by default, and
      // the free flagship is untouched by demo state.
      expect(canUsePackWithDemo(free, packId: 'pots', demo: demo), isFalse);
      expect(canUsePackWithDemo(free, packId: 'celiac', demo: demo), isTrue);
    });

    test('empty settings decode to the default state', () {
      final demo = PackDemoState.fromSettings();
      expect(demo.enabled, isFalse);
      expect(demo.activePackIds, isEmpty);
      expect(decodeDemoPackIds(null), isEmpty);
      expect(decodeDemoPackIds(''), isEmpty);
    });
  });

  group('demo activation is a set of toggles', () {
    test('(b) activating pack A grants A only', () {
      const demo = PackDemoState(enabled: true, activePackIds: {'pots'});
      expect(canUsePackWithDemo(free, packId: 'pots', demo: demo), isTrue);
      expect(packAccessIsDemoOnly(free, packId: 'pots', demo: demo), isTrue);
      for (final id in [
        'mcas',
        'cvid',
        'eds',
        'mastocytosis',
        'marfan',
        'loeys_dietz',
      ]) {
        expect(
          canUsePackWithDemo(free, packId: id, demo: demo),
          isFalse,
          reason: id,
        );
      }
    });

    test('(c) activating pack B adds it; A stays active', () {
      var demo = const PackDemoState(enabled: true, activePackIds: {'pots'});
      demo = demo.withPackToggled('mcas', true);
      expect(demo.activePackIds, {'pots', 'mcas'});
      expect(canUsePackWithDemo(free, packId: 'pots', demo: demo), isTrue);
      expect(canUsePackWithDemo(free, packId: 'mcas', demo: demo), isTrue);
      expect(canUsePackWithDemo(free, packId: 'cvid', demo: demo), isFalse);
    });

    test('(d) toggling pack A off revokes A only; B stays active', () {
      var demo = const PackDemoState(
        enabled: true,
        activePackIds: {'pots', 'mcas'},
      );
      demo = demo.withPackToggled('pots', false);
      expect(demo.activePackIds, {'mcas'});
      expect(canUsePackWithDemo(free, packId: 'pots', demo: demo), isFalse);
      expect(canUsePackWithDemo(free, packId: 'mcas', demo: demo), isTrue);
    });

    test('(f) demo mode off makes every activation inert', () {
      const demo = PackDemoState(
        enabled: false,
        activePackIds: {'pots', 'mcas'},
      );
      expect(demo.grantsAccessTo('pots'), isFalse);
      expect(demo.grantsAccessTo('mcas'), isFalse);
      expect(canUsePackWithDemo(free, packId: 'pots', demo: demo), isFalse);
      expect(canUsePackWithDemo(free, packId: 'mcas', demo: demo), isFalse);
      // The stored selection survives while the mode is off.
      expect(demo.activePackIds, {'pots', 'mcas'});
    });

    test('a Plus user gains nothing and loses nothing from demo', () {
      const demo = PackDemoState(enabled: true, activePackIds: {'pots'});
      expect(canUsePackWithDemo(plus, packId: 'pots', demo: demo), isTrue);
      // Access is real, not demo-only, so no DEMO label is due.
      expect(packAccessIsDemoOnly(plus, packId: 'pots', demo: demo), isFalse);
    });

    test('pack id sets round trip through the settings encoding', () {
      final encoded = encodeDemoPackIds({'pots', 'mcas'});
      expect(encoded, 'mcas,pots');
      expect(decodeDemoPackIds(encoded), {'pots', 'mcas'});
      final demo = PackDemoState.fromSettings(
        enabledRaw: 'true',
        packIdsRaw: encoded,
      );
      expect(demo.enabled, isTrue);
      expect(demo.activePackIds, {'pots', 'mcas'});
    });
  });

  group('simulated tier', () {
    test('(a) tier None with an empty pack set grants nothing', () {
      const demo = PackDemoState(enabled: true, tier: DemoTier.none);
      for (final pack in allPacks) {
        // Free packs (celiac; long COVID since v25) are usable
        // without any grant — they are not the overlay's to give.
        if (kFreePackIds.contains(pack.id)) continue;
        expect(
          canUsePackWithDemo(free, packId: pack.id, demo: demo),
          isFalse,
          reason: pack.id,
        );
      }
    });

    test('(b) simulated Plus makes every pack demo-accessible', () {
      const demo = PackDemoState(enabled: true, tier: DemoTier.plus);
      for (final pack in allPacks) {
        expect(
          canUsePackWithDemo(free, packId: pack.id, demo: demo),
          isTrue,
          reason: pack.id,
        );
      }
      // The access is the overlay's, not a real entitlement's.
      expect(packAccessIsDemoOnly(free, packId: 'mcas', demo: demo), isTrue);
    });

    test('(c) simulated Lifetime makes every pack demo-accessible', () {
      const demo = PackDemoState(enabled: true, tier: DemoTier.lifetime);
      for (final pack in allPacks) {
        expect(
          canUsePackWithDemo(free, packId: pack.id, demo: demo),
          isTrue,
          reason: pack.id,
        );
      }
      expect(packAccessIsDemoOnly(free, packId: 'pots', demo: demo), isTrue);
    });

    test('(d) tier back to None revokes tier access; toggled packs stay', () {
      var demo = const PackDemoState(
        enabled: true,
        tier: DemoTier.plus,
        activePackIds: {'pots'},
      );
      demo = demo.withTier(DemoTier.none);
      expect(demo.tier, DemoTier.none);
      expect(canUsePackWithDemo(free, packId: 'pots', demo: demo), isTrue);
      expect(canUsePackWithDemo(free, packId: 'mcas', demo: demo), isFalse);
    });

    test('the simulated tier persists through the settings encoding', () {
      expect(
        PackDemoState.fromSettings(tierRaw: 'lifetime').tier,
        DemoTier.lifetime,
      );
      expect(PackDemoState.fromSettings(tierRaw: 'plus').tier, DemoTier.plus);
      expect(DemoTier.fromStorage('bogus'), DemoTier.none);
      expect(DemoTier.fromStorage(null), DemoTier.none);
    });
  });

  group('owner lifetime grant (the demo-flavor mechanism)', () {
    test('the persisted Lifetime the demo flavors write resolves to '
        'full real access', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      // Exactly what DemoSeeder writes in the non-production demo
      // flavors: a real Lifetime entitlement in the standard
      // entitlement settings, nothing hard-coded anywhere.
      await repository.setSetting(kEntitlementTierKey, 'lifetime');
      await repository.setSetting(kEntitlementProductKey, kLifetimeProductId);
      await repository.setSetting(
        kEntitlementUpdatedAtKey,
        DateTime.now().toUtc().toIso8601String(),
      );
      final service = BillingService(
        repository: repository,
        gateway: _FakeGateway(),
      );
      await service.start();
      expect(service.entitlement.tier, EntitlementTier.lifetime);
      expect(service.entitlement.isLifetime, isTrue);
      for (final pack in allPacks) {
        expect(
          canUsePack(service.entitlement, packId: pack.id),
          isTrue,
          reason: pack.id,
        );
      }
      expect(
        canUseExport(service.entitlement, EvidenceExportKind.fhir),
        isTrue,
      );
      await service.dispose();
      await db.close();
    });
  });

  test(
    '(e) demo toggles never modify purchase or entitlement records',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      final service = BillingService(
        repository: repository,
        gateway: _FakeGateway(),
      );
      await service.start();

      // Give the store a real entitlement first, so "unchanged" is
      // checked against something worth protecting.
      await service.applyOwnedProducts(const [kPlusYearlyProductId]);
      expect(
        service.entitlement.tier,
        kForceLifetimeEntitlement
            ? EntitlementTier.lifetime
            : EntitlementTier.plus,
      );
      final tierBefore = await repository.getSetting(kEntitlementTierKey);
      final productBefore = await repository.getSetting(kEntitlementProductKey);
      final updatedBefore = await repository.getSetting(
        kEntitlementUpdatedAtKey,
      );
      expect(
        tierBefore,
        kForceLifetimeEntitlement ? 'lifetime' : 'plus',
      );
      expect(
        productBefore,
        kForceLifetimeEntitlement
            ? kLifetimeProductId
            : kPlusYearlyProductId,
      );
      expect(updatedBefore, isNotNull);

      // Exactly what the Settings UI writes while demo mode is
      // toggled on, packs are added and removed, and the mode is
      // switched back off.
      await repository.setSetting(kDemoModeEnabledKey, 'true');
      await repository.setSetting(
        kDemoActivePackIdsKey,
        encodeDemoPackIds({'pots'}),
      );
      await repository.setSetting(
        kDemoActivePackIdsKey,
        encodeDemoPackIds({'pots', 'mcas'}),
      );
      await repository.setSetting(
        kDemoActivePackIdsKey,
        encodeDemoPackIds({'mcas'}),
      );
      await repository.setSetting(kDemoTierKey, 'lifetime');
      await repository.setSetting(kDemoTierKey, 'none');
      await repository.setSetting(kDemoModeEnabledKey, 'false');

      // Every entitlement record is byte-identical afterwards.
      expect(await repository.getSetting(kEntitlementTierKey), tierBefore);
      expect(
        await repository.getSetting(kEntitlementProductKey),
        productBefore,
      );
      expect(
        await repository.getSetting(kEntitlementUpdatedAtKey),
        updatedBefore,
      );
      final reloaded = BillingService(
        repository: repository,
        gateway: _FakeGateway(),
      );
      await reloaded.start();
      expect(
        reloaded.entitlement.tier,
        kForceLifetimeEntitlement
            ? EntitlementTier.lifetime
            : EntitlementTier.plus,
      );

      // And the plain (no-demo) gate result never moved either.
      expect(canUsePack(const Entitlement(), packId: 'pots'), isFalse);

      await service.dispose();
      await reloaded.dispose();
      await db.close();
    },
  );

  group('simulated tier covers Plus exports in demo (2026-11-10)', () {
    const plusExports = [
      EvidenceExportKind.fhir,
      EvidenceExportKind.researchCsv,
      EvidenceExportKind.dataQuality,
    ];

    test('pack toggles alone never unlock Plus exports', () {
      const packsOnly = PackDemoState(
        enabled: true,
        activePackIds: {'pots', 'mcas', 'cvid'},
      );
      for (final kind in plusExports) {
        expect(
          canUseExportWithDemo(free, kind, demo: packsOnly),
          isFalse,
          reason: '$kind',
        );
        expect(
          exportAccessIsDemoOnly(free, kind, demo: packsOnly),
          isFalse,
          reason: '$kind',
        );
      }
    });

    test('simulated Plus unlocks every Plus export, flagged demo-only', () {
      const demo = PackDemoState(enabled: true, tier: DemoTier.plus);
      for (final kind in plusExports) {
        expect(
          canUseExportWithDemo(free, kind, demo: demo),
          isTrue,
          reason: '$kind',
        );
        expect(
          exportAccessIsDemoOnly(free, kind, demo: demo),
          isTrue,
          reason: '$kind',
        );
      }
    });

    test('simulated Lifetime unlocks exports too', () {
      const demo = PackDemoState(enabled: true, tier: DemoTier.lifetime);
      for (final kind in plusExports) {
        expect(
          canUseExportWithDemo(free, kind, demo: demo),
          isTrue,
          reason: '$kind',
        );
      }
    });

    test('a stored simulated tier grants nothing while demo is off', () {
      const demo = PackDemoState(enabled: false, tier: DemoTier.lifetime);
      for (final kind in plusExports) {
        expect(
          canUseExportWithDemo(free, kind, demo: demo),
          isFalse,
          reason: '$kind',
        );
        expect(
          exportAccessIsDemoOnly(free, kind, demo: demo),
          isFalse,
          reason: '$kind',
        );
      }
    });

    test('the doctor report stays free in every state', () {
      expect(canUseExportWithDemo(free, EvidenceExportKind.doctorReport), isTrue);
      const demo = PackDemoState(enabled: true, tier: DemoTier.plus);
      expect(
        canUseExportWithDemo(free, EvidenceExportKind.doctorReport, demo: demo),
        isTrue,
      );
      expect(
        exportAccessIsDemoOnly(free, EvidenceExportKind.doctorReport, demo: demo),
        isFalse,
      );
    });

    test('a real Plus user is never reported demo-only', () {
      const demo = PackDemoState(enabled: true, tier: DemoTier.plus);
      for (final kind in plusExports) {
        expect(
          canUseExportWithDemo(plus, kind, demo: demo),
          isTrue,
          reason: '$kind',
        );
        expect(
          exportAccessIsDemoOnly(plus, kind, demo: demo),
          isFalse,
          reason: '$kind',
        );
      }
    });
  });
}
