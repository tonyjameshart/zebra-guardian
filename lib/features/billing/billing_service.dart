import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/database/log_repository.dart';
import 'entitlement.dart';

/// A store product, in the app's own terms, so the UI and tests do
/// not depend on the store plugin's types.
class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.priceLabel,
  });

  final String id;
  final String title;
  final String description;

  /// The store's own localized price string (for example $29.99).
  final String priceLabel;
}

/// One completed or restored purchase, in the app's own terms.
class OwnedPurchase {
  const OwnedPurchase({required this.productId, required this.purchaseId});

  final String productId;
  final String purchaseId;
}

/// The seam between the app and a store billing backend.
///
/// The production implementation is [StoreBillingGateway] over the
/// official `in_app_purchase` plugin (Play Billing on Android,
/// StoreKit on iOS). Tests provide a fake. All purchase state the
/// app trusts arrives through [purchaseUpdates]; a buy call only
/// opens the store's own purchase sheet.
abstract class BillingGateway {
  Future<bool> isAvailable();
  Future<List<StoreProduct>> queryProducts(Set<String> ids);
  Stream<List<OwnedPurchase>> get purchaseUpdates;
  Future<void> buy(StoreProduct product);
  Future<void> restorePurchases();
}

/// `in_app_purchase` gateway for Google Play and the App Store.
class StoreBillingGateway implements BillingGateway {
  StoreBillingGateway([InAppPurchase? store])
      : _store = store ?? InAppPurchase.instance;

  final InAppPurchase _store;
  final Map<String, ProductDetails> _details = {};

  @override
  Future<bool> isAvailable() => _store.isAvailable();

  @override
  Future<List<StoreProduct>> queryProducts(Set<String> ids) async {
    final response = await _store.queryProductDetails(ids);
    _details
      ..clear()
      ..addEntries(response.productDetails.map((d) => MapEntry(d.id, d)));
    return response.productDetails
        .map(
          (d) => StoreProduct(
            id: d.id,
            title: d.title,
            description: d.description,
            priceLabel: d.price,
          ),
        )
        .toList();
  }

  @override
  Stream<List<OwnedPurchase>> get purchaseUpdates =>
      _store.purchaseStream.map((purchases) {
        for (final p in purchases) {
          // The store requires every finished transaction to be
          // completed, or it will keep redelivering it.
          if (p.pendingCompletePurchase) {
            unawaited(_store.completePurchase(p));
          }
        }
        return [
          for (final p in purchases)
            if (p.status == PurchaseStatus.purchased ||
                p.status == PurchaseStatus.restored)
              OwnedPurchase(
                productId: p.productID,
                purchaseId: p.purchaseID ?? '',
              ),
        ];
      });

  @override
  Future<void> buy(StoreProduct product) async {
    var details = _details[product.id];
    if (details == null) {
      await queryProducts(kStoreProductIds);
      details = _details[product.id];
    }
    if (details == null) {
      throw StateError('Product ${product.id} is not available.');
    }
    // Both products use the non-consumable purchase flow in the
    // plugin API: the yearly product is an auto-renewing
    // subscription in the store, the lifetime product a
    // non-consumable. The stores handle renewal and revocation;
    // this app only records the resulting entitlement.
    await _store.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: details),
    );
  }

  @override
  Future<void> restorePurchases() => _store.restorePurchases();
}

/// Owns the entitlement lifecycle: loads the persisted entitlement
/// from the encrypted store, listens for store purchase updates,
/// and persists every change.
///
/// Verification posture for v1 (local-first, no server): the
/// entitlement is granted from purchase records the store itself
/// delivers to the app through the official plugin, and is stored
/// only on this device. That matches the app's no-server
/// architecture. If a backend ever exists, receipt verification
/// belongs there; the gateway seam is where it would slot in.
class BillingService {
  BillingService({required this.repository, required this.gateway});

  final LogRepository repository;
  final BillingGateway gateway;

  Entitlement _entitlement = const Entitlement();
  Entitlement get entitlement => _entitlement;

  StreamSubscription<List<OwnedPurchase>>? _sub;
  final StreamController<Entitlement> _changes =
      StreamController<Entitlement>.broadcast();
  Stream<Entitlement> get changes => _changes.stream;

  /// Loads the persisted entitlement and starts listening to the
  /// store. Returns the current entitlement.
  Future<Entitlement> start() async {
    final tier = await repository.getSetting(kEntitlementTierKey);
    final product = await repository.getSetting(kEntitlementProductKey);
    final updated = await repository.getSetting(kEntitlementUpdatedAtKey);
    _entitlement = Entitlement(
      tier: EntitlementTier.fromStorage(tier),
      productId: product,
      updatedAt: updated == null ? null : DateTime.tryParse(updated),
    );
    // Owner override (see kForceLifetimeEntitlement): upgrade
    // the in-memory entitlement to Lifetime at read time. The
    // persisted record is left exactly as it was.
    if (kForceLifetimeEntitlement) {
      _entitlement = Entitlement(
        tier: EntitlementTier.lifetime,
        productId: kLifetimeProductId,
        updatedAt: _entitlement.updatedAt,
      );
    }
    _sub ??= gateway.purchaseUpdates.listen(_onPurchases);
    return _entitlement;
  }

  Future<void> _onPurchases(List<OwnedPurchase> purchases) async {
    if (purchases.isEmpty) return;
    final owned = <String>{
      if (_entitlement.productId != null) _entitlement.productId!,
      for (final p in purchases)
        if (kStoreProductIds.contains(p.productId)) p.productId,
    };
    final resolved = resolveEntitlement(owned, updatedAt: DateTime.now());
    // Never downgrade on a partial update: a restore that reports
    // only the subscription must not erase a lifetime purchase.
    if (_entitlement.isLifetime && !resolved.isLifetime) return;
    await _persist(resolved);
  }

  Future<void> _persist(Entitlement next) async {
    _entitlement = next;
    await repository.setSetting(kEntitlementTierKey, next.tier.storageKey);
    await repository.setSetting(
      kEntitlementProductKey,
      next.productId ?? '',
    );
    await repository.setSetting(
      kEntitlementUpdatedAtKey,
      (next.updatedAt ?? DateTime.now()).toIso8601String(),
    );
    _changes.add(next);
  }

  /// Applies an entitlement directly. Used when a restore completes
  /// with a known owned set, and by tests.
  Future<void> applyOwnedProducts(Iterable<String> productIds) =>
      _onPurchases([
        for (final id in productIds)
          OwnedPurchase(productId: id, purchaseId: 'apply'),
      ]);

  Future<void> dispose() async {
    await _sub?.cancel();
    await _changes.close();
  }
}
