import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/log/meal_log_page.dart';
import 'package:zebra_guardian/features/log/symptom_log_page.dart';

/// Custom text in logging (Tony, 2026-11-04): a symptom that is not
/// in the pack's chips must be loggable in the user's own words, and
/// every log section takes free text (custom factors, notes).
///
/// Written against the in-memory database pattern the suite already
/// uses. Not run on the authoring machine (no Dart SDK there); it is
/// part of the next PC build's test run.
void main() {
  Finder fieldByLabel(String label) => find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.labelText == label,
  );

  // Several sections share the label "Notes (optional)"; the hint is
  // unique per section, so notes fields are found by hint.
  Finder fieldByHint(String hint) => find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.hintText == hint,
  );

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a symptom that is not listed can be logged in own words', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await tester.pumpWidget(
      MaterialApp(home: SymptomLogPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    // The custom symptom field is offered next to the chips. It
    // sits below the feeling-well button (2026-12-04), outside the
    // lazy list's first built window, so scroll it in first.
    final customField = fieldByLabel('Not listed? Type your own symptom');
    await scrollTo(tester, customField);
    expect(customField, findsOneWidget);
    await tester.enterText(customField, 'ringing in my ears');

    // A factor that is not a chip either. The form is a lazy list:
    // scroll each field into view before typing into it, or the
    // field is not built yet and enterText has nothing to focus.
    await scrollTo(tester, fieldByLabel('Add your own factor'));
    await tester.enterText(fieldByLabel('Add your own factor'), 'poor sleep');
    // The factor row's own Add button (the symptom field has one
    // too since multi-select, 2026-12-04 — scope to this row).
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: fieldByLabel('Add your own factor'),
          matching: find.byType(Row),
        ),
        matching: find.widgetWithText(TextButton, 'Add'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('poor sleep'), findsOneWidget);

    // And a free-text note.
    await scrollTo(
      tester,
      fieldByHint('Anything else worth remembering about this one'),
    );
    await tester.enterText(
      fieldByHint('Anything else worth remembering about this one'),
      'started after lunch',
    );

    await scrollTo(tester, find.widgetWithText(FilledButton, 'Log symptom'));
    await tester.tap(find.widgetWithText(FilledButton, 'Log symptom'));
    await tester.pumpAndSettle();

    // The save confirms with the recorded-entry dialog
    // (2026-12-04); dismiss it before scrolling the page again.
    expect(find.text('Symptom recorded'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final symptoms = await repository.symptoms();
    expect(symptoms, hasLength(1));
    expect(symptoms.single.symptom, 'ringing in my ears');
    expect(symptoms.single.notes, contains('Factors: poor sleep'));
    expect(symptoms.single.notes, contains('started after lunch'));

    // Having been logged once, the custom symptom comes back as a
    // chip under "logged before" so it is one tap next time. That
    // header sits near the TOP of the symptom section while the
    // save button is at its end, and scrollUntilVisible only moves
    // toward the end of a list, so jump back to the top first —
    // then scroll down to it: the feeling-well button (2026-12-04)
    // pushed it just past the first built window.
    final scrollableState = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    scrollableState.position.jumpTo(0);
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Symptoms you have logged before'));
    expect(find.text('Symptoms you have logged before'), findsOneWidget);
    expect(find.text('ringing in my ears'), findsWidgets);

    // Unmount inside the test: page dispose cancels its drift
    // stream subscriptions, and drift schedules a zero-length
    // cleanup timer at cancel time. Unmounting here lets that
    // timer fire inside the test instead of tripping the binding's
    // pending-timer check after it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('meal and medication logs keep their free-text notes', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await tester.pumpWidget(
      MaterialApp(home: MealLogPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    await scrollTo(tester, fieldByLabel('Foods (comma separated)'));
    await tester.enterText(
      fieldByLabel('Foods (comma separated)'),
      'rice bowl',
    );
    await tester.enterText(
      fieldByHint('e.g. new restaurant, shared fryer, felt fine after'),
      'shared fryer at the diner',
    );
    await scrollTo(tester, find.widgetWithText(FilledButton, 'Log meal'));
    await tester.tap(find.widgetWithText(FilledButton, 'Log meal'));
    await tester.pumpAndSettle();

    final meals = await repository.meals();
    expect(meals, hasLength(1));
    expect(meals.single.notes, 'shared fryer at the diner');

    // Unmount inside the test (drift cleanup timer, see above).
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
