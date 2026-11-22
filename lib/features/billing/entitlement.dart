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

const Set<String> kStoreProductIds = {kPlusYearlyProductId, kLifetimeProductId};

/// OWNER OVERRIDE (Tony, 2026-11-12, in force for now): when
/// true, the app resolves the Lifetime entitlement at read time
/// in every build, whatever the store says. It writes nothing:
/// no purchase record, no persisted entitlement change. Set to
/// false to return to store truth.
///
/// WARNING: a build shipped with this on grants Lifetime to
/// every install. Flip it off before any public release.
const bool kForceLifetimeEntitlement = true;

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

  /// The tier name in the app language.
  String labelFor(bool spanish) => switch (tier) {
    EntitlementTier.free => spanish ? 'Gratis' : 'Free',
    EntitlementTier.plus => 'Plus',
    EntitlementTier.lifetime =>
      spanish ? 'Plus (de por vida)' : 'Plus (Lifetime)',
  };
}

/// Resolves the entitlement from the set of product IDs the store
/// says this user owns. Lifetime wins over a yearly subscription:
/// someone who bought both keeps the better one.
Entitlement resolveEntitlement(
  Iterable<String> ownedProductIds, {
  DateTime? updatedAt,
}) {
  if (kForceLifetimeEntitlement) {
    return Entitlement(
      tier: EntitlementTier.lifetime,
      productId: kLifetimeProductId,
      updatedAt: updatedAt,
    );
  }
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

/// Demo mode: on-device pack previews (2026-11-09, Tony's spec:
/// "Picking second adds. Radio button is toggle."). Demo state is
/// device-local settings, in the same encrypted store as the
/// entitlement, under its own keys. It is a read-time overlay only:
/// nothing here ever writes a purchase record, a receipt, an owned
/// flag, or any entitlement key, and the store is never involved.
///
/// Semantics: demo mode is either off (the overlay is inert) or on,
/// and while on it carries a SET of pack ids the user has toggled
/// on. Toggling a pack on adds it to the set; toggling it off
/// removes just that one. Packs are never demo-active by default:
/// a fresh install has demo off and the set empty.
const String kDemoModeEnabledKey = 'demo_mode_enabled';
const String kDemoActivePackIdsKey = 'demo_active_pack_ids';
const String kDemoTierKey = 'demo_tier';

/// A store tier simulated inside demo mode (2026-11-09): what
/// someone who purchased that tier would get, as part of the
/// same read-time overlay. Plus and Lifetime each cover every
/// pack while the simulated purchase would be active. The
/// simulation never writes a purchase record either.
enum DemoTier {
  none('none'),
  plus('plus'),
  lifetime('lifetime');

  const DemoTier(this.storageKey);
  final String storageKey;

  static DemoTier fromStorage(String? value) {
    for (final tier in values) {
      if (tier.storageKey == value) return tier;
    }
    return DemoTier.none;
  }

  /// Whether the simulated tier covers every pack on its own.
  bool get coversAllPacks => this != DemoTier.none;
}

/// The persisted demo-mode state: whether the overlay is live, and
/// which packs are toggled on for preview. The stored selection is
/// kept while demo mode is off, so turning it back on restores the
/// same previews; while off it grants nothing.
class PackDemoState {
  const PackDemoState({
    this.enabled = false,
    this.activePackIds = const {},
    this.tier = DemoTier.none,
  });

  factory PackDemoState.fromSettings({
    String? enabledRaw,
    String? packIdsRaw,
    String? tierRaw,
  }) => PackDemoState(
    enabled: enabledRaw == 'true',
    activePackIds: decodeDemoPackIds(packIdsRaw),
    tier: DemoTier.fromStorage(tierRaw),
  );

  final bool enabled;
  final Set<String> activePackIds;
  final DemoTier tier;

  /// Whether demo mode alone is switched on for [packId].
  bool grantsAccessTo(String packId) =>
      enabled && (tier.coversAllPacks || activePackIds.contains(packId));

  /// This state with [packId] toggled on or off. Toggling one pack
  /// never touches the others: picking a second pack adds it.
  PackDemoState withPackToggled(String packId, bool on) {
    final next = {...activePackIds};
    if (on) {
      next.add(packId);
    } else {
      next.remove(packId);
    }
    return PackDemoState(enabled: enabled, activePackIds: next, tier: tier);
  }

  PackDemoState copyWith({
    bool? enabled,
    Set<String>? activePackIds,
    DemoTier? tier,
  }) => PackDemoState(
    enabled: enabled ?? this.enabled,
    activePackIds: activePackIds ?? this.activePackIds,
    tier: tier ?? this.tier,
  );

  /// This state with the simulated tier set to [next]. Setting
  /// it back to none revokes only the tier's coverage; packs
  /// toggled on individually stay on.
  PackDemoState withTier(DemoTier next) => copyWith(tier: next);
}

/// Settings encoding for the demo-active pack set: a sorted,
/// comma-joined list of pack ids (pack ids never contain commas).
/// The empty set is the empty string.
String encodeDemoPackIds(Set<String> ids) => (ids.toList()..sort()).join(',');

Set<String> decodeDemoPackIds(String? raw) {
  if (raw == null || raw.isEmpty) return const {};
  return {
    for (final part in raw.split(','))
      if (part.trim().isNotEmpty) part.trim(),
  };
}

/// [canUsePack] with the demo overlay applied: real entitlement
/// first, demo preview second. Demo mode can only ever add access
/// to a pack the real rules deny; it never removes real access.
bool canUsePackWithDemo(
  Entitlement entitlement, {
  required String packId,
  String? activePackId,
  PackDemoState demo = const PackDemoState(),
}) =>
    canUsePack(entitlement, packId: packId, activePackId: activePackId) ||
    demo.grantsAccessTo(packId);

/// Whether [packId] is usable only because of demo mode: the real
/// rules deny it and the demo overlay grants it. The UI marks any
/// pack in this state with a DEMO label, so a preview is never
/// mistaken for a purchase.
bool packAccessIsDemoOnly(
  Entitlement entitlement, {
  required String packId,
  String? activePackId,
  PackDemoState demo = const PackDemoState(),
}) =>
    !canUsePack(entitlement, packId: packId, activePackId: activePackId) &&
    demo.grantsAccessTo(packId);

/// [canUseExport] with the demo overlay applied (2026-11-10,
/// fully-functioning demo pass). A simulated Plus or Lifetime
/// tier covers the Plus exports too, because that is what a
/// purchaser of the tier would get; individual pack toggles
/// never unlock exports, and neither does demo mode with no
/// simulated tier. The overlay stays read-time only: the
/// simulated tier writes no purchase record, so an export
/// unlocked here is a preview over demo data, never a sale.
bool canUseExportWithDemo(
  Entitlement entitlement,
  EvidenceExportKind kind, {
  PackDemoState demo = const PackDemoState(),
}) =>
    canUseExport(entitlement, kind) ||
    (exportRequiresPlus(kind) && demo.enabled && demo.tier.coversAllPacks);

/// Whether [kind] is usable only because of the demo overlay's
/// simulated tier: the real entitlement denies it and the
/// simulation grants it.
bool exportAccessIsDemoOnly(
  Entitlement entitlement,
  EvidenceExportKind kind, {
  PackDemoState demo = const PackDemoState(),
}) =>
    !canUseExport(entitlement, kind) &&
    exportRequiresPlus(kind) &&
    demo.enabled &&
    demo.tier.coversAllPacks;
