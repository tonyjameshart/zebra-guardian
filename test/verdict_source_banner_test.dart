import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/product.dart';
import 'package:zebra_guardian/features/scan/open_food_facts.dart';
import 'package:zebra_guardian/features/scan/scan_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// Verdict source strength (product/UX audit, 2026-12-04): a
/// Brave name-only Caution must be visibly distinct ON the
/// verdict card from a label-data Caution. The positive case
/// drives the real lookup path (Open Food Facts miss, Brave
/// backup hit) through the page's lookup-service seam; Brave
/// results are never cached, so the cache cannot seed one.
void main() {
  const barcode = '8000500267036';

  Future<void> pumpScan(
    WidgetTester tester,
    LogRepository repo, {
    ProductLookupService? lookupService,
  }) async {
    tester.view.physicalSize = const Size(1236, 2745);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: ScanPage(
            repository: repo,
            initialBarcode: barcode,
            lookupService: lookupService,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('Brave backup verdict carries the name-only banner',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LogRepository(db);
    final mockClient = MockClient((request) async {
      if (request.url.host.contains('brave')) {
        return http.Response(
          jsonEncode({
            'type': 'search',
            'web': {
              'results': [
                {
                  'title': 'Nutella Hazelnut Spread 750g - Ferrero',
                  'url': 'https://example.com/nutella',
                },
              ],
            },
          }),
          200,
        );
      }
      return http.Response('{"status": 0}', 404);
    });
    final service = ProductLookupService(
      repo,
      client: mockClient,
      braveApiKey: 'test-key',
    );

    await pumpScan(tester, repo, lookupService: service);

    expect(
      find.textContaining('Check the physical label before you decide'),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('label-data verdict has no name-only banner',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LogRepository(db);
    await repo.cacheProduct(
      CachedProduct(
        barcode: barcode,
        name: 'Nutella',
        brands: 'Ferrero',
        label: const LabelData(
          ingredientsText: '',
          allergenKeys: <String>{},
          traceKeys: <String>{},
          hasAllergenData: false,
        ),
        fetchedAt: DateTime.now(),
      ),
    );

    await pumpScan(tester, repo);

    expect(
      find.textContaining('Check the physical label before you decide'),
      findsNothing,
    );
    await unmount(tester);
  });
}
