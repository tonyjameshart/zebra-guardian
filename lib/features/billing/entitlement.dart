/// Monetization entitlements for Zebra Guardian.
///
/// Pricing (product plan, 2026-10-27; device-support plan,
/// 2026-11-03): one subscription, identical on Google Play and the
/// App Store.
/// - Free: the full core tracker, unlimited history, on-device
///   pattern detection, barcode scanning, pantry basics, and the
///   basic Doctor Report. Logging is never paywalled.
/// - Plus, $29.99/year: every condition pack, the advanced evidence
///   exports (FHIR R4, Research CSV, Data Quality report).
/// - Lifetime, $99 one time: Plus forever, for people who do not
///   want another subscription.
///
/// Product IDs are the store product identifiers. They must match
/// the products Tony creates in Play Console (`plus_yearly` as an
/// auto-renewing subscription, `lifetime` as a non-consumable) and
/// in App Store Connect, exactly. Nothing can be charged until those
/// store records exist; the app code is complete without them and
/// degrades honestly when the store has no products to sell.
library;

const String kPlusYearlyProductId = 'plus_yearly';
const String kLifetimeProductId = 'lifetime';

const Set<String> kStoreProductIds = {
  kPlusYearlyProductId,
  kLifetimeProductId,
};

/// Fallback display prices, used only when the store has not
/// returned real product details (for example a sideloaded build).
/// The price shown at purchase time is always the store's own.
const String kPlusYearlyFallbackPrice = '\$29.99/year';
const String kLifetimeFallbackPrice = '\$99 one time';

/// Settings keys for the persisted entitlement, in the encrypted
/// on-device store (via LogRepository settings).
const String kEntitlementTierKey = 'entitlement_tier';
const String kEntitlementProductKey = 'entitlement_product';
const String kEntitlementUpdatedAtKey = 'entitlement_updated_at';

enum EntitlementTier {
  free('free'),
  plus('plus'),
  lifetime('lifetime');

  const EntitlementTier(this.storageKey);
  final String storageKey;

  static EntitlementTier fromStorage(String? value) {
    for (final tier in values) {
      if (tier.storageKey == value) return tier;
    }
    return EntitlementTier.free;
  }
}

/// The user's current entitlement, resolved from store purchases
/// and persisted on-device.
class Entitlement {
  const Entitlement({
    this.tier = EntitlementTier.free,
    this.productId,
    this.updatedAt,
  });

  final EntitlementTier tier;
  final String? productId;
  final DateTime? updatedAt;

  bool get isPlus => tier != EntitlementTier.free;
  bool get isLifetime => tier == EntitlementTier.lifetime;

  String get label => switch (tier) {
        EntitlementTier.free => 'Free',
        EntitlementTier.plus => 'Plus',
        EntitlementTier.lifetime => 'Plus (Lifetime)',
      };
}

/// Resolves the entitlement from the set of product IDs the store
/// says this user owns. Lifetime wins over a yearly subscription:
/// someone who bought both keeps the better one.
Entitlement resolveEntitlement(
  Iterable<String> ownedProductIds, {
  DateTime? updatedAt,
}) {
  final owned = ownedProductIds.toSet();
  if (owned.contains(kLifetimeProductId)) {
    return Entitlement(
      tier: EntitlementTier.lifetime,
      productId: kLifetimeProductId,
      updatedAt: updatedAt,
    );
  }
  if (owned.contains(kPlusYearlyProductId)) {
    return Entitlement(
      tier: EntitlementTier.plus,
      productId: kPlusYearlyProductId,
      updatedAt: updatedAt,
    );
  }
  return Entitlement(updatedAt: updatedAt);
}

/// The flagship celiac pack is part of the free core. Every other
/// condition pack is a Plus feature (product plan: Plus unlocks all
/// condition packs).
bool packRequiresPlus(String packId) => packId != 'celiac';

/// Whether [entitlement] may use the pack [packId]. A pack the user
/// already has active stays usable if an entitlement lapses, so a
/// subscription ending mid-care never strands logged data behind a
/// paywall; switching to a different Plus pack is what is gated.
bool canUsePack(
  Entitlement entitlement, {
  required String packId,
  String? activePackId,
}) {
  if (!packRequiresPlus(packId)) return true;
  if (entitlement.isPlus) return true;
  return packId == activePackId;
}

/// Advanced evidence exports are Plus features. The basic Doctor
/// Report (text and PDF) stays free for everyone.
enum EvidenceExportKind { doctorReport, fhir, researchCsv, dataQuality }

bool exportRequiresPlus(EvidenceExportKind kind) =>
    kind != EvidenceExportKind.doctorReport;

bool canUseExport(Entitlement entitlement, EvidenceExportKind kind) =>
    !exportRequiresPlus(kind) || entitlement.isPlus;
