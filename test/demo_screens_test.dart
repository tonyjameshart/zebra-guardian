import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/billing/billing_service.dart';
import 'package:zebra_guardian/features/billing/entitlement.dart';
import 'package:zebra_guardian/features/billing/plus_page.dart';
import 'package:zebra_guardian/features/care/backup_section.dart';
import 'package:zebra_guardian/features/care/care_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/main.dart';

/// Screen-level demo seams (2026-11-10).
///
/// - The Care tab reads entitlement from the REAL store even
///   while it displays demo data. Before this pass it read the
///   data store, so in demo mode a real Plus user was shown as
///   Free, and the Plus page opened from Care would have saved
///   a real purchase's entitlement into the demo store.
/// - A simulated demo tier unlocks the Plus exports on Care,
///   and the lock card explains that shortcut while demo is on.
/// - The Plus page explains the free demo previews instead of
///   dead-ending on a bare purchase wall.
/// - The backup section labels demo exports and disables
///   restore while the demo dataset is on screen.
class _FakeGateway implements BillingGateway {
  @override
  Future<bool> isAvailable() async => false;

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
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> unmount(WidgetTester tester) async {
    // Page dispose cancels drift stream subscriptions, and drift
    // schedules a zero-length cleanup timer at cancel time.
    // Unmounting inside the test lets it fire here.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> pumpCareFhir(
    WidgetTester tester, {
    required LogRepository data,
    required LogRepository settings,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(
            body: CarePage(
              repository: data,
              settingsRepository: settings,
              demoDataActive: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('FHIR R4'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Care unlocks exports from the REAL store entitlement while demo data is on screen',
    (tester) async {
      final dataDb = AppDatabase(NativeDatabase.memory());
      final settingsDb = AppDatabase(NativeDatabase.memory());
      addTearDown(dataDb.close);
      addTearDown(settingsDb.close);
      final data = LogRepository(dataDb);
      final settings = LogRepository(settingsDb);
      // Plus lives in the real store. The demo store on screen
      // has no entitlement row at all; before the fix the Care
      // tab read it and showed this user as Free.
      await settings.setSetting(
        kEntitlementTierKey,
        EntitlementTier.plus.storageKey,
      );

      await pumpCareFhir(tester, data: data, settings: settings);

      await tester.scrollUntilVisible(
        find.widgetWithText(
          FilledButton,
          AppStrings.en.buildExportAction(AppStrings.en.formatFhir),
        ),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(AppStrings.en.plusLockedBody), findsNothing);
      await unmount(tester);
    },
  );

  testWidgets('a simulated demo tier unlocks the Plus exports on Care', (
    tester,
  ) async {
    final dataDb = AppDatabase(NativeDatabase.memory());
    final settingsDb = AppDatabase(NativeDatabase.memory());
    addTearDown(dataDb.close);
    addTearDown(settingsDb.close);
    final data = LogRepository(dataDb);
    final settings = LogRepository(settingsDb);
    // No real entitlement anywhere; the demo simulation says Plus.
    await settings.setSetting(kDemoModeEnabledKey, 'true');
    await settings.setSetting(kDemoTierKey, DemoTier.plus.storageKey);

    await pumpCareFhir(tester, data: data, settings: settings);

    await tester.scrollUntilVisible(
      find.widgetWithText(
        FilledButton,
        AppStrings.en.buildExportAction(AppStrings.en.formatFhir),
      ),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(AppStrings.en.plusLockedBody), findsNothing);
    await unmount(tester);
  });

  testWidgets(
    'exports are never locked: no lock card with demo on and no tier',
    (tester) async {
      final dataDb = AppDatabase(NativeDatabase.memory());
      final settingsDb = AppDatabase(NativeDatabase.memory());
      addTearDown(dataDb.close);
      addTearDown(settingsDb.close);
      final data = LogRepository(dataDb);
      final settings = LogRepository(settingsDb);
      await settings.setSetting(kDemoModeEnabledKey, 'true');
      await settings.setSetting(kDemoTierKey, DemoTier.none.storageKey);

      await pumpCareFhir(tester, data: data, settings: settings);

      await tester.scrollUntilVisible(
        find.widgetWithText(
          FilledButton,
          AppStrings.en.buildExportAction(AppStrings.en.formatFhir),
        ),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(AppStrings.en.plusLockedBody), findsNothing);
      expect(find.text(AppStrings.en.careDemoTierHint), findsNothing);
      await unmount(tester);
    },
  );

  testWidgets('Plus page explains demo previews while demo mode is on', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: PlusPage(
            repository: LogRepository(db),
            gateway: _FakeGateway(),
            demoState: const PackDemoState(enabled: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.en.plusDemoBannerBody), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Plus page shows no demo banner when demo mode is off', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: PlusPage(
            repository: LogRepository(db),
            gateway: _FakeGateway(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.en.plusDemoBannerBody), findsNothing);
    await unmount(tester);
  });

  testWidgets('backup in demo is labeled and restore is disabled', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(
            body: SingleChildScrollView(
              child: BackupSection(
                repository: LogRepository(db),
                demoDataActive: true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.en.backupDemoNotice), findsOneWidget);
    final importButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, AppStrings.en.importBackupAction),
    );
    expect(importButton.onPressed, isNull);
    final exportButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, AppStrings.en.exportBackupAction),
    );
    expect(exportButton.onPressed, isNotNull);
    await unmount(tester);
  });

  testWidgets('backup outside demo keeps restore enabled, no demo notice', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(
            body: SingleChildScrollView(
              child: BackupSection(repository: LogRepository(db)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.en.backupDemoNotice), findsNothing);
    final importButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, AppStrings.en.importBackupAction),
    );
    expect(importButton.onPressed, isNotNull);
    await unmount(tester);
  });

  testWidgets(
    'entering demo mirrors the guided-mode preference into the demo store',
    (tester) async {
      final realDb = AppDatabase(NativeDatabase.memory());
      final demoDb = AppDatabase(NativeDatabase.memory());
      addTearDown(realDb.close);
      addTearDown(demoDb.close);
      final real = LogRepository(realDb);
      final demo = LogRepository(demoDb);
      await real.setSetting('onboarding_complete', 'true');
      await real.setSetting('guided_mode', 'true');
      await real.setSetting(kDemoModeEnabledKey, 'true');

      await tester.pumpWidget(
        ZebraGuardianApp(repository: real, demoRepository: demo),
      );
      await tester.pumpAndSettle();

      // The demo store was seeded on entry and carries the real
      // store's guided-mode choice, so guided users keep their
      // guided log flow on demo data.
      expect(await demo.getSetting('guided_mode'), 'true');
      expect((await demo.meals()).length, greaterThan(200));
      await unmount(tester);
    },
  );
}
