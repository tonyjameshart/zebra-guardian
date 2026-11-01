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
    await tester.pumpWidget(ZebraGuardianApp(repository: repository));
    await tester.pumpAndSettle();

    // Onboarding: welcome + theme choice, defaulting to Cute and Soft.
    expect(find.text('Welcome to Zebra Guardian'), findsOneWidget);
    expect(find.text('Cute and Soft'), findsOneWidget);
    expect(find.text('Retro Fantasy'), findsOneWidget);
    expect(find.text('Clinical Clean'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Get started'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Zebra Guardian'), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Log'), findsOneWidget);
    expect(find.text('Pantry'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Care'), findsOneWidget);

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
