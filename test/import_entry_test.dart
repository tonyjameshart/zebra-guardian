import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/care/care_page.dart';
import 'package:zebra_guardian/features/import/universal_import_page.dart';
import 'package:zebra_guardian/features/medications/medication_schedules_section.dart';
import 'package:zebra_guardian/features/profile/profile_page.dart';
import 'package:zebra_guardian/features/today/today_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

/// Import placement (Tony's field reports, 2026-11-07): the
/// "Import records" entry points came off the Today page, the
/// Care tab, and the Medications section; the import flow is
/// reached ONLY from Settings (the Profile page), alongside the
/// Doctor Report and backup entries.
void main() {
  Future<void> unmount(WidgetTester tester) async {
    // Unmount inside the test: page dispose cancels drift stream
    // subscriptions, and drift schedules a zero-length cleanup
    // timer at cancel time. Unmounting here lets that timer fire
    // inside the test instead of tripping the binding's
    // pending-timer check after it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('Today page has no Import records entry', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LogRepository(db);

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: TodayPage(repository: repo),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Import records'), findsNothing);

    // Scroll the page end to end: the entry is gone, not merely
    // below the fold. The scan card is the positive control - it
    // sat directly above where the import card used to be, so
    // passing it proves the scroll covered that slot.
    var sawScanCard = find.text('Scan a food').evaluate().isNotEmpty;
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text('Import records'), findsNothing);
      sawScanCard =
          sawScanCard || find.text('Scan a food').evaluate().isNotEmpty;
    }
    expect(sawScanCard, isTrue);

    await unmount(tester);
  });

  testWidgets('Settings Import records tile opens the import flow',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LogRepository(db);

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: ProfilePage(
            repository: repo,
            themeId: AppThemeId.cuteSoft,
            onThemeChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tile = find.text('Import records');
    await tester.scrollUntilVisible(
      tile,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tile, findsOneWidget);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.byType(UniversalImportPage), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('Care page has no Import records entry', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LogRepository(db);

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: CarePage(repository: repo),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Positive control: the Care page itself rendered.
    expect(find.text('Care Team Evidence'), findsOneWidget);
    expect(find.text('Import records'), findsNothing);

    // Scroll end to end: the tile is gone, not below the fold.
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text('Import records'), findsNothing);
    }

    await unmount(tester);
  });

  testWidgets('Medications section has no Import records entry',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LogRepository(db);

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(
            body: ListView(
              children: [MedicationSchedulesSection(repository: repo)],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Import records'), findsNothing);
    // The rest of the section is intact: add-schedule and the
    // separate pharmacy-photo import (a different page, not the
    // universal import flow) are both still offered.
    expect(find.text('Add a scheduled medication'), findsOneWidget);
    expect(find.text('Import from a pharmacy photo'), findsOneWidget);

    await unmount(tester);
  });
}
