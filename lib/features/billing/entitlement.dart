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
const bool kForceLifetimeEntitlement = bool.fromEnvironment(
  'ZG_FORCE_LIFETIME',
); // default false (foxysteve H8); tester builds opt in explicitly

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

/// The free packs: the flagship celiac pack is part of the free
/// core, and the Long COVID pack is free by owner ruling (Tony
/// Hart, 2026-11-23 — free breaks the paid-pack pattern
/// deliberately). Every other condition pack is a Plus feature
/// (product plan: Plus unlocks all condition packs). Free packs
/// never require Plus, never trial, and never lock.
const Set<String> kFreePackIds = {'celiac', 'long_covid'};

bool packRequiresPlus(String packId) => !kFreePackIds.contains(packId);

/// Stripe trials (board decision, 2026-11-23 — Stephen, Tony, and
/// Barbara decided every Stripe gets a trial period before it
/// locks until payment; Tony adopted Holly's suggested lengths:
/// 14 days standard, 30 for Yao, because Yao episodes are episodic
/// and a flare may not occur inside 14 days).
///
/// NAMING: this is a StripeTrial — a Stripe's trial period. It has
/// nothing to do with EpisodeMedResponse, the person's own trial
/// of a medication (Q12.4); the two never share a name in code or
/// docs.
///
/// DORMANT in v25, like the rest of the gate: nothing records a
/// trial start and nothing consults the status yet, because
/// recording starts while [kPacksFreeForNow] is on would burn
/// people's trials during the free period. When the gate goes
/// live: record the start in the settings store under
/// [stripeTrialStartKey] at first activation of the Stripe, and
/// consult [stripeTrialStatus] alongside the gate below.
///
/// Trial state is on-device only — there is no account system.
/// That is accepted for v25; Gaila reviews the money side.
const Map<String, int> kStripeTrialDays = {'yao': 30};
const int kDefaultStripeTrialDays = 14;

/// The trial length for [packId] in days (one-line changes by
/// design: edit [kStripeTrialDays]).
int stripeTrialDays(String packId) =>
    kStripeTrialDays[packId] ?? kDefaultStripeTrialDays;

/// Settings key holding a Stripe's trial start (ISO-8601), stored
/// beside the active pack set in the encrypted on-device store.
String stripeTrialStartKey(String packId) => 'stripe_trial_start_$packId';

/// When a trial that started at [trialStart] ends.
DateTime stripeTrialEndsAt(String packId, DateTime trialStart) =>
    trialStart.add(Duration(days: stripeTrialDays(packId)));

enum StripeTrialStatus {
  /// No trial has been recorded for this Stripe.
  notStarted,

  /// Inside the trial window.
  trialing,

  /// The window has passed. The Stripe's features pause, but the
  /// person's logged data stays readable and exportable — data is
  /// never held hostage.
  expired,

  /// No trial concept applies: free Stripes (never trial, never
  /// lock) and owners (Plus / Lifetime).
  notApplicable,
}

/// Resolves a Stripe's trial status at [now] from its recorded
/// start (null when none was recorded).
StripeTrialStatus stripeTrialStatus({
  required String packId,
  required Entitlement entitlement,
  required DateTime? trialStart,
  required DateTime now,
}) {
  if (!packRequiresPlus(packId) || entitlement.isPlus) {
    return StripeTrialStatus.notApplicable;
  }
  if (trialStart == null) return StripeTrialStatus.notStarted;
  return now.isBefore(stripeTrialEndsAt(packId, trialStart))
      ? StripeTrialStatus.trialing
      : StripeTrialStatus.expired;
}

/// EVERYTHING FREE FOR NOW (Tony, 2026-11-22): "Everything is free
/// for now." No gate fires anywhere in the toggle work, and no
/// lapse enforcement either: toggling any pack on or off is free
/// and unblocked. The entitlement check stays wired below
/// ([canTogglePackOn] + [canUsePackInSet]) so gating can be
/// switched on later by flipping this to false — the gate logic
/// itself is implemented, including the lapse/grandfather rule,
/// and is dormant behind this flag, not deleted.
const bool kPacksFreeForNow = true;

/// RELEASE GUARD (fresh-look audit, 2026-12-04): the two flags
/// above — [kForceLifetimeEntitlement] and [kPacksFreeForNow] —
/// are ON deliberately for tester builds, and a public build
/// shipped with either still on would give away the store. This
/// returns one loud warning per flag that is on; main() prints
/// them at every startup, and test/release_flags_guard_test.dart
/// pins the current values so flipping a flag without updating
/// the test and the DEVELOPMENT.md release checklist in the same
/// commit fails the suite. Do NOT flip the flags in a tester
/// build; flipping them is a release-day act, done on purpose.
List<String> releaseFlagWarnings() => [
  if (kForceLifetimeEntitlement)
    'RELEASE FLAG ON: kForceLifetimeEntitlement grants Lifetime '
        'to every install. Must be false for any public build.',
  if (kPacksFreeForNow)
    'RELEASE FLAG ON: kPacksFreeForNow makes every pack free. '
        'Must be false for any public build.',
];

/// [canUsePack] over a set of active packs: a pack already in the
/// active set stays usable if an entitlement lapses, so a
/// subscription ending mid-care never strands logged data behind a
/// paywall; switching a new Plus pack on is what is gated.
bool canUsePackInSet(
  Entitlement entitlement, {
  required String packId,
  Set<String> activePackIds = const {},
}) {
  if (!packRequiresPlus(packId)) return true;
  if (entitlement.isPlus) return true;
  return activePackIds.contains(packId);
}

/// Whether the user may toggle [packId] on. While
/// [kPacksFreeForNow] is true this always returns true: the gate
/// is wired but dormant. With the flag off, the rule is the
/// per-pack gate from the scope (§4.4): toggling a Plus pack on
/// requires Plus, a grandfathered active pack, or the demo overlay.
/// Toggling off is always free and never consults this.
bool canTogglePackOn(
  Entitlement entitlement, {
  required String packId,
  Set<String> activePackIds = const {},
  PackDemoState demo = const PackDemoState(),
}) {
  if (kPacksFreeForNow) return true;
  return canUsePackInSet(
        entitlement,
        packId: packId,
        activePackIds: activePackIds,
      ) ||
      demo.grantsAccessTo(packId);
}

/// Whether the user may toggle [packId] off. Refuses only when
/// removing it would leave no pack active: the last-pack guard
/// (scope §4.5). It is a safety rule, not a paywall, so it applies
/// even while [kPacksFreeForNow] is true. Toggling off a pack that
/// is not active is a no-op and always allowed.
bool canTogglePackOff(Set<String> activePackIds, String packId) {
  if (!activePackIds.contains(packId)) return true;
  return activePackIds.length > 1;
}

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

/// The real active-pack set: multi-pack toggles (T1, 2026-11-22,
/// scope §4.2). This is the set of condition packs the user has
/// toggled on in the real app. It lives under its own settings key,
/// [kActivePackIdsKey], which is DIFFERENT from the demo overlay's
/// [kDemoActivePackIdsKey]: a demo preview can never leak into real
/// access, and a real toggle can never leak into a demo session.
/// The two sets share only the comma-joined encoding above, never
/// a key and never a store row.
///
/// [AllergyProfile.packId] stays the primary pack: it is the
/// fallback for unknown ids, the grandfathering anchor, and the
/// value every existing consumer reads. The active set defaults
/// to `{packId}` on first read, so an existing user keeps exactly
/// the pack they already had: no migration, no schema change, no
/// data loss.
const String kActivePackIdsKey = 'active_pack_ids';

/// The persisted set of active condition packs for the real app.
/// Immutable: toggling returns a new set, like [PackDemoState].
class ActivePackSet {
  const ActivePackSet({this.packIds = const {}});

  /// Reads the set from settings. When nothing is stored yet (an
  /// existing user who has never toggled), the set is
  /// `{primaryPackId}`: the pack the user already has. An empty
  /// stored value means the same thing, because the last-pack
  /// guard (T3) never lets an empty set be stored.
  factory ActivePackSet.fromSettings({
    String? packIdsRaw,
    required String primaryPackId,
  }) {
    final decoded = decodeDemoPackIds(packIdsRaw);
    if (decoded.isEmpty) return ActivePackSet(packIds: {primaryPackId});
    return ActivePackSet(packIds: decoded);
  }

  final Set<String> packIds;

  /// Whether [packId] is toggled on.
  bool contains(String packId) => packIds.contains(packId);

  /// This set with [packId] toggled on or off. Toggling one pack
  /// never touches the others: picking a second pack adds it.
  ActivePackSet withPackToggled(String packId, bool on) {
    final next = {...packIds};
    if (on) {
      next.add(packId);
    } else {
      next.remove(packId);
    }
    return ActivePackSet(packIds: next);
  }

  /// The encoded form for storage (sorted, comma-joined).
  String get encoded => encodeDemoPackIds(packIds);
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
