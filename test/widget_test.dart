import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/main.dart';

void main() {
  testWidgets('first run shows onboarding, then the five main tabs',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    // A tall viewport: the whole onboarding list builds at once,
    // so the pack chips are tappable without scrolling (the pack
    // pick is required before Get Started enables — UI assessment
    // 2026-12-06, suggestion 9). The scroll-into-view calls below
    // stay as no-ops.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ZebraGuardianApp(repository: repository));
    await tester.pumpAndSettle();

    // Onboarding: welcome + theme choice, defaulting to Cute and Soft.
    // The v15 page leads with the language picker, so the theme
    // cards sit below the fold of the lazy list: scroll each into
    // view before asserting it, the same pattern 'Get started'
    // uses below.
    expect(find.text('Welcome to Zebra Guardian'), findsOneWidget);
    for (final themeName in [
      'Cute and Soft',
      'Retro Fantasy',
      'Clinical Clean',
    ]) {
      await tester.scrollUntilVisible(
        find.text(themeName),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(themeName), findsOneWidget);
    }

    await tester.scrollUntilVisible(
      find.text('Get started'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    // Onboarding asks what the user tracks: at least one pack
    // before Get Started enables. Pick one so the flow finishes.
    await tester.tap(find.text('Celiac and Gluten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Zebra Guardian'), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Log'), findsOneWidget);
    expect(find.text('Pantry'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Care'), findsOneWidget);

    // Today wears the v14 design on a fresh store: the streak pill
    // in the header, the terracotta Scan card, the three count
    // cards, and the Quick log row further down. A fresh store also
    // shows the welcome card, so scroll each section into view
    // before asserting it exists.
    expect(find.text('No slips logged'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Scan a food'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Scan a food'), findsOneWidget);
    // The v15 Today stack is taller (feel check-in, same-as-
    // yesterday, catch-up cards), so the count cards sit further
    // down the lazy list: scroll each into view before asserting.
    for (final countLabel in ['Meals today', 'Check-ins', 'Pantry items']) {
      await tester.scrollUntilVisible(
        find.text(countLabel),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(countLabel), findsOneWidget);
    }
    await tester.scrollUntilVisible(
      find.text('Quick log'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Quick log'), findsOneWidget);

    // Onboarding completion persisted.
    expect(await repository.getSetting('onboarding_complete'), 'true');
    await db.close();
  });

  testWidgets('returning user skips onboarding', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    await repository.setSetting('onboarding_complete', 'true');
    await repository.setSetting('theme_id', 'clinical_clean');
    await tester.pumpWidget(ZebraGuardianApp(repository: repository));
    await tester.pumpAndSettle();
    expect(find.text('Get started'), findsNothing);
    expect(find.text('Today'), findsWidgets);
    await db.close();
  });
}
