/// Demo build configuration (demo-build-spec.md, 2026-11-04).
///
/// Two demo flavors exist beside production:
/// - demoPublic: `--dart-define=DEMO_SEED=public`, package suffix
///   `.demo`, seeded with the synthetic Demo Patient dataset. It is
///   shareable and used in decks and evaluation.
/// - demoPrivate: `--dart-define=DEMO_SEED=private`, package suffix
///   `.privatedemo`, seeded with a modeled 90-day history for Tony's
///   phone only. Never distributed.
///
/// Production is compiled without the define: [seedMode] is empty,
/// every flag below is false, the banner is null, and no seed asset
/// is bundled for it (the pubspec scopes the seed assets to the two
/// demo flavors). Nothing about the production app changes.
library;

abstract final class DemoConfig {
  /// 'public', 'private', or '' in production.
  static const String seedMode = String.fromEnvironment('DEMO_SEED');

  static const bool isPublicDemo = seedMode == 'public';
  static const bool isPrivateDemo = seedMode == 'private';
  static const bool isDemo = isPublicDemo || isPrivateDemo;

  /// The banner shown at the top of the Today page in demo builds,
  /// so a demo can never be mistaken for the real app. The private
  /// banner string exists only in demo builds' source; QA string-
  /// searches the production artifact for it (spec section 8.3).
  static const String? bannerText = isPublicDemo
      ? 'DEMO: synthetic data'
      : isPrivateDemo
          ? 'PRIVATE DEMO: Tony only, not for distribution'
          : null;

  /// The bundled seed asset for this flavor, in
  /// LogRepository.restoreAllData format. Null in production.
  static const String? seedAsset = isPublicDemo
      ? 'assets/demo/seed_public.json'
      : isPrivateDemo
          ? 'assets/demo/seed_private.json'
          : null;

  /// The Book 1 celiac resources asset, bundled in both demo
  /// flavors only (spec section 7).
  static const String resourcesAsset = 'assets/demo/celiac_resources.json';
}
