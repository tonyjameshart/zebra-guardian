import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/product.dart';
import 'package:zebra_guardian/features/scan/scan_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// Scan result layout + pantry action (Tony's field report,
/// 2026-11-07): the GF risk verdict must be visible without
/// scrolling, and the result needs an Add to pantry action
/// alongside "I trust this product".
///
/// The seed reproduces the report exactly: a product whose source
/// data lists no ingredients, which the engine answers with
/// Caution, never a clean verdict.
void main() {
  const barcode = '634868931789';
  const productName = 'Tager Rub Chili Pepper';

  Future<LogRepository> seededRepository(AppDatabase db) async {
    final repo = LogRepository(db);
    await repo.cacheProduct(
      CachedProduct(
        barcode: barcode,
        name: productName,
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
    return repo;
  }

  Future<void> pumpScanResult(WidgetTester tester, LogRepository repo) async {
    // A Galaxy-class phone viewport (412 x 915 logical).
    tester.view.physicalSize = const Size(1236, 2745);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: ScanPage(repository: repo, initialBarcode: barcode),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    // Unmount inside the test: page dispose cancels drift stream
    // subscriptions, and drift schedules a zero-length cleanup
    // timer at cancel time. Unmounting here lets that timer fire
    // inside the test instead of tripping the binding's
    // pending-timer check after it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('verdict card is fully visible without scrolling',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = await seededRepository(db);

    await pumpScanResult(tester, repo);

    // The camera card is gone in the result phase; that is what
    // makes room for the verdict in the first screenful.
    expect(find.byType(MobileScanner), findsNothing);

    final pageHeight = tester.getSize(find.byType(Scaffold).first).height;
    final headline = find.text('Caution: check the label');
    expect(headline, findsOneWidget);
    expect(tester.getRect(headline).bottom, lessThan(pageHeight));

    // The whole verdict card, disclaimer included, is on screen:
    // nothing about the verdict was moved below the fold.
    final disclaimer = find.text(AppStrings.en.verdictDisclaimer);
    expect(disclaimer, findsOneWidget);
    expect(tester.getRect(disclaimer).bottom, lessThan(pageHeight));

    // And the trust action the report was filed from is there too.
    expect(find.text('I trust this product'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('Add to pantry stores the product and flips state',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = await seededRepository(db);

    await pumpScanResult(tester, repo);

    expect(await repo.pantryItems(), isEmpty);
    final addButton = find.widgetWithText(FilledButton, 'Add to pantry');
    expect(addButton, findsOneWidget);

    // The action row can sit just below the first viewport on a
    // long result; bring it on screen before tapping, as a user
    // would.
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();

    await tester.tap(addButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    // The same store the pantry flow uses: name + barcode, with
    // the verdict read back from the cached label data.
    final items = await repo.pantryItems();
    expect(items, hasLength(1));
    expect(items.single.name, productName);
    expect(items.single.barcode, barcode);

    expect(find.text('Added to pantry: $productName'), findsOneWidget);
    expect(find.text('In pantry'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add to pantry'), findsNothing);

    await unmount(tester);
  });

  testWidgets('a product already in the pantry shows In pantry',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = await seededRepository(db);
    await repo.addPantryItem(name: productName, barcode: barcode);

    await pumpScanResult(tester, repo);

    expect(find.text('In pantry'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add to pantry'), findsNothing);
    expect(await repo.pantryItems(), hasLength(1));

    await unmount(tester);
  });
}
