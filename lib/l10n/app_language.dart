/// Bilingual support, English and Spanish (Tony, 2026-11-04: the app
/// must be fully bilingual, support disabilities, and make data
/// gathering as low-effort as possible).
///
/// This file is the app's string table and language plumbing:
///
/// - [AppLanguage] is the user's choice, stored in the encrypted
///   store under the `app_language` setting ('en' / 'es'). It
///   defaults to the phone's language on first run and can be
///   changed at first open (onboarding) or any time in Profile.
/// - [AppStrings] holds every user-facing string for the surfaces
///   that have been localized: onboarding, the shell navigation,
///   Today, Log, the flare check-in, Scan chrome, and the Profile
///   language/accessibility sections. Strings with values in them
///   are methods, so interpolation is typed, not templated.
/// - [AppStringsScope] carries the active strings down the tree.
///   Widgets read them with `context.strings`. Outside the app shell
///   (unit tests pumping a page on its own) the scope is absent and
///   the fallback is English, which keeps every existing test
///   pumping pages standalone working unchanged.
///
/// Canonical data rule: the UI may DISPLAY in Spanish, but values
/// saved to the store stay canonical English (pack symptom names,
/// meal types, vitals positions, med status). Patterns, reports, and
/// exports therefore read the same data whichever language the
/// patient logged in. The one exception is the patient's own words:
/// custom symptoms, factors, foods, and notes are saved exactly as
/// typed or dictated.
///
/// The MaterialApp also sets `locale` and the flutter_localizations
/// delegates (see main.dart), so platform widgets (dialogs, date
/// pickers) follow the same language as the app's own strings.
library;

import 'package:flutter/widgets.dart';

/// The two launch languages.
enum AppLanguage {
  english('en', 'en_US'),
  spanish('es', 'es_ES');

  const AppLanguage(this.storageKey, this.speechLocaleId);

  /// Value stored in the `app_language` setting.
  final String storageKey;

  /// Locale passed to the speech recognizer, so dictation follows
  /// the app language.
  final String speechLocaleId;

  Locale get locale => Locale(storageKey);

  static AppLanguage fromStorage(String? value) =>
      value == 'es' ? AppLanguage.spanish : AppLanguage.english;

  /// First-run default from the phone's language.
  static AppLanguage fromPlatform(Locale platformLocale) =>
      platformLocale.languageCode == 'es'
          ? AppLanguage.spanish
          : AppLanguage.english;
}

/// Every localized string for the migrated surfaces, in one language.
/// The two instances are [AppStrings.en] and [AppStrings.es]; the
/// parity test asserts both carry real text for every field.
class AppStrings {
  const AppStrings({
    required this.isSpanish,
    required this.navToday,
    required this.navLog,
    required this.navPantry,
    required this.navInsights,
    required this.navCare,
    required this.profileTooltip,
    required this.languageLabel,
    required this.languageBody,
    required this.goodMorning,
    required this.goodAfternoon,
    required this.goodEvening,
    required this.months,
    required this.weekdays,
    required this.noSlipsLogged,
    required this.slipToday,
    required this.todayWelcomeTitle,
    required this.todayWelcomeBody,
    required this.makeFirstLog,
    required this.scanAFood,
    required this.scanAFoodBody,
    required this.mealsToday,
    required this.checkIns,
    required this.pantryItems,
    required this.quickLog,
    required this.mealWord,
    required this.symptomWord,
    required this.medWord,
    required this.moodWord,
    required this.favorites,
    required this.repeatLastMeal,
    required this.logIt,
    required this.noFoodsListed,
    required this.recentVitals,
    required this.nextMed,
    required this.noneLeftToday,
    required this.onTrack,
    required this.dueNow,
    required this.medicationsToday,
    required this.takenAction,
    required this.skipAction,
    required this.takenState,
    required this.skippedState,
    required this.patternToWatch,
    required this.loggedToday,
    required this.nothingYet,
    required this.couldNotLoadToday,
    required this.howDoYouFeel,
    required this.howDoYouFeelBody,
    required this.feelingOkay,
    required this.feelingNotGreat,
    required this.feelingBad,
    required this.sameAsYesterday,
    required this.sameAsYesterdayBody,
    required this.anythingToAdd,
    required this.anythingToAddBody,
    required this.addALog,
    required this.onboardingWelcome,
    required this.onboardingBody,
    required this.pickALanguage,
    required this.pickALook,
    required this.pickALookBody,
    required this.guidedMode,
    required this.guidedModeBody,
    required this.getStarted,
    required this.onboardingDisclaimer,
    required this.flareTitle,
    required this.flareWhatSymptom,
    required this.flareSeverity,
    required this.flareTellMe,
    required this.flareTellMeHint,
    required this.flareWhenNow,
    required this.flareWhenEarlier,
    required this.flareSave,
    required this.severityWords,
    required this.favoriteMeals,
    required this.oneTapLogsAgain,
    required this.recentMeals,
    required this.tapToRefill,
    required this.logASymptom,
    required this.loggedBefore,
    required this.notListedSymptom,
    required this.notListedHint,
    required this.typedSymptomNote,
    required this.factorsLabel,
    required this.addYourOwnFactor,
    required this.addFactorHint,
    required this.addAction,
    required this.severityLabel,
    required this.notesOptional,
    required this.symptomNotesHint,
    required this.logSymptomAction,
    required this.logAMeal,
    required this.foodsLabel,
    required this.foodsHint,
    required this.mealNotesHint,
    required this.glutenFree,
    required this.ateOut,
    required this.saveAsFavorite,
    required this.logMealAction,
    required this.headsUpPrefix,
    required this.headsUpSuffix,
    required this.logAMedication,
    required this.medName,
    required this.doseOptional,
    required this.medNotesHint,
    required this.takenChip,
    required this.skippedChip,
    required this.logMedicationAction,
    required this.logVitals,
    required this.vitalsBody,
    required this.heartRate,
    required this.systolic,
    required this.diastolic,
    required this.vitalsNotesHint,
    required this.logVitalsAction,
    required this.enterVitalFirst,
    required this.mealTypes,
    required this.vitalsPositions,
    required this.guidedStepOf,
    required this.guidedNext,
    required this.guidedBack,
    required this.scanTitle,
    required this.scanInstructions,
    required this.barcodeNumber,
    required this.lookUp,
    required this.tryAnother,
    required this.scanAnother,
    required this.addToPantry,
    required this.logAsMeal,
    required this.saveToFavorites,
    required this.ingredients,
    required this.noIngredients,
    required this.torch,
    required this.barcodeInFrame,
    required this.scanNotFoundTitle,
    required this.scanFailedTitle,
    required this.scanFailedBody,
    required this.loggedAsMealSnack,
    required this.accessibilityLabel,
    required this.accessibilityBody,
  });

  final bool isSpanish;

  // Shell navigation.
  final String navToday;
  final String navLog;
  final String navPantry;
  final String navInsights;
  final String navCare;
  final String profileTooltip;

  /// Profile language section.
  final String languageLabel;
  final String languageBody;

  // Today.
  final String goodMorning;
  final String goodAfternoon;
  final String goodEvening;
  final List<String> months;
  final List<String> weekdays;
  final String noSlipsLogged;
  final String slipToday;
  final String todayWelcomeTitle;
  final String todayWelcomeBody;
  final String makeFirstLog;
  final String scanAFood;
  final String scanAFoodBody;
  final String mealsToday;
  final String checkIns;
  final String pantryItems;
  final String quickLog;
  final String mealWord;
  final String symptomWord;
  final String medWord;
  final String moodWord;
  final String favorites;
  final String repeatLastMeal;
  final String logIt;
  final String noFoodsListed;
  final String recentVitals;
  final String nextMed;
  final String noneLeftToday;
  final String onTrack;
  final String dueNow;
  final String medicationsToday;
  final String takenAction;
  final String skipAction;
  final String takenState;
  final String skippedState;
  final String patternToWatch;
  final String loggedToday;
  final String nothingYet;
  final String couldNotLoadToday;
  final String howDoYouFeel;
  final String howDoYouFeelBody;
  final String feelingOkay;
  final String feelingNotGreat;
  final String feelingBad;
  final String sameAsYesterday;
  final String sameAsYesterdayBody;
  final String anythingToAdd;
  final String anythingToAddBody;
  final String addALog;

  // Onboarding.
  final String onboardingWelcome;
  final String onboardingBody;
  final String pickALanguage;
  final String pickALook;
  final String pickALookBody;
  final String guidedMode;
  final String guidedModeBody;
  final String getStarted;
  final String onboardingDisclaimer;

  // Flare check-in.
  final String flareTitle;
  final String flareWhatSymptom;
  final String flareSeverity;
  final String flareTellMe;
  final String flareTellMeHint;
  final String flareWhenNow;
  final String flareWhenEarlier;
  final String flareSave;

  /// Words for severities 1..5, mild to severe. Faces pair with
  /// these in the UI so severity is never a bare number.
  final List<String> severityWords;

  // Log page.
  final String favoriteMeals;
  final String oneTapLogsAgain;
  final String recentMeals;
  final String tapToRefill;
  final String logASymptom;
  final String loggedBefore;
  final String notListedSymptom;
  final String notListedHint;
  final String typedSymptomNote;
  final String factorsLabel;
  final String addYourOwnFactor;
  final String addFactorHint;
  final String addAction;
  final String severityLabel;
  final String notesOptional;
  final String symptomNotesHint;
  final String logSymptomAction;
  final String logAMeal;
  final String foodsLabel;
  final String foodsHint;
  final String mealNotesHint;
  final String glutenFree;
  final String ateOut;
  final String saveAsFavorite;
  final String logMealAction;
  final String headsUpPrefix;
  final String headsUpSuffix;
  final String logAMedication;
  final String medName;
  final String doseOptional;
  final String medNotesHint;
  final String takenChip;
  final String skippedChip;
  final String logMedicationAction;
  final String logVitals;
  final String vitalsBody;
  final String heartRate;
  final String systolic;
  final String diastolic;
  final String vitalsNotesHint;
  final String logVitalsAction;
  final String enterVitalFirst;

  /// Display names for the four canonical meal types, in the same
  /// order as the stored values (Breakfast, Lunch, Dinner, Snack).
  final List<String> mealTypes;

  /// Display names for the three canonical vitals positions
  /// (Lying, Sitting, Standing). Stored values stay canonical.
  final List<String> vitalsPositions;

  /// Guided mode chrome: "Step {a} of {b}" parts.
  final String guidedStepOf;
  final String guidedNext;
  final String guidedBack;

  // Scan chrome.
  final String scanTitle;
  final String scanInstructions;
  final String barcodeNumber;
  final String lookUp;
  final String tryAnother;
  final String scanAnother;
  final String addToPantry;
  final String logAsMeal;
  final String saveToFavorites;
  final String ingredients;
  final String noIngredients;
  final String torch;
  final String barcodeInFrame;
  final String scanNotFoundTitle;
  final String scanFailedTitle;
  final String scanFailedBody;
  final String loggedAsMealSnack;

  String scanNotFoundBody(String barcode) => isSpanish
      ? 'El código $barcode todavía no está en la base de datos de '
          'productos. Aun así puedes registrar la comida a mano en '
          'la pestaña Registrar.'
      : 'Barcode $barcode is not in the product database yet. You '
          'can still log the food manually in the Log tab.';

  /// Profile accessibility section.
  final String accessibilityLabel;
  final String accessibilityBody;

  // -- Interpolated strings (methods, so values stay typed) ---------

  String daysGlutenFree(int days) =>
      isSpanish ? '$days días sin gluten' : '$days days GF';

  String oneDayGlutenFree() => isSpanish ? '1 día sin gluten' : '1 day GF';

  String severityOf(int severity) =>
      isSpanish ? 'gravedad $severity de 5' : 'severity $severity of 5';

  String severityWord(int severity) =>
      severityWords[(severity - 1).clamp(0, severityWords.length - 1)];

  String latestSymptom(String symptom, int severity) => isSpanish
      ? 'Último síntoma: $symptom (${severityOf(severity)})'
      : 'Latest symptom: $symptom (${severityOf(severity)})';

  String loggedAgain(String label) =>
      isSpanish ? 'Registrado otra vez: $label' : 'Logged again: $label';

  String doseTaken(String label) =>
      isSpanish ? 'Tomada: $label' : 'Taken: $label';

  String doseSkipped(String label) =>
      isSpanish ? 'Omitida: $label' : 'Skipped: $label';

  String timeToday(String time) => isSpanish ? 'hoy a las $time' : '$time today';

  String containsGlutenNote() =>
      isSpanish ? ' · contiene gluten' : ' · contains gluten';

  String mealLogged(String mealTypeDisplay) =>
      isSpanish ? 'Registrado: $mealTypeDisplay' : 'Logged: $mealTypeDisplay';

  String symptomLogged(String symptom, int severity) => isSpanish
      ? 'Registrado: $symptom, ${severityOf(severity)}'
      : 'Logged: $symptom, ${severityOf(severity)}';

  String vitalsLogged(String positionDisplay) => isSpanish
      ? 'Signos registrados: $positionDisplay'
      : 'Logged vitals: $positionDisplay';

  String medicationLogged(String name, bool taken) => isSpanish
      ? 'Registrado: $name (${taken ? 'tomada' : 'omitida'})'
      : 'Logged: $name (${taken ? 'taken' : 'skipped'})';

  String headsUp(String labels) => '$headsUpPrefix ($labels). $headsUpSuffix';

  String verdictContains(String names) =>
      isSpanish ? 'Contiene: $names' : 'Contains: $names';

  String get verdictCaution =>
      isSpanish ? 'Precaución: revisa la etiqueta' : 'Caution: check the label';

  String get verdictNoneFound => isSpanish
      ? 'Sin alérgenos registrados en los datos de la etiqueta'
      : 'No listed allergens found on the label data';

  String addedToPantry(String name) =>
      isSpanish ? 'Añadido a la despensa: $name' : 'Added to pantry: $name';

  String get savedToFavorites => isSpanish
      ? 'Guardado en favoritos. Encuéntralo en Hoy.'
      : 'Saved to favorites. Find it on Today.';

  String checkInSaved(String feeling) => isSpanish
      ? 'Registro guardado: $feeling'
      : 'Check-in saved: $feeling';

  String guidedStep(int step, int total) =>
      isSpanish ? 'Paso $step de $total' : 'Step $step of $total';

  /// The two language instances.
  static const AppStrings en = AppStrings(
    isSpanish: false,
    navToday: 'Today',
    navLog: 'Log',
    navPantry: 'Pantry',
    navInsights: 'Insights',
    navCare: 'Care',
    profileTooltip: 'Profile and settings',
    languageLabel: 'Language',
    languageBody:
        'The whole app, in the language you read best. You can '
        'change this any time; nothing you logged changes.',
    goodMorning: 'Good morning',
    goodAfternoon: 'Good afternoon',
    goodEvening: 'Good evening',
    months: [
      'January', 'February', 'March', 'April', 'May', 'June', 'July',
      'August', 'September', 'October', 'November', 'December',
    ],
    weekdays: [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday',
      'Saturday', 'Sunday',
    ],
    noSlipsLogged: 'No slips logged',
    slipToday: 'Slip today',
    todayWelcomeTitle: 'Welcome to Zebra Guardian',
    todayWelcomeBody:
        'Log a symptom, a meal, or a medication, and the app starts '
        'watching for patterns for you. Ten seconds a log is all it '
        'takes. Scanning a product checks its label against your '
        'allergy profile.',
    makeFirstLog: 'Make your first log',
    scanAFood: 'Scan a food',
    scanAFoodBody: 'Check the label for gluten and wheat before you eat',
    mealsToday: 'Meals today',
    checkIns: 'Check-ins',
    pantryItems: 'Pantry items',
    quickLog: 'Quick log',
    mealWord: 'Meal',
    symptomWord: 'Symptom',
    medWord: 'Med',
    moodWord: 'Mood',
    favorites: 'Favorites',
    repeatLastMeal: 'Repeat last meal',
    logIt: 'Log it',
    noFoodsListed: '(no foods listed)',
    recentVitals: 'Recent vitals',
    nextMed: 'Next med',
    noneLeftToday: 'None left today',
    onTrack: 'On track',
    dueNow: 'Due now',
    medicationsToday: 'Medications today',
    takenAction: 'Taken',
    skipAction: 'Skip',
    takenState: 'Taken',
    skippedState: 'Skipped',
    patternToWatch: 'Pattern to watch',
    loggedToday: 'Logged today',
    nothingYet: 'Nothing yet. A quick log above keeps the streak alive.',
    couldNotLoadToday: 'Could not load today',
    howDoYouFeel: 'How do you feel?',
    howDoYouFeelBody:
        'One tap starts a check-in. Say it, tap it, or type it, '
        'whatever is easiest right now.',
    feelingOkay: 'Okay',
    feelingNotGreat: 'Not great',
    feelingBad: 'Bad',
    sameAsYesterday: 'Same as yesterday?',
    sameAsYesterdayBody:
        'Yesterday\u2019s meals, one tap to log them again today.',
    anythingToAdd: 'Anything to add about today?',
    anythingToAddBody:
        'A symptom, a meal, anything. Catching it now, while it is '
        'fresh, is the data your care team can use.',
    addALog: 'Add a log',
    onboardingWelcome: 'Welcome to Zebra Guardian',
    onboardingBody:
        'A calm place to log symptoms, meals, medications, and '
        'vitals, spot patterns on your own device, and bring your '
        'care team a clear report. Ten seconds a log is all it '
        'takes, and your data stays on this device.',
    pickALanguage: 'Language / Idioma',
    pickALook: 'Pick a look',
    pickALookBody:
        'You can change this any time in Settings. The whole app '
        'restyles, including this page, so try them on.',
    guidedMode: 'Guided mode',
    guidedModeBody:
        'One question at a time, in big steps. Made for foggy, '
        'tired, or painful days. You can turn this off any time in '
        'Profile.',
    getStarted: 'Get started',
    onboardingDisclaimer:
        'Patterns the app finds are candidates for discussion with '
        'your care team, never a diagnosis.',
    flareTitle: 'Check-in',
    flareWhatSymptom: 'What symptom? (optional)',
    flareSeverity: 'How strong is it?',
    flareTellMe: 'Tell me what happened',
    flareTellMeHint: 'Tap the mic and say it, or type it here',
    flareWhenNow: 'Now',
    flareWhenEarlier: 'Earlier today',
    flareSave: 'Save check-in',
    severityWords: ['Mild', 'Noticeable', 'Moderate', 'Strong', 'Severe'],
    favoriteMeals: 'Favorite meals',
    oneTapLogsAgain: 'One tap logs it again, right now.',
    recentMeals: 'Recent meals',
    tapToRefill: 'Tap one to refill the meal form below.',
    logASymptom: 'Log a symptom',
    loggedBefore: 'Symptoms you have logged before',
    notListedSymptom: 'Not listed? Type your own symptom',
    notListedHint: 'e.g. ringing in my ears, jaw tightness',
    typedSymptomNote:
        'A symptom you type is logged in your words, and it joins '
        'the chips above next time.',
    factorsLabel: 'What was going on? (optional factors)',
    addYourOwnFactor: 'Add your own factor',
    addFactorHint: 'e.g. poor sleep, new soap, long drive',
    addAction: 'Add',
    severityLabel: 'Severity',
    notesOptional: 'Notes (optional)',
    symptomNotesHint: 'Anything else worth remembering about this one',
    logSymptomAction: 'Log symptom',
    logAMeal: 'Log a meal',
    foodsLabel: 'Foods (comma separated)',
    foodsHint: 'rice bowl, grilled chicken, salad',
    mealNotesHint: 'e.g. new restaurant, shared fryer, felt fine after',
    glutenFree: 'Gluten-free',
    ateOut: 'Ate out',
    saveAsFavorite: 'Save as a favorite for one-tap re-logging',
    logMealAction: 'Log meal',
    headsUpPrefix: 'Heads up: this matches your profile',
    headsUpSuffix:
        'Check the label; the package is the source of truth.',
    logAMedication: 'Log a medication',
    medName: 'Medication name',
    doseOptional: 'Dose (optional)',
    medNotesHint: 'e.g. took it late, with food, new pharmacy',
    takenChip: 'Taken',
    skippedChip: 'Skipped',
    logMedicationAction: 'Log medication',
    logVitals: 'Log vitals',
    vitalsBody:
        'Heart rate and blood pressure, with your body position, so '
        'position changes can be compared later.',
    heartRate: 'Heart rate (bpm)',
    systolic: 'Systolic',
    diastolic: 'Diastolic',
    vitalsNotesHint: 'e.g. after climbing stairs, just woke up',
    logVitalsAction: 'Log vitals',
    enterVitalFirst:
        'Enter at least one value: heart rate or blood pressure.',
    mealTypes: ['Breakfast', 'Lunch', 'Dinner', 'Snack'],
    vitalsPositions: ['Lying', 'Sitting', 'Standing'],
    guidedStepOf: 'of',
    guidedNext: 'Next',
    guidedBack: 'Back',
    scanTitle: 'Scan a product',
    scanInstructions:
        'Point the camera at a barcode, or type the number below. '
        'Only the barcode digits leave the device, to look the '
        'product up.',
    barcodeNumber: 'Barcode number',
    lookUp: 'Look up',
    tryAnother: 'Try another barcode',
    scanAnother: 'Scan another',
    addToPantry: 'Add to pantry',
    logAsMeal: 'Log as meal',
    saveToFavorites: 'Save to favorites',
    ingredients: 'Ingredients',
    noIngredients: 'No ingredient list in the data source.',
    torch: 'Torch',
    barcodeInFrame: 'Barcode in the frame',
    scanNotFoundTitle: 'We could not find this barcode.',
    scanFailedTitle: 'The lookup did not go through.',
    scanFailedBody:
        'You may be offline, and this barcode is not saved on the '
        'device yet. You can still log the food manually in the '
        'Log tab.',
    loggedAsMealSnack:
        'Logged as a meal (Snack). Edit it any time in the Log tab.',
    accessibilityLabel: 'Accessibility',
    accessibilityBody:
        'Guided mode asks one question at a time. The app also '
        'follows your phone\u2019s text size and screen reader; every '
        'verdict is spoken and shown in words, never by color alone.',
  );

  static const AppStrings es = AppStrings(
    isSpanish: true,
    navToday: 'Hoy',
    navLog: 'Registrar',
    navPantry: 'Despensa',
    navInsights: 'Patrones',
    navCare: 'Cuidado',
    profileTooltip: 'Perfil y ajustes',
    languageLabel: 'Idioma',
    languageBody:
        'Toda la aplicación, en el idioma que lees mejor. Puedes '
        'cambiarlo cuando quieras; nada de lo registrado cambia.',
    goodMorning: 'Buenos días',
    goodAfternoon: 'Buenas tardes',
    goodEvening: 'Buenas noches',
    months: [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio',
      'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
    ],
    weekdays: [
      'lunes', 'martes', 'miércoles', 'jueves', 'viernes',
      'sábado', 'domingo',
    ],
    noSlipsLogged: 'Sin descuidos registrados',
    slipToday: 'Descuido hoy',
    todayWelcomeTitle: 'Te damos la bienvenida a Zebra Guardian',
    todayWelcomeBody:
        'Registra un síntoma, una comida o un medicamento, y la '
        'aplicación empieza a buscar patrones por ti. Cada registro '
        'toma diez segundos. Escanear un producto compara su '
        'etiqueta con tu perfil de alergias.',
    makeFirstLog: 'Haz tu primer registro',
    scanAFood: 'Escanea un alimento',
    scanAFoodBody: 'Revisa la etiqueta por gluten y trigo antes de comer',
    mealsToday: 'Comidas de hoy',
    checkIns: 'Registros',
    pantryItems: 'Artículos en la despensa',
    quickLog: 'Registro rápido',
    mealWord: 'Comida',
    symptomWord: 'Síntoma',
    medWord: 'Medicamento',
    moodWord: 'Ánimo',
    favorites: 'Favoritos',
    repeatLastMeal: 'Repetir la última comida',
    logIt: 'Registrar',
    noFoodsListed: '(sin alimentos escritos)',
    recentVitals: 'Signos recientes',
    nextMed: 'Próximo medicamento',
    noneLeftToday: 'Ninguno por hoy',
    onTrack: 'Al día',
    dueNow: 'Toca ahora',
    medicationsToday: 'Medicamentos de hoy',
    takenAction: 'Tomado',
    skipAction: 'Omitir',
    takenState: 'Tomado',
    skippedState: 'Omitido',
    patternToWatch: 'Patrón para vigilar',
    loggedToday: 'Registrado hoy',
    nothingYet: 'Nada todavía. Un registro rápido arriba mantiene la racha.',
    couldNotLoadToday: 'No se pudo cargar el día de hoy',
    howDoYouFeel: '¿Cómo te sientes?',
    howDoYouFeelBody:
        'Un toque empieza un registro. Dilo, tócalo o escríbelo, lo '
        'que sea más fácil ahora mismo.',
    feelingOkay: 'Bien',
    feelingNotGreat: 'No muy bien',
    feelingBad: 'Mal',
    sameAsYesterday: '¿Lo mismo que ayer?',
    sameAsYesterdayBody:
        'Las comidas de ayer, con un toque para registrarlas hoy.',
    anythingToAdd: '¿Algo que añadir de hoy?',
    anythingToAddBody:
        'Un síntoma, una comida, lo que sea. Anotarlo ahora, '
        'mientras está fresco, es el dato que tu equipo de cuidado '
        'puede usar.',
    addALog: 'Añadir un registro',
    onboardingWelcome: 'Te damos la bienvenida a Zebra Guardian',
    onboardingBody:
        'Un lugar tranquilo para registrar síntomas, comidas, '
        'medicamentos y signos, encontrar patrones en tu propio '
        'dispositivo y llevar un informe claro a tu equipo de '
        'cuidado. Cada registro toma diez segundos, y tus datos se '
        'quedan en este dispositivo.',
    pickALanguage: 'Language / Idioma',
    pickALook: 'Elige un estilo',
    pickALookBody:
        'Puedes cambiarlo cuando quieras en Ajustes. Toda la '
        'aplicación cambia de estilo, incluida esta página, así que '
        'pruébalos.',
    guidedMode: 'Modo guiado',
    guidedModeBody:
        'Una pregunta a la vez, en pasos grandes. Pensado para días '
        'de niebla mental, cansancio o dolor. Puedes apagarlo cuando '
        'quieras en Perfil.',
    getStarted: 'Empezar',
    onboardingDisclaimer:
        'Los patrones que encuentra la aplicación son temas para '
        'hablar con tu equipo de cuidado, nunca un diagnóstico.',
    flareTitle: 'Registro rápido',
    flareWhatSymptom: '¿Qué síntoma? (opcional)',
    flareSeverity: '¿Qué tan fuerte es?',
    flareTellMe: 'Cuéntame qué pasó',
    flareTellMeHint: 'Toca el micrófono y dilo, o escríbelo aquí',
    flareWhenNow: 'Ahora',
    flareWhenEarlier: 'Más temprano hoy',
    flareSave: 'Guardar registro',
    severityWords: ['Leve', 'Notorio', 'Moderado', 'Fuerte', 'Grave'],
    favoriteMeals: 'Comidas favoritas',
    oneTapLogsAgain: 'Un toque lo registra otra vez, ahora mismo.',
    recentMeals: 'Comidas recientes',
    tapToRefill: 'Toca una para llenar el formulario de comida abajo.',
    logASymptom: 'Registrar un síntoma',
    loggedBefore: 'Síntomas que ya registraste',
    notListedSymptom: '¿No está en la lista? Escribe tu síntoma',
    notListedHint: 'ej. zumbido en los oídos, mandíbula tensa',
    typedSymptomNote:
        'Un síntoma que escribes se guarda con tus palabras, y la '
        'próxima vez aparece en los botones de arriba.',
    factorsLabel: '¿Qué estaba pasando? (factores opcionales)',
    addYourOwnFactor: 'Añade tu propio factor',
    addFactorHint: 'ej. dormí mal, jabón nuevo, viaje largo',
    addAction: 'Añadir',
    severityLabel: 'Gravedad',
    notesOptional: 'Notas (opcional)',
    symptomNotesHint: 'Cualquier otra cosa que valga la pena recordar',
    logSymptomAction: 'Registrar síntoma',
    logAMeal: 'Registrar una comida',
    foodsLabel: 'Alimentos (separados por comas)',
    foodsHint: 'plato de arroz, pollo a la plancha, ensalada',
    mealNotesHint: 'ej. restaurante nuevo, freidora compartida, me sentí bien',
    glutenFree: 'Sin gluten',
    ateOut: 'Comí fuera',
    saveAsFavorite: 'Guardar como favorito para registrar con un toque',
    logMealAction: 'Registrar comida',
    headsUpPrefix: 'Atención: esto coincide con tu perfil',
    headsUpSuffix:
        'Revisa la etiqueta; el envase es la fuente confiable.',
    logAMedication: 'Registrar un medicamento',
    medName: 'Nombre del medicamento',
    doseOptional: 'Dosis (opcional)',
    medNotesHint: 'ej. lo tomé tarde, con comida, farmacia nueva',
    takenChip: 'Tomado',
    skippedChip: 'Omitido',
    logMedicationAction: 'Registrar medicamento',
    logVitals: 'Registrar signos',
    vitalsBody:
        'Ritmo cardíaco y presión arterial, con la posición de tu '
        'cuerpo, para poder comparar los cambios de posición '
        'después.',
    heartRate: 'Ritmo cardíaco (lpm)',
    systolic: 'Sistólica',
    diastolic: 'Diastólica',
    vitalsNotesHint: 'ej. después de subir escaleras, al despertar',
    logVitalsAction: 'Registrar signos',
    enterVitalFirst:
        'Escribe al menos un valor: ritmo cardíaco o presión arterial.',
    mealTypes: ['Desayuno', 'Almuerzo', 'Cena', 'Merienda'],
    vitalsPositions: ['Acostado', 'Sentado', 'De pie'],
    guidedStepOf: 'de',
    guidedNext: 'Siguiente',
    guidedBack: 'Atrás',
    scanTitle: 'Escanea un producto',
    scanInstructions:
        'Apunta la cámara a un código de barras, o escribe el número '
        'abajo. Solo los dígitos del código salen del dispositivo, '
        'para buscar el producto.',
    barcodeNumber: 'Número del código de barras',
    lookUp: 'Buscar',
    tryAnother: 'Probar otro código',
    scanAnother: 'Escanear otro',
    addToPantry: 'Añadir a la despensa',
    logAsMeal: 'Registrar como comida',
    saveToFavorites: 'Guardar en favoritos',
    ingredients: 'Ingredientes',
    noIngredients: 'La fuente de datos no tiene lista de ingredientes.',
    torch: 'Linterna',
    barcodeInFrame: 'Código de barras en la imagen',
    scanNotFoundTitle: 'No encontramos este código de barras.',
    scanFailedTitle: 'La búsqueda no se completó.',
    scanFailedBody:
        'Puede que no tengas conexión, y este código aún no está '
        'guardado en el dispositivo. Aun así puedes registrar la '
        'comida a mano en la pestaña Registrar.',
    loggedAsMealSnack:
        'Registrado como comida (Merienda). Edítalo cuando quieras '
        'en la pestaña Registrar.',
    accessibilityLabel: 'Accesibilidad',
    accessibilityBody:
        'El modo guiado pregunta una cosa a la vez. La aplicación '
        'también sigue el tamaño de texto y el lector de pantalla de '
        'tu teléfono; cada resultado se dice y se muestra en '
        'palabras, nunca solo por color.',
  );

  static AppStrings of(AppLanguage language) =>
      language == AppLanguage.spanish ? es : en;
}

/// Carries the active [AppStrings] down the tree. Installed by the
/// app shell above the navigator; absent in standalone page tests,
/// where [of] falls back to English.
class AppStringsScope extends InheritedWidget {
  const AppStringsScope({
    super.key,
    required this.language,
    required super.child,
  });

  final AppLanguage language;

  AppStrings get strings => AppStrings.of(language);

  static AppStrings of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppStringsScope>();
    return scope?.strings ?? AppStrings.en;
  }

  static AppLanguage languageOf(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppStringsScope>();
    return scope?.language ?? AppLanguage.english;
  }

  @override
  bool updateShouldNotify(AppStringsScope oldWidget) =>
      oldWidget.language != language;
}

/// `context.strings` and `context.appLanguage`, in the pattern of the
/// existing `context.tokens`.
extension AppStringsX on BuildContext {
  AppStrings get strings => AppStringsScope.of(this);
  AppLanguage get appLanguage => AppStringsScope.languageOf(this);
}
