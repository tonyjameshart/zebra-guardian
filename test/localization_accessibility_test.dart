import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/log/flare_log_page.dart';
import 'package:zebra_guardian/features/log/log_hub_page.dart';
import 'package:zebra_guardian/features/log/symptom_log_page.dart';
import 'package:zebra_guardian/features/packs/condition_pack.dart';
import 'package:zebra_guardian/features/pantry/pantry_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// Bilingual + low-effort plan (Tony, 2026-11-04): English/Spanish
/// parity, canonical storage under a Spanish UI, the flare check-in,
/// and guided mode.
///
/// Written against the in-memory database pattern the suite already
/// uses. Not run on the authoring machine (no Dart SDK there); it is
/// part of the next PC build's test run.
void main() {
  group('AppStrings parity', () {
    test('both languages carry complete structured content', () {
      for (final s in [AppStrings.en, AppStrings.es]) {
        expect(s.months, hasLength(12));
        expect(s.weekdays, hasLength(7));
        expect(s.severityWords, hasLength(5));
        expect(s.mealTypes, hasLength(4));
        expect(s.vitalsPositions, hasLength(3));
        expect(s.navToday, isNotEmpty);
        expect(s.howDoYouFeel, isNotEmpty);
        expect(s.logSymptomAction, isNotEmpty);
        expect(s.verdictCaution, isNotEmpty);
      }
    });

    test('Spanish is a real translation, not a copy of English', () {
      expect(AppStrings.es.navToday, isNot(AppStrings.en.navToday));
      expect(AppStrings.es.howDoYouFeel, contains('sientes'));
      expect(AppStrings.es.logASymptom, contains('síntoma'));
      expect(AppStrings.es.severityWord(1), 'Leve');
      expect(AppStrings.es.severityWord(5), 'Grave');
      expect(AppStrings.en.severityWord(5), 'Severe');
      expect(AppStrings.es.guidedStep(2, 4), 'Paso 2 de 4');
      expect(AppStrings.en.guidedStep(2, 4), 'Step 2 of 4');
    });

    test('v16 surfaces carry complete strings in both languages', () {
      for (final s in [AppStrings.en, AppStrings.es]) {
        // Pantry (incl. safe list), Insights, Care, Recipes, Import.
        expect(s.pantryFacets, hasLength(5));
        expect(s.weekdayInitials, hasLength(7));
        expect(s.pantryBody, isNotEmpty);
        expect(s.safeListTitle, isNotEmpty);
        expect(s.trustThisProduct, isNotEmpty);
        expect(s.trustStaleBody, isNotEmpty);
        expect(s.evidencePackTitle, isNotEmpty);
        expect(s.patternsFooter, isNotEmpty);
        expect(s.careTitle, isNotEmpty);
        expect(s.careBody, isNotEmpty);
        expect(s.reportLanguageLabel, isNotEmpty);
        expect(s.careTeamTitle, isNotEmpty);
        expect(s.backupTitle, isNotEmpty);
        expect(s.recipesIntro, isNotEmpty);
        expect(s.saveRecipeAction, isNotEmpty);
        expect(s.importPhotoMedsBody, isNotEmpty);
        expect(s.importPantryPhotoBody, isNotEmpty);
        expect(s.cameraPermissionOff, isNotEmpty);
        expect(s.cameraUnsupported, isNotEmpty);
        expect(s.verdictDisclaimer, isNotEmpty);
        expect(s.importFromMychart, isNotEmpty);
        expect(s.importReviewBody, isNotEmpty);
        expect(s.medSchedulesTitle, isNotEmpty);
      }
      // And the Spanish is a translation, not a copy.
      expect(AppStrings.es.pantryFacets.first, 'Todo');
      expect(AppStrings.es.safeListTitle, 'Con tu confianza');
      expect(AppStrings.es.trustThisProduct, 'Confío en este producto');
      expect(
        AppStrings.es.cameraUnsupported,
        isNot(AppStrings.en.cameraUnsupported),
      );
      // v17: the import card opens the universal import, so the
      // label is the records door, not the MyChart name.
      expect(AppStrings.es.importFromMychart, 'Importar registros');
    });

    test('pack factors and watchlists carry parallel Spanish labels', () {
      for (final pack in allPacks) {
        expect(
          pack.factorOptionsEs,
          hasLength(pack.factorOptions.length),
          reason: '${pack.id} factor labels must parallel the factors',
        );
        for (final label in pack.factorOptionsEs) {
          expect(label, isNotEmpty, reason: '${pack.id} factor label');
        }
        for (final category in pack.triggerCategories) {
          expect(
            category.nameEs,
            isNotEmpty,
            reason: '${pack.id} category name',
          );
          expect(
            category.triggersEs,
            hasLength(category.triggers.length),
            reason: '${pack.id} trigger labels must parallel triggers',
          );
        }
      }
      // Spot-check real translations and the canonical lookup.
      expect(celiacPack.factorLabelEs(0), 'Comí fuera');
      expect(celiacPack.labelEsFor('Ate out'), 'Comí fuera');
      expect(mcasPack.labelEsFor('Aged cheese'), 'Queso curado');
      expect(mcasPack.labelEsFor('Not a pack value'), 'Not a pack value');
      expect(mcasPack.triggerCategories.first.nameLabelEs, 'Alimentos');
    });

    test('language storage round-trips', () {
      expect(AppLanguage.fromStorage('es'), AppLanguage.spanish);
      expect(AppLanguage.fromStorage('en'), AppLanguage.english);
      expect(AppLanguage.fromStorage(null), AppLanguage.english);
      expect(AppLanguage.fromPlatform(const Locale('es')), AppLanguage.spanish);
      expect(AppLanguage.fromPlatform(const Locale('fr')), AppLanguage.english);
    });
  });

  testWidgets('Spanish Log page shows Spanish chips but saves canonical', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.spanish,
          child: SymptomLogPage(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The AppBar title and the section headline both carry it now
    // that the symptom form is its own page.
    expect(find.text('Registrar un síntoma'), findsWidgets);
    // Type-ahead (2026-12-04): the full list is no longer dumped;
    // typing brings the celiac pack's first symptom up as a
    // matching result, displayed in Spanish.
    await tester.enterText(find.byType(TextField).first, 'hinch');
    await tester.pumpAndSettle();
    expect(find.text('Hinchazón'), findsOneWidget);
    // The last-24-hours card (2026-12-09) pushes the results
    // down; bring the chip fully on screen before tapping.
    await tester.ensureVisible(find.text('Hinchazón'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hinchazón'));
    await tester.pumpAndSettle();
    // Stepped jump: ListView children below the fold are not
    // built until scrolled to, and scrollUntilVisible is flaky
    // reaching them under suite load.
    final scrollPosition = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    for (
      var offset = 0.0;
      offset <= scrollPosition.maxScrollExtent &&
          find
              .byKey(const ValueKey('selected-symptom-Bloating'))
              .evaluate()
              .isEmpty;
      offset += 300
    ) {
      scrollPosition.jumpTo(offset);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    // Probe: the pick must be in the to-log list before saving.
    expect(
      find.byKey(const ValueKey('selected-symptom-Bloating')),
      findsOneWidget,
    );

    // The save button ends the lazy list; scrollUntilVisible is
    // unreliable reaching it (the tap lands off-screen), so jump
    // straight to the end of the list first.
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Registrar síntoma'));
    await tester.pumpAndSettle();
    // Probe 2: the log result card must have popped.
    expect(find.text('Log result'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();

    final symptoms = await repository.symptoms();
    expect(symptoms, hasLength(1));
    // Canonical English in the store, whichever language logged it.
    expect(symptoms.single.symptom, 'Bloating');

    // Unmount inside the test: page dispose cancels its drift
    // stream subscriptions, and drift schedules a zero-length
    // cleanup timer at cancel time. Unmounting here lets that
    // timer fire inside the test instead of tripping the binding's
    // pending-timer check after it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Spanish Pantry shows Spanish chrome and the safe list', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);
    // One item in the pantry: the facet chips render with the list.
    await repository.addPantryItem(name: 'Pasta de arroz', quantity: 1);

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.spanish,
          child: Scaffold(body: PantryPage(repository: repository)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Despensa'), findsOneWidget);
    expect(find.text('Escanear para añadir'), findsOneWidget);
    // The page is one lazy ListView: scroll the facet chips into
    // existence before asserting on them.
    await tester.scrollUntilVisible(
      find.text('Todo'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Todo'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Con tu confianza'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Con tu confianza'), findsOneWidget);
    expect(
      find.text(
        'Nada aquí todavía. Cuando un escaneo cae en Precaución '
        'solo porque faltan datos de la etiqueta, puedes marcar '
        'el producto como confiable para ti.',
      ),
      findsOneWidget,
    );

    // Unmount inside the test (drift stream cleanup timers).
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Spanish Log shows Spanish factor chips from pack data', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.spanish,
          child: SymptomLogPage(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The celiac pack's first factor, displayed in Spanish while the
    // stored value stays the canonical 'Ate out'.
    await tester.scrollUntilVisible(
      find.text('Comí fuera'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // The factor chip shows Spanish; the canonical English factor
    // text appears nowhere on the symptom page.
    expect(find.text('Comí fuera'), findsWidgets);
    expect(find.text('Ate out'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('flare check-in saves a feeling in two taps', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: FlareLogPage(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('How do you feel?'), findsOneWidget);
    await tester.tap(find.text('Bad'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Save check-in'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save check-in'));
    await tester.pumpAndSettle();

    // The save pops up the log result card (2026-12-04);
    // Done dismisses it and the page pops. A single
    // pump only: this harness hosts the page as the root, so the
    // page's own pop cannot complete — pumpAndSettle would spin
    // on it. The unmount at the end lets the page's drift cleanup
    // timer fire inside the test.
    expect(find.text('Log result'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pump();

    final symptoms = await repository.symptoms();
    expect(symptoms, hasLength(1));
    expect(symptoms.single.symptom, 'Feeling bad');
    // Picking "Bad" pre-sets severity to Strong (4 of 5).
    expect(symptoms.single.severity, 4);
    expect(symptoms.single.notes, contains('Check-in: Feeling bad'));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('flare check-in logs one entry per picked symptom', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    // Phone-tall surface so every symptom chip is on screen at once.
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: FlareLogPage(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();

    // Multi-select: pick three symptoms, then change your mind on one.
    await tester.tap(find.text('Bloating'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abdominal pain'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Headache'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Headache')); // toggles back off
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Save check-in'));
    await tester.pumpAndSettle();

    // The save pops up the log result card (2026-12-04);
    // Done dismisses it and the page pops. A single
    // pump only: this harness hosts the page as the root, so the
    // page's own pop cannot complete — pumpAndSettle would spin
    // on it. The unmount at the end lets the page's drift cleanup
    // timer fire inside the test.
    expect(find.text('Log result'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pump();

    final symptoms = await repository.symptoms();
    // One entry per remaining symptom (order between simultaneous
    // entries is not a contract), each carrying the check-in's
    // severity and note.
    expect(symptoms, hasLength(2));
    expect(symptoms.map((e) => e.symptom).toSet(), {
      'Bloating',
      'Abdominal pain',
    });
    expect(symptoms.every((e) => e.severity == 3), isTrue);
    expect(symptoms.every((e) => e.notes.contains('Check-in:')), isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('guided mode walks the log types one page at a time', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);
    await repository.setSetting('guided_mode', 'true');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: LogHubPage(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();

    // The hub lists the four types numbered in guided order.
    expect(find.text('1. Log a symptom'), findsOneWidget);
    expect(find.text('2. Log a meal'), findsOneWidget);
    expect(find.text('3. Log a medication'), findsOneWidget);
    expect(find.text('4. Log vitals'), findsOneWidget);

    // Step 1: only the symptom page, with its step header.
    await tester.tap(find.text('1. Log a symptom'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text('Log a symptom'), findsWidgets);
    // The meal form is a later step, not on this page.
    expect(find.text('Log a meal'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Log meal'), findsNothing);

    // Next sits below the active form: scroll it into view, then
    // it replaces the page with step 2.
    await tester.scrollUntilVisible(
      find.text('Next'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.text('Log a meal'), findsWidgets);
    expect(find.widgetWithText(FilledButton, 'Log meal'), findsOneWidget);

    // Unmount inside the test: the log pages' dispose cancels their
    // drift stream subscriptions, and drift schedules a zero-length
    // cleanup timer at cancel time. Unmounting here lets that
    // timer fire inside the test instead of tripping the binding's
    // pending-timer check after it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
