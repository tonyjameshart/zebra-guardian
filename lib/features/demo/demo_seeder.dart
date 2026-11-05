import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/database/log_repository.dart';
import '../billing/entitlement.dart';
import 'demo_config.dart';
import 'demo_date_shift.dart';

/// First-run seeder for the demo flavors (spec section 4.5).
///
/// Runs once per install: loads the flavor's bundled seed asset,
/// imports it into the encrypted store through the same restore
/// path backups use, then writes a seeded marker so it never runs
/// twice. Also sets the demo entitlement (Lifetime, so every pack
/// is visible, spec section 2) and skips onboarding, so a demo
/// opens straight onto a lived-in Today page.
///
/// Production never reaches this code: [DemoConfig.isDemo] is false
/// and the seed assets are not bundled (pubspec flavor scoping).
class DemoSeeder {
  static const String markerKey = 'demo_seed_complete_v1';

  /// Seeds the store when this is a demo build that has not been
  /// seeded yet. Returns true when seeding happened. A failure
  /// leaves the marker unset, so the next launch retries.
  static Future<bool> seedIfNeeded(
    LogRepository repository, {
    AssetBundle? bundle,
    DateTime? today,
  }) async {
    if (!DemoConfig.isDemo) return false;
    if (await repository.getSetting(markerKey) == DemoConfig.seedMode) {
      return false;
    }
    try {
      final text = await (bundle ?? rootBundle).loadString(
        DemoConfig.seedAsset!,
      );
      var data = (jsonDecode(text) as Map).cast<String, dynamic>();
      if (DemoConfig.isPrivateDemo) {
        data = shiftSeedDataToEndOn(data, today ?? DateTime.now());
      }
      await repository.restoreAllData(data);
      await repository.setSetting(kEntitlementTierKey, 'lifetime');
      await repository.setSetting(kEntitlementProductKey, kLifetimeProductId);
      await repository.setSetting(
        kEntitlementUpdatedAtKey,
        DateTime.now().toUtc().toIso8601String(),
      );
      await repository.setSetting('onboarding_complete', 'true');
      await repository.setSetting('guided_mode', 'false');
      await repository.setSetting(markerKey, DemoConfig.seedMode);
      return true;
    } catch (error) {
      debugPrint('Demo seeding failed, will retry next launch: $error');
      return false;
    }
  }
}
