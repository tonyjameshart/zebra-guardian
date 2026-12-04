import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/log/symptom_log_page.dart';

/// Symptom multi-select (owner report, 2026-12-04): "When trying
/// to select multiple symptoms I am only able to select one." The
/// symptom page used to hold a single picked symptom — tapping a
/// second chip replaced the first. Now every pick is its own entry
/// at its own severity, and the confirmation dialog and the day's
/// report list them all.
void main() {
  Finder fieldByLabel(String label) => find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == label,
      );

  /// Finds [finder] in the page's lazy list by stepping the
  /// scroll position down from the top until the target is built,
  /// then brings it into view. (scrollUntilVisible's drag gesture
  /// is unreliable for mid-list targets — the target can be built
  /// and disposed again inside one drag — and a target above the
  /// current position is never found by downward scrolling.)
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    position.jumpTo(0);
    await tester.pump();
    for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
      position.jumpTo(position.pixels + 300);
      await tester.pump();
    }
    if (finder.evaluate().isNotEmpty) {
      await tester.ensureVisible(finder);
    }
    await tester.pumpAndSettle();
  }

  Future<void> scrollToTop(WidgetTester tester) async {
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    position.jumpTo(0);
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  Finder selectedRow(String symptom) =>
      find.byKey(ValueKey('selected-symptom-$symptom'));

  testWidgets('three symptoms, three severities, three entries',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await tester.pumpWidget(
      MaterialApp(home: SymptomLogPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    // Add three symptoms in own words, one after another — under
    // the old page the second pick replaced the first.
    final field = fieldByLabel('Not listed? Type your own symptom');
    for (final name in ['jaw tightness', 'brain fog', 'knee ache']) {
      await scrollTo(tester, field);
      await tester.enterText(field, name);
      await tester.pumpAndSettle();
      // The symptom field's Add button (the factor row has one too;
      // this one shares a Row with the symptom field).
      await tester.tap(
        find.descendant(
          of: find.ancestor(of: field, matching: find.byType(Row)),
          matching: find.widgetWithText(TextButton, 'Add'),
        ),
      );
      await tester.pumpAndSettle();
      expect(selectedRow(name), findsOneWidget);
    }

    // Each pick carries its own severity.
    Future<void> setSeverity(String name, String chipPrefix) async {
      await scrollTo(tester, selectedRow(name));
      await tester.tap(
        find.descendant(
          of: selectedRow(name),
          matching: find.textContaining(chipPrefix),
        ),
      );
      await tester.pumpAndSettle();
    }

    await setSeverity('jaw tightness', '2 ·');
    await setSeverity('brain fog', '4 ·');
    await setSeverity('knee ache', '5 ·');

    await scrollTo(
      tester,
      find.widgetWithText(FilledButton, 'Log symptom'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Log symptom'));
    await tester.pumpAndSettle();

    // The confirmation lists every symptom saved in the session.
    expect(find.text('Symptom recorded'), findsOneWidget);
    expect(find.text('jaw tightness'), findsOneWidget);
    expect(find.text('brain fog'), findsOneWidget);
    expect(find.text('knee ache'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // And the store holds three entries, severities as picked.
    final symptoms = await repository.symptoms();
    expect(symptoms, hasLength(3));
    final byName = {for (final e in symptoms) e.symptom: e.severity};
    expect(byName, {
      'jaw tightness': 2,
      'brain fog': 4,
      'knee ache': 5,
    });

    await unmount(tester);
  });

  testWidgets('pack chips toggle: two picked, one unpicked, one saved',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await tester.pumpWidget(
      MaterialApp(home: SymptomLogPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    // Read the first two pack chip labels off the tree (severity
    // chips carry '·' in their labels; pack chips do not). The
    // celiac set leads with Bloating, per the Spanish-chips test
    // in localization_accessibility. Chips are addressed by label
    // from here on: tree indices shift as the lazy list scrolls.
    final packLabels = <String>[];
    for (final chip
        in tester.widgetList<ChoiceChip>(find.byType(ChoiceChip))) {
      final label = chip.label;
      if (label is Text &&
          label.data != null &&
          !label.data!.contains('·')) {
        packLabels.add(label.data!);
      }
    }
    expect(packLabels.length, greaterThanOrEqualTo(2));
    final first = packLabels[0];
    final second = packLabels[1];
    Finder chipByName(String name) =>
        find.widgetWithText(ChoiceChip, name);

    await tester.tap(chipByName(first));
    await tester.pumpAndSettle();
    await tester.tap(chipByName(second));
    await tester.pumpAndSettle();

    // Both stay picked — the second tap no longer replaces the
    // first — and both appear in the to-log list (scroll it into
    // the lazy list's built window first).
    expect(tester.widget<ChoiceChip>(chipByName(first)).selected, isTrue);
    expect(tester.widget<ChoiceChip>(chipByName(second)).selected, isTrue);
    await scrollTo(tester, selectedRow(first));
    expect(selectedRow(first), findsOneWidget);
    await scrollTo(tester, selectedRow(second));
    expect(selectedRow(second), findsOneWidget);

    // Tapping a picked chip again unpicks it.
    await scrollToTop(tester);
    await tester.tap(chipByName(first));
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(chipByName(first)).selected, isFalse);
    expect(selectedRow(first), findsNothing);

    await scrollTo(
      tester,
      find.widgetWithText(FilledButton, 'Log symptom'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Log symptom'));
    await tester.pumpAndSettle();
    expect(find.text('Symptom recorded'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final symptoms = await repository.symptoms();
    expect(symptoms, hasLength(1));
    expect(symptoms.single.symptom, second);

    await unmount(tester);
  });

  testWidgets('a typed symptom left in the field saves alongside picks',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await tester.pumpWidget(
      MaterialApp(home: SymptomLogPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    // One chip pick (starts at the default severity 3)…
    await tester.tap(find.byType(ChoiceChip).at(0));
    await tester.pumpAndSettle();
    await scrollTo(tester, selectedRow('Bloating'));
    expect(selectedRow('Bloating'), findsOneWidget);

    // …raised to 4 in its own row…
    await scrollTo(tester, selectedRow('Bloating'));
    await tester.tap(
      find.descendant(
        of: selectedRow('Bloating'),
        matching: find.widgetWithText(ChoiceChip, '4 · Strong'),
      ),
    );
    await tester.pumpAndSettle();

    // The typed symptom that is never added to the list saves at
    // the page severity (still the default 3), so the two entries
    // prove their severities are independent.
    final field = fieldByLabel('Not listed? Type your own symptom');
    await scrollTo(tester, field);
    await tester.enterText(field, 'elbow pain');
    await tester.pumpAndSettle();

    await scrollTo(
      tester,
      find.widgetWithText(FilledButton, 'Log symptom'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Log symptom'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final symptoms = await repository.symptoms();
    expect(symptoms, hasLength(2));
    final byName = {for (final e in symptoms) e.symptom: e.severity};
    expect(byName['elbow pain'], 3);
    expect(byName['Bloating'], 4);

    await unmount(tester);
  });
}
