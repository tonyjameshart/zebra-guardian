import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/product.dart';
import 'package:zebra_guardian/features/log/meal_log_page.dart';
import 'package:zebra_guardian/features/log/medication_log_page.dart';
import 'package:zebra_guardian/features/log/symptom_log_page.dart';
import 'package:zebra_guardian/features/log/vitals_log_page.dart';
import 'package:zebra_guardian/features/pantry/pantry_page.dart';
import 'package:zebra_guardian/features/profile/profile_page.dart';
import 'package:zebra_guardian/features/scan/scan_page.dart';
import 'package:zebra_guardian/features/today/today_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

/// 200 percent text scaling (accessibility pass 2026-11-09, audit
/// item 9). The audit's scaling evidence was static only; these
/// tests pump the named pages at a 2.0 text scaler on a 360dp
/// wide viewport, in English and Spanish, and any RenderFlex
/// overflow fails the test. Two rows were restructured for this:
/// the Pantry quantity and expiry row (quantity controls moved
/// under the product name, expiry on its own line) and the
/// Profile Plus card price pills (a Wrap instead of a Row).
void main() {
  Future<void> pumpScaled(
    WidgetTester tester, {
    required AppLanguage language,
    required Widget page,
  }) async {
    // 360 x 800 logical points: a narrow phone at 200 percent.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData.fromView(
            tester.view,
          ).copyWith(textScaler: const TextScaler.linear(2.0)),
          child: AppStringsScope(language: language, child: page),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.takeException(),
      isNull,
      reason: 'No layout exception at 200 percent text',
    );
  }

  Future<void> unmount(WidgetTester tester) async {
    // Unmount inside the test so drift's stream-cleanup timers
    // fire here instead of tripping the pending-timer check.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<LogRepository> repoFor(AppDatabase db) async => LogRepository(db);

  for (final language in AppLanguage.values) {
    final s = AppStrings.of(language);
    final tag = language.name;

    testWidgets('Today lays out at 200 percent ($tag)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = await repoFor(db);

      await pumpScaled(
        tester,
        language: language,
        page: TodayPage(repository: repo),
      );
      // The check-in card sits below the fold at this scale;
      // scroll it into the tree before asserting on it.
      await tester.scrollUntilVisible(
        find.text(s.howDoYouFeel),
        200,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 100,
      );
      await tester.pumpAndSettle();
      expect(find.text(s.howDoYouFeel), findsWidgets);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('Today digest title lays out at 200 percent ($tag)', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = await repoFor(db);
      // The digest card only renders once the user has history
      // (TodayData.hasHistory); log one entry so it is in the tree.
      await repo.logMedication(name: 'Midodrine', dose: '5 mg');

      await pumpScaled(
        tester,
        language: language,
        // Scaffold, like the real shell: once entries exist, the
        // logged-entries ListTiles carry delete IconButtons, which
        // need a Material ancestor.
        page: Scaffold(body: TodayPage(repository: repo)),
      );
      // The digest card sits below the fold at this scale; scroll it
      // into the tree so its title row is laid out. Before the
      // Expanded fix (2026-12-06) the bare title Text in the Row
      // overflowed ~51px at this width/scale.
      await tester.scrollUntilVisible(
        find.text(s.digestTitle),
        200,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 100,
      );
      await tester.pumpAndSettle();
      expect(find.text(s.digestTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('Scan result lays out at 200 percent ($tag)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = await repoFor(db);
      const barcode = '634868931789';
      await repo.cacheProduct(
        CachedProduct(
          barcode: barcode,
          name: 'Tager Rub Chili Pepper',
          brands: '',
          label: const LabelData(
            ingredientsText: '',
            allergenKeys: <String>{},
            traceKeys: <String>{},
            hasAllergenData: false,
          ),
          fetchedAt: DateTime.now(),
        ),
      );

      await pumpScaled(
        tester,
        language: language,
        page: ScanPage(repository: repo, initialBarcode: barcode),
      );
      expect(find.text(s.verdictCaution), findsOneWidget);
      // The barcode stays on one line at 200 percent (UI
      // assessment, 2026-12-06, suggestion 5a): it is a
      // non-wrapping line inside a scale-down FittedBox, so the
      // digits shrink instead of splitting mid-number.
      expect(find.text(s.barcodeLine(barcode)), findsOneWidget);
      final barcodeText = tester.widget<Text>(
        find.text(s.barcodeLine(barcode)),
      );
      expect(barcodeText.softWrap, isFalse);
      expect(
        find.ancestor(
          of: find.text(s.barcodeLine(barcode)),
          matching: find.byType(FittedBox),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('Pantry item card lays out at 200 percent ($tag)', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = await repoFor(db);
      await repo.addPantryItem(
        name: 'Rice pasta',
        quantity: 1,
        expiryDate: DateTime.now().add(const Duration(days: 1)),
      );

      await pumpScaled(
        tester,
        language: language,
        // PantryPage has no Scaffold of its own (the app shell
        // provides it), and its search field needs a Material
        // ancestor: pump it the way the shell hosts it.
        page: Scaffold(body: PantryPage(repository: repo)),
      );
      expect(find.text(s.navPantry), findsWidgets);
      // The item card sits below the header cards in the list;
      // scroll it into the tree, then let any overflow surface.
      await tester.scrollUntilVisible(
        find.textContaining('Rice pasta'),
        200,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 100,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Rice pasta'), findsWidgets);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('Profile lays out at 200 percent ($tag)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = await repoFor(db);

      await pumpScaled(
        tester,
        language: language,
        page: ProfilePage(
          repository: repo,
          themeId: AppThemeId.cuteSoft,
          onThemeChanged: (_) {},
          language: language,
        ),
      );
      expect(find.text(s.allergyProfileTitle), findsWidgets);
      // Pricing UI removed (owner ruling, 2026-12-09): scroll to
      // the condition packs so they are built and laid out, and
      // no price label appears anywhere.
      await tester.scrollUntilVisible(
        find.text(s.conditionPacksTitle),
        200,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 100,
      );
      await tester.pumpAndSettle();
      expect(find.text(s.conditionPacksTitle), findsOneWidget);
      expect(find.text(s.priceYearlyLabel), findsNothing);
      expect(find.text(s.priceLifetimeLabel), findsNothing);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('Symptom log lays out at 200 percent ($tag)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = await repoFor(db);

      await pumpScaled(
        tester,
        language: language,
        page: SymptomLogPage(repository: repo),
      );
      expect(find.text(s.logASymptom), findsWidgets);
      await unmount(tester);
    });

    testWidgets('Meal log lays out at 200 percent ($tag)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = await repoFor(db);

      await pumpScaled(
        tester,
        language: language,
        page: MealLogPage(repository: repo),
      );
      expect(find.text(s.logAMeal), findsWidgets);
      await unmount(tester);
    });

    testWidgets('Medication log lays out at 200 percent ($tag)', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = await repoFor(db);

      await pumpScaled(
        tester,
        language: language,
        page: MedicationLogPage(repository: repo),
      );
      expect(find.text(s.logAMedication), findsWidgets);
      await unmount(tester);
    });

    testWidgets('Vitals log lays out at 200 percent ($tag)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = await repoFor(db);

      await pumpScaled(
        tester,
        language: language,
        page: VitalsLogPage(repository: repo),
      );
      expect(find.text(s.logVitals), findsWidgets);
      await unmount(tester);
    });
  }
}
