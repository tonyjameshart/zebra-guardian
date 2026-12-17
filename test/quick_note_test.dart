import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/log/quick_note_page.dart';
import 'package:zebra_guardian/features/voice/speech_service.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

/// In-memory [SpeechInputService] with a configurable recognizer
/// set, so the Spanish card tests can pretend Spanish is or is not
/// loaded without a plugin or platform channels.
class FakeSpeechService implements SpeechInputService {
  Set<String> availableLocaleCodes = {'en'};

  @override
  bool get isListening => false;

  @override
  Future<bool> initialize() async => true;

  bool lastContinuous = false;

  @override
  Future<bool> start({
    required SpeechResultCallback onResult,
    required SpeechSessionEndCallback onSessionEnd,
    SpeechSessionEndReasonCallback? onSessionEndReason,
    bool continuous = false,
  }) async {
    lastContinuous = continuous;
    return false;
  }

  @override
  Future<void> stop() async {}

  @override
  void setLocaleId(String? localeId) {}

  @override
  Future<bool> hasLocaleFor(String languageCode) async =>
      availableLocaleCodes.contains(languageCode.toLowerCase());
}

void main() {
  group('Quick Note mappings', () {
    test('severity maps 10-scale onto the app 1-5 scale', () {
      expect(quickNoteSeverityToAppScale(1), 1);
      expect(quickNoteSeverityToAppScale(3), 2);
      expect(quickNoteSeverityToAppScale(4), 2);
      expect(quickNoteSeverityToAppScale(6), 3);
      expect(quickNoteSeverityToAppScale(7), 4);
      expect(quickNoteSeverityToAppScale(9), 5);
      expect(quickNoteSeverityToAppScale(10), 5);
      // Above the parser's own range clamps instead of breaking
      // the scale the rest of the app reads.
      expect(quickNoteSeverityToAppScale(99), 5);
    });

    test('medication actions map onto the stored statuses', () {
      expect(quickNoteMedicationStatus('took'), 'taken');
      expect(quickNoteMedicationStatus('late'), 'taken');
      expect(quickNoteMedicationStatus('skipped'), 'skipped');
      expect(quickNoteMedicationStatus('held'), 'skipped');
    });

    test('medication labels follow the app language', () {
      expect(quickNoteMedicationLabel(AppStrings.en, 'took'), 'Taken');
      expect(quickNoteMedicationLabel(AppStrings.en, 'late'), 'Late');
      expect(quickNoteMedicationLabel(AppStrings.en, 'skipped'), 'Skipped');
      expect(quickNoteMedicationLabel(AppStrings.en, 'held'), 'Held');
      expect(quickNoteMedicationLabel(AppStrings.es, 'took'), 'Tomado');
      expect(quickNoteMedicationLabel(AppStrings.es, 'late'), 'Tarde');
      expect(quickNoteMedicationLabel(AppStrings.es, 'skipped'), 'Omitido');
      expect(quickNoteMedicationLabel(AppStrings.es, 'held'), 'Suspendido');
    });
  });

  Future<void> pumpPage(
    WidgetTester tester,
    LogRepository repository, {
    AppLanguage language = AppLanguage.english,
    FakeSpeechService? service,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: AppStringsScope(
          language: language,
          child: Scaffold(
            body: QuickNotePage(
              repository: repository,
              service: service ?? FakeSpeechService(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    // Unmount inside the test: the page's dispose cancels its drift
    // stream subscription, and drift schedules a zero-length
    // cleanup timer at cancel time. Unmounting here lets that timer
    // fire inside the test instead of tripping the binding's
    // pending-timer check after it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  Finder fieldByLabel(String label) => find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.labelText == label,
  );

  testWidgets('typing a symptom shows its chip and saving logs it', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await pumpPage(tester, repository);
    await tester.enterText(fieldByLabel('Voice log'), 'headache 7/10');
    await tester.pumpAndSettle();

    // 7/10 maps onto the app's 1-5 scale as 4, with the severity
    // word the manual page uses.
    expect(find.textContaining('Headache'), findsOneWidget);
    expect(find.textContaining('4 · Strong'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
    await tester.pumpAndSettle();

    final symptoms = await repository.symptoms();
    expect(symptoms.length, 1);
    expect(symptoms.single.symptom, 'headache');
    expect(symptoms.single.severity, 4);
    // The verbatim note travels with the entry.
    expect(symptoms.single.notes, 'headache 7/10');
    // Symptom saves confirm with the recorded-entry dialog
    // (2026-12-04), not the old count snackbar.
    expect(find.text('Log result'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await unmount(tester);
  });

  testWidgets('a symptom with no stated severity starts at 3', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await pumpPage(tester, repository);
    await tester.enterText(fieldByLabel('Voice log'), 'nausea');
    await tester.pumpAndSettle();

    expect(find.textContaining('Nausea'), findsOneWidget);
    expect(find.textContaining('3 · Moderate'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('typing a meal shows its chip and saving logs it', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await pumpPage(tester, repository);
    await tester.enterText(fieldByLabel('Voice log'), 'lunch: rice and beans');
    await tester.pumpAndSettle();

    expect(find.textContaining('Lunch: rice, beans'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
    await tester.pumpAndSettle();

    final meals = await repository.meals();
    expect(meals.length, 1);
    expect(meals.single.mealType, 'Lunch');
    expect(meals.single.foods, ['rice', 'beans']);
    // Gluten-free never defaults ON (2026-12-06 scenario test).
    expect(meals.single.glutenFree, isFalse);
    expect(meals.single.ateOut, isFalse);

    await unmount(tester);
  });

  testWidgets('a medication action needs a name before it saves', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await pumpPage(tester, repository);
    await tester.enterText(fieldByLabel('Voice log'), 'took my pill');
    await tester.pumpAndSettle();

    expect(find.text('Taken'), findsOneWidget);

    // No name yet: save is refused, nothing is written.
    await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
    await tester.pumpAndSettle();
    expect(
      find.text('Add a medication name to save that one.'),
      findsOneWidget,
    );
    expect(await repository.medications(), isEmpty);

    // With a name it saves as taken.
    await tester.enterText(fieldByLabel('Medication name'), 'Metformin');
    await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
    await tester.pumpAndSettle();
    final meds = await repository.medications();
    expect(meds.length, 1);
    expect(meds.single.name, 'Metformin');
    expect(meds.single.status, 'taken');

    await unmount(tester);
  });

  testWidgets('removing a chip keeps it out of the save', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await pumpPage(tester, repository);
    await tester.enterText(
      fieldByLabel('Voice log'),
      'headache 7/10 and nausea',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Headache'), findsOneWidget);
    expect(find.textContaining('Nausea'), findsOneWidget);

    // Delete the headache chip (its X icon — the app theme uses
    // Icons.clear as the chip delete icon).
    final headacheChip = find.ancestor(
      of: find.textContaining('Headache'),
      matching: find.byType(InputChip),
    );
    await tester.tap(
      find.descendant(of: headacheChip, matching: find.byIcon(Icons.clear)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Headache'), findsNothing);
    expect(find.textContaining('Nausea'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
    await tester.pumpAndSettle();
    final symptoms = await repository.symptoms();
    expect(symptoms.length, 1);
    expect(symptoms.single.symptom, 'nausea');

    await unmount(tester);
  });

  testWidgets('an unparseable note shows its review notice, unsaved', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await pumpPage(tester, repository);
    await tester.enterText(fieldByLabel('Voice log'), 'hello there');
    await tester.pumpAndSettle();

    expect(
      find.text(
        'I could not log anything from that yet — your words are kept '
        'above, and nothing was saved.',
      ),
      findsOneWidget,
    );
    // Save stays live for unparsed words (2026-12-04): tapping it
    // shows what was heard and offers save-as-written. Cancelling
    // keeps the words unsaved — the user's call, never a silent
    // discard.
    final saveButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save voice log'),
    );
    expect(saveButton.onPressed, isNotNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Save voice log'));
    await tester.pumpAndSettle();
    expect(find.text("I didn't recognize that"), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await repository.symptoms(), isEmpty);

    await unmount(tester);
  });

  testWidgets('Spanish note parses and saves the same as English', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    final service = FakeSpeechService()..availableLocaleCodes = {'en', 'es'};
    await pumpPage(
      tester,
      repository,
      language: AppLanguage.spanish,
      service: service,
    );

    await tester.enterText(
      fieldByLabel('Registro por voz'),
      'dolor de cabeza 7/10 esta mañana',
    );
    await tester.pumpAndSettle();

    // The chip shows the pack's Spanish label; the value saved
    // stays the canonical English name.
    expect(find.textContaining('Dolor de cabeza'), findsOneWidget);
    expect(find.textContaining('4 · Fuerte'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(FilledButton, 'Guardar registro por voz'),
    );
    await tester.pumpAndSettle();
    final symptoms = await repository.symptoms();
    expect(symptoms.length, 1);
    expect(symptoms.single.symptom, 'headache');
    expect(symptoms.single.severity, 4);

    await unmount(tester);
  });

  group('Spanish recognizer card', () {
    testWidgets('shows in Spanish when no Spanish recognizer is loaded', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      addTearDown(db.close);

      final service = FakeSpeechService()..availableLocaleCodes = {'en'};
      await pumpPage(
        tester,
        repository,
        language: AppLanguage.spanish,
        service: service,
      );

      expect(
        find.text('La entrada por voz en español no está instalada'),
        findsOneWidget,
      );
      expect(
        find.textContaining('es posible que la entrada por voz no funcione'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Reconocimiento de voz sin conexión'),
        findsOneWidget,
      );

      await unmount(tester);
    });

    testWidgets('closes and stays closed for the session', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      addTearDown(db.close);

      final service = FakeSpeechService()..availableLocaleCodes = {'en'};
      await pumpPage(
        tester,
        repository,
        language: AppLanguage.spanish,
        service: service,
      );
      expect(
        find.text('La entrada por voz en español no está instalada'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();
      expect(
        find.text('La entrada por voz en español no está instalada'),
        findsNothing,
      );

      // Typing more does not bring it back.
      await tester.enterText(
        fieldByLabel('Registro por voz'),
        'dolor de cabeza',
      );
      await tester.pumpAndSettle();
      expect(
        find.text('La entrada por voz en español no está instalada'),
        findsNothing,
      );

      await unmount(tester);
    });

    testWidgets('hidden when a Spanish recognizer is loaded', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      addTearDown(db.close);

      final service = FakeSpeechService()..availableLocaleCodes = {'en', 'es'};
      await pumpPage(
        tester,
        repository,
        language: AppLanguage.spanish,
        service: service,
      );

      expect(
        find.text('La entrada por voz en español no está instalada'),
        findsNothing,
      );

      await unmount(tester);
    });

    testWidgets('never shows in English', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      addTearDown(db.close);

      final service = FakeSpeechService()..availableLocaleCodes = {'en'};
      await pumpPage(tester, repository, service: service);

      expect(
        find.text('La entrada por voz en español no está instalada'),
        findsNothing,
      );

      await unmount(tester);
    });
  });

  testWidgets('the empty state says what the screen is for and why '
      'Save is off', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await pumpPage(tester, repository);

    // The purpose line and the Save explanation (UI assessment,
    // 2026-12-06, suggestion 2) — not a bare "Nothing understood
    // yet" on a tall empty screen. Scroll to the Save line: it is
    // unique to the card (the purpose line also sits in the
    // field's hint, so it matches twice).
    await tester.scrollUntilVisible(
      find.text(
        'Save stays off until there is something to save. Tap the '
        'microphone or type a sentence above.',
      ),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Say or type anything to log — symptoms, a medication, a '
        'meal, or how you feel',
      ),
      findsWidgets,
    );
    expect(
      find.text(
        'Save stays off until there is something to save. Tap the '
        'microphone or type a sentence above.',
      ),
      findsOneWidget,
    );
    final saveButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save voice log'),
    );
    expect(saveButton.onPressed, isNull);

    await unmount(tester);
  });
}
