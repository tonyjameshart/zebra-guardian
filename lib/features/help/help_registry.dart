/// Help registry (v41): every feature/page/card/button/link
/// discoverable in the v40 code inventory, in English and
/// Spanish, with labelled Android/iOS platform notes and parity
/// class. GENERATED from the onboarding/help content table;
/// edit entries there and regenerate rather than hand-editing
/// single strings, so EN/ES parity and the external docs stay
/// in sync. (Generator + docs: zg-onboarding-help/.)
library;

import 'help_entry.dart';

/// Page class -> help entry id, for every *Page/*Sheet in lib/
/// at v40 (52 surfaces). The registry test fails if a page here
/// has no entry, which is how new pages get help coverage.
const Map<String, String> kHelpPageInventory = {
  "PlusPage": "care-plus-page",
  "CarePage": "care-overview",
  "DoctorReportPdfPage": "care-doctor-pdf",
  "VisitPrepPage": "care-visit-prep",
  "CompanionPage": "companion-overview",
  "ZaraSheet": "zara-sheet",
  "CeliacResourcesPage": "care-celiac-resources",
  "DocumentReviewPage": "import-document-review",
  "DocumentDetailPage": "care-documents",
  "DoseByBottlePage": "import-dose-by-bottle",
  "ImportMedicationsPhotoPage": "import-pharmacy",
  "ImportPantryPhotoPage": "pantry-packaging-import",
  "ImportReceiptPage": "pantry-receipt-import",
  "ImportRecipePhotoPage": "import-recipe-photo",
  "UniversalImportPage": "import-universal",
  "InsightsPage": "insights-overview",
  "DailyReportPage": "log-daily-report",
  "EpisodeDetailPage": "log-episode-detail",
  "EpisodesPage": "log-episodes",
  "FlareLogPage": "log-flare-check-in",
  "HistoryPage": "log-history",
  "LogHubPage": "log-hub",
  "MealLogPage": "log-meal",
  "MedTrialPage": "log-med-trial",
  "MedicationLogPage": "log-medication",
  "QuickNotePage": "log-quick-note-voice",
  "PainScaleSheet": "log-pain-scale",
  "BristolScaleSheet": "log-bristol",
  "SymptomLogPage": "log-symptom",
  "SymptomLogReportPage": "log-symptom-report",
  "VitalsLogPage": "log-vitals",
  "MedsLogPage": "med-schedules",
  "OnboardingPage": "start-log-first",
  "PantryPage": "pantry-overview",
  "ShoppingListPage": "pantry-shopping-list",
  "PrivacyPage": "privacy-on-device",
  "ProfilePage": "profile-overview",
  "RecipeDetailPage": "pantry-recipe-detail",
  "RecipeFormPage": "pantry-recipe-form",
  "RecipesPage": "pantry-recipes",
  "ScanPage": "pantry-scan-barcode",
  "TodayPage": "start-first-log",
  "PacingLessonPage": "today-pacing-lesson",
  "AssessmentsPage": "insights-assessments",
  "AssessmentTakePage": "insights-assessment-take",
  "CommunityRulesPage": "insights-community-rules",
  "LessonPathPage": "insights-lessons",
  "LessonPage": "today-pacing-lesson",
  "YourAreaPage": "insights-your-area",
  "MedicationHubPage": "medication-hub",
  "SymptomGroupsPage": "log-symptom-groups",
  "_SplashPage": "splash-loading",
};

abstract final class HelpRegistry {
  static const List<HelpEntry> entries = [
    HelpEntry(
      id: "start-log-first",
      category: HelpCategory.gettingStarted,
      zaraContext: "general",
      source: "OnboardingPage welcome",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Start by logging, not by signing up",
      titleEs: "Empieza registrando, no creando una cuenta",
      bodyEn:
          "Zebra Guardian is useful from your first log. You do not need an account to start, and nothing asks you to pay before you have logged something and seen it work for you.",
      bodyEs:
          "Zebra Guardian sirve desde tu primer registro. No necesitas una cuenta para empezar y nada te pide pagar antes de registrar algo y ver que te funciona.",
      stepsEn: [
        "Finish or skip the welcome screens.",
        "Make one log: a symptom, a meal, or how you feel.",
        "See it on Today and in your last 24 hours.",
      ],
      stepsEs: [
        "Termina o salta las pantallas de bienvenida.",
        "Haz un registro: un síntoma, una comida o cómo te sientes.",
        "Míralo en Hoy y en tus últimas 24 horas.",
      ],
      tipsEn: ["One honest log today beats a perfect setup tomorrow."],
      tipsEs: [
        "Un registro honesto hoy vale más que una configuración perfecta mañana.",
      ],
      keywordsEn: ["start", "first log", "account", "begin"],
      keywordsEs: ["empezar", "primer registro", "cuenta", "inicio"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["start-first-log", "start-skip-onboarding", "log-hub"],
    ),
    HelpEntry(
      id: "start-language",
      category: HelpCategory.gettingStarted,
      zaraContext: "general",
      source: "OnboardingPage language buttons",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Choose English or Spanish",
      titleEs: "Elige inglés o español",
      bodyEn:
          "The first choice is language. Big English and Español buttons switch the whole app at once, including this help, voice dictation, and reports you choose to share.",
      bodyEs:
          "La primera elección es el idioma. Los botones grandes English y Español cambian toda la app a la vez, incluida esta ayuda, el dictado por voz y los informes que decidas compartir.",
      stepsEn: [
        "Tap English or Español on the welcome screen.",
        "Check the words below change right away.",
        "Change it later any time in Profile.",
      ],
      stepsEs: [
        "Toca English o Español en la bienvenida.",
        "Comprueba que las palabras cambian al instante.",
        "Cámbialo luego cuando quieras en Perfil.",
      ],
      tipsEn: [
        "Your own typed words are always saved exactly as you wrote them, in either language.",
      ],
      tipsEs: [
        "Tus propias palabras se guardan siempre tal como las escribiste, en cualquier idioma.",
      ],
      keywordsEn: ["language", "spanish", "english", "idioma"],
      keywordsEs: ["idioma", "español", "inglés", "lengua"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["profile-language", "voice-dictation"],
    ),
    HelpEntry(
      id: "start-theme",
      category: HelpCategory.gettingStarted,
      zaraContext: "general",
      source: "OnboardingPage ThemePicker",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Pick a look you can read",
      titleEs: "Elige un aspecto que puedas leer",
      bodyEn:
          "Three looks change colors and shapes on the spot, so you judge them on the real screen. Pick the one that is easiest on your eyes; comfort matters more than style.",
      bodyEs:
          "Tres aspectos cambian colores y formas al instante, para juzgarlos en la pantalla real. Elige el más cómodo para tus ojos; la comodidad importa más que el estilo.",
      stepsEn: [
        "Tap a look on the welcome screen.",
        "Watch this page restyle itself.",
        "Change it later in Profile if it stops suiting you.",
      ],
      stepsEs: [
        "Toca un aspecto en la bienvenida.",
        "Mira cómo esta página cambia de estilo.",
        "Cámbialo luego en Perfil si deja de gustarte.",
      ],
      tipsEn: [
        "Cute Zara has light and dark variants: Profile > Appearance System/Light/Dark, same on Android/iOS.",
      ],
      tipsEs: [
        "El modo oscuro sigue el ajuste de tu teléfono en todos los aspectos.",
      ],
      keywordsEn: ["theme", "look", "colors", "dark"],
      keywordsEs: ["tema", "aspecto", "colores", "oscuro"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["profile-theme", "accessibility-display"],
    ),
    HelpEntry(
      id: "start-condition-packs",
      category: HelpCategory.gettingStarted,
      zaraContext: "general",
      source: "OnboardingPage pack chips",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Tell it what you track",
      titleEs: "Di qué quieres seguir",
      bodyEn:
          "Condition packs pre-load symptom, factor, and food lists for conditions such as celiac, POTS, MCAS, EDS, Yao, and Long COVID. Nothing is pre-selected, and picking a pack never labels you: it only chooses handy lists.",
      bodyEs:
          "Los paquetes de condiciones precargan listas de síntomas, factores y alimentos para celiaquía, POTS, MCAS, EDS, Yao y COVID persistente. Nada viene preseleccionado y elegir un paquete nunca te etiqueta: solo elige listas útiles.",
      stepsEn: [
        "Tap every pack that matches what you track.",
        "Tap again to remove one.",
        "Turn packs on or off later in Profile.",
      ],
      stepsEs: [
        "Toca cada paquete que coincida con lo que sigues.",
        "Toca de nuevo para quitar uno.",
        "Activa o desactiva paquetes luego en Perfil.",
      ],
      tipsEn: [
        "Not sure? Skip for now and add packs later; custom symptoms always work.",
      ],
      tipsEs: [
        "¿No estás seguro? Salta por ahora y añade paquetes después; los síntomas personalizados siempre funcionan.",
      ],
      keywordsEn: ["packs", "conditions", "celiac", "pots"],
      keywordsEs: ["paquetes", "condiciones", "celiaquía", "pots"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: [
        "profile-packs",
        "log-symptom-groups",
        "start-skip-onboarding",
      ],
    ),
    HelpEntry(
      id: "start-guided-mode",
      category: HelpCategory.gettingStarted,
      zaraContext: "general",
      source: "OnboardingPage guided switch",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Guided mode, step by step",
      titleEs: "Modo guiado, paso a paso",
      bodyEn:
          "Guided mode walks a log one question at a time with Next and Back, for low-energy or foggy days. Turn it off for the all-on-one-page forms. Either way the same log is saved.",
      bodyEs:
          "El modo guiado guía un registro pregunta a pregunta con Siguiente y Atrás, para días de poca energía o niebla mental. Apágalo para formularios en una sola página. En ambos casos se guarda el mismo registro.",
      stepsEn: [
        "Leave the switch on for step-by-step logging.",
        "Or turn it off to see each form whole.",
        "Change it later in Profile.",
      ],
      stepsEs: [
        "Deja el interruptor encendido para registrar paso a paso.",
        "O apágalo para ver cada formulario completo.",
        "Cámbialo luego en Perfil.",
      ],
      tipsEn: [
        "Guided mode is a display choice, not a different kind of data.",
      ],
      tipsEs: [
        "El modo guiado es una opción de visualización, no otro tipo de datos.",
      ],
      keywordsEn: ["guided", "steps", "fog", "easy"],
      keywordsEs: ["guiado", "pasos", "niebla", "fácil"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-guided-flow", "accessibility-display"],
    ),
    HelpEntry(
      id: "start-skip-onboarding",
      category: HelpCategory.gettingStarted,
      zaraContext: "general",
      source: "OnboardingPage skip button",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Skip setup and explore first",
      titleEs: "Salta la configuración y explora primero",
      bodyEn:
          "Skip for now finishes the welcome without picking packs. You land on Today, can log right away, and can set language, look, packs, and guided mode later in Profile. Skipping loses nothing.",
      bodyEs:
          "Saltar por ahora termina la bienvenida sin elegir paquetes. Llegas a Hoy, puedes registrar enseguida y ajustar idioma, aspecto, paquetes y modo guiado luego en Perfil. Saltar no pierde nada.",
      stepsEn: [
        "Tap Skip for now on the welcome screen.",
        "Make a first log on Today.",
        "Open Profile when you want the choices back.",
      ],
      stepsEs: [
        "Toca Saltar por ahora en la bienvenida.",
        "Haz un primer registro en Hoy.",
        "Abre Perfil cuando quieras recuperar las opciones.",
      ],
      tipsEn: [
        "The welcome choices are preferences, never a gate on your own data.",
      ],
      tipsEs: [
        "Las opciones de bienvenida son preferencias, nunca una barrera para tus datos.",
      ],
      keywordsEn: ["skip", "explore", "later", "setup"],
      keywordsEs: ["saltar", "explorar", "después", "configuración"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["start-log-first", "profile-overview"],
    ),
    HelpEntry(
      id: "start-first-log",
      category: HelpCategory.gettingStarted,
      zaraContext: "todayTasks",
      source: "TodayPage welcome card",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Make your first log",
      titleEs: "Haz tu primer registro",
      bodyEn:
          "The fastest first log is how you feel, one symptom, or one meal. Tap, type, or speak; then a result card shows exactly what was saved so you can fix it before moving on.",
      bodyEs:
          "El primer registro más rápido es cómo te sientes, un síntoma o una comida. Toca, escribe o habla; luego una tarjeta muestra exactamente lo guardado para corregirlo antes de seguir.",
      stepsEn: [
        "On Today, tap Make your first log or a quick-log button.",
        "Pick the closest answer; rough is fine.",
        "Check the result card and tap Done.",
      ],
      stepsEs: [
        "En Hoy, toca Haz tu primer registro o un botón rápido.",
        "Elige la respuesta más cercana; aproximado está bien.",
        "Revisa la tarjeta de resultado y toca Listo.",
      ],
      tipsEn: ["Feeling well is a real log too; good days are evidence."],
      tipsEs: [
        "Sentirse bien también es un registro real; los días buenos son evidencia.",
      ],
      keywordsEn: ["first log", "today", "quick", "feel"],
      keywordsEs: ["primer registro", "hoy", "rápido", "sentirse"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["today-check-in", "log-result-card", "log-quick-note-voice"],
    ),
    HelpEntry(
      id: "start-tabs",
      category: HelpCategory.gettingStarted,
      zaraContext: "general",
      source: "HomeShell bottom navigation",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "The five tabs",
      titleEs: "Las cinco pestañas",
      bodyEn:
          "Today is your day at a glance. Log is every kind of entry. Pantry is food safety and stock. Insights shows patterns from your own log. Care builds reports and holds your care team, appointments, and backup.",
      bodyEs:
          "Hoy es tu día de un vistazo. Registrar reúne cada tipo de entrada. Despensa es seguridad alimentaria y existencias. Datos muestra patrones de tu propio registro. Cuidado crea informes y guarda tu equipo, citas y copia de seguridad.",
      stepsEn: [
        "Tap a tab name at the bottom to switch.",
        "The filled pill shows where you are.",
        "Your place in each tab is kept while you switch.",
      ],
      stepsEs: [
        "Toca un nombre de pestaña abajo para cambiar.",
        "La píldora rellena muestra dónde estás.",
        "Tu lugar en cada pestaña se conserva al cambiar.",
      ],
      tipsEn: [
        "Profile and Help live behind the person and question-mark buttons at the top.",
      ],
      tipsEs: [
        "Perfil y Ayuda están tras los botones de persona e interrogación arriba.",
      ],
      keywordsEn: ["tabs", "navigation", "today", "care"],
      keywordsEs: ["pestañas", "navegación", "hoy", "cuidado"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: [
        "today-overview",
        "log-hub",
        "pantry-overview",
        "insights-overview",
        "care-overview",
      ],
    ),
    HelpEntry(
      id: "start-help-center",
      category: HelpCategory.gettingStarted,
      zaraContext: "general",
      source: "HelpCenterPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Find help for any button",
      titleEs: "Encuentra ayuda para cualquier botón",
      bodyEn:
          "This Help Center covers every page, card, button, and link in the app. Search in English or Spanish, filter by tab or platform, and open a topic for steps, tips, and labelled Android and iOS notes.",
      bodyEs:
          "Este centro de ayuda cubre cada página, tarjeta, botón y enlace de la app. Busca en inglés o español, filtra por pestaña o plataforma y abre un tema para ver pasos, consejos y notas etiquetadas de Android e iOS.",
      stepsEn: [
        "Tap the question-mark button or Help in Profile.",
        "Type a word like barcode, voice, or backup.",
        "Open a topic and follow its numbered steps.",
      ],
      stepsEs: [
        "Toca el botón de interrogación o Ayuda en Perfil.",
        "Escribe una palabra como código, voz o copia.",
        "Abre un tema y sigue sus pasos numerados.",
      ],
      tipsEn: ["Search ignores accents: codigo finds código."],
      tipsEs: ["La búsqueda ignora acentos: codigo encuentra código."],
      keywordsEn: ["help", "search", "how", "button"],
      keywordsEs: ["ayuda", "buscar", "cómo", "botón"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["zara-bubble", "start-tabs"],
    ),
    HelpEntry(
      id: "start-profile-button",
      category: HelpCategory.gettingStarted,
      zaraContext: "general",
      source: "HomeShell profile button",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Profile button (top corner)",
      titleEs: "Botón de perfil (esquina superior)",
      bodyEn:
          "The person button opens Profile: your name for reports, language, look, condition packs, allergy watchlists, privacy ledger, demo data, and help. It is settings, not an account.",
      bodyEs:
          "El botón de persona abre Perfil: tu nombre para informes, idioma, aspecto, paquetes de condiciones, listas de alérgenos, registro de privacidad, datos de demostración y ayuda. Son ajustes, no una cuenta.",
      stepsEn: [
        "Tap the person button at the top.",
        "Change any setting; it applies at once.",
        "Tap back to return to your tab.",
      ],
      stepsEs: [
        "Toca el botón de persona arriba.",
        "Cambia cualquier ajuste; se aplica al instante.",
        "Toca atrás para volver a tu pestaña.",
      ],
      tipsEn: ["Nothing in Profile needs a password or sign-in."],
      tipsEs: ["Nada en Perfil necesita contraseña ni inicio de sesión."],
      keywordsEn: ["profile", "settings", "person"],
      keywordsEs: ["perfil", "ajustes", "persona"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["profile-overview", "privacy-ledger"],
    ),
    HelpEntry(
      id: "today-overview",
      category: HelpCategory.today,
      zaraContext: "todayTasks",
      source: "TodayPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Today: your day at a glance",
      titleEs: "Hoy: tu día de un vistazo",
      bodyEn:
          "Today gathers the check-in, quick log, scan-a-food card, medicines due, tasks, counts for meals and check-ins, pantry count, recent vitals, and what you already logged today.",
      bodyEs:
          "Hoy reúne el registro de cómo te sientes, registro rápido, tarjeta para escanear comida, medicamentos pendientes, tareas, conteos de comidas y registros, despensa, constantes recientes y lo ya registrado hoy.",
      stepsEn: [
        "Open the Today tab each morning or whenever.",
        "Tap any card to act on it.",
        "Scroll to Logged today to review or fix entries.",
      ],
      stepsEs: [
        "Abre la pestaña Hoy cada mañana o cuando quieras.",
        "Toca cualquier tarjeta para actuar.",
        "Desplázate a Registrado hoy para revisar o corregir.",
      ],
      tipsEn: [
        "Empty cards are invitations, not failures; nothing here grades you.",
      ],
      tipsEs: [
        "Las tarjetas vacías son invitaciones, no fracasos; nada aquí te califica.",
      ],
      keywordsEn: ["today", "home", "day", "cards"],
      keywordsEs: ["hoy", "inicio", "día", "tarjetas"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["today-check-in", "today-quick-log", "today-logged-today"],
    ),
    HelpEntry(
      id: "today-check-in",
      category: HelpCategory.today,
      zaraContext: "todayTasks",
      source: "TodayPage how-do-you-feel card",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Check in: how do you feel?",
      titleEs: "Registro: ¿cómo te sientes?",
      bodyEn:
          "One tap records feeling okay, not great, or bad, with the time. Feeling well counts as evidence too, and patterns need good days as much as hard ones.",
      bodyEs:
          "Un toque registra sentirse bien, no muy bien o mal, con la hora. Sentirse bien también cuenta como evidencia, y los patrones necesitan días buenos tanto como difíciles.",
      stepsEn: [
        "Tap the answer closest to now.",
        "Add detail with Anything to add if you want.",
        "Fix or delete it later from Logged today.",
      ],
      stepsEs: [
        "Toca la respuesta más cercana a ahora.",
        "Añade detalle con Algo que añadir si quieres.",
        "Corrígelo o bórralo luego desde Registrado hoy.",
      ],
      tipsEn: ["Rough and honest beats precise and skipped."],
      tipsEs: ["Aproximado y honesto gana a preciso y omitido."],
      keywordsEn: ["check-in", "feel", "mood", "well"],
      keywordsEs: ["registro", "sentirse", "ánimo", "bien"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-flare-check-in", "today-anything-to-add"],
    ),
    HelpEntry(
      id: "today-same-as-yesterday",
      category: HelpCategory.today,
      zaraContext: "todayTasks",
      source: "TodayPage same-as-yesterday card",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Same as yesterday",
      titleEs: "Igual que ayer",
      bodyEn:
          "On a repeat day, Same as yesterday carries yesterday's check-in forward in one tap, so a flat stretch still shows in your record without re-typing it.",
      bodyEs:
          "En un día repetido, Igual que ayer traslada el registro de ayer con un toque, para que una racha plana se vea en tu historial sin reescribirla.",
      stepsEn: [
        "Read what yesterday said.",
        "Tap Same as yesterday if it still fits.",
        "Edit the new entry if today differs a little.",
      ],
      stepsEs: [
        "Lee lo que decía ayer.",
        "Toca Igual que ayer si aún encaja.",
        "Edita la nueva entrada si hoy difiere un poco.",
      ],
      tipsEn: ["It creates a new entry for today; yesterday is never changed."],
      tipsEs: ["Crea una entrada nueva para hoy; ayer nunca cambia."],
      keywordsEn: ["yesterday", "repeat", "same"],
      keywordsEs: ["ayer", "repetir", "igual"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["today-check-in", "log-history"],
    ),
    HelpEntry(
      id: "today-anything-to-add",
      category: HelpCategory.today,
      zaraContext: "todayTasks",
      source: "TodayPage anything-to-add card",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Anything to add?",
      titleEs: "¿Algo que añadir?",
      bodyEn:
          "A free-text and voice doorway from Today: say or type a sentence and the app proposes entries it understood, which you review before anything is saved.",
      bodyEs:
          "Una puerta de texto libre y voz desde Hoy: di o escribe una frase y la app propone las entradas que entendió, que revisas antes de guardar nada.",
      stepsEn: [
        "Tap Anything to add.",
        "Type, or tap the mic and speak until Stop.",
        "Review each proposed entry, then save.",
      ],
      stepsEs: [
        "Toca Algo que añadir.",
        "Escribe, o toca el micrófono y habla hasta Detener.",
        "Revisa cada entrada propuesta y guarda.",
      ],
      tipsEn: ["Nothing saves until you confirm the review."],
      tipsEs: ["Nada se guarda hasta que confirmas la revisión."],
      keywordsEn: ["note", "voice", "add", "sentence"],
      keywordsEs: ["nota", "voz", "añadir", "frase"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-quick-note-voice", "voice-dictation"],
    ),
    HelpEntry(
      id: "today-quick-log",
      category: HelpCategory.today,
      zaraContext: "todayTasks",
      source: "TodayPage quick-log row",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Quick log buttons",
      titleEs: "Botones de registro rápido",
      bodyEn:
          "Meal, Symptom, Med, and Mood buttons jump straight to that form. They are shortcuts to the same pages in the Log tab, not a separate system.",
      bodyEs:
          "Los botones Comida, Síntoma, Medicamento y Ánimo saltan directo a ese formulario. Son atajos a las mismas páginas de Registrar, no un sistema aparte.",
      stepsEn: [
        "Tap Meal, Symptom, Med, or Mood.",
        "Fill only what you know.",
        "Save and check the result card.",
      ],
      stepsEs: [
        "Toca Comida, Síntoma, Medicamento o Ánimo.",
        "Completa solo lo que sepas.",
        "Guarda y revisa la tarjeta de resultado.",
      ],
      tipsEn: ["Favorites and Repeat last meal sit nearby for one-tap meals."],
      tipsEs: [
        "Favoritos y Repetir última comida están cerca para comidas de un toque.",
      ],
      keywordsEn: ["quick log", "meal", "symptom", "med"],
      keywordsEs: ["registro rápido", "comida", "síntoma", "medicamento"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-meal", "log-symptom", "log-medication"],
    ),
    HelpEntry(
      id: "today-scan-card",
      category: HelpCategory.today,
      zaraContext: "pantryScan",
      source: "TodayPage scan-a-food card",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Scan a food card",
      titleEs: "Tarjeta Escanear una comida",
      bodyEn:
          "The Scan a food card opens the barcode scanner to check ingredients against your allergens, including gluten, before you eat or buy.",
      bodyEs:
          "La tarjeta Escanear una comida abre el escáner de códigos para revisar ingredientes contra tus alérgenos, incluido el gluten, antes de comer o comprar.",
      stepsEn: [
        "Tap Scan a food.",
        "Point the camera at the barcode.",
        "Read the verdict and its reason before deciding.",
      ],
      stepsEs: [
        "Toca Escanear una comida.",
        "Apunta la cámara al código de barras.",
        "Lee el veredicto y su motivo antes de decidir.",
      ],
      tipsEn: ["No barcode? Type the number, or log the food by hand in Log."],
      tipsEs: [
        "¿Sin código? Escribe el número o registra la comida a mano en Registrar.",
      ],
      keywordsEn: ["scan", "barcode", "food", "gluten"],
      keywordsEs: ["escanear", "código", "comida", "gluten"],
      platformNotesEn: [
        "Android and iOS both ask camera permission the first time; the wording and Settings path differ (see Permissions: camera).",
      ],
      platformNotesEs: [
        "Android e iOS piden permiso de cámara la primera vez; el texto y la ruta en Ajustes difieren (ver Permisos: cámara).",
      ],
      relatedIds: ["pantry-scan-barcode", "pantry-verdict-labels"],
    ),
    HelpEntry(
      id: "today-meds-due",
      category: HelpCategory.today,
      zaraContext: "medication",
      source: "TodayPage meds action card",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Medicines due card",
      titleEs: "Tarjeta de medicamentos pendientes",
      bodyEn:
          "Shows doses from schedules you entered that are not logged yet today, with Taken and Mark all due taken. It only reflects your own schedule; it never suggests what to take.",
      bodyEs:
          "Muestra dosis de horarios que introdujiste y aún no registraste hoy, con Tomada y Marcar todas las pendientes. Solo refleja tu propio horario; nunca sugiere qué tomar.",
      stepsEn: [
        "Read which doses are due.",
        "Tap Taken for one, or Mark all due taken.",
        "Add a schedule from the card if none exists.",
      ],
      stepsEs: [
        "Lee qué dosis están pendientes.",
        "Toca Tomada para una, o Marcar todas las pendientes.",
        "Añade un horario desde la tarjeta si no hay ninguno.",
      ],
      tipsEn: [
        "Skipped is a valid log too; honest records help your clinician.",
      ],
      tipsEs: [
        "Omitida también es un registro válido; los datos honestos ayudan a tu médico.",
      ],
      keywordsEn: ["meds due", "taken", "schedule", "dose"],
      keywordsEs: ["medicamentos pendientes", "tomada", "horario", "dosis"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["medication-hub", "log-medication", "med-reminders"],
    ),
    HelpEntry(
      id: "today-tasks",
      category: HelpCategory.today,
      zaraContext: "todayTasks",
      source: "TodayPage tasks / community_lessons_tasks",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Today tasks",
      titleEs: "Tareas de hoy",
      bodyEn:
          "Small self-chosen tasks such as water, a walk, rest, or your own wording. Tap the circle to mark one done; tasks are pacing support, not a score.",
      bodyEs:
          "Tareas pequeñas elegidas por ti, como agua, un paseo, descanso o tus propias palabras. Toca el círculo para marcarla hecha; son apoyo de ritmo, no una puntuación.",
      stepsEn: [
        "Tap Add task and pick a quick add or write your own.",
        "Tap a task circle when done.",
        "Leave unfinished tasks without guilt; tomorrow is new.",
      ],
      stepsEs: [
        "Toca Añadir tarea y elige un acceso rápido o escribe la tuya.",
        "Toca el círculo de la tarea al terminar.",
        "Deja tareas sin terminar sin culpa; mañana es otro día.",
      ],
      tipsEn: ["Two small tasks done beats ten planned and dreaded."],
      tipsEs: ["Dos tareas pequeñas hechas ganan a diez planeadas y temidas."],
      keywordsEn: ["tasks", "todo", "water", "walk", "rest"],
      keywordsEs: ["tareas", "pendientes", "agua", "paseo", "descanso"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["today-pacing-lesson", "companion-spoons"],
    ),
    HelpEntry(
      id: "today-pacing-lesson",
      category: HelpCategory.today,
      zaraContext: "todayTasks",
      source: "PacingLessonPage (today_picks)",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Pacing lesson and daily pick",
      titleEs: "Lección de ritmo y elección diaria",
      bodyEn:
          "A short daily lesson or question about pacing energy, with your answer kept on the phone. It teaches; it does not grade, diagnose, or prescribe.",
      bodyEs:
          "Una lección o pregunta diaria corta sobre dosificar la energía, con tu respuesta guardada en el teléfono. Enseña; no califica, diagnostica ni prescribe.",
      stepsEn: [
        "Tap the lesson or question card.",
        "Read or answer at your pace.",
        "Close it any time; progress is kept.",
      ],
      stepsEs: [
        "Toca la tarjeta de lección o pregunta.",
        "Lee o responde a tu ritmo.",
        "Ciérrala cuando quieras; el progreso se guarda.",
      ],
      tipsEn: ["Skipping a day breaks nothing."],
      tipsEs: ["Saltar un día no rompe nada."],
      keywordsEn: ["pacing", "lesson", "question", "energy"],
      keywordsEs: ["ritmo", "lección", "pregunta", "energía"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["insights-lessons", "companion-spoons"],
    ),
    HelpEntry(
      id: "today-digest",
      category: HelpCategory.today,
      zaraContext: "todayTasks",
      source: "TodayPage digest card",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Weekly digest card",
      titleEs: "Tarjeta de resumen semanal",
      bodyEn:
          "A plain-language summary of the week from your own log: counts, the top pattern if one is strong enough, or an honest note that more logging is needed.",
      bodyEs:
          "Un resumen en lenguaje sencillo de la semana desde tu propio registro: conteos, el patrón principal si es bastante fuerte, o una nota honesta de que falta registrar más.",
      stepsEn: [
        "Read the digest on Today.",
        "Tap through to Insights for the evidence.",
        "Treat it as a prompt for your clinician, not a verdict.",
      ],
      stepsEs: [
        "Lee el resumen en Hoy.",
        "Toca para ir a Datos y ver la evidencia.",
        "Tómalo como tema para tu médico, no como veredicto.",
      ],
      tipsEn: [
        "No pattern yet means keep logging, not that nothing is happening.",
      ],
      tipsEs: [
        "Sin patrón aún significa seguir registrando, no que no pase nada.",
      ],
      keywordsEn: ["digest", "week", "summary", "pattern"],
      keywordsEs: ["resumen", "semana", "patrón"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["insights-patterns", "insights-confidence"],
    ),
    HelpEntry(
      id: "today-logged-today",
      category: HelpCategory.today,
      zaraContext: "todayTasks",
      source: "TodayPage logged-today / last-24 card",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Logged today and last 24 hours",
      titleEs: "Registrado hoy y últimas 24 horas",
      bodyEn:
          "Everything saved today, plus a last-24-hours verification card. This is your proof a log landed, and the fastest place to edit or delete a mistake.",
      bodyEs:
          "Todo lo guardado hoy, más una tarjeta de verificación de las últimas 24 horas. Es tu prueba de que un registro llegó y el lugar más rápido para corregir o borrar un error.",
      stepsEn: [
        "Scroll to Logged today.",
        "Tap an entry to edit it.",
        "Use its delete button to remove it; core edit and delete are never locked.",
      ],
      stepsEs: [
        "Desplázate a Registrado hoy.",
        "Toca una entrada para editarla.",
        "Usa su botón de borrar para eliminarla; editar y borrar nunca se bloquean.",
      ],
      tipsEn: ["If it is not here, it did not save; log it again."],
      tipsEs: ["Si no está aquí, no se guardó; regístralo de nuevo."],
      keywordsEn: ["logged today", "edit", "delete", "24 hours"],
      keywordsEs: ["registrado hoy", "editar", "borrar", "24 horas"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-last-24", "log-edit-delete", "log-history"],
    ),
    HelpEntry(
      id: "today-counts-vitals",
      category: HelpCategory.today,
      zaraContext: "todayTasks",
      source: "TodayPage counts and recent vitals",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Counts, streak, and recent vitals",
      titleEs: "Conteos, racha y constantes recientes",
      bodyEn:
          "Meals today, check-ins, pantry items, gluten-free days where relevant, and your most recent vitals readings, each tapping through to its full page.",
      bodyEs:
          "Comidas de hoy, registros, artículos de despensa, días sin gluten cuando aplica y tus constantes más recientes, cada uno con acceso a su página completa.",
      stepsEn: [
        "Read the counts at a glance.",
        "Tap one to open its page.",
        "Log vitals from Log if a reading is missing.",
      ],
      stepsEs: [
        "Lee los conteos de un vistazo.",
        "Toca uno para abrir su página.",
        "Registra constantes desde Registrar si falta una lectura.",
      ],
      tipsEn: ["Counts describe your logging, not your worth or health grade."],
      tipsEs: ["Los conteos describen tu registro, no tu valor ni tu salud."],
      keywordsEn: ["counts", "streak", "vitals", "meals"],
      keywordsEs: ["conteos", "racha", "constantes", "comidas"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-vitals", "pantry-overview"],
    ),
    HelpEntry(
      id: "today-next-appointment",
      category: HelpCategory.today,
      zaraContext: "careReport",
      source: "TodayPage next-appointment card",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Next appointment card",
      titleEs: "Tarjeta de próxima cita",
      bodyEn:
          "Your soonest saved appointment, so visit prep starts before the waiting room. Appointments are entered by you in Care; the app does not book them.",
      bodyEs:
          "Tu cita guardada más cercana, para preparar la visita antes de la sala de espera. Las citas las introduces tú en Cuidado; la app no las reserva.",
      stepsEn: [
        "Tap the card to see appointment details.",
        "Open Visit prep to gather questions.",
        "Add or edit appointments in Care.",
      ],
      stepsEs: [
        "Toca la tarjeta para ver los detalles.",
        "Abre Preparar visita para reunir preguntas.",
        "Añade o edita citas en Cuidado.",
      ],
      tipsEn: [
        "Add the clinician's name exactly as on your paperwork for reports.",
      ],
      tipsEs: [
        "Añade el nombre del médico tal como en tus documentos para los informes.",
      ],
      keywordsEn: ["appointment", "visit", "next"],
      keywordsEs: ["cita", "visita", "próxima"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["care-appointments", "care-visit-prep"],
    ),
    HelpEntry(
      id: "log-hub",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "LogHubPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Log hub: every kind of entry",
      titleEs: "Centro de registro: cada tipo de entrada",
      bodyEn:
          "The Log tab is the front door to symptom, meal, medication, vitals, pain, Bristol, quick note, flare check-in, episodes, medication trials, history, and reports.",
      bodyEs:
          "La pestaña Registrar es la puerta a síntomas, comidas, medicamentos, constantes, dolor, Bristol, nota rápida, registro de brote, episodios, pruebas de medicamentos, historial e informes.",
      stepsEn: [
        "Open the Log tab.",
        "Tap the kind of entry you want.",
        "Use the footer link to see today's report.",
      ],
      stepsEs: [
        "Abre la pestaña Registrar.",
        "Toca el tipo de entrada que quieres.",
        "Usa el enlace inferior para ver el informe de hoy.",
      ],
      tipsEn: ["Voice quick note is the fastest door when typing is hard."],
      tipsEs: [
        "La nota rápida por voz es la puerta más rápida cuando escribir cuesta.",
      ],
      keywordsEn: ["log", "hub", "entry", "record"],
      keywordsEs: ["registrar", "centro", "entrada", "anotar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-quick-note-voice", "log-symptom", "log-history"],
    ),
    HelpEntry(
      id: "log-symptom",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "SymptomLogPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Log a symptom",
      titleEs: "Registrar un síntoma",
      bodyEn:
          "Search or browse symptom groups, select one or several symptoms, set severity with words and faces, add factors and notes, and save. Your own wording is always allowed.",
      bodyEs:
          "Busca o explora grupos de síntomas, selecciona uno o varios, marca la gravedad con palabras y caras, añade factores y notas, y guarda. Tus propias palabras siempre valen.",
      stepsEn: [
        "Open Log, then Log a symptom.",
        "Tap symptoms to select them.",
        "Set severity, add factors or notes, and save.",
      ],
      stepsEs: [
        "Abre Registrar y luego Registrar un síntoma.",
        "Toca síntomas para seleccionarlos.",
        "Marca gravedad, añade factores o notas y guarda.",
      ],
      tipsEn: ["Type-ahead search finds symptoms across all your packs."],
      tipsEs: [
        "La búsqueda mientras escribes encuentra síntomas de todos tus paquetes.",
      ],
      keywordsEn: ["symptom", "severity", "factors"],
      keywordsEs: ["síntoma", "gravedad", "factores"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: [
        "log-symptom-groups",
        "log-custom-symptom",
        "log-severity-factors",
      ],
    ),
    HelpEntry(
      id: "log-symptom-groups",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "SymptomLogPage body-system filter",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Stripe packs and body systems",
      titleEs: "Paquetes Stripe y sistemas del cuerpo",
      bodyEn:
          "Stripe packs are the only pack surface. In Log a symptom, open Browse by body system to filter your active Stripe packs by gut, pain, head and nerves, heart and lungs, skin, energy, mood, immune, or pelvic. Your earlier groups, pins, hidden symptoms and renames were kept in the picker; added condition groups switched on the matching Stripe pack.",
      bodyEs:
          "Los paquetes Stripe son la única superficie de paquetes. En Registrar un síntoma, abre Explorar por sistema del cuerpo para filtrar tus paquetes Stripe activos por intestino, dolor, cabeza y nervios, corazón y pulmones, piel, energía, ánimo, inmune o pélvico. Tus grupos, fijados, ocultos y nombres anteriores se conservaron; los grupos de condición añadidos activaron el paquete Stripe correspondiente.",
      stepsEn: [
        "Open Browse by body system in Log a symptom.",
        "Tap each symptom that applies.",
        "Pick symptoms, set severity, and save.",
      ],
      stepsEs: [
        "Abre Explorar por sistema del cuerpo en Registrar un síntoma.",
        "Toca cada síntoma que aplique.",
        "Elige síntomas, marca la gravedad y guarda.",
      ],
      tipsEn: [
        "Multi-select saves taps on a bad day; each symptom keeps its own severity.",
      ],
      tipsEs: [
        "La selección múltiple ahorra toques en un día malo; cada síntoma guarda su gravedad.",
      ],
      keywordsEn: ["groups", "multi-select", "body"],
      keywordsEs: ["grupos", "selección múltiple", "cuerpo"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-symptom", "start-condition-packs"],
    ),
    HelpEntry(
      id: "log-custom-symptom",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "SymptomLogPage not-listed field",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Symptom not listed? Write your own",
      titleEs: "¿Síntoma no listado? Escribe el tuyo",
      bodyEn:
          "If your words are not in the lists, type them in Not listed. Custom symptoms are saved exactly as written and become findable in search and history.",
      bodyEs:
          "Si tus palabras no están en las listas, escríbelas en No listado. Los síntomas personalizados se guardan tal como los escribes y se encuentran en búsqueda e historial.",
      stepsEn: [
        "Search first; it may be worded differently.",
        "Type your own words in Not listed.",
        "Save; reuse the same wording next time for cleaner patterns.",
      ],
      stepsEs: [
        "Busca primero; puede estar redactado distinto.",
        "Escribe tus palabras en No listado.",
        "Guarda; reutiliza la misma redacción para patrones más claros.",
      ],
      tipsEn: ["Consistent wording is what lets patterns form."],
      tipsEs: ["La redacción constante es lo que permite formar patrones."],
      keywordsEn: ["custom", "not listed", "own words"],
      keywordsEs: ["personalizado", "no listado", "propias palabras"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-symptom", "insights-patterns"],
    ),
    HelpEntry(
      id: "log-severity-factors",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "SymptomLogPage severity/factors",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Severity and factors",
      titleEs: "Gravedad y factores",
      bodyEn:
          "Severity uses words and faces, never a bare number alone. Factors are things around the symptom (food, weather, activity, your own additions) recorded as context, not claimed causes.",
      bodyEs:
          "La gravedad usa palabras y caras, nunca un número solo. Los factores son cosas alrededor del síntoma (comida, clima, actividad, tus añadidos) registradas como contexto, no como causas afirmadas.",
      stepsEn: [
        "Pick the severity word closest to now.",
        "Tap any factors that were present.",
        "Add your own factor if the list misses it.",
      ],
      stepsEs: [
        "Elige la palabra de gravedad más cercana a ahora.",
        "Toca los factores que estuvieron presentes.",
        "Añade tu propio factor si falta en la lista.",
      ],
      tipsEn: ["Factors become pattern evidence only over many entries."],
      tipsEs: [
        "Los factores se vuelven evidencia de patrón solo con muchas entradas.",
      ],
      keywordsEn: ["severity", "factors", "context"],
      keywordsEs: ["gravedad", "factores", "contexto"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["insights-confidence", "log-symptom"],
    ),
    HelpEntry(
      id: "log-backfill-date",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "SymptomLogPage logged-on date row",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Log for an earlier day",
      titleEs: "Registrar para un día anterior",
      bodyEn:
          "Forgot yesterday? The logged-on date row backfills an entry to the day it happened, so history and patterns stay truthful.",
      bodyEs:
          "¿Olvidaste ayer? La fila de fecha registra la entrada en el día en que ocurrió, para que historial y patrones sean veraces.",
      stepsEn: [
        "Open the symptom form.",
        "Tap the logged-on date and pick the day.",
        "Save; it files under that day.",
      ],
      stepsEs: [
        "Abre el formulario de síntoma.",
        "Toca la fecha de registro y elige el día.",
        "Guarda; se archiva en ese día.",
      ],
      tipsEn: ["Backfill honestly; a late true entry beats a tidy false one."],
      tipsEs: [
        "Registra con honestidad; una entrada tardía y verdadera gana a una falsa y ordenada.",
      ],
      keywordsEn: ["backfill", "date", "yesterday", "forgot"],
      keywordsEs: ["fecha", "ayer", "olvidé", "anterior"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-history", "log-edit-delete"],
    ),
    HelpEntry(
      id: "log-meal",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "MealLogPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Log a meal",
      titleEs: "Registrar una comida",
      bodyEn:
          "Foods, meal type, gluten-free and ate-out flags, notes, and save-as-favorite. A heads-up appears if a food matches your watchlist, with the reason shown.",
      bodyEs:
          "Alimentos, tipo de comida, marcas sin gluten y fuera de casa, notas y guardar como favorito. Aparece un aviso si un alimento coincide con tu lista de vigilancia, con el motivo visible.",
      stepsEn: [
        "Open Log, then Log a meal.",
        "List the foods and pick the meal type.",
        "Mark gluten-free or ate out if true, then save.",
      ],
      stepsEs: [
        "Abre Registrar y luego Registrar una comida.",
        "Lista los alimentos y elige el tipo de comida.",
        "Marca sin gluten o fuera de casa si es verdad y guarda.",
      ],
      tipsEn: ["Save repeat meals as favorites for one-tap logging."],
      tipsEs: [
        "Guarda comidas repetidas como favoritas para registrar de un toque.",
      ],
      keywordsEn: ["meal", "food", "gluten-free", "ate out"],
      keywordsEs: ["comida", "alimento", "sin gluten", "fuera"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-favorite-meals", "pantry-scan-barcode"],
    ),
    HelpEntry(
      id: "log-favorite-meals",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "MealLogPage favorites / Today favorites",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Favorite and recent meals",
      titleEs: "Comidas favoritas y recientes",
      bodyEn:
          "Favorites log again in one tap; recent meals refill the form so you can adjust portions or foods before saving.",
      bodyEs:
          "Las favoritas se registran de nuevo con un toque; las recientes rellenan el formulario para ajustar porciones o alimentos antes de guardar.",
      stepsEn: [
        "Tap a favorite to log it now.",
        "Or tap a recent meal to refill and edit.",
        "Remove a favorite that no longer fits.",
      ],
      stepsEs: [
        "Toca una favorita para registrarla ahora.",
        "O toca una comida reciente para rellenar y editar.",
        "Quita una favorita que ya no encaje.",
      ],
      tipsEn: ["Check the result card; one tap is fast, not final."],
      tipsEs: [
        "Revisa la tarjeta de resultado; un toque es rápido, no definitivo.",
      ],
      keywordsEn: ["favorites", "recent", "repeat meal"],
      keywordsEs: ["favoritos", "recientes", "repetir comida"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-meal", "today-quick-log"],
    ),
    HelpEntry(
      id: "log-medication",
      category: HelpCategory.log,
      zaraContext: "medication",
      source: "MedicationLogPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Log a medication dose",
      titleEs: "Registrar una dosis de medicamento",
      bodyEn:
          "Record a dose you took or skipped, with name, your own dose wording, and notes. This records your schedule; the app never tells you what or how much to take.",
      bodyEs:
          "Registra una dosis que tomaste o omitiste, con nombre, tu propia redacción de dosis y notas. Esto registra tu horario; la app nunca te dice qué ni cuánto tomar.",
      stepsEn: [
        "Open Log, then Log a medication.",
        "Enter the name and Taken or Skipped.",
        "Save and check the result card.",
      ],
      stepsEs: [
        "Abre Registrar y luego Registrar un medicamento.",
        "Introduce el nombre y Tomada u Omitida.",
        "Guarda y revisa la tarjeta de resultado.",
      ],
      tipsEn: [
        "For repeating doses, set a schedule once in Medication instead.",
      ],
      tipsEs: ["Para dosis repetidas, crea un horario una vez en Medicación."],
      keywordsEn: ["medication", "taken", "skipped", "dose"],
      keywordsEs: ["medicamento", "tomada", "omitida", "dosis"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["medication-hub", "today-meds-due"],
    ),
    HelpEntry(
      id: "log-vitals",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "VitalsLogPage",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Log vitals",
      titleEs: "Registrar constantes",
      bodyEn:
          "Heart rate and blood pressure with position (lying, sitting, standing), notes, and an optional cuff photo that pre-fills numbers for you to confirm.",
      bodyEs:
          "Frecuencia cardíaca y presión arterial con postura (acostado, sentado, de pie), notas y foto opcional del tensiómetro que pre-rellena números para que confirmes.",
      stepsEn: [
        "Open Log, then Log vitals.",
        "Type readings, or photograph the cuff display.",
        "Confirm every number before saving.",
      ],
      stepsEs: [
        "Abre Registrar y luego Registrar constantes.",
        "Escribe las lecturas o fotografía la pantalla del tensiómetro.",
        "Confirma cada número antes de guardar.",
      ],
      tipsEn: [
        "Position matters for comparison; keep it consistent when you can.",
      ],
      tipsEs: [
        "La postura importa para comparar; mantenla constante cuando puedas.",
      ],
      keywordsEn: ["vitals", "heart rate", "blood pressure", "cuff"],
      keywordsEs: ["constantes", "frecuencia", "presión", "tensiómetro"],
      platformNotesEn: [
        "Camera permission is asked only when you photograph the cuff; typing needs no permission on Android or iOS.",
      ],
      platformNotesEs: [
        "El permiso de cámara se pide solo al fotografiar el tensiómetro; escribir no necesita permiso en Android ni iOS.",
      ],
      relatedIds: ["import-photo-capture", "today-counts-vitals"],
    ),
    HelpEntry(
      id: "log-pain-scale",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "PainScaleSheet",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Pain scale card",
      titleEs: "Tarjeta de escala de dolor",
      bodyEn:
          "A one-tap pain level with a plain-language description for each level, so today's number means the same as last month's.",
      bodyEs:
          "Un nivel de dolor de un toque con descripción en lenguaje sencillo para cada nivel, para que el número de hoy signifique lo mismo que el del mes pasado.",
      stepsEn: [
        "Tap Pain in Log or Today.",
        "Pick the level whose description fits.",
        "It saves at once; edit it from Logged today if needed.",
      ],
      stepsEs: [
        "Toca Dolor en Registrar o Hoy.",
        "Elige el nivel cuya descripción encaje.",
        "Se guarda al instante; edítalo desde Registrado hoy si hace falta.",
      ],
      tipsEn: ["The description is the anchor; trust it over the number."],
      tipsEs: [
        "La descripción es el ancla; confía en ella más que en el número.",
      ],
      keywordsEn: ["pain", "scale", "level"],
      keywordsEs: ["dolor", "escala", "nivel"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-bristol", "log-symptom"],
    ),
    HelpEntry(
      id: "log-bristol",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "BristolScaleSheet / stool color picker",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Bristol stool scale and color",
      titleEs: "Escala de Bristol y color",
      bodyEn:
          "Pick the stool type by picture and description, and optionally its color. Flag colors carry plain guidance to discuss with your clinician; the app does not interpret them for you.",
      bodyEs:
          "Elige el tipo de heces por imagen y descripción, y opcionalmente su color. Los colores de aviso traen orientación sencilla para hablar con tu médico; la app no los interpreta por ti.",
      stepsEn: [
        "Tap Bristol in Log.",
        "Pick the type that matches.",
        "Add color if you want, then save.",
      ],
      stepsEs: [
        "Toca Bristol en Registrar.",
        "Elige el tipo que coincida.",
        "Añade color si quieres y guarda.",
      ],
      tipsEn: [
        "Bristol and pain appear in daily and doctor reports automatically.",
      ],
      tipsEs: [
        "Bristol y dolor aparecen automáticamente en informes diarios y médicos.",
      ],
      keywordsEn: ["bristol", "stool", "color", "bowel"],
      keywordsEs: ["bristol", "heces", "color", "intestino"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-pain-scale", "care-doctor-report"],
    ),
    HelpEntry(
      id: "log-quick-note-voice",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "QuickNotePage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Quick note: type or speak a sentence",
      titleEs: "Nota rápida: escribe o di una frase",
      bodyEn:
          "Say or type what happened in your own words. The app shows what it understood (symptom, meal, medication, feeling well) for review, and can save the note exactly as written.",
      bodyEs:
          "Di o escribe lo que pasó con tus palabras. La app muestra lo que entendió (síntoma, comida, medicamento, sentirse bien) para revisar, y puede guardar la nota tal como está escrita.",
      stepsEn: [
        "Open Quick note from Log or Today.",
        "Type, or tap Start dictation and speak until Stop.",
        "Review, fix anything, then Save.",
      ],
      stepsEs: [
        "Abre Nota rápida desde Registrar o Hoy.",
        "Escribe, o toca Iniciar dictado y habla hasta Detener.",
        "Revisa, corrige lo que sea y guarda.",
      ],
      tipsEn: [
        "If it understands nothing, Save as written keeps your words safe.",
      ],
      tipsEs: ["Si no entiende nada, Guardar tal cual conserva tus palabras."],
      keywordsEn: ["quick note", "sentence", "voice", "dictate"],
      keywordsEs: ["nota rápida", "frase", "voz", "dictar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["voice-dictation", "log-result-card"],
    ),
    HelpEntry(
      id: "voice-dictation",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "VoiceTextField / SpeechService",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Voice dictation that keeps listening",
      titleEs: "Dictado por voz que sigue escuchando",
      bodyEn:
          "Tap the mic, speak for as long as you need, and press Stop. The full transcript is kept and only parsed after Stop, so pauses and corrections are not lost.",
      bodyEs:
          "Toca el micrófono, habla todo lo que necesites y pulsa Detener. La transcripción completa se conserva y solo se procesa tras Detener, así no se pierden pausas ni correcciones.",
      stepsEn: [
        "Tap the mic or Tap to dictate.",
        "Speak naturally; pause when you need.",
        "Press Stop, then review the text before saving.",
      ],
      stepsEs: [
        "Toca el micrófono o Tocar para dictar.",
        "Habla con naturalidad; pausa cuando necesites.",
        "Pulsa Detener y revisa el texto antes de guardar.",
      ],
      tipsEn: ["Typing always works if dictation is unavailable or denied."],
      tipsEs: [
        "Escribir siempre funciona si el dictado no está disponible o se deniega.",
      ],
      keywordsEn: ["voice", "mic", "dictation", "speak", "stop"],
      keywordsEs: ["voz", "micrófono", "dictado", "hablar", "detener"],
      platformNotesEn: [
        "Android: recognition runs on-device (onDevice) and needs the microphone permission; a language pack for your language may be required by the phone.",
        "iOS: speech recognition and microphone permissions are separate prompts; recognition is requested on-device, and availability depends on the device and language.",
      ],
      platformNotesEs: [
        "Android: el reconocimiento es en el dispositivo (onDevice) y necesita permiso de micrófono; el teléfono puede requerir un paquete de idioma.",
        "iOS: reconocimiento de voz y micrófono son permisos separados; se solicita en el dispositivo y la disponibilidad depende del aparato e idioma.",
      ],
      relatedIds: [
        "permissions-mic-speech",
        "troubleshooting-voice",
        "log-quick-note-voice",
      ],
    ),
    HelpEntry(
      id: "log-flare-check-in",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "FlareLogPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Flare check-in",
      titleEs: "Registro de brote",
      bodyEn:
          "A short check-in for a flare moment: what symptom, how severe, tell me more in your words, and whether it is now or earlier. Built for the worst minutes, not the best.",
      bodyEs:
          "Un registro corto para un momento de brote: qué síntoma, qué gravedad, cuéntame más con tus palabras y si es ahora o antes. Hecho para los peores minutos, no los mejores.",
      stepsEn: [
        "Tap Check-in in Log.",
        "Pick the symptom and severity.",
        "Add words if you can, choose Now or Earlier, save.",
      ],
      stepsEs: [
        "Toca Registro en Registrar.",
        "Elige el síntoma y la gravedad.",
        "Añade palabras si puedes, elige Ahora o Antes y guarda.",
      ],
      tipsEn: ["One tap now, details later from History when you feel able."],
      tipsEs: ["Un toque ahora, detalles luego desde Historial cuando puedas."],
      keywordsEn: ["flare", "check-in", "severe", "now"],
      keywordsEs: ["brote", "registro", "grave", "ahora"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["today-check-in", "log-episodes"],
    ),
    HelpEntry(
      id: "log-result-card",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "LogResultCard",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Result card after every save",
      titleEs: "Tarjeta de resultado tras cada guardado",
      bodyEn:
          "After saving, a result card lists exactly what was recorded, with Edit and Remove. It is your receipt: if it is wrong here, fix it here.",
      bodyEs:
          "Al guardar, una tarjeta lista exactamente lo registrado, con Editar y Quitar. Es tu recibo: si está mal aquí, corrígelo aquí.",
      stepsEn: [
        "Read the result card after each save.",
        "Tap Edit to change an entry.",
        "Tap Done when it matches reality.",
      ],
      stepsEs: [
        "Lee la tarjeta de resultado tras cada guardado.",
        "Toca Editar para cambiar una entrada.",
        "Toca Listo cuando coincida con la realidad.",
      ],
      tipsEn: ["Voice saves say so on the card, so you know the source."],
      tipsEs: [
        "Los guardados por voz lo indican en la tarjeta, para saber la fuente.",
      ],
      keywordsEn: ["result", "saved", "receipt", "edit"],
      keywordsEs: ["resultado", "guardado", "recibo", "editar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-edit-delete", "today-logged-today"],
    ),
    HelpEntry(
      id: "log-last-24",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "Last24HoursCard",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Last 24 hours verification",
      titleEs: "Verificación de las últimas 24 horas",
      bodyEn:
          "A rolling card of the last day of entries, whichever tab you are on, so you can verify a save without hunting through history.",
      bodyEs:
          "Una tarjeta móvil del último día de entradas, estés en la pestaña que estés, para verificar un guardado sin buscar en el historial.",
      stepsEn: [
        "Open the last-24-hours card.",
        "Check the entry and its time.",
        "Tap to edit anything wrong.",
      ],
      stepsEs: [
        "Abre la tarjeta de últimas 24 horas.",
        "Comprueba la entrada y su hora.",
        "Toca para editar lo que esté mal.",
      ],
      tipsEn: ["Times are your phone's local times."],
      tipsEs: ["Las horas son las locales de tu teléfono."],
      keywordsEn: ["24 hours", "verify", "recent"],
      keywordsEs: ["24 horas", "verificar", "reciente"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["today-logged-today", "log-history"],
    ),
    HelpEntry(
      id: "log-history",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "HistoryPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "History and search",
      titleEs: "Historial e historial de búsqueda",
      bodyEn:
          "Every entry, searchable by your words, newest first. History is never locked: finding, editing, and deleting your own record is core, always.",
      bodyEs:
          "Cada entrada, buscable por tus palabras, la más reciente primero. El historial nunca se bloquea: encontrar, editar y borrar tu propio registro es básico, siempre.",
      stepsEn: [
        "Open History from Log.",
        "Type a symptom, food, or word from a note.",
        "Tap an entry to view or edit it.",
      ],
      stepsEs: [
        "Abre Historial desde Registrar.",
        "Escribe un síntoma, alimento o palabra de una nota.",
        "Toca una entrada para verla o editarla.",
      ],
      tipsEn: ["Search your exact custom wording to see its whole story."],
      tipsEs: [
        "Busca tu redacción personalizada exacta para ver toda su historia.",
      ],
      keywordsEn: ["history", "search", "past", "find"],
      keywordsEs: ["historial", "buscar", "pasado", "encontrar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-edit-delete", "log-daily-report"],
    ),
    HelpEntry(
      id: "log-edit-delete",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "LogEntryEditor / editable entries",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Edit or delete an entry",
      titleEs: "Editar o borrar una entrada",
      bodyEn:
          "Every entry can be edited or deleted from the result card, Logged today, last 24 hours, or History. Deleting asks first and removes that entry only.",
      bodyEs:
          "Cada entrada se puede editar o borrar desde la tarjeta de resultado, Registrado hoy, últimas 24 horas o Historial. Borrar pregunta primero y elimina solo esa entrada.",
      stepsEn: [
        "Tap the entry.",
        "Change fields and save, or tap delete.",
        "Confirm deletion only when you mean it.",
      ],
      stepsEs: [
        "Toca la entrada.",
        "Cambia campos y guarda, o toca borrar.",
        "Confirma el borrado solo cuando sea en serio.",
      ],
      tipsEn: [
        "Edit, delete, history, basic report, and CSV export are never locked behind anything.",
      ],
      tipsEs: [
        "Editar, borrar, historial, informe básico y exportación CSV nunca se bloquean tras nada.",
      ],
      keywordsEn: ["edit", "delete", "fix", "remove"],
      keywordsEs: ["editar", "borrar", "corregir", "quitar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-history", "care-exports"],
    ),
    HelpEntry(
      id: "log-daily-report",
      category: HelpCategory.log,
      zaraContext: "careReport",
      source: "DailyReportPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Daily report",
      titleEs: "Informe diario",
      bodyEn:
          "One day on one page: symptoms, medications, meals, vitals, pain, and Bristol, with previous/next day arrows and a share button.",
      bodyEs:
          "Un día en una página: síntomas, medicamentos, comidas, constantes, dolor y Bristol, con flechas de día anterior/siguiente y botón de compartir.",
      stepsEn: [
        "Open the daily report from Log or Today.",
        "Use the arrows to move between days.",
        "Share it only where you choose.",
      ],
      stepsEs: [
        "Abre el informe diario desde Registrar o Hoy.",
        "Usa las flechas para moverte entre días.",
        "Compártelo solo donde tú elijas.",
      ],
      tipsEn: ["An empty day says so plainly; it never invents entries."],
      tipsEs: ["Un día vacío lo dice claramente; nunca inventa entradas."],
      keywordsEn: ["daily report", "day", "share"],
      keywordsEs: ["informe diario", "día", "compartir"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["care-doctor-report", "share-export-platform"],
    ),
    HelpEntry(
      id: "log-symptom-report",
      category: HelpCategory.log,
      zaraContext: "careReport",
      source: "SymptomLogReportPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Symptom report",
      titleEs: "Informe de síntomas",
      bodyEn:
          "A focused list of symptom entries with severity and source (manual, feeling-well, voice), for spotting frequency before a visit.",
      bodyEs:
          "Una lista enfocada de entradas de síntomas con gravedad y fuente (manual, sentirse bien, voz), para ver la frecuencia antes de una visita.",
      stepsEn: [
        "Open the symptom report from Log.",
        "Scan dates, severity, and source.",
        "Bring questions it raises to Visit prep.",
      ],
      stepsEs: [
        "Abre el informe de síntomas desde Registrar.",
        "Revisa fechas, gravedad y fuente.",
        "Lleva las preguntas que surjan a Preparar visita.",
      ],
      tipsEn: ["Source labels keep voice and manual entries honest."],
      tipsEs: [
        "Las etiquetas de fuente mantienen honestas las entradas por voz y manuales.",
      ],
      keywordsEn: ["symptom report", "frequency", "source"],
      keywordsEs: ["informe de síntomas", "frecuencia", "fuente"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["care-visit-prep", "log-history"],
    ),
    HelpEntry(
      id: "log-episodes",
      category: HelpCategory.log,
      zaraContext: "insightsWidgets",
      source: "EpisodesPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Episodes: grouped flare stretches",
      titleEs: "Episodios: tramos de brote agrupados",
      bodyEn:
          "Episodes group hard stretches into start and end dates. The app may suggest a grouping; you confirm, fix dates, or reject it. Your call always wins.",
      bodyEs:
          "Los episodios agrupan tramos difíciles en fechas de inicio y fin. La app puede sugerir una agrupación; tú confirmas, corriges fechas o la rechazas. Tu decisión siempre gana.",
      stepsEn: [
        "Open Episodes from Log.",
        "Confirm, fix dates, or mark Not an episode.",
        "Add your own episode or end/reopen one.",
      ],
      stepsEs: [
        "Abre Episodios desde Registrar.",
        "Confirma, corrige fechas o marca No es un episodio.",
        "Añade tu propio episodio o cierra/reabre uno.",
      ],
      tipsEn: ["Auto-grouping can be turned off in Profile."],
      tipsEs: ["La agrupación automática se puede apagar en Perfil."],
      keywordsEn: ["episodes", "flare stretch", "group"],
      keywordsEs: ["episodios", "brote", "agrupar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-episode-detail", "insights-episodes"],
    ),
    HelpEntry(
      id: "log-episode-detail",
      category: HelpCategory.log,
      zaraContext: "insightsWidgets",
      source: "EpisodeDetailPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Episode detail",
      titleEs: "Detalle de episodio",
      bodyEn:
          "One episode's dates, length, notes, and the entries inside it, with end, reopen, edit, and delete. Ongoing episodes stay open until you close them.",
      bodyEs:
          "Fechas, duración, notas y entradas de un episodio, con cerrar, reabrir, editar y borrar. Los episodios en curso quedan abiertos hasta que los cierres.",
      stepsEn: [
        "Tap an episode to open it.",
        "Add notes in your words.",
        "End it when the stretch is truly over.",
      ],
      stepsEs: [
        "Toca un episodio para abrirlo.",
        "Añade notas con tus palabras.",
        "Ciérralo cuando el tramo haya terminado de verdad.",
      ],
      tipsEn: ["Day counts include both the first and last day."],
      tipsEs: ["El conteo de días incluye el primer y último día."],
      keywordsEn: ["episode detail", "ongoing", "notes"],
      keywordsEs: ["detalle de episodio", "en curso", "notas"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-episodes", "insights-episodes"],
    ),
    HelpEntry(
      id: "log-med-trial",
      category: HelpCategory.log,
      zaraContext: "medication",
      source: "MedTrialPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Medication trials you record",
      titleEs: "Pruebas de medicamentos que registras",
      bodyEn:
          "Record a trial you and your clinician decided on: name, your dose wording, dates, and whether it helped, did nothing, or made things worse, in your judgement.",
      bodyEs:
          "Registra una prueba que tú y tu médico decidieron: nombre, tu redacción de dosis, fechas y si ayudó, no hizo nada o empeoró, según tu juicio.",
      stepsEn: [
        "Open Medication trials from Log.",
        "Add name, dates, and your verdict.",
        "Add notes; delete a trial entered by mistake.",
      ],
      stepsEs: [
        "Abre Pruebas de medicamentos desde Registrar.",
        "Añade nombre, fechas y tu veredicto.",
        "Añade notas; borra una prueba introducida por error.",
      ],
      tipsEn: ["The app records trials; it never proposes one."],
      tipsEs: ["La app registra pruebas; nunca propone una."],
      keywordsEn: ["trial", "helped", "worse", "verdict"],
      keywordsEs: ["prueba", "ayudó", "empeoró", "veredicto"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-med-responses", "medication-hub"],
    ),
    HelpEntry(
      id: "log-med-responses",
      category: HelpCategory.log,
      zaraContext: "medication",
      source: "MedResponsesSection / MedResponseForm",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Medication responses",
      titleEs: "Respuestas a medicamentos",
      bodyEn:
          "Note how you responded after a dose, in your words and timing, so the pattern is evidence for your clinician rather than memory.",
      bodyEs:
          "Anota cómo respondiste tras una dosis, con tus palabras y tiempos, para que el patrón sea evidencia para tu médico y no solo memoria.",
      stepsEn: [
        "Open a medication entry.",
        "Add a response note and when it happened.",
        "Review responses before a visit.",
      ],
      stepsEs: [
        "Abre una entrada de medicamento.",
        "Añade una nota de respuesta y cuándo pasó.",
        "Revisa las respuestas antes de una visita.",
      ],
      tipsEn: ["Timing plus wording is what makes a response useful."],
      tipsEs: ["Tiempo más redacción es lo que hace útil una respuesta."],
      keywordsEn: ["response", "after dose", "effect"],
      keywordsEs: ["respuesta", "tras dosis", "efecto"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-med-trial", "care-visit-prep"],
    ),
    HelpEntry(
      id: "log-photo-attach",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "PhotoAttachField",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Attach a photo to a log",
      titleEs: "Adjuntar una foto a un registro",
      bodyEn:
          "Attach a photo (label, meal, rash you are tracking, cuff display) to an entry. Photos are stored encrypted on the phone with the entry.",
      bodyEs:
          "Adjunta una foto (etiqueta, comida, sarpullido que sigues, pantalla del tensiómetro) a una entrada. Las fotos se guardan cifradas en el teléfono con la entrada.",
      stepsEn: [
        "Tap Add photo in a log form.",
        "Take or choose a photo.",
        "Remove it before saving if it is the wrong one.",
      ],
      stepsEs: [
        "Toca Añadir foto en un formulario.",
        "Haz o elige una foto.",
        "Quítala antes de guardar si es la equivocada.",
      ],
      tipsEn: ["Only attach what you would show your clinician."],
      tipsEs: ["Adjunta solo lo que mostrarías a tu médico."],
      keywordsEn: ["photo", "attach", "picture"],
      keywordsEs: ["foto", "adjuntar", "imagen"],
      platformNotesEn: [
        "Android: the system photo picker needs no storage permission. iOS: photo access is asked only for the picker/camera you open.",
      ],
      platformNotesEs: [
        "Android: el selector de fotos del sistema no necesita permiso de almacenamiento. iOS: el acceso a fotos se pide solo para el selector/cámara que abres.",
      ],
      relatedIds: ["privacy-on-device", "import-photo-capture"],
    ),
    HelpEntry(
      id: "log-guided-flow",
      category: HelpCategory.log,
      zaraContext: "logSymptom",
      source: "LogFlow guided steps",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Guided logging, one question at a time",
      titleEs: "Registro guiado, una pregunta a la vez",
      bodyEn:
          "With guided mode on, forms become Step 1 of N with Next and Back, large targets, and nothing else competing for attention.",
      bodyEs:
          "Con el modo guiado encendido, los formularios se vuelven Paso 1 de N con Siguiente y Atrás, objetivos grandes y nada más compitiendo por tu atención.",
      stepsEn: [
        "Turn guided mode on in onboarding or Profile.",
        "Answer one question, tap Next.",
        "Tap Back to change an earlier answer.",
      ],
      stepsEs: [
        "Enciende el modo guiado en la bienvenida o Perfil.",
        "Responde una pregunta y toca Siguiente.",
        "Toca Atrás para cambiar una respuesta anterior.",
      ],
      tipsEn: ["Same saved log either way; guided is about energy, not data."],
      tipsEs: [
        "El mismo registro guardado en ambos casos; guiado es energía, no datos.",
      ],
      keywordsEn: ["guided", "step", "next", "back"],
      keywordsEs: ["guiado", "paso", "siguiente", "atrás"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["start-guided-mode", "accessibility-display"],
    ),
    HelpEntry(
      id: "pantry-overview",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "PantryPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Pantry: food safety and stock",
      titleEs: "Despensa: seguridad alimentaria y existencias",
      bodyEn:
          "Pantry holds what you have, what is safe for you, what is running low or expiring, and your shopping list. Scan, add by hand, or import a receipt or packaging photo.",
      bodyEs:
          "Despensa guarda lo que tienes, lo que es seguro para ti, lo que se está acabando o caducando y tu lista de compras. Escanea, añade a mano o importa un recibo o foto de envase.",
      stepsEn: [
        "Open the Pantry tab.",
        "Scan to add, or Add by hand.",
        "Search, filter, and sort your stock.",
      ],
      stepsEs: [
        "Abre la pestaña Despensa.",
        "Escanea para añadir o Añade a mano.",
        "Busca, filtra y ordena tus existencias.",
      ],
      tipsEn: [
        "The safe list and stock list are different jobs; both live here.",
      ],
      tipsEs: [
        "La lista segura y la de existencias son trabajos distintos; ambas viven aquí.",
      ],
      keywordsEn: ["pantry", "stock", "food", "safe"],
      keywordsEs: ["despensa", "existencias", "comida", "seguro"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: [
        "pantry-scan-barcode",
        "pantry-safe-list",
        "pantry-shopping-list",
      ],
    ),
    HelpEntry(
      id: "pantry-scan-barcode",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "ScanPage",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Scan a barcode",
      titleEs: "Escanear un código de barras",
      bodyEn:
          "Point the camera at a barcode; the app looks the product up and checks ingredients and allergen declarations against your watchlists, including gluten.",
      bodyEs:
          "Apunta la cámara a un código de barras; la app busca el producto y revisa ingredientes y declaraciones de alérgenos contra tus listas, incluido el gluten.",
      stepsEn: [
        "Tap Scan to add in Pantry, or Scan a food on Today.",
        "Hold the barcode in the frame; use the torch in dim light.",
        "Read the verdict, then Add to pantry, Log as meal, or Save to favorites.",
      ],
      stepsEs: [
        "Toca Escanear para añadir en Despensa, o Escanear una comida en Hoy.",
        "Mantén el código en el marco; usa la linterna con poca luz.",
        "Lee el veredicto y luego Añade a despensa, Registra como comida o Guarda en favoritos.",
      ],
      tipsEn: [
        "Try another and Scan another keep you in the scanner for a whole shop.",
      ],
      tipsEs: [
        "Probar otro y Escanear otro te mantienen en el escáner para toda la compra.",
      ],
      keywordsEn: ["scan", "barcode", "camera", "torch"],
      keywordsEs: ["escanear", "código", "cámara", "linterna"],
      platformNotesEn: [
        "Same scanner, layout, and verdicts on Android and iOS; only the camera permission prompt and its Settings path differ.",
      ],
      platformNotesEs: [
        "Mismo escáner, diseño y veredictos en Android e iOS; solo difieren el permiso de cámara y su ruta en Ajustes.",
      ],
      relatedIds: [
        "pantry-verdict-labels",
        "pantry-manual-barcode",
        "permissions-camera",
      ],
    ),
    HelpEntry(
      id: "pantry-manual-barcode",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "ScanPage barcode number field",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Type a barcode number",
      titleEs: "Escribir el número del código",
      bodyEn:
          "Damaged label or no camera permission? Type the barcode digits and tap Look up. The same product check runs.",
      bodyEs:
          "¿Etiqueta dañada o sin permiso de cámara? Escribe los dígitos del código y toca Buscar. Se ejecuta la misma revisión del producto.",
      stepsEn: [
        "Open the scanner.",
        "Type the barcode number.",
        "Tap Look up and read the verdict.",
      ],
      stepsEs: [
        "Abre el escáner.",
        "Escribe el número del código.",
        "Toca Buscar y lee el veredicto.",
      ],
      tipsEn: [
        "Not found yet means the database lacks it, not that it is safe or unsafe; log it by hand and read the label.",
      ],
      tipsEs: [
        "No encontrado aún significa que la base de datos no lo tiene, no que sea seguro o inseguro; regístralo a mano y lee la etiqueta.",
      ],
      keywordsEn: ["barcode number", "type", "look up", "not found"],
      keywordsEs: ["número de código", "escribir", "buscar", "no encontrado"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-scan-barcode", "troubleshooting-scan"],
    ),
    HelpEntry(
      id: "pantry-verdict-labels",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "ScanPage verdict card / verdict_engine",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Safety labels: safe, caution, avoid",
      titleEs: "Etiquetas de seguridad: seguro, precaución, evitar",
      bodyEn:
          "Verdicts say contains, caution, low, or no listed allergens, always with the matched ingredient or declaration shown. Missing data is labelled as missing, never guessed into safe.",
      bodyEs:
          "Los veredictos dicen contiene, precaución, bajo o sin alérgenos listados, siempre con el ingrediente o declaración coincidente visible. Los datos faltantes se etiquetan como faltantes, nunca se adivinan como seguros.",
      stepsEn: [
        "Scan or look up the product.",
        "Read the label word and the reason under it.",
        "Check ingredients yourself when data is incomplete.",
      ],
      stepsEs: [
        "Escanea o busca el producto.",
        "Lee la palabra de la etiqueta y el motivo debajo.",
        "Revisa los ingredientes tú mismo cuando falten datos.",
      ],
      tipsEn: ["The label on the package in your hand outranks any database."],
      tipsEs: [
        "La etiqueta del envase en tu mano manda sobre cualquier base de datos.",
      ],
      keywordsEn: ["verdict", "safe", "caution", "avoid", "contains"],
      keywordsEs: ["veredicto", "seguro", "precaución", "evitar", "contiene"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: [
        "pantry-why-verdict",
        "pantry-safe-list",
        "profile-watchlists",
      ],
    ),
    HelpEntry(
      id: "pantry-why-verdict",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "ScanPage why-this-verdict / verdict_provenance",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Why this verdict?",
      titleEs: "¿Por qué este veredicto?",
      bodyEn:
          "Provenance lines show whether the match came from the allergens list, the ingredients, a trace warning, or a certification, and how fresh the product data is. Refresh data re-checks the source.",
      bodyEs:
          "Las líneas de procedencia muestran si la coincidencia vino de la lista de alérgenos, los ingredientes, un aviso de trazas o una certificación, y qué tan recientes son los datos. Actualizar datos vuelve a consultar la fuente.",
      stepsEn: [
        "Tap Why this verdict on a scan result.",
        "Read each source line.",
        "Tap Refresh data if the package changed.",
      ],
      stepsEs: [
        "Toca Por qué este veredicto en un resultado.",
        "Lee cada línea de fuente.",
        "Toca Actualizar datos si el envase cambió.",
      ],
      tipsEn: [
        "No ingredients or no declaration is shown as a gap, not hidden.",
      ],
      tipsEs: [
        "Sin ingredientes o sin declaración se muestra como hueco, no se oculta.",
      ],
      keywordsEn: ["why", "provenance", "source", "refresh"],
      keywordsEs: ["por qué", "procedencia", "fuente", "actualizar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-verdict-labels", "privacy-ledger"],
    ),
    HelpEntry(
      id: "pantry-safe-list",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "PantryPage safe list / trusted_product",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "My safe foods list",
      titleEs: "Mi lista de alimentos seguros",
      bodyEn:
          "Products you personally trust, marked by you after a scan. Trust can go stale when recipes change; the app asks you to re-check instead of assuming forever.",
      bodyEs:
          "Productos en los que tú personalmente confías, marcados por ti tras un escaneo. La confianza puede caducar cuando cambian las recetas; la app te pide reverificar en vez de asumir para siempre.",
      stepsEn: [
        "Scan a product you have eaten safely.",
        "Tap Trust this product.",
        "Re-scan when the app flags trust as stale.",
      ],
      stepsEs: [
        "Escanea un producto que hayas comido con seguridad.",
        "Toca Confiar en este producto.",
        "Vuelve a escanear cuando la app marque la confianza como antigua.",
      ],
      tipsEn: ["Trusted by you is your judgement recorded, not a guarantee."],
      tipsEs: ["Confiado por ti es tu juicio registrado, no una garantía."],
      keywordsEn: ["safe list", "trust", "trusted"],
      keywordsEs: ["lista segura", "confiar", "confiado"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-verdict-labels", "pantry-overview"],
    ),
    HelpEntry(
      id: "pantry-add-by-hand",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "PantryPage add/edit item dialog",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Add or edit a pantry item by hand",
      titleEs: "Añadir o editar un artículo a mano",
      bodyEn:
          "Name, quantity, category, and an optional expiry date. Edit, delete, and one-more/one-less quantity buttons keep stock honest without re-typing.",
      bodyEs:
          "Nombre, cantidad, categoría y fecha de caducidad opcional. Editar, borrar y botones de uno más/uno menos mantienen las existencias honestas sin reescribir.",
      stepsEn: [
        "Tap Add by hand.",
        "Enter name and quantity; set a date if known.",
        "Save; use plus/minus as you use items.",
      ],
      stepsEs: [
        "Toca Añadir a mano.",
        "Introduce nombre y cantidad; pon fecha si la sabes.",
        "Guarda; usa más/menos según uses artículos.",
      ],
      tipsEn: ["A name is required; everything else can wait."],
      tipsEs: ["El nombre es obligatorio; lo demás puede esperar."],
      keywordsEn: ["add by hand", "edit item", "quantity"],
      keywordsEs: ["añadir a mano", "editar artículo", "cantidad"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-quantity-use", "pantry-expiry"],
    ),
    HelpEntry(
      id: "pantry-search-sort",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "PantryPage search/facets/sort/category",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Search, filter, and sort pantry",
      titleEs: "Buscar, filtrar y ordenar la despensa",
      bodyEn:
          "Search by name, filter by facet or category, and sort by name, quantity, or expiry. No-match and empty states say which one you are looking at.",
      bodyEs:
          "Busca por nombre, filtra por faceta o categoría y ordena por nombre, cantidad o caducidad. Los estados sin coincidencias y vacío dicen cuál estás viendo.",
      stepsEn: [
        "Type in Search pantry.",
        "Pick a facet, category, or sort.",
        "Clear search to see everything again.",
      ],
      stepsEs: [
        "Escribe en Buscar en despensa.",
        "Elige faceta, categoría u orden.",
        "Borra la búsqueda para ver todo de nuevo.",
      ],
      tipsEn: [
        "Sort by expiry before a shop; sort by quantity before cooking.",
      ],
      tipsEs: [
        "Ordena por caducidad antes de comprar; por cantidad antes de cocinar.",
      ],
      keywordsEn: ["search pantry", "sort", "filter", "category"],
      keywordsEs: ["buscar despensa", "ordenar", "filtrar", "categoría"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-overview", "pantry-use-first"],
    ),
    HelpEntry(
      id: "pantry-quantity-use",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "PantryPage use / one-more / one-less",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Use an item and adjust quantity",
      titleEs: "Usar un artículo y ajustar cantidad",
      bodyEn:
          "Use takes one off stock as you cook; one-more and one-less fix counts. Running low collects items near empty so the shopping list writes itself.",
      bodyEs:
          "Usar resta uno de las existencias al cocinar; uno más y uno menos corrigen conteos. Pocas existencias reúne artículos casi vacíos para que la lista de compras se escriba sola.",
      stepsEn: [
        "Tap Use when you take an item.",
        "Tap plus or minus to correct the count.",
        "Check Running low before shopping.",
      ],
      stepsEs: [
        "Toca Usar cuando tomes un artículo.",
        "Toca más o menos para corregir el conteo.",
        "Revisa Pocas existencias antes de comprar.",
      ],
      tipsEn: ["Counts are guides, not audits; rough is fine."],
      tipsEs: ["Los conteos son guías, no auditorías; aproximado está bien."],
      keywordsEn: ["use", "quantity", "running low"],
      keywordsEs: ["usar", "cantidad", "pocas existencias"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-shopping-list", "pantry-add-by-hand"],
    ),
    HelpEntry(
      id: "pantry-use-first",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "PantryPage use-first section",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Use first: expiring soon",
      titleEs: "Usar primero: caduca pronto",
      bodyEn:
          "Items nearest expiry rise to Use first, with expiring-soon labels, so food gets eaten instead of wasted.",
      bodyEs:
          "Los artículos más cercanos a caducar suben a Usar primero, con etiquetas de caduca pronto, para comer la comida en vez de desperdiciarla.",
      stepsEn: [
        "Open Pantry and read Use first.",
        "Plan a meal around the soonest item.",
        "Update quantity after cooking.",
      ],
      stepsEs: [
        "Abre Despensa y lee Usar primero.",
        "Planea una comida con el artículo más próximo.",
        "Actualiza la cantidad tras cocinar.",
      ],
      tipsEn: ["No expiry date means unknown, not never."],
      tipsEs: ["Sin fecha de caducidad significa desconocido, no nunca."],
      keywordsEn: ["use first", "expiring", "expiry"],
      keywordsEs: ["usar primero", "caduca", "caducidad"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-expiry", "pantry-recipes"],
    ),
    HelpEntry(
      id: "pantry-expiry",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "PantryPage expiry date controls",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Expiry dates",
      titleEs: "Fechas de caducidad",
      bodyEn:
          "Set, clear, or leave off an expiry date per item. Dates drive Use first and expiring labels; the app never declares food safe or unsafe by date alone.",
      bodyEs:
          "Pon, borra o deja sin fecha de caducidad cada artículo. Las fechas impulsan Usar primero y las etiquetas; la app nunca declara comida segura o insegura solo por la fecha.",
      stepsEn: [
        "Edit an item and tap Set date.",
        "Pick the package date.",
        "Clear the date if it was wrong.",
      ],
      stepsEs: [
        "Edita un artículo y toca Poner fecha.",
        "Elige la fecha del envase.",
        "Borra la fecha si estaba mal.",
      ],
      tipsEn: ["Trust your senses and the package over any app date."],
      tipsEs: [
        "Confía en tus sentidos y el envase sobre cualquier fecha de la app.",
      ],
      keywordsEn: ["expiry", "date", "use by"],
      keywordsEs: ["caducidad", "fecha", "consumir antes"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-use-first", "pantry-add-by-hand"],
    ),
    HelpEntry(
      id: "pantry-shopping-list",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "ShoppingListPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Shopping list",
      titleEs: "Lista de compras",
      bodyEn:
          "Built from running-low and missing items. Bought puts an item back into pantry stock; the list is derived, so keeping quantities roughly right keeps it useful.",
      bodyEs:
          "Construida desde artículos escasos y faltantes. Comprado devuelve un artículo a las existencias; la lista se deriva, así que cantidades aproximadas la mantienen útil.",
      stepsEn: [
        "Open Shopping list from Pantry.",
        "Shop from the list.",
        "Tap Bought as items go in the basket.",
      ],
      stepsEs: [
        "Abre Lista de compras desde Despensa.",
        "Compra siguiendo la lista.",
        "Toca Comprado según entren artículos a la cesta.",
      ],
      tipsEn: ["An empty list means stock looks fine, not that you must shop."],
      tipsEs: [
        "Una lista vacía significa que las existencias se ven bien, no que debas comprar.",
      ],
      keywordsEn: ["shopping list", "bought", "buy"],
      keywordsEs: ["lista de compras", "comprado", "comprar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-quantity-use", "pantry-receipt-import"],
    ),
    HelpEntry(
      id: "pantry-recipes",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "RecipesPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Recipes",
      titleEs: "Recetas",
      bodyEn:
          "Your saved recipes with ingredient stock checks against pantry, so you can see what is missing before you start cooking.",
      bodyEs:
          "Tus recetas guardadas con revisión de ingredientes contra la despensa, para ver qué falta antes de empezar a cocinar.",
      stepsEn: [
        "Open Recipes from Pantry.",
        "Tap a recipe to see steps and stock.",
        "Add missing ingredients to your shopping flow.",
      ],
      stepsEs: [
        "Abre Recetas desde Despensa.",
        "Toca una receta para ver pasos y existencias.",
        "Añade ingredientes faltantes a tu compra.",
      ],
      tipsEn: ["Ingredient stock shows not-in-pantry plainly; no guessing."],
      tipsEs: [
        "Las existencias de ingredientes muestran no-en-despensa claramente; sin adivinar.",
      ],
      keywordsEn: ["recipes", "cook", "ingredients"],
      keywordsEs: ["recetas", "cocinar", "ingredientes"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-recipe-detail", "pantry-recipe-form"],
    ),
    HelpEntry(
      id: "pantry-recipe-detail",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "RecipeDetailPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Recipe detail",
      titleEs: "Detalle de receta",
      bodyEn:
          "Ingredients, steps, notes, and source for one recipe, with edit and delete. A deleted or missing recipe says so instead of showing a blank page.",
      bodyEs:
          "Ingredientes, pasos, notas y fuente de una receta, con editar y borrar. Una receta borrada o faltante lo dice en vez de mostrar una página en blanco.",
      stepsEn: [
        "Tap a recipe in the list.",
        "Read ingredients and steps.",
        "Tap edit to fix it, or delete to remove it.",
      ],
      stepsEs: [
        "Toca una receta en la lista.",
        "Lee ingredientes y pasos.",
        "Toca editar para corregirla o borrar para eliminarla.",
      ],
      tipsEn: ["Keep the source line; future you will want it."],
      tipsEs: ["Conserva la línea de fuente; tu yo futuro la querrá."],
      keywordsEn: ["recipe detail", "steps", "source"],
      keywordsEs: ["detalle de receta", "pasos", "fuente"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-recipes", "import-recipe-photo"],
    ),
    HelpEntry(
      id: "pantry-recipe-form",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "RecipeFormPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Add or edit a recipe",
      titleEs: "Añadir o editar una receta",
      bodyEn:
          "Title, source, ingredients, steps, and notes, typed or reviewed from a cookbook photo import. Save keeps exactly your wording.",
      bodyEs:
          "Título, fuente, ingredientes, pasos y notas, escritos o revisados desde una foto de libro de cocina. Guardar conserva exactamente tu redacción.",
      stepsEn: [
        "Tap add recipe, or edit on a recipe.",
        "Fill title, ingredients, and steps.",
        "Save and check the detail page.",
      ],
      stepsEs: [
        "Toca añadir receta, o editar en una receta.",
        "Completa título, ingredientes y pasos.",
        "Guarda y revisa la página de detalle.",
      ],
      tipsEn: ["One ingredient per line makes stock checks work best."],
      tipsEs: [
        "Un ingrediente por línea hace que la revisión de existencias funcione mejor.",
      ],
      keywordsEn: ["add recipe", "edit recipe", "form"],
      keywordsEs: ["añadir receta", "editar receta", "formulario"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-recipes", "import-recipe-photo"],
    ),
    HelpEntry(
      id: "pantry-receipt-import",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "ImportReceiptPage",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Import a receipt photo",
      titleEs: "Importar una foto de recibo",
      bodyEn:
          "Photograph a shopping receipt; the app lists items it read for review, and only the ones you include enter pantry stock.",
      bodyEs:
          "Fotografía un recibo de compra; la app lista los artículos que leyó para revisar, y solo los que incluyas entran a la despensa.",
      stepsEn: [
        "Tap Import receipt in Pantry.",
        "Choose or take the receipt photo.",
        "Review each line, include what is right, confirm.",
      ],
      stepsEs: [
        "Toca Importar recibo en Despensa.",
        "Elige o haz la foto del recibo.",
        "Revisa cada línea, incluye lo correcto y confirma.",
      ],
      tipsEn: ["Receipt abbreviations are guesses until you confirm them."],
      tipsEs: [
        "Las abreviaturas del recibo son suposiciones hasta que las confirmas.",
      ],
      keywordsEn: ["receipt", "import", "photo"],
      keywordsEs: ["recibo", "importar", "foto"],
      platformNotesEn: [
        "Same review flow on Android and iOS; only the camera/photo picker surface differs.",
      ],
      platformNotesEs: [
        "Mismo flujo de revisión en Android e iOS; solo difiere la superficie de cámara/selector de fotos.",
      ],
      relatedIds: ["pantry-shopping-list", "import-photo-capture"],
    ),
    HelpEntry(
      id: "pantry-packaging-import",
      category: HelpCategory.pantry,
      zaraContext: "pantryScan",
      source: "ImportPantryPhotoPage",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Import packaging photo",
      titleEs: "Importar foto de envase",
      bodyEn:
          "Photograph a shelf, labels, a receipt, or pick photos or a shelf video: on-device OCR and barcode decoding extract items, quantity, expiry, UPC and allergen/gluten hints — every barcode in one shelf photo is decoded — duplicates merge, payment lines on receipts are dropped, and you review, edit or remove each item before Save all. Only barcode digits are sent if a product lookup runs.",
      bodyEs:
          "Fotografía un estante, etiquetas o un recibo, o elige fotos o un video: el OCR y los códigos de barras se leen en el dispositivo — todos los códigos de una foto del estante —, los duplicados se combinan y revisas cada artículo antes de Guardar todo. Solo se envían los dígitos si se busca un producto.",
      stepsEn: [
        "Tap Import packaging photo in Pantry.",
        "Photograph the front and label text.",
        "Review, edit or remove each item, then Save all.",
      ],
      stepsEs: [
        "Toca Importar foto de envase en Despensa.",
        "Fotografía el frente y el texto de la etiqueta.",
        "Revisa nombre y fecha, y guarda.",
      ],
      tipsEn: [
        "Unreadable photo says so; typing the item by hand always works.",
      ],
      tipsEs: [
        "Una foto ilegible lo dice; escribir el artículo a mano siempre funciona.",
      ],
      keywordsEn: ["packaging", "photo", "label", "import"],
      keywordsEs: ["envase", "foto", "etiqueta", "importar"],
      platformNotesEn: [
        "Same review flow on Android and iOS; only the camera/photo picker surface differs.",
      ],
      platformNotesEs: [
        "Mismo flujo de revisión en Android e iOS; solo difiere la superficie de cámara/selector de fotos.",
      ],
      relatedIds: ["pantry-add-by-hand", "pantry-scan-barcode"],
    ),
    HelpEntry(
      id: "insights-overview",
      category: HelpCategory.insights,
      zaraContext: "insightsWidgets",
      source: "InsightsPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Insights: patterns from your log",
      titleEs: "Datos: patrones de tu registro",
      bodyEn:
          "Insights reads only your own entries: last 7 days, symptom clusters, episode patterns, confidence-labelled findings, widgets, and assessments. Thin data is labelled thin.",
      bodyEs:
          "Datos lee solo tus entradas: últimos 7 días, grupos de síntomas, patrones de episodios, hallazgos con confianza etiquetada, widgets y evaluaciones. Los datos escasos se etiquetan como escasos.",
      stepsEn: [
        "Open the Insights tab.",
        "Read the digest and last 7 days first.",
        "Open a finding to see its evidence counts.",
      ],
      stepsEs: [
        "Abre la pestaña Datos.",
        "Lee primero el resumen y los últimos 7 días.",
        "Abre un hallazgo para ver sus conteos de evidencia.",
      ],
      tipsEn: ["Insights is a mirror of your log, not a diagnosis engine."],
      tipsEs: [
        "Datos es un espejo de tu registro, no un motor de diagnóstico.",
      ],
      keywordsEn: ["insights", "patterns", "data"],
      keywordsEs: ["datos", "patrones", "análisis"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: [
        "insights-patterns",
        "insights-last-7-days",
        "insights-widgets",
      ],
    ),
    HelpEntry(
      id: "insights-patterns",
      category: HelpCategory.insights,
      zaraContext: "insightsWidgets",
      source: "InsightsPage patterns / pattern_detector",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Pattern findings",
      titleEs: "Hallazgos de patrones",
      bodyEn:
          "Findings link a factor or food to later symptoms with hit counts (for example, 4 of 6 episodes). They are associations in your data to discuss, never proven causes.",
      bodyEs:
          "Los hallazgos enlazan un factor o alimento con síntomas posteriores con conteos (por ejemplo, 4 de 6 episodios). Son asociaciones en tus datos para conversar, nunca causas probadas.",
      stepsEn: [
        "Open a finding in Insights.",
        "Read hits, episodes, and percent together.",
        "Take it to Visit prep as a question.",
      ],
      stepsEs: [
        "Abre un hallazgo en Datos.",
        "Lee aciertos, episodios y porcentaje juntos.",
        "Llévalo a Preparar visita como pregunta.",
      ],
      tipsEn: ["More consistent logging is the only way findings strengthen."],
      tipsEs: [
        "Registrar con constancia es la única forma de fortalecer hallazgos.",
      ],
      keywordsEn: ["patterns", "findings", "association"],
      keywordsEs: ["patrones", "hallazgos", "asociación"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["insights-confidence", "care-visit-prep"],
    ),
    HelpEntry(
      id: "insights-confidence",
      category: HelpCategory.insights,
      zaraContext: "insightsWidgets",
      source: "InsightsPage confidence labels",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Confidence: strong, moderate, early",
      titleEs: "Confianza: fuerte, moderada, temprana",
      bodyEn:
          "Every finding carries a shown-work confidence label. Early means few episodes; strong means the pattern repeated often. The label travels with the finding into reports.",
      bodyEs:
          "Cada hallazgo lleva una etiqueta de confianza con el trabajo mostrado. Temprana significa pocos episodios; fuerte, que el patrón se repitió mucho. La etiqueta viaja con el hallazgo a los informes.",
      stepsEn: [
        "Read the confidence word before the finding.",
        "Check the counts behind it.",
        "Discount early findings until they repeat.",
      ],
      stepsEs: [
        "Lee la palabra de confianza antes del hallazgo.",
        "Revisa los conteos detrás.",
        "Descuenta hallazgos tempranos hasta que se repitan.",
      ],
      tipsEn: ["Confidence describes data amount, not medical certainty."],
      tipsEs: ["La confianza describe cantidad de datos, no certeza médica."],
      keywordsEn: ["confidence", "strong", "early", "evidence"],
      keywordsEs: ["confianza", "fuerte", "temprana", "evidencia"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["insights-patterns", "today-digest"],
    ),
    HelpEntry(
      id: "insights-last-7-days",
      category: HelpCategory.insights,
      zaraContext: "insightsWidgets",
      source: "InsightsPage last-7-days chart",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Your last 7 days",
      titleEs: "Tus últimos 7 días",
      bodyEn:
          "Entries per day for the week, with weekday initials. An empty week says nothing logged, plainly, instead of drawing a flat fake chart.",
      bodyEs:
          "Entradas por día de la semana, con iniciales de días. Una semana vacía dice nada registrado, claramente, en vez de dibujar un gráfico falso plano.",
      stepsEn: [
        "Open Insights and find the 7-day chart.",
        "Compare busy and quiet logging days.",
        "Tap through to History for a specific day.",
      ],
      stepsEs: [
        "Abre Datos y busca el gráfico de 7 días.",
        "Compara días de registro activos y tranquilos.",
        "Ve a Historial para un día específico.",
      ],
      tipsEn: ["Logging rhythm is information too, especially around flares."],
      tipsEs: [
        "El ritmo de registro también es información, sobre todo en brotes.",
      ],
      keywordsEn: ["7 days", "week", "chart", "entries"],
      keywordsEs: ["7 días", "semana", "gráfico", "entradas"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-history", "insights-overview"],
    ),
    HelpEntry(
      id: "insights-clusters",
      category: HelpCategory.insights,
      zaraContext: "insightsWidgets",
      source: "InsightsPage symptom clusters / evidence pack",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Symptom clusters and evidence pack",
      titleEs: "Grupos de síntomas y paquete de evidencia",
      bodyEn:
          "Symptoms that tend to arrive together, grouped with counts, plus an evidence pack summary you can carry into a visit conversation.",
      bodyEs:
          "Síntomas que tienden a llegar juntos, agrupados con conteos, más un resumen de paquete de evidencia para llevar a una conversación de visita.",
      stepsEn: [
        "Open Insights and tap Evidence pack to expand it (long lists start collapsed).",
        "Read which symptoms travel together.",
        "Add your questions in Visit prep.",
      ],
      stepsEs: [
        "Abre Datos y toca Paquete de evidencia para expandirlo (las listas largas empiezan cerradas).",
        "Lee qué síntomas viajan juntos.",
        "Añade tus preguntas en Preparar visita.",
      ],
      tipsEn: ["Clusters describe co-occurrence, not a named condition."],
      tipsEs: [
        "Los grupos describen co-ocurrencia, no una condición con nombre.",
      ],
      keywordsEn: ["clusters", "evidence pack", "together"],
      keywordsEs: ["grupos", "paquete de evidencia", "juntos"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["insights-patterns", "care-doctor-report"],
    ),
    HelpEntry(
      id: "insights-episodes",
      category: HelpCategory.insights,
      zaraContext: "insightsWidgets",
      source: "InsightsPage episodes card",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Episode patterns in Insights",
      titleEs: "Patrones de episodios en Datos",
      bodyEn:
          "How episodes relate to factors such as non-gluten-free meals or eating out, with counts and mean length. Notes state the limits of the comparison.",
      bodyEs:
          "Cómo se relacionan los episodios con factores como comidas sin gluten o comer fuera, con conteos y duración media. Las notas indican los límites de la comparación.",
      stepsEn: [
        "Open the episodes card in Insights.",
        "Read factor counts with the note.",
        "Confirm or fix episodes in Log if grouping is off.",
      ],
      stepsEs: [
        "Abre la tarjeta de episodios en Datos.",
        "Lee los conteos de factores con la nota.",
        "Confirma o corrige episodios en Registrar si la agrupación falla.",
      ],
      tipsEn: ["Two episodes can suggest; they cannot prove."],
      tipsEs: ["Dos episodios pueden sugerir; no pueden probar."],
      keywordsEn: ["episode patterns", "factors", "restaurant"],
      keywordsEs: ["patrones de episodios", "factores", "restaurante"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-episodes", "insights-confidence"],
    ),
    HelpEntry(
      id: "insights-widgets",
      category: HelpCategory.insights,
      zaraContext: "insightsWidgets",
      source: "InsightsWidgets (v37)",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Insights widgets: add, remove, reorder",
      titleEs: "Widgets de Datos: añadir, quitar, reordenar",
      bodyEn:
          "Customizable cards for sleep, mood, weather, pressure, and more. Add widgets, remove ones you ignore, and reorder so your signals sit on top.",
      bodyEs:
          "Tarjetas personalizables de sueño, ánimo, clima, presión y más. Añade widgets, quita los que ignoras y reordena para que tus señales queden arriba.",
      stepsEn: [
        "Tap Add widgets in Insights.",
        "Toggle cards on or off.",
        "Reorder, then check the tab reads your way.",
      ],
      stepsEs: [
        "Toca Añadir widgets en Datos.",
        "Activa o desactiva tarjetas.",
        "Reordena y comprueba que la pestaña se lee a tu manera.",
      ],
      tipsEn: ["Fewer, watched widgets beat many ignored ones."],
      tipsEs: ["Pocos widgets observados ganan a muchos ignorados."],
      keywordsEn: ["widgets", "customize", "cards", "reorder"],
      keywordsEs: ["widgets", "personalizar", "tarjetas", "reordenar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["insights-your-area", "companion-overview"],
    ),
    HelpEntry(
      id: "insights-your-area",
      category: HelpCategory.insights,
      zaraContext: "insightsWidgets",
      source: "YourAreaPage",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Your area: weather and pressure",
      titleEs: "Tu zona: clima y presión",
      bodyEn:
          "Local weather and barometric pressure beside your symptoms, fetched only when you ask. Location is approximate and rounded before any weather request, or type a place instead.",
      bodyEs:
          "Clima local y presión barométrica junto a tus síntomas, obtenidos solo cuando pides. La ubicación es aproximada y redondeada antes de cualquier solicitud, o escribe un lugar.",
      stepsEn: [
        "Open Your area from Insights.",
        "Type a place, or allow approximate location.",
        "Compare pressure swings with symptom days.",
      ],
      stepsEs: [
        "Abre Tu zona desde Datos.",
        "Escribe un lugar o permite ubicación aproximada.",
        "Compara cambios de presión con días de síntomas.",
      ],
      tipsEn: [
        "Weather is context recorded beside symptoms, not a claimed trigger.",
      ],
      tipsEs: [
        "El clima es contexto junto a síntomas, no un desencadenante afirmado.",
      ],
      keywordsEn: ["weather", "pressure", "area", "location"],
      keywordsEs: ["clima", "presión", "zona", "ubicación"],
      platformNotesEn: [
        "Android asks coarse-location permission; iOS asks When In Use location. Same rounded-coordinate weather flow and same type-a-place alternative on both.",
      ],
      platformNotesEs: [
        "Android pide permiso de ubicación aproximada; iOS pide ubicación Al usar. Mismo flujo con coordenadas redondeadas y misma alternativa de escribir un lugar en ambos.",
      ],
      relatedIds: ["permissions-location", "companion-overview"],
    ),
    HelpEntry(
      id: "insights-assessments",
      category: HelpCategory.insights,
      zaraContext: "insightsAssessments",
      source: "AssessmentsPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Assessments list",
      titleEs: "Lista de evaluaciones",
      bodyEn:
          "Short standard questionnaires you can complete and track over time, saved on the phone. Some are completable in-app; licensed ones are catalog-only and say so.",
      bodyEs:
          "Cuestionarios estándar cortos que puedes completar y seguir en el tiempo, guardados en el teléfono. Algunos se completan en la app; los con licencia son solo catálogo y lo dicen.",
      stepsEn: [
        "Open Assessments from Insights.",
        "Pick a questionnaire and note its minutes.",
        "Review past results below the list.",
      ],
      stepsEs: [
        "Abre Evaluaciones desde Datos.",
        "Elige un cuestionario y nota sus minutos.",
        "Revisa resultados pasados bajo la lista.",
      ],
      tipsEn: [
        "Scores are trend lines for you and your clinician, not labels.",
      ],
      tipsEs: [
        "Las puntuaciones son tendencias para ti y tu médico, no etiquetas.",
      ],
      keywordsEn: ["assessments", "questionnaires", "scores"],
      keywordsEs: ["evaluaciones", "cuestionarios", "puntuaciones"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["insights-assessment-take", "care-visit-prep"],
    ),
    HelpEntry(
      id: "insights-assessment-take",
      category: HelpCategory.insights,
      zaraContext: "insightsAssessments",
      source: "AssessmentTakePage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Taking an assessment",
      titleEs: "Completar una evaluación",
      bodyEn:
          "One question at a time with progress (for example 3 of 5). Answers save locally with the date so change over time is visible.",
      bodyEs:
          "Una pregunta a la vez con progreso (por ejemplo 3 de 5). Las respuestas se guardan localmente con la fecha para ver el cambio en el tiempo.",
      stepsEn: [
        "Tap an assessment to start.",
        "Answer each question honestly for the stated window.",
        "Finish to save; retake later to compare.",
      ],
      stepsEs: [
        "Toca una evaluación para empezar.",
        "Responde cada pregunta con honestidad para el periodo indicado.",
        "Termina para guardar; repite luego para comparar.",
      ],
      tipsEn: ["Answer for the window asked, not your worst or best day."],
      tipsEs: ["Responde para el periodo pedido, no tu peor ni mejor día."],
      keywordsEn: ["take assessment", "questions", "progress"],
      keywordsEs: ["completar evaluación", "preguntas", "progreso"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["insights-assessments", "insights-confidence"],
    ),
    HelpEntry(
      id: "insights-lessons",
      category: HelpCategory.insights,
      zaraContext: "insightsWidgets",
      source: "LessonPathPage / LessonPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Lesson path",
      titleEs: "Ruta de lecciones",
      bodyEn:
          "Short lessons in a path, each a few minutes, marked done as you finish. Education only: lessons never diagnose or tell you what to take.",
      bodyEs:
          "Lecciones cortas en una ruta, cada una de pocos minutos, marcadas hechas al terminar. Solo educación: las lecciones nunca diagnostican ni te dicen qué tomar.",
      stepsEn: [
        "Open the lesson path.",
        "Tap the next unfinished lesson.",
        "Finish to mark it done and unlock the next.",
      ],
      stepsEs: [
        "Abre la ruta de lecciones.",
        "Toca la siguiente lección sin terminar.",
        "Termina para marcarla hecha y desbloquear la siguiente.",
      ],
      tipsEn: ["One lesson on a good day; none owed on a bad day."],
      tipsEs: ["Una lección en un día bueno; ninguna debida en un día malo."],
      keywordsEn: ["lessons", "learn", "path"],
      keywordsEs: ["lecciones", "aprender", "ruta"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["today-pacing-lesson", "insights-community-rules"],
    ),
    HelpEntry(
      id: "insights-community-rules",
      category: HelpCategory.insights,
      zaraContext: "general",
      source: "CommunityRulesPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Community rules",
      titleEs: "Reglas de la comunidad",
      bodyEn:
          "Be kind, no harassment, share experiences not medical advice, and protect privacy. The rules page explains each in plain words before any community feature.",
      bodyEs:
          "Sé amable, sin acoso, comparte experiencias no consejo médico y protege la privacidad. La página de reglas explica cada una en palabras sencillas antes de cualquier función comunitaria.",
      stepsEn: [
        "Open Community rules.",
        "Read each rule and its reason.",
        "Keep other people's information out of posts.",
      ],
      stepsEs: [
        "Abre Reglas de la comunidad.",
        "Lee cada regla y su motivo.",
        "Mantén la información de otros fuera de las publicaciones.",
      ],
      tipsEn: ["Experience-sharing helps; prescribing to strangers harms."],
      tipsEs: ["Compartir experiencias ayuda; recetar a extraños daña."],
      keywordsEn: ["community", "rules", "kind"],
      keywordsEs: ["comunidad", "reglas", "amable"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["insights-lessons", "privacy-on-device"],
    ),
    HelpEntry(
      id: "companion-overview",
      category: HelpCategory.insights,
      zaraContext: "connections",
      source: "CompanionPage (Zara & Companion)",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Zara & Companion: sleep, spoons, weather",
      titleEs: "Zara y Compañero: sueño, cucharas, clima",
      bodyEn:
          "Sleep entries, spoon-energy budgeting, flare state, weather, and custom trackers in one companion page, feeding Zara's on-device summaries.",
      bodyEs:
          "Entradas de sueño, presupuesto de energía en cucharas, estado de brote, clima y rastreadores personalizados en una página compañera, que alimenta los resúmenes de Zara en el dispositivo.",
      stepsEn: [
        "Open Companion from Insights or Zara.",
        "Log sleep or spoons in seconds.",
        "Check flare and weather context together.",
      ],
      stepsEs: [
        "Abre Compañero desde Datos o Zara.",
        "Registra sueño o cucharas en segundos.",
        "Revisa brote y clima juntos.",
      ],
      tipsEn: ["Spoons are your budgeting metaphor, recorded your way."],
      tipsEs: [
        "Las cucharas son tu metáfora de presupuesto, registrada a tu manera.",
      ],
      keywordsEn: ["companion", "sleep", "spoons", "trackers"],
      keywordsEs: ["compañero", "sueño", "cucharas", "rastreadores"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["companion-spoons", "connections-import", "zara-bubble"],
    ),
    HelpEntry(
      id: "companion-spoons",
      category: HelpCategory.insights,
      zaraContext: "todayTasks",
      source: "CompanionPage spoons",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Spoons left",
      titleEs: "Cucharas restantes",
      bodyEn:
          "Log activities with their spoon cost and see spoons left or over budget. It is pacing arithmetic you control, not a judgement.",
      bodyEs:
          "Registra actividades con su costo en cucharas y ve las restantes o el exceso. Es aritmética de ritmo que tú controlas, no un juicio.",
      stepsEn: [
        "Add an activity and its spoon cost.",
        "Watch spoons left update.",
        "Plan rest before the budget is gone.",
      ],
      stepsEs: [
        "Añade una actividad y su costo en cucharas.",
        "Mira actualizarse las cucharas restantes.",
        "Planea descanso antes de agotar el presupuesto.",
      ],
      tipsEn: ["Over budget is data for tomorrow's plan, not a failure."],
      tipsEs: ["Pasarse es dato para el plan de mañana, no un fracaso."],
      keywordsEn: ["spoons", "energy", "budget", "pacing"],
      keywordsEs: ["cucharas", "energía", "presupuesto", "ritmo"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["today-tasks", "today-pacing-lesson"],
    ),
    HelpEntry(
      id: "connections-import",
      category: HelpCategory.insights,
      zaraContext: "connections",
      source: "CompanionPage connections / Health Connect import",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Connections: import honestly labelled",
      titleEs: "Conexiones: importar con etiquetas honestas",
      bodyEn:
          "Each source shows what it can import, last sync, and errors. Today that is file import of health/wearable exports; the app never asks for a device password and never fakes a live sync.",
      bodyEs:
          "Cada fuente muestra qué puede importar, última sincronización y errores. Hoy es importación de archivos de exportaciones de salud/dispositivos; la app nunca pide tu contraseña ni finge sincronización en vivo.",
      stepsEn: [
        "Open Connections from Care > Connections, or Profile (person icon) > Connections. Same page/state; Eight Sleep import asks for no password.",
        "Pick the source and import its export file.",
        "Review imported sleep or health entries before trusting them.",
      ],
      stepsEs: [
        "Abre Conexiones en Compañero.",
        "Elige la fuente e importa su archivo de exportación.",
        "Revisa las entradas importadas antes de confiar en ellas.",
      ],
      tipsEn: ["If a source cannot sync directly, the page says so in words."],
      tipsEs: [
        "Si una fuente no puede sincronizar directo, la página lo dice en palabras.",
      ],
      keywordsEn: ["connections", "import", "sync", "wearable"],
      keywordsEs: ["conexiones", "importar", "sincronizar", "dispositivo"],
      platformNotesEn: [
        "Android: Health Connect data arrives by export-file import in this build; native Health Connect sync is not claimed.",
        "iOS: HealthKit direct sync is not connected in this build; use a file export the importer understands, labelled as file import.",
      ],
      platformNotesEs: [
        "Android: los datos de Health Connect llegan por importación de archivo en esta versión; no se afirma sincronización nativa.",
        "iOS: la sincronización directa con HealthKit no está conectada en esta versión; usa una exportación de archivo que el importador entienda, etiquetada como importación de archivo.",
      ],
      relatedIds: [
        "health-connect-android",
        "healthkit-ios",
        "privacy-on-device",
      ],
    ),
    HelpEntry(
      id: "care-overview",
      category: HelpCategory.care,
      zaraContext: "careReport",
      source: "CarePage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Care: reports, team, appointments, backup",
      titleEs: "Cuidado: informes, equipo, citas, copia",
      bodyEn:
          "Care turns your log into doctor-ready evidence and holds the practical things: report builder, visit prep, care team, appointments, documents, celiac resources, and encrypted backup.",
      bodyEs:
          "Cuidado convierte tu registro en evidencia lista para tu médico y guarda lo práctico: creador de informes, preparación de visita, equipo de cuidado, citas, documentos, recursos de celiaquía y copia cifrada.",
      stepsEn: [
        "Open the Care tab.",
        "Build a report or open Visit prep.",
        "Keep team, appointments, and backup current here.",
      ],
      stepsEs: [
        "Abre la pestaña Cuidado.",
        "Crea un informe o abre Preparar visita.",
        "Mantén equipo, citas y copia al día aquí.",
      ],
      tipsEn: ["Everything in Care is built from entries you already logged."],
      tipsEs: [
        "Todo en Cuidado se construye desde entradas que ya registraste.",
      ],
      keywordsEn: ["care", "reports", "team", "backup"],
      keywordsEs: ["cuidado", "informes", "equipo", "copia"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: [
        "care-doctor-report",
        "care-visit-prep",
        "care-backup-export",
      ],
    ),
    HelpEntry(
      id: "care-doctor-report",
      category: HelpCategory.care,
      zaraContext: "careReport",
      source: "CarePage report builder / doctor_report",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Doctor report builder",
      titleEs: "Creador de informe para tu médico",
      bodyEn:
          "Choose format, date window, language, and condition packs, then Build. The report summarizes symptoms, meals, medications, vitals, pain, Bristol, episodes, and patterns with confidence labels.",
      bodyEs:
          "Elige formato, periodo, idioma y paquetes de condiciones, y luego Crear. El informe resume síntomas, comidas, medicamentos, constantes, dolor, Bristol, episodios y patrones con etiquetas de confianza.",
      stepsEn: [
        "Pick window: all, 30 days, or 14 days.",
        "Pick report language: English, Spanish, or both.",
        "Tap Build, review, then copy, print, or share.",
      ],
      stepsEs: [
        "Elige periodo: todo, 30 días o 14 días.",
        "Elige idioma del informe: inglés, español o ambos.",
        "Toca Crear, revisa y luego copia, imprime o comparte.",
      ],
      tipsEn: [
        "Your profile name appears as the patient name; check it in Profile.",
      ],
      tipsEs: [
        "Tu nombre de perfil aparece como nombre de paciente; revísalo en Perfil.",
      ],
      keywordsEn: ["doctor report", "build", "window", "language"],
      keywordsEs: ["informe médico", "crear", "periodo", "idioma"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: [
        "care-doctor-pdf",
        "care-report-options",
        "profile-overview",
      ],
    ),
    HelpEntry(
      id: "care-doctor-pdf",
      category: HelpCategory.care,
      zaraContext: "careReport",
      source: "DoctorReportPdfPage",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Printable PDF report",
      titleEs: "Informe PDF imprimible",
      bodyEn:
          "A paginated PDF of the doctor report for printing or attaching to a portal message, generated on the phone from your log.",
      bodyEs:
          "Un PDF paginado del informe médico para imprimir o adjuntar a un mensaje del portal, generado en el teléfono desde tu registro.",
      stepsEn: [
        "Build the report in Care.",
        "Tap the printable PDF button.",
        "Print or share the PDF where you choose.",
      ],
      stepsEs: [
        "Crea el informe en Cuidado.",
        "Toca el botón de PDF imprimible.",
        "Imprime o comparte el PDF donde elijas.",
      ],
      tipsEn: [
        "Check page count and dates before sending; portals love wrong attachments.",
      ],
      tipsEs: [
        "Revisa páginas y fechas antes de enviar; los portales aman adjuntos equivocados.",
      ],
      keywordsEn: ["pdf", "printable", "print"],
      keywordsEs: ["pdf", "imprimible", "imprimir"],
      platformNotesEn: [
        "Same PDF on Android and iOS; only the print/share sheet destinations differ.",
      ],
      platformNotesEs: [
        "Mismo PDF en Android e iOS; solo difieren los destinos de imprimir/compartir.",
      ],
      relatedIds: ["care-doctor-report", "share-export-platform"],
    ),
    HelpEntry(
      id: "care-report-options",
      category: HelpCategory.care,
      zaraContext: "careReport",
      source: "CarePage report window/language/packs",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Report options: window, language, packs",
      titleEs: "Opciones de informe: periodo, idioma, paquetes",
      bodyEn:
          "Window limits dates, language sets report wording (both prints bilingual), and pack selection scopes condition sections. No packs selected is explained, not silently empty.",
      bodyEs:
          "El periodo limita fechas, el idioma fija la redacción (ambos imprime bilingüe) y la selección de paquetes delimita secciones. Sin paquetes seleccionados se explica, no queda vacío en silencio.",
      stepsEn: [
        "Set window before building.",
        "Choose English, Spanish, or both.",
        "Toggle packs to scope the report.",
      ],
      stepsEs: [
        "Fija el periodo antes de crear.",
        "Elige inglés, español o ambos.",
        "Activa paquetes para delimitar el informe.",
      ],
      tipsEn: [
        "Bilingual reports help when patient and clinician prefer different languages.",
      ],
      tipsEs: [
        "Los informes bilingües ayudan cuando paciente y médico prefieren idiomas distintos.",
      ],
      keywordsEn: ["report options", "window", "bilingual", "packs"],
      keywordsEs: ["opciones de informe", "periodo", "bilingüe", "paquetes"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["care-doctor-report", "start-language"],
    ),
    HelpEntry(
      id: "care-visit-prep",
      category: HelpCategory.care,
      zaraContext: "careReport",
      source: "VisitPrepPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Visit prep",
      titleEs: "Preparar visita",
      bodyEn:
          "What changed, new symptoms, top symptoms, and your questions list for the next appointment, shareable as one summary. Questions are yours; add them as they occur to you.",
      bodyEs:
          "Qué cambió, síntomas nuevos, síntomas principales y tu lista de preguntas para la próxima cita, compartible como un resumen. Las preguntas son tuyas; añádelas según se te ocurran.",
      stepsEn: [
        "Open Visit prep from Care.",
        "Read what changed since the window start.",
        "Add questions, then share the summary.",
      ],
      stepsEs: [
        "Abre Preparar visita desde Cuidado.",
        "Lee qué cambió desde el inicio del periodo.",
        "Añade preguntas y comparte el resumen.",
      ],
      tipsEn: [
        "Add questions on the day you think of them, not in the waiting room.",
      ],
      tipsEs: [
        "Añade preguntas el día que se te ocurran, no en la sala de espera.",
      ],
      keywordsEn: ["visit prep", "questions", "what changed"],
      keywordsEs: ["preparar visita", "preguntas", "qué cambió"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["care-appointments", "zara-sheet"],
    ),
    HelpEntry(
      id: "care-exports",
      category: HelpCategory.care,
      zaraContext: "careReport",
      source: "CarePage exports (FHIR/CSV/quality)",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Exports: CSV, FHIR, data quality",
      titleEs: "Exportaciones: CSV, FHIR, calidad de datos",
      bodyEn:
          "CSV for spreadsheets, FHIR R4 for health-record systems, and a data-quality segment showing gaps. Basic report and CSV are core and never locked.",
      bodyEs:
          "CSV para hojas de cálculo, FHIR R4 para sistemas de historia clínica y un segmento de calidad que muestra huecos. El informe básico y CSV son básicos y nunca se bloquean.",
      stepsEn: [
        "Choose Report or Quality segment in Care.",
        "Pick CSV or FHIR format.",
        "Build, then copy or share the file.",
      ],
      stepsEs: [
        "Elige segmento Informe o Calidad en Cuidado.",
        "Elige formato CSV o FHIR.",
        "Crea y luego copia o comparte el archivo.",
      ],
      tipsEn: [
        "Exports contain your health record; share them like medical paperwork.",
      ],
      tipsEs: [
        "Las exportaciones contienen tu historial de salud; compártelas como documentos médicos.",
      ],
      keywordsEn: ["export", "csv", "fhir", "data quality"],
      keywordsEs: ["exportar", "csv", "fhir", "calidad de datos"],
      platformNotesEn: [
        "Same files on Android and iOS; only the share sheet and file destinations differ.",
      ],
      platformNotesEs: [
        "Mismos archivos en Android e iOS; solo difieren la hoja de compartir y destinos de archivo.",
      ],
      relatedIds: [
        "care-doctor-report",
        "share-export-platform",
        "privacy-on-device",
      ],
    ),
    HelpEntry(
      id: "care-team",
      category: HelpCategory.care,
      zaraContext: "careReport",
      source: "CarePage care team section",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Care team",
      titleEs: "Equipo de cuidado",
      bodyEn:
          "Names, roles, and contact details for your clinicians and pharmacy, entered by you or imported from a MyChart document you provide. Reports can name them correctly.",
      bodyEs:
          "Nombres, roles y contactos de tus médicos y farmacia, introducidos por ti o importados de un documento MyChart que proporciones. Los informes pueden nombrarlos correctamente.",
      stepsEn: [
        "Tap Add provider in Care.",
        "Enter name, role, and contact.",
        "Edit or delete when your team changes.",
      ],
      stepsEs: [
        "Toca Añadir proveedor en Cuidado.",
        "Introduce nombre, rol y contacto.",
        "Edita o borra cuando cambie tu equipo.",
      ],
      tipsEn: ["Primary care and prescriber roles print clearly on reports."],
      tipsEs: [
        "Los roles de atención primaria y prescriptor se imprimen claros en informes.",
      ],
      keywordsEn: ["care team", "provider", "doctor", "pharmacy"],
      keywordsEs: ["equipo de cuidado", "proveedor", "médico", "farmacia"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["import-mychart", "care-appointments"],
    ),
    HelpEntry(
      id: "care-appointments",
      category: HelpCategory.care,
      zaraContext: "careReport",
      source: "CarePage appointments section",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Appointments",
      titleEs: "Citas",
      bodyEn:
          "Title, provider, location, notes, and date-time for visits you enter. The next one surfaces on Today; the app does not book or message clinics.",
      bodyEs:
          "Título, proveedor, lugar, notas y fecha-hora de visitas que introduces. La próxima aparece en Hoy; la app no reserva ni escribe a clínicas.",
      stepsEn: [
        "Tap Add appointment in Care.",
        "Enter title, provider, place, and when.",
        "Check Today for the next-appointment card.",
      ],
      stepsEs: [
        "Toca Añadir cita en Cuidado.",
        "Introduce título, proveedor, lugar y cuándo.",
        "Revisa Hoy para la tarjeta de próxima cita.",
      ],
      tipsEn: [
        "Put prep questions in Visit prep, not only in appointment notes.",
      ],
      tipsEs: [
        "Pon preguntas de preparación en Preparar visita, no solo en notas de la cita.",
      ],
      keywordsEn: ["appointments", "visit", "schedule"],
      keywordsEs: ["citas", "visita", "horario"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["today-next-appointment", "care-visit-prep"],
    ),
    HelpEntry(
      id: "care-backup-export",
      category: HelpCategory.care,
      zaraContext: "careReport",
      source: "BackupSection export",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Export an encrypted backup",
      titleEs: "Exportar una copia cifrada",
      bodyEn:
          "A password-protected backup file of your record, made on the phone. The password is yours alone and cannot be recovered by the app, so store it like a house key.",
      bodyEs:
          "Un archivo de copia protegido con contraseña de tu registro, hecho en el teléfono. La contraseña es solo tuya y la app no puede recuperarla; guárdala como una llave de casa.",
      stepsEn: [
        "Open Backup in Care or Profile.",
        "Tap Export backup and set a password twice.",
        "Save the file somewhere you control.",
      ],
      stepsEs: [
        "Abre Copia en Cuidado o Perfil.",
        "Toca Exportar copia y pon una contraseña dos veces.",
        "Guarda el archivo donde tú controles.",
      ],
      tipsEn: [
        "The last-backup line warns when your copy is old; heed it before changing phones.",
      ],
      tipsEs: [
        "La línea de última copia avisa cuando es antigua; hazle caso antes de cambiar de teléfono.",
      ],
      keywordsEn: ["backup", "export", "password", "encrypted"],
      keywordsEs: ["copia", "exportar", "contraseña", "cifrada"],
      platformNotesEn: [
        "Android: save/share targets may include Files, Drive, or email apps you installed.",
        "iOS: save/share targets may include Files, iCloud Drive, AirDrop, or Mail. The backup file and password rules are identical.",
      ],
      platformNotesEs: [
        "Android: los destinos pueden incluir Archivos, Drive o apps de correo instaladas.",
        "iOS: los destinos pueden incluir Archivos, iCloud Drive, AirDrop o Mail. El archivo y las reglas de contraseña son idénticos.",
      ],
      relatedIds: ["care-backup-restore", "backup-platform"],
    ),
    HelpEntry(
      id: "care-backup-restore",
      category: HelpCategory.care,
      zaraContext: "careReport",
      source: "BackupSection import",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Restore a backup",
      titleEs: "Restaurar una copia",
      bodyEn:
          "Import replaces everything on the phone with the backup's contents after you confirm and enter its password. It is a restore, not a merge.",
      bodyEs:
          "Importar reemplaza todo en el teléfono con el contenido de la copia tras confirmar e introducir su contraseña. Es una restauración, no una fusión.",
      stepsEn: [
        "Tap Import backup in Care.",
        "Choose the backup file and enter its password.",
        "Read Replace everything, then confirm only if sure.",
      ],
      stepsEs: [
        "Toca Importar copia en Cuidado.",
        "Elige el archivo e introduce su contraseña.",
        "Lee Reemplazar todo y confirma solo si estás seguro.",
      ],
      tipsEn: [
        "Export a fresh backup of the current phone before restoring over it.",
      ],
      tipsEs: [
        "Exporta una copia nueva del teléfono actual antes de restaurar encima.",
      ],
      keywordsEn: ["restore", "import backup", "replace"],
      keywordsEs: ["restaurar", "importar copia", "reemplazar"],
      platformNotesEn: [
        "Android: pick the file from Files/Drive/downloads. iOS: pick it from Files/iCloud Drive. Same replace-everything confirmation and password check.",
      ],
      platformNotesEs: [
        "Android: elige el archivo desde Archivos/Drive/descargas. iOS: desde Archivos/iCloud Drive. Misma confirmación de reemplazo y revisión de contraseña.",
      ],
      relatedIds: ["care-backup-export", "backup-platform"],
    ),
    HelpEntry(
      id: "care-celiac-resources",
      category: HelpCategory.care,
      zaraContext: "pantryScan",
      source: "CeliacResourcesPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Celiac resources",
      titleEs: "Recursos de celiaquía",
      bodyEn:
          "Organizations, apps, pantry staples, and kitchen tools for gluten-free living, collected in Care. External links open outside the app; check them like any website.",
      bodyEs:
          "Organizaciones, apps, básicos de despensa y utensilios de cocina para vivir sin gluten, reunidos en Cuidado. Los enlaces externos abren fuera de la app; revísalos como cualquier sitio web.",
      stepsEn: [
        "Open Celiac resources from Care.",
        "Browse organizations, staples, and tools.",
        "Tap a link only if you want to leave the app.",
      ],
      stepsEs: [
        "Abre Recursos de celiaquía desde Cuidado.",
        "Explora organizaciones, básicos y utensilios.",
        "Toca un enlace solo si quieres salir de la app.",
      ],
      tipsEn: ["Resources inform; your clinician and dietitian advise."],
      tipsEs: ["Los recursos informan; tu médico y dietista aconsejan."],
      keywordsEn: ["celiac resources", "gluten-free", "links"],
      keywordsEs: ["recursos celiaquía", "sin gluten", "enlaces"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-safe-list", "start-condition-packs"],
    ),
    HelpEntry(
      id: "care-documents",
      category: HelpCategory.care,
      zaraContext: "careReport",
      source: "DocumentDetailPage / saved documents",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Saved documents",
      titleEs: "Documentos guardados",
      bodyEn:
          "Imported reports and EKG documents you reviewed and saved, with title, date, extracted text, and delete. Originals stay encrypted on the phone.",
      bodyEs:
          "Informes y documentos de ECG importados que revisaste y guardaste, con título, fecha, texto extraído y borrar. Los originales quedan cifrados en el teléfono.",
      stepsEn: [
        "Open saved documents from Care or Import.",
        "Tap a document to read its extracted text.",
        "Delete documents you no longer need.",
      ],
      stepsEs: [
        "Abre documentos guardados desde Cuidado o Importar.",
        "Toca un documento para leer su texto extraído.",
        "Borra documentos que ya no necesites.",
      ],
      tipsEn: [
        "Extracted text is a reading aid; the original document is the record.",
      ],
      tipsEs: [
        "El texto extraído es ayuda de lectura; el documento original es el registro.",
      ],
      keywordsEn: ["documents", "saved", "ekg", "reports"],
      keywordsEs: ["documentos", "guardados", "ecg", "informes"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["import-document-review", "privacy-on-device"],
    ),
    HelpEntry(
      id: "care-plus-page",
      category: HelpCategory.care,
      zaraContext: "general",
      source: "PlusPage",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Plus page: what is extra, what stays core",
      titleEs: "Página Plus: qué es extra, qué sigue básico",
      bodyEn:
          "Plus describes optional extras. Core logging, edit, delete, history, basic report, CSV, and barcode safety stay core; value comes before any optional upgrade decision, after your first logs.",
      bodyEs:
          "Plus describe extras opcionales. Registro básico, editar, borrar, historial, informe básico, CSV y seguridad de códigos siguen básicos; el valor llega antes de cualquier decisión de mejora opcional, tras tus primeros registros.",
      stepsEn: [
        "Open Plus only when you want the details.",
        "Read what stays core first.",
        "Restore purchases there if the store offers it.",
      ],
      stepsEs: [
        "Abre Plus solo cuando quieras los detalles.",
        "Lee primero qué sigue básico.",
        "Restaura compras allí si la tienda lo ofrece.",
      ],
      tipsEn: ["Nothing in onboarding or first logging routes you here."],
      tipsEs: ["Nada en la bienvenida ni en el primer registro te lleva aquí."],
      keywordsEn: ["plus", "extra", "core", "restore"],
      keywordsEs: ["plus", "extra", "básico", "restaurar"],
      platformNotesEn: [
        "Android purchases, if offered, run through Google Play; iOS through the App Store. Core features and help are identical either way.",
      ],
      platformNotesEs: [
        "Las compras Android, si se ofrecen, van por Google Play; iOS por App Store. Las funciones básicas y la ayuda son idénticas en ambos.",
      ],
      relatedIds: ["start-log-first", "log-edit-delete"],
    ),
    HelpEntry(
      id: "profile-overview",
      category: HelpCategory.more,
      zaraContext: "general",
      source: "ProfilePage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Profile: settings, not an account",
      titleEs: "Perfil: ajustes, no una cuenta",
      bodyEn:
          "Name for reports, language, look, condition packs, allergy and histamine watchlists, custom entries, privacy, backup shortcut, demo data, and help. No sign-in, no password.",
      bodyEs:
          "Nombre para informes, idioma, aspecto, paquetes de condiciones, listas de alérgenos e histamina, entradas personalizadas, privacidad, acceso a copia, datos de demostración y ayuda. Sin inicio de sesión ni contraseña.",
      stepsEn: [
        "Tap the person button at the top.",
        "Change settings; each applies at once.",
        "Your changes save on this phone.",
      ],
      stepsEs: [
        "Toca el botón de persona arriba.",
        "Cambia ajustes; cada uno se aplica al instante.",
        "Tus cambios se guardan en este teléfono.",
      ],
      tipsEn: [
        "The name you enter is shown as patient name on shared reports.",
      ],
      tipsEs: [
        "El nombre que introduces se muestra como paciente en informes compartidos.",
      ],
      keywordsEn: ["profile", "settings", "name"],
      keywordsEs: ["perfil", "ajustes", "nombre"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["start-profile-button", "privacy-ledger"],
    ),
    HelpEntry(
      id: "profile-language",
      category: HelpCategory.more,
      zaraContext: "general",
      source: "ProfilePage language section",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Change language in Profile",
      titleEs: "Cambiar idioma en Perfil",
      bodyEn:
          "Switch English/Español any time. Interface, help, dictation locale, and new report wording follow; your own saved words never change.",
      bodyEs:
          "Cambia inglés/español cuando quieras. Interfaz, ayuda, idioma de dictado y redacción nueva de informes siguen; tus palabras guardadas nunca cambian.",
      stepsEn: [
        "Open Profile, language section.",
        "Tap English or Español.",
        "Check Today and Help switched too.",
      ],
      stepsEs: [
        "Abre Perfil, sección de idioma.",
        "Toca English o Español.",
        "Comprueba que Hoy y Ayuda también cambiaron.",
      ],
      tipsEn: [
        "Stored values stay canonical so patterns survive a language switch.",
      ],
      tipsEs: [
        "Los valores guardados quedan canónicos para que los patrones sobrevivan al cambio de idioma.",
      ],
      keywordsEn: ["language", "english", "spanish"],
      keywordsEs: ["idioma", "inglés", "español"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["start-language", "voice-dictation"],
    ),
    HelpEntry(
      id: "profile-theme",
      category: HelpCategory.more,
      zaraContext: "general",
      source: "ProfilePage theme section / ThemePicker",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Change look in Profile",
      titleEs: "Cambiar aspecto en Perfil",
      bodyEn:
          "The same three looks from onboarding, with in-use and tap-to-use labels in words, not color alone. Cute Zara light/dark: Appearance System follows Android/iOS, or pin Light/Dark.",
      bodyEs:
          "Los mismos tres aspectos de la bienvenida, con etiquetas en uso y tocar para usar en palabras, no solo color. Oscuro sigue al teléfono en cada aspecto.",
      stepsEn: [
        "Open Profile, app theme section.",
        "Tap a look to apply it instantly.",
        "Keep the most readable, not the prettiest.",
      ],
      stepsEs: [
        "Abre Perfil, sección de tema.",
        "Toca un aspecto para aplicarlo al instante.",
        "Quédate con el más legible, no el más bonito.",
      ],
      tipsEn: [
        "Theme changes never move buttons; layout and order stay identical.",
      ],
      tipsEs: [
        "Cambiar tema nunca mueve botones; diseño y orden quedan idénticos.",
      ],
      keywordsEn: ["theme", "look", "dark", "readable"],
      keywordsEs: ["tema", "aspecto", "oscuro", "legible"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["start-theme", "accessibility-display"],
    ),
    HelpEntry(
      id: "profile-packs",
      category: HelpCategory.more,
      zaraContext: "general",
      source: "ProfilePage condition packs section",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Condition packs in Profile",
      titleEs: "Paquetes de condiciones en Perfil",
      bodyEn:
          "Turn packs on or off as your tracking needs change. Active and extra packs are labelled in words; turning a pack off hides its lists, never deletes your entries.",
      bodyEs:
          "Activa o desactiva paquetes según cambie lo que sigues. Paquetes activos y extra se etiquetan en palabras; desactivar oculta sus listas, nunca borra tus entradas.",
      stepsEn: [
        "Open Profile, condition packs.",
        "Toggle packs on or off.",
        "Check Log symptom lists updated.",
      ],
      stepsEs: [
        "Abre Perfil, paquetes de condiciones.",
        "Activa o desactiva paquetes.",
        "Comprueba que las listas de síntomas se actualizaron.",
      ],
      tipsEn: ["Your custom symptoms survive any pack change."],
      tipsEs: [
        "Tus síntomas personalizados sobreviven a cualquier cambio de paquete.",
      ],
      keywordsEn: ["packs", "conditions", "toggle"],
      keywordsEs: ["paquetes", "condiciones", "activar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["start-condition-packs", "log-symptom-groups"],
    ),
    HelpEntry(
      id: "profile-watchlists",
      category: HelpCategory.more,
      zaraContext: "pantryScan",
      source: "ProfilePage watchlists / WatchlistSection",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Allergen and histamine watchlists",
      titleEs: "Listas de alérgenos e histamina",
      bodyEn:
          "What scan verdicts check against: allergens to watch, histamine watchlist, and your custom entries. Add your own allergen wording; it joins future scans.",
      bodyEs:
          "Contra qué revisan los veredictos de escaneo: alérgenos a vigilar, lista de histamina y tus entradas personalizadas. Añade tu propio alérgeno; se une a escaneos futuros.",
      stepsEn: [
        "Open Profile watchlists.",
        "Add an allergen in your words.",
        "Re-scan a known product to see it applied.",
      ],
      stepsEs: [
        "Abre las listas en Perfil.",
        "Añade un alérgeno con tus palabras.",
        "Vuelve a escanear un producto conocido para verlo aplicado.",
      ],
      tipsEn: [
        "Watchlists are your safety rules recorded; keep them current with your clinician's guidance.",
      ],
      tipsEs: [
        "Las listas son tus reglas de seguridad registradas; mantenlas al día con la guía de tu médico.",
      ],
      keywordsEn: ["watchlist", "allergen", "histamine", "custom"],
      keywordsEs: [
        "lista de vigilancia",
        "alérgeno",
        "histamina",
        "personalizado",
      ],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-verdict-labels", "pantry-safe-list"],
    ),
    HelpEntry(
      id: "profile-demo-mode",
      category: HelpCategory.more,
      zaraContext: "general",
      source: "ProfilePage demo mode section",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Demo mode and demo data",
      titleEs: "Modo demostración y datos de demostración",
      bodyEn:
          "Demo data lets you explore with sample entries, clearly banner-labelled, separate from your real record. Clear or reset demo data without touching your own log.",
      bodyEs:
          "Los datos de demostración permiten explorar con entradas de ejemplo, claramente etiquetadas con banda, separadas de tu registro real. Borra o reinicia la demostración sin tocar tu registro.",
      stepsEn: [
        "Open Profile demo section.",
        "Turn demo mode on and note the banner.",
        "Clear demo data when finished exploring.",
      ],
      stepsEs: [
        "Abre la sección de demostración en Perfil.",
        "Enciende el modo demostración y nota la banda.",
        "Borra los datos de demostración al terminar de explorar.",
      ],
      tipsEn: [
        "If the demo banner shows, you are not looking at your real record.",
      ],
      tipsEs: [
        "Si se ve la banda de demostración, no estás viendo tu registro real.",
      ],
      keywordsEn: ["demo", "sample", "explore", "reset"],
      keywordsEs: ["demostración", "ejemplo", "explorar", "reiniciar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["start-skip-onboarding", "privacy-on-device"],
    ),
    HelpEntry(
      id: "medication-hub",
      category: HelpCategory.more,
      zaraContext: "medication",
      source: "MedicationHubPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Medication hub",
      titleEs: "Centro de medicación",
      bodyEn:
          "Schedules, doses due, a taken ring, week strip, and 30-day consistency from doses you logged. It organizes your own schedule; it never sets one for you.",
      bodyEs:
          "Horarios, dosis pendientes, anillo de tomadas, franja semanal y constancia de 30 días desde dosis que registraste. Organiza tu propio horario; nunca fija uno por ti.",
      stepsEn: [
        "Open Medication from Log or Today.",
        "Read doses due and the taken ring.",
        "Tap Add medication for the wizard.",
      ],
      stepsEs: [
        "Abre Medicación desde Registrar o Hoy.",
        "Lee dosis pendientes y el anillo de tomadas.",
        "Toca Añadir medicamento para el asistente.",
      ],
      tipsEn: [
        "Consistency describes logging and taking as recorded, nothing more.",
      ],
      tipsEs: [
        "La constancia describe registro y tomas tal como constan, nada más.",
      ],
      keywordsEn: ["medication hub", "schedules", "ring", "consistency"],
      keywordsEs: ["centro de medicación", "horarios", "anillo", "constancia"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["medication-wizard", "today-meds-due", "med-reminders"],
    ),
    HelpEntry(
      id: "medication-wizard",
      category: HelpCategory.more,
      zaraContext: "medication",
      source: "MedicationHubPage add wizard (4 steps)",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Add medication wizard",
      titleEs: "Asistente para añadir medicamento",
      bodyEn:
          "Four steps: name, form, dose and times, notes such as with food, plus reminder choice. You enter what your clinician already directed; the wizard suggests nothing.",
      bodyEs:
          "Cuatro pasos: nombre, forma, dosis y horas, notas como con comida, más elección de recordatorio. Introduces lo que tu médico ya indicó; el asistente no sugiere nada.",
      stepsEn: [
        "Tap Add medication.",
        "Complete name, form, dose, and times.",
        "Add notes, choose reminders, save.",
      ],
      stepsEs: [
        "Toca Añadir medicamento.",
        "Completa nombre, forma, dosis y horas.",
        "Añade notas, elige recordatorios y guarda.",
      ],
      tipsEn: [
        "Copy wording from the bottle label to avoid transcription drift.",
      ],
      tipsEs: [
        "Copia la redacción de la etiqueta del frasco para evitar errores.",
      ],
      keywordsEn: ["add medication", "wizard", "form", "times"],
      keywordsEs: ["añadir medicamento", "asistente", "forma", "horas"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["medication-hub", "import-pill-bottle", "med-reminders"],
    ),
    HelpEntry(
      id: "med-schedules",
      category: HelpCategory.more,
      zaraContext: "medication",
      source: "MedicationSchedulesSection / MedsLogPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Medication schedules list",
      titleEs: "Lista de horarios de medicación",
      bodyEn:
          "Each scheduled medication with dose wording, times of day, gluten status where known, and remove. A name and at least one time are required, with errors in words.",
      bodyEs:
          "Cada medicamento programado con redacción de dosis, horas del día, estado de gluten cuando se conoce y quitar. Nombre y al menos una hora son obligatorios, con errores en palabras.",
      stepsEn: [
        "Open schedules in Log or Medication.",
        "Add a scheduled medication with times.",
        "Remove a schedule that ended.",
      ],
      stepsEs: [
        "Abre horarios en Registrar o Medicación.",
        "Añade un medicamento programado con horas.",
        "Quita un horario que terminó.",
      ],
      tipsEn: ["As-needed medications can be logged without a schedule."],
      tipsEs: [
        "Los medicamentos según necesidad se pueden registrar sin horario.",
      ],
      keywordsEn: ["schedules", "times", "remove"],
      keywordsEs: ["horarios", "horas", "quitar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["medication-wizard", "log-medication"],
    ),
    HelpEntry(
      id: "med-reminders",
      category: HelpCategory.more,
      zaraContext: "medication",
      source: "MedicationHubPage reminders toggle",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Medication reminders and notification permission",
      titleEs: "Recordatorios y permiso de notificaciones",
      bodyEn:
          "Reminders are opt-in per medication. Notification permission is asked only when you save with reminders on, never at first launch or during onboarding.",
      bodyEs:
          "Los recordatorios son opcionales por medicamento. El permiso de notificaciones se pide solo al guardar con recordatorios encendidos, nunca al primer inicio ni en la bienvenida.",
      stepsEn: [
        "Turn reminders on in the medication wizard.",
        "Save; answer the system permission prompt.",
        "Turn reminders off any time in the schedule.",
      ],
      stepsEs: [
        "Enciende recordatorios en el asistente.",
        "Guarda; responde al permiso del sistema.",
        "Apaga recordatorios cuando quieras en el horario.",
      ],
      tipsEn: [
        "Denied permission keeps the schedule; only the nudge is missing.",
      ],
      tipsEs: ["Permiso denegado conserva el horario; solo falta el aviso."],
      keywordsEn: ["reminders", "notifications", "permission"],
      keywordsEs: ["recordatorios", "notificaciones", "permiso"],
      platformNotesEn: [
        "Android: POST_NOTIFICATIONS is requested at save through the app notification channel; manage later in Settings, Apps, Zebra Guardian, Notifications.",
        "iOS: in this build the reminder preference is saved and no fake notification is promised; check Settings, Zebra Guardian, Notifications if a prompt appears in a future build.",
      ],
      platformNotesEs: [
        "Android: POST_NOTIFICATIONS se pide al guardar por el canal de notificaciones; gestiónalo luego en Ajustes, Apps, Zebra Guardian, Notificaciones.",
        "iOS: en esta versión la preferencia se guarda y no se promete una notificación falsa; revisa Ajustes, Zebra Guardian, Notificaciones si aparece un aviso en una versión futura.",
      ],
      relatedIds: ["permissions-notifications", "medication-wizard"],
    ),
    HelpEntry(
      id: "import-universal",
      category: HelpCategory.more,
      zaraContext: "connections",
      source: "UniversalImportPage",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Import hub: bring documents in",
      titleEs: "Centro de importación: trae documentos",
      bodyEn:
          "One doorway for MyChart PDFs, pill bottles, pharmacy sheets, and documents/reports, each badged by source and reviewed by you before anything saves.",
      bodyEs:
          "Una puerta para PDF de MyChart, frascos, hojas de farmacia y documentos/informes, cada uno etiquetado por fuente y revisado por ti antes de guardar nada.",
      stepsEn: [
        "Open Import from Care or Log.",
        "Pick the source that matches your document.",
        "Review every proposed item, then confirm.",
      ],
      stepsEs: [
        "Abre Importar desde Cuidado o Registrar.",
        "Elige la fuente que coincida con tu documento.",
        "Revisa cada elemento propuesto y confirma.",
      ],
      tipsEn: [
        "Check-this chips mark uncertain reads; never confirm them blind.",
      ],
      tipsEs: [
        "Las marcas Revisar esto señalan lecturas inciertas; nunca las confirmes a ciegas.",
      ],
      keywordsEn: ["import", "documents", "source", "review"],
      keywordsEs: ["importar", "documentos", "fuente", "revisar"],
      platformNotesEn: [
        "Same sources, badges, and review order on Android and iOS; only camera, photo picker, and file picker surfaces differ.",
      ],
      platformNotesEs: [
        "Mismas fuentes, etiquetas y orden de revisión en Android e iOS; solo difieren cámara, selector de fotos y de archivos.",
      ],
      relatedIds: [
        "import-mychart",
        "import-pill-bottle",
        "import-document-review",
      ],
    ),
    HelpEntry(
      id: "import-mychart",
      category: HelpCategory.more,
      zaraContext: "connections",
      source: "UniversalImportPage MyChart / document_import",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Import from MyChart PDF",
      titleEs: "Importar desde PDF de MyChart",
      bodyEn:
          "Choose a MyChart PDF you exported; the app proposes medications and care-team members, marking already-saved ones, for your review. It never signs in to MyChart.",
      bodyEs:
          "Elige un PDF de MyChart que exportaste; la app propone medicamentos y equipo de cuidado, marcando los ya guardados, para tu revisión. Nunca inicia sesión en MyChart.",
      stepsEn: [
        "Export the PDF from MyChart yourself.",
        "Choose it in Import, MyChart source.",
        "Review medications and team, then import.",
      ],
      stepsEs: [
        "Exporta el PDF desde MyChart tú mismo.",
        "Elígelo en Importar, fuente MyChart.",
        "Revisa medicamentos y equipo, y luego importa.",
      ],
      tipsEn: ["Already-scheduled chips prevent duplicate schedules."],
      tipsEs: ["Las marcas Ya programado evitan horarios duplicados."],
      keywordsEn: ["mychart", "pdf", "medications", "care team"],
      keywordsEs: ["mychart", "pdf", "medicamentos", "equipo"],
      platformNotesEn: [
        "Android: pick the PDF from Files/Downloads. iOS: pick it from Files/iCloud Drive. Same parser and review.",
      ],
      platformNotesEs: [
        "Android: elige el PDF desde Archivos/Descargas. iOS: desde Archivos/iCloud Drive. Mismo analizador y revisión.",
      ],
      relatedIds: ["care-team", "med-schedules"],
    ),
    HelpEntry(
      id: "import-pill-bottle",
      category: HelpCategory.more,
      zaraContext: "medication",
      source: "UniversalImportPage bottle / pill_bottle",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Import from a pill bottle photo",
      titleEs: "Importar desde foto de frasco",
      bodyEn:
          "Photograph the bottle label; name, directions, and times are proposed for review, with check-this marks on uncertain lines. Keeping the label photo is optional.",
      bodyEs:
          "Fotografía la etiqueta del frasco; nombre, indicaciones y horas se proponen para revisar, con marcas de revisar en líneas inciertas. Guardar la foto de la etiqueta es opcional.",
      stepsEn: [
        "Choose Bottle source in Import.",
        "Take or pick a clear label photo.",
        "Correct every line, then save as schedule.",
      ],
      stepsEs: [
        "Elige fuente Frasco en Importar.",
        "Haz o elige una foto clara de la etiqueta.",
        "Corrige cada línea y guarda como horario.",
      ],
      tipsEn: ["The bottle in your hand outranks the photo reading."],
      tipsEs: ["El frasco en tu mano manda sobre la lectura de la foto."],
      keywordsEn: ["pill bottle", "label photo", "directions"],
      keywordsEs: ["frasco", "foto de etiqueta", "indicaciones"],
      platformNotesEn: [
        "Same label review on Android and iOS; only camera/photo picker surfaces differ.",
      ],
      platformNotesEs: [
        "Misma revisión de etiqueta en Android e iOS; solo difieren cámara/selector de fotos.",
      ],
      relatedIds: ["medication-wizard", "import-dose-by-bottle"],
    ),
    HelpEntry(
      id: "import-dose-by-bottle",
      category: HelpCategory.more,
      zaraContext: "medication",
      source: "DoseByBottlePage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Dose by bottle: log taken now",
      titleEs: "Dosis por frasco: registrar tomada ahora",
      bodyEn:
          "Photograph a bottle you just took from; if it matches a schedule, Log taken now records it. No match routes you to review it as an import instead of guessing.",
      bodyEs:
          "Fotografía un frasco del que acabas de tomar; si coincide con un horario, Registrar tomada ahora lo anota. Sin coincidencia te lleva a revisarlo como importación en vez de adivinar.",
      stepsEn: [
        "Open Dose by bottle.",
        "Photograph the label.",
        "Confirm the match, then Log taken now.",
      ],
      stepsEs: [
        "Abre Dosis por frasco.",
        "Fotografía la etiqueta.",
        "Confirma la coincidencia y luego Registrar tomada ahora.",
      ],
      tipsEn: ["No-match is a safety feature, not a failure."],
      tipsEs: ["Sin coincidencia es una función de seguridad, no un fallo."],
      keywordsEn: ["dose by bottle", "taken now", "match"],
      keywordsEs: ["dosis por frasco", "tomada ahora", "coincidencia"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["import-pill-bottle", "log-medication"],
    ),
    HelpEntry(
      id: "import-pharmacy",
      category: HelpCategory.more,
      zaraContext: "medication",
      source: "ImportMedicationsPhotoPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Import pharmacy sheet photo",
      titleEs: "Importar foto de hoja de farmacia",
      bodyEn:
          "Photograph a pharmacy medication sheet; proposed medications show dose directions and times, or honestly say no directions were in the photo.",
      bodyEs:
          "Fotografía una hoja de medicamentos de farmacia; los medicamentos propuestos muestran indicaciones y horas, o dicen honestamente que no había indicaciones en la foto.",
      stepsEn: [
        "Choose Pharmacy source in Import.",
        "Photograph the whole sheet flat and lit.",
        "Review each medication before importing.",
      ],
      stepsEs: [
        "Elige fuente Farmacia en Importar.",
        "Fotografía toda la hoja plana e iluminada.",
        "Revisa cada medicamento antes de importar.",
      ],
      tipsEn: ["As-needed chips keep unscheduled medications unscheduled."],
      tipsEs: [
        "Las marcas Según necesidad mantienen sin horario lo que no tiene horario.",
      ],
      keywordsEn: ["pharmacy", "sheet", "photo", "medications"],
      keywordsEs: ["farmacia", "hoja", "foto", "medicamentos"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["med-schedules", "import-universal"],
    ),
    HelpEntry(
      id: "import-document-review",
      category: HelpCategory.more,
      zaraContext: "connections",
      source: "DocumentReviewPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Review an imported document",
      titleEs: "Revisar un documento importado",
      bodyEn:
          "Title, date, kind (EKG or report), extracted values such as heart rate and intervals where present, and full extracted text, all editable before saving.",
      bodyEs:
          "Título, fecha, tipo (ECG o informe), valores extraídos como frecuencia e intervalos cuando están, y texto completo extraído, todo editable antes de guardar.",
      stepsEn: [
        "Import a document or report photo/PDF.",
        "Correct title, date, and extracted values.",
        "Save; find it later in Saved documents.",
      ],
      stepsEs: [
        "Importa un documento o foto/PDF de informe.",
        "Corrige título, fecha y valores extraídos.",
        "Guarda; encuéntralo luego en Documentos guardados.",
      ],
      tipsEn: ["No-text-found is stated plainly; the original still saves."],
      tipsEs: [
        "Sin texto encontrado se dice claramente; el original igual se guarda.",
      ],
      keywordsEn: ["document review", "ekg", "extracted text"],
      keywordsEs: ["revisión de documento", "ecg", "texto extraído"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["care-documents", "import-universal"],
    ),
    HelpEntry(
      id: "import-recipe-photo",
      category: HelpCategory.more,
      zaraContext: "pantryScan",
      source: "ImportRecipePhotoPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Import a recipe photo",
      titleEs: "Importar una foto de receta",
      bodyEn:
          "Photograph a cookbook page; title, ingredients, and steps are proposed in a review form you correct before saving to Recipes.",
      bodyEs:
          "Fotografía una página de libro de cocina; título, ingredientes y pasos se proponen en un formulario de revisión que corriges antes de guardar en Recetas.",
      stepsEn: [
        "Open Recipes, photo import.",
        "Photograph one page, flat and lit.",
        "Review and save the recipe.",
      ],
      stepsEs: [
        "Abre Recetas, importar foto.",
        "Fotografía una página, plana e iluminada.",
        "Revisa y guarda la receta.",
      ],
      tipsEn: ["One recipe per photo reads cleanest."],
      tipsEs: ["Una receta por foto se lee más limpia."],
      keywordsEn: ["recipe photo", "cookbook", "import"],
      keywordsEs: ["foto de receta", "libro de cocina", "importar"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-recipe-form", "pantry-recipes"],
    ),
    HelpEntry(
      id: "import-photo-capture",
      category: HelpCategory.more,
      zaraContext: "general",
      source: "PhotoCapture / image_picker",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Taking and choosing photos",
      titleEs: "Hacer y elegir fotos",
      bodyEn:
          "Take photo, Choose from gallery, Choose PDF, and Add another photo appear where imports accept them. The app reads photos on the phone for review; you confirm every result.",
      bodyEs:
          "Hacer foto, Elegir de galería, Elegir PDF y Añadir otra foto aparecen donde las importaciones los aceptan. La app lee fotos en el teléfono para revisar; tú confirmas cada resultado.",
      stepsEn: [
        "Tap Take photo or Choose from gallery.",
        "Frame flat, lit, and close.",
        "Review the reading before saving anything.",
      ],
      stepsEs: [
        "Toca Hacer foto o Elegir de galería.",
        "Encuadra plano, iluminado y cerca.",
        "Revisa la lectura antes de guardar nada.",
      ],
      tipsEn: ["Blurry in, uncertain out: check-this marks tell you where."],
      tipsEs: [
        "Borrosa al entrar, incierta al salir: las marcas Revisar esto te dicen dónde.",
      ],
      keywordsEn: ["photo", "camera", "gallery", "pdf"],
      keywordsEs: ["foto", "cámara", "galería", "pdf"],
      platformNotesEn: [
        "Android: camera intent and system photo picker need no storage permission. iOS: camera/photo prompts appear only for the surface you open. Same buttons, order, and review flow.",
      ],
      platformNotesEs: [
        "Android: la cámara y el selector del sistema no necesitan permiso de almacenamiento. iOS: los permisos aparecen solo para la superficie que abres. Mismos botones, orden y flujo de revisión.",
      ],
      relatedIds: ["permissions-camera", "troubleshooting-import"],
    ),
    HelpEntry(
      id: "home-widgets-android",
      category: HelpCategory.more,
      zaraContext: "todayTasks",
      source: "ZebraHomeWidget suite (Android providers)",
      platform: HelpPlatform.android,
      parity: HelpParity.platformOnly,
      titleEn: "Home-screen widgets",
      titleEs: "Widgets de pantalla de inicio",
      bodyEn:
          "Scan, Log, Symptom, Pantry, and Today tiles plus streak and next-med summaries, tapping straight into the matching page. Widget data is a snapshot from your log on the phone.",
      bodyEs:
          "Accesos de Escanear, Registrar, Síntoma, Despensa y Hoy, más racha y próximo medicamento, que abren directo la página correspondiente. Los datos del widget son una foto de tu registro en el teléfono.",
      stepsEn: [
        "Long-press the home screen and add a Zebra Guardian widget.",
        "Pick the tile size that fits.",
        "Tap a tile to land on that page in the app.",
      ],
      stepsEs: [
        "Mantén pulsada la pantalla de inicio y añade un widget de Zebra Guardian.",
        "Elige el tamaño que encaje.",
        "Toca un acceso para llegar a esa página en la app.",
      ],
      tipsEn: ["Widgets show summaries only; full detail stays in the app."],
      tipsEs: [
        "Los widgets muestran solo resúmenes; el detalle completo queda en la app.",
      ],
      keywordsEn: ["widgets", "home screen", "tiles", "streak"],
      keywordsEs: ["widgets", "pantalla de inicio", "accesos", "racha"],
      platformNotesEn: [
        "Android: home-screen widget providers ship in this build (2x2, 1x1 scan/symptom, 2x1 strip, 4x2 dashboard) plus a Wear companion surface.",
        "iOS: no WidgetKit extension ships in this build, so there is no iOS home-screen widget yet; every tile destination is one tap inside the app, labelled here instead of faked.",
      ],
      platformNotesEs: [
        "Android: los widgets de pantalla de inicio vienen en esta versión (2x2, 1x1 escaneo/síntoma, 2x1 tira, 4x2 panel) más superficie Wear.",
        "iOS: ninguna extensión WidgetKit viene en esta versión, así que aún no hay widget iOS; cada destino está a un toque dentro de la app, etiquetado aquí en vez de fingido.",
      ],
      relatedIds: ["today-overview", "pantry-scan-barcode"],
    ),
    HelpEntry(
      id: "wear-watch",
      category: HelpCategory.more,
      zaraContext: "connections",
      source: "ZebraWearBridge",
      platform: HelpPlatform.android,
      parity: HelpParity.platformOnly,
      titleEn: "Watch companion surface",
      titleEs: "Superficie compañera de reloj",
      bodyEn:
          "A Wear OS companion receives the same streak and next-med snapshot as the phone widgets, over the paired-watch data layer. It displays; logging stays on the phone.",
      bodyEs:
          "Un compañero Wear OS recibe la misma foto de racha y próximo medicamento que los widgets, por la capa de datos del reloj emparejado. Muestra; registrar queda en el teléfono.",
      stepsEn: [
        "Pair the watch with the phone.",
        "Open the Zebra Guardian watch surface.",
        "Tap through to the phone for any logging.",
      ],
      stepsEs: [
        "Empareja el reloj con el teléfono.",
        "Abre la superficie de Zebra Guardian en el reloj.",
        "Ve al teléfono para cualquier registro.",
      ],
      tipsEn: ["No watch is required; nothing in the app depends on it."],
      tipsEs: ["Ningún reloj es obligatorio; nada en la app depende de él."],
      keywordsEn: ["watch", "wear", "companion"],
      keywordsEs: ["reloj", "wear", "compañero"],
      platformNotesEn: [
        "Android/Wear OS: snapshot bridge ships in this build. iOS/watchOS: no watch app ships in this build; labelled, not faked.",
      ],
      platformNotesEs: [
        "Android/Wear OS: el puente de foto viene en esta versión. iOS/watchOS: ninguna app de reloj viene en esta versión; etiquetado, no fingido.",
      ],
      relatedIds: ["home-widgets-android", "connections-import"],
    ),
    HelpEntry(
      id: "zara-bubble",
      category: HelpCategory.zara,
      zaraContext: "general",
      source: "ZaraBubbleHost",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Zara bubble: help that knows the page",
      titleEs: "Burbuja de Zara: ayuda que conoce la página",
      bodyEn:
          "Zara's round bubble floats over the main pages, gently alive, draggable to either edge. It knows which page or card you are on by a context label only, and hides while the keyboard is open.",
      bodyEs:
          "La burbuja redonda de Zara flota sobre las páginas principales, suavemente viva, arrastrable a cualquier borde. Sabe en qué página o tarjeta estás solo por una etiqueta de contexto, y se oculta con el teclado abierto.",
      stepsEn: [
        "Tap Zara's face to open her sheet.",
        "Drag her to the other edge if she covers something.",
        "She settles still after a while to save battery and calm.",
      ],
      stepsEs: [
        "Toca la cara de Zara para abrir su hoja.",
        "Arrástrala al otro borde si tapa algo.",
        "Se queda quieta tras un rato para ahorrar batería y dar calma.",
      ],
      tipsEn: ["Reduced-motion settings still her animation completely."],
      tipsEs: [
        "El ajuste de reducir movimiento detiene su animación por completo.",
      ],
      keywordsEn: ["zara", "bubble", "drag", "assistant"],
      keywordsEs: ["zara", "burbuja", "arrastrar", "asistente"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["zara-sheet", "zara-contexts", "zara-limits"],
    ),
    HelpEntry(
      id: "zara-sheet",
      category: HelpCategory.zara,
      zaraContext: "general",
      source: "ZaraSheet",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Ask Zara sheet",
      titleEs: "Hoja Pregunta a Zara",
      bodyEn:
          "Context chip, suggested questions for this page, and a question box with a microphone: tap the mic, speak, then tap the big Stop button, or say Zara stop, Zara log it to ask, Zara read it to hear the answer, Zara cancel to discard (asks first). Answers about app help and your own log are computed on the phone, deterministically, with no cloud and no credits. Read answer aloud uses the phone built-in voice; if no voice is available the answer stays on screen.",
      bodyEs:
          "Etiqueta de contexto, preguntas sugeridas para esta página y caja de pregunta con micrófono: toca el micrófono para preguntar por voz, tócalo otra vez para detener y luego Preguntar. Las respuestas sobre la app y tu registro se calculan en el teléfono, de forma determinista, sin nube ni créditos. Leer respuesta en voz alta usa la voz integrada del teléfono; si no hay voz disponible, la respuesta sigue en pantalla.",
      stepsEn: [
        "Tap a suggested question, type your own, or tap the mic and speak.",
        "Tap Ask, then read the answer card or tap Read answer aloud.",
        "Try What changed, Any patterns, or Prepare my visit.",
      ],
      stepsEs: [
        "Toca una pregunta sugerida, escribe la tuya o toca el micrófono y habla.",
        "Toca Preguntar y lee la tarjeta de respuesta o toca Leer respuesta en voz alta.",
        "Prueba Qué cambió, Algún patrón o Prepara mi visita.",
      ],
      tipsEn: [
        "Suggested questions change with the page you opened her from.",
        "Long lists and sections across the app start collapsed; tap a heading to expand, tap again to collapse.",
      ],
      tipsEs: [
        "Las preguntas sugeridas cambian según la página desde la que la abriste.",
        "Las listas y secciones largas de la app empiezan cerradas; toca un encabezado para expandir y otra vez para cerrar.",
      ],
      keywordsEn: [
        "ask zara",
        "questions",
        "suggested",
        "voice",
        "mic",
        "speak",
        "read aloud",
      ],
      keywordsEs: [
        "preguntar a zara",
        "preguntas",
        "sugeridas",
        "voz",
        "micrófono",
        "hablar",
        "leer en voz alta",
      ],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["zara-bubble", "zara-limits", "start-help-center"],
    ),
    HelpEntry(
      id: "zara-contexts",
      category: HelpCategory.zara,
      zaraContext: "general",
      source: "ZaraContextId / ZaraContextReporter",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Zara contexts: Today, Log, Medication, Pantry, Insights, Care",
      titleEs:
          "Contextos de Zara: Hoy, Registrar, Medicación, Despensa, Datos, Cuidado",
      bodyEn:
          "Nine contexts (today tasks, log symptom, medication, pantry scan, insights widgets, insights assessments, care report, connections, general) tune Zara's summary, suggestions, and help topics to where you are.",
      bodyEs:
          "Nueve contextos (tareas de hoy, registrar síntoma, medicación, escaneo de despensa, widgets de datos, evaluaciones, informe de cuidado, conexiones, general) ajustan el resumen, sugerencias y temas de ayuda de Zara a dónde estás.",
      stepsEn: [
        "Open Zara from different tabs and compare suggestions.",
        "Use This page first in Help for matching topics.",
        "General context covers everywhere else.",
      ],
      stepsEs: [
        "Abre Zara desde distintas pestañas y compara sugerencias.",
        "Usa Esta página en Ayuda para temas coincidentes.",
        "El contexto general cubre todo lo demás.",
      ],
      tipsEn: [
        "Only the context label is used; no health data leaves the phone for Zara.",
      ],
      tipsEs: [
        "Solo se usa la etiqueta de contexto; ningún dato de salud sale del teléfono por Zara.",
      ],
      keywordsEn: ["contexts", "page aware", "suggestions"],
      keywordsEs: ["contextos", "consciente de página", "sugerencias"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["zara-sheet", "privacy-on-device"],
    ),
    HelpEntry(
      id: "zara-limits",
      category: HelpCategory.zara,
      zaraContext: "general",
      source: "ZaraSheet disclaimer / zaraHelpAnswer",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "What Zara will not do",
      titleEs: "Lo que Zara no hará",
      bodyEn:
          "Zara does not diagnose, does not suggest doses, and does not replace your clinician. Asked those, she says so and offers to summarize your log for your visit instead.",
      bodyEs:
          "Zara no diagnostica, no sugiere dosis y no sustituye a tu médico. Si le preguntas eso, lo dice y ofrece resumir tu registro para tu visita.",
      stepsEn: [
        "Ask how something works or about your log.",
        "For care decisions, use Prepare my visit.",
        "Bring the summary to your clinician.",
      ],
      stepsEs: [
        "Pregunta cómo funciona algo o sobre tu registro.",
        "Para decisiones de cuidado, usa Preparar visita.",
        "Lleva el resumen a tu médico.",
      ],
      tipsEn: ["A helpful no plus a useful summary beats a confident guess."],
      tipsEs: [
        "Un no útil más un resumen servicial gana a una adivinanza segura.",
      ],
      keywordsEn: ["limits", "diagnosis", "dosing", "clinician"],
      keywordsEs: ["límites", "diagnóstico", "dosis", "médico"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["care-visit-prep", "zara-sheet"],
    ),
    HelpEntry(
      id: "privacy-on-device",
      category: HelpCategory.privacyAccess,
      zaraContext: "connections",
      source: "PrivacyPage / encrypted store",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Private by design: on this phone, encrypted",
      titleEs: "Privado por diseño: en este teléfono, cifrado",
      bodyEn:
          "Your log, photos, and documents stay on the phone in encrypted storage. Zara answers on-device. Network calls the app does make are listed in the privacy ledger.",
      bodyEs:
          "Tu registro, fotos y documentos quedan en el teléfono en almacenamiento cifrado. Zara responde en el dispositivo. Las llamadas de red que la app sí hace se listan en el registro de privacidad.",
      stepsEn: [
        "Open Profile, Privacy to read the ledger.",
        "Export a backup only where you control.",
        "Share reports only where you choose.",
      ],
      stepsEs: [
        "Abre Perfil, Privacidad para leer el registro.",
        "Exporta una copia solo donde tú controles.",
        "Comparte informes solo donde tú elijas.",
      ],
      tipsEn: ["No account means no account database of your health record."],
      tipsEs: [
        "Sin cuenta significa sin base de datos de cuentas con tu historial.",
      ],
      keywordsEn: ["privacy", "encrypted", "on device", "private"],
      keywordsEs: ["privacidad", "cifrado", "en el dispositivo", "privado"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["privacy-ledger", "care-backup-export"],
    ),
    HelpEntry(
      id: "privacy-ledger",
      category: HelpCategory.privacyAccess,
      zaraContext: "connections",
      source: "PrivacyPage ledger",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Privacy ledger: every network call listed",
      titleEs: "Registro de privacidad: cada llamada de red listada",
      bodyEn:
          "Barcode lookups and weather fetches are recorded with outcome (found, not found, failed) so you can audit what left the phone, and export the ledger itself.",
      bodyEs:
          "Las búsquedas de códigos y clima se registran con resultado (encontrado, no encontrado, fallido) para auditar qué salió del teléfono, y exportar el propio registro.",
      stepsEn: [
        "Open Privacy from Profile.",
        "Read calls by type and outcome.",
        "Export the ledger if you want a copy.",
      ],
      stepsEs: [
        "Abre Privacidad desde Perfil.",
        "Lee llamadas por tipo y resultado.",
        "Exporta el registro si quieres una copia.",
      ],
      tipsEn: ["An empty ledger means no calls yet, stated plainly."],
      tipsEs: [
        "Un registro vacío significa sin llamadas aún, dicho claramente.",
      ],
      keywordsEn: ["privacy ledger", "network", "audit", "calls"],
      keywordsEs: ["registro de privacidad", "red", "auditar", "llamadas"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["privacy-on-device", "pantry-why-verdict"],
    ),
    HelpEntry(
      id: "permissions-camera",
      category: HelpCategory.privacyAccess,
      zaraContext: "pantryScan",
      source: "ScanPage permission state / Info.plist / manifest",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Permission: camera",
      titleEs: "Permiso: cámara",
      bodyEn:
          "Camera is asked only for barcode scanning and label/document photos. Denied is fine: type barcode numbers and log by hand instead.",
      bodyEs:
          "La cámara se pide solo para escanear códigos y fotos de etiquetas/documentos. Denegarla está bien: escribe números de código y registra a mano.",
      stepsEn: [
        "Allow camera when you first scan or photograph.",
        "If denied, use manual entry right away.",
        "Change it later in system Settings.",
      ],
      stepsEs: [
        "Permite la cámara al escanear o fotografiar por primera vez.",
        "Si se deniega, usa entrada manual enseguida.",
        "Cámbialo luego en Ajustes del sistema.",
      ],
      tipsEn: ["The app explains why before the system prompt appears."],
      tipsEs: [
        "La app explica el porqué antes de que aparezca el aviso del sistema.",
      ],
      keywordsEn: ["camera permission", "denied", "settings"],
      keywordsEs: ["permiso de cámara", "denegado", "ajustes"],
      platformNotesEn: [
        "Android: Settings, Apps, Zebra Guardian, Permissions, Camera, Allow.",
        "iOS: Settings, Zebra Guardian, Camera. The in-app manual alternatives are identical.",
      ],
      platformNotesEs: [
        "Android: Ajustes, Apps, Zebra Guardian, Permisos, Cámara, Permitir.",
        "iOS: Ajustes, Zebra Guardian, Cámara. Las alternativas manuales en la app son idénticas.",
      ],
      relatedIds: ["pantry-scan-barcode", "pantry-manual-barcode"],
    ),
    HelpEntry(
      id: "permissions-mic-speech",
      category: HelpCategory.privacyAccess,
      zaraContext: "logSymptom",
      source: "SpeechService permissions",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Permissions: microphone and speech",
      titleEs: "Permisos: micrófono y voz",
      bodyEn:
          "Microphone and speech recognition are asked only while dictating. No audio is stored by the app. Denied or unavailable falls back to typing, always.",
      bodyEs:
          "Micrófono y reconocimiento de voz se piden solo al dictar. La app no guarda audio. Denegado o no disponible vuelve a escribir, siempre.",
      stepsEn: [
        "Tap the mic and answer the prompt once.",
        "Speak until Stop; review the transcript.",
        "Type instead whenever you prefer.",
      ],
      stepsEs: [
        "Toca el micrófono y responde al aviso una vez.",
        "Habla hasta Detener; revisa la transcripción.",
        "Escribe en su lugar cuando prefieras.",
      ],
      tipsEn: [
        "Dictation language follows the app language, English or Spanish.",
      ],
      tipsEs: [
        "El idioma de dictado sigue el idioma de la app, inglés o español.",
      ],
      keywordsEn: ["microphone", "speech permission", "dictation"],
      keywordsEs: ["micrófono", "permiso de voz", "dictado"],
      platformNotesEn: [
        "Android: microphone permission (RECORD_AUDIO); on-device recognition may need a downloaded language pack.",
        "iOS: separate Microphone and Speech Recognition prompts; on-device recognition is requested and depends on device/language support.",
      ],
      platformNotesEs: [
        "Android: permiso de micrófono (RECORD_AUDIO); el reconocimiento en dispositivo puede necesitar paquete de idioma descargado.",
        "iOS: avisos separados de Micrófono y Reconocimiento de voz; se solicita en dispositivo y depende del aparato/idioma.",
      ],
      relatedIds: ["voice-dictation", "troubleshooting-voice"],
    ),
    HelpEntry(
      id: "permissions-location",
      category: HelpCategory.privacyAccess,
      zaraContext: "insightsWidgets",
      source: "CompanionPage weather location",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Permission: approximate location for weather",
      titleEs: "Permiso: ubicación aproximada para clima",
      bodyEn:
          "Location is asked only when you fetch weather by location, coordinates are rounded before sending, and typing a place always works instead.",
      bodyEs:
          "La ubicación se pide solo al obtener clima por ubicación, las coordenadas se redondean antes de enviar y escribir un lugar siempre funciona en su lugar.",
      stepsEn: [
        "Tap fetch weather in Your area or Companion.",
        "Allow approximate location, or type a place.",
        "Deny freely; nothing else needs location.",
      ],
      stepsEs: [
        "Toca obtener clima en Tu zona o Compañero.",
        "Permite ubicación aproximada o escribe un lugar.",
        "Deniega sin problema; nada más necesita ubicación.",
      ],
      tipsEn: [
        "Coarse and rounded is deliberate: weather needs a region, not your address.",
      ],
      tipsEs: [
        "Aproximada y redondeada es deliberado: el clima necesita una región, no tu dirección.",
      ],
      keywordsEn: ["location", "weather", "approximate"],
      keywordsEs: ["ubicación", "clima", "aproximada"],
      platformNotesEn: [
        "Android: coarse location permission. iOS: When In Use location. Same rounding, same type-a-place alternative.",
      ],
      platformNotesEs: [
        "Android: permiso de ubicación aproximada. iOS: ubicación Al usar. Mismo redondeo, misma alternativa de escribir un lugar.",
      ],
      relatedIds: ["insights-your-area", "privacy-ledger"],
    ),
    HelpEntry(
      id: "permissions-notifications",
      category: HelpCategory.privacyAccess,
      zaraContext: "medication",
      source: "Medication reminders permission",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Permission: notifications",
      titleEs: "Permiso: notificaciones",
      bodyEn:
          "Notifications are asked only when saving a medication with reminders on. Nothing else in the app nags: no streak warnings, no marketing pushes.",
      bodyEs:
          "Las notificaciones se piden solo al guardar un medicamento con recordatorios. Nada más en la app molesta: sin avisos de racha ni publicidad.",
      stepsEn: [
        "Save a medication with reminders on.",
        "Answer the system prompt.",
        "Manage later in system Settings.",
      ],
      stepsEs: [
        "Guarda un medicamento con recordatorios.",
        "Responde al aviso del sistema.",
        "Gestiona luego en Ajustes del sistema.",
      ],
      tipsEn: ["Denied keeps schedules and logging fully working."],
      tipsEs: [
        "Denegado mantiene horarios y registro funcionando por completo.",
      ],
      keywordsEn: ["notifications", "permission", "reminders"],
      keywordsEs: ["notificaciones", "permiso", "recordatorios"],
      platformNotesEn: [
        "Android: notification permission requested at save; Settings, Apps, Zebra Guardian, Notifications.",
        "iOS: reminder preference is saved in this build without a promised push; Settings, Zebra Guardian, Notifications governs any future prompt.",
      ],
      platformNotesEs: [
        "Android: permiso de notificaciones pedido al guardar; Ajustes, Apps, Zebra Guardian, Notificaciones.",
        "iOS: la preferencia se guarda en esta versión sin prometer aviso; Ajustes, Zebra Guardian, Notificaciones gobernará cualquier aviso futuro.",
      ],
      relatedIds: ["med-reminders", "medication-hub"],
    ),
    HelpEntry(
      id: "health-connect-android",
      category: HelpCategory.privacyAccess,
      zaraContext: "connections",
      source: "CompanionModels Health Connect import",
      platform: HelpPlatform.android,
      parity: HelpParity.platformOnly,
      titleEn: "Health Connect on Android",
      titleEs: "Health Connect en Android",
      bodyEn:
          "Health Connect and wearable data enter by export-file import in this build, reviewed like every import. Native Health Connect sync is not claimed until it truly ships.",
      bodyEs:
          "Los datos de Health Connect y dispositivos entran por importación de archivo en esta versión, revisados como toda importación. La sincronización nativa no se afirma hasta que exista de verdad.",
      stepsEn: [
        "Export from Health Connect or your wearable app.",
        "Import the file in Connections.",
        "Review sleep and health entries before trusting them.",
      ],
      stepsEs: [
        "Exporta desde Health Connect o tu app de dispositivo.",
        "Importa el archivo en Conexiones.",
        "Revisa entradas de sueño y salud antes de confiar.",
      ],
      tipsEn: [
        "File import is labelled file import, never dressed as live sync.",
      ],
      tipsEs: [
        "La importación de archivo se etiqueta como tal, nunca disfrazada de sincronización en vivo.",
      ],
      keywordsEn: ["health connect", "android", "wearable", "import"],
      keywordsEs: ["health connect", "android", "dispositivo", "importar"],
      platformNotesEn: [
        "Android only topic: Health Connect exists on Android. iOS readers: see HealthKit (iOS) for the labelled equivalent state.",
      ],
      platformNotesEs: [
        "Tema solo Android: Health Connect existe en Android. En iOS: ver HealthKit (iOS) para el estado equivalente etiquetado.",
      ],
      relatedIds: ["connections-import", "healthkit-ios"],
    ),
    HelpEntry(
      id: "healthkit-ios",
      category: HelpCategory.privacyAccess,
      zaraContext: "connections",
      source: "CompanionPage connections (iOS state)",
      platform: HelpPlatform.ios,
      parity: HelpParity.platformOnly,
      titleEn: "HealthKit on iOS",
      titleEs: "HealthKit en iOS",
      bodyEn:
          "Direct HealthKit sync is not connected in this build. Sleep and health data can still arrive by a file export the importer understands, labelled as file import.",
      bodyEs:
          "La sincronización directa con HealthKit no está conectada en esta versión. Sueño y salud pueden llegar por exportación de archivo que el importador entienda, etiquetada como importación de archivo.",
      stepsEn: [
        "Export a file from your health or sleep app.",
        "Import it in Connections.",
        "Review entries; nothing syncs silently.",
      ],
      stepsEs: [
        "Exporta un archivo desde tu app de salud o sueño.",
        "Impórtalo en Conexiones.",
        "Revisa entradas; nada se sincroniza en silencio.",
      ],
      tipsEn: ["Honest absence beats a fake connected badge."],
      tipsEs: ["Una ausencia honesta gana a una insignia falsa de conectado."],
      keywordsEn: ["healthkit", "ios", "apple health", "sleep"],
      keywordsEs: ["healthkit", "ios", "salud apple", "sueño"],
      platformNotesEn: [
        "iOS only topic: HealthKit exists on iOS. Android readers: see Health Connect (Android). Layout, copy order, and import review are otherwise identical.",
      ],
      platformNotesEs: [
        "Tema solo iOS: HealthKit existe en iOS. En Android: ver Health Connect (Android). Diseño, orden de textos y revisión de importación son por lo demás idénticos.",
      ],
      relatedIds: ["connections-import", "health-connect-android"],
    ),
    HelpEntry(
      id: "accessibility-display",
      category: HelpCategory.privacyAccess,
      zaraContext: "general",
      source: "Profile accessibility / theme / text scaling",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Accessibility: text size, dark, motion, screen readers",
      titleEs:
          "Accesibilidad: tamaño de texto, oscuro, movimiento, lectores de pantalla",
      bodyEn:
          "Large system text, dark themes, reduced motion, and screen-reader labels are supported throughout: headings are headings, selected states use words and checks, and outcomes are announced, not only shown.",
      bodyEs:
          "Texto grande del sistema, temas oscuros, movimiento reducido y etiquetas de lector de pantalla se apoyan en todo: encabezados son encabezados, estados seleccionados usan palabras y marcas, y los resultados se anuncian, no solo se muestran.",
      stepsEn: [
        "Set text size in phone Settings; set Cute Zara System/Light/Dark in Profile > Appearance.",
        "Turn on reduce motion if animation bothers you.",
        "Use TalkBack or VoiceOver labels on every button.",
      ],
      stepsEs: [
        "Ajusta tamaño de texto y modo oscuro en Ajustes del teléfono.",
        "Enciende reducir movimiento si la animación molesta.",
        "Usa etiquetas de TalkBack o VoiceOver en cada botón.",
      ],
      tipsEn: ["Help itself is tested narrow, dark, and at double text size."],
      tipsEs: [
        "La propia ayuda se prueba estrecha, oscura y a doble tamaño de texto.",
      ],
      keywordsEn: [
        "accessibility",
        "text size",
        "dark",
        "voiceover",
        "talkback",
      ],
      keywordsEs: [
        "accesibilidad",
        "tamaño de texto",
        "oscuro",
        "voiceover",
        "talkback",
      ],
      platformNotesEn: [
        "Android: TalkBack, font size, and Remove animations in system Settings. iOS: VoiceOver, Dynamic Type, and Reduce Motion. Same in-app layout, labels, and order.",
      ],
      platformNotesEs: [
        "Android: TalkBack, tamaño de fuente y Quitar animaciones en Ajustes. iOS: VoiceOver, Dynamic Type y Reducir movimiento. Mismo diseño, etiquetas y orden en la app.",
      ],
      relatedIds: ["profile-theme", "zara-bubble"],
    ),
    HelpEntry(
      id: "backup-platform",
      category: HelpCategory.privacyAccess,
      zaraContext: "careReport",
      source: "BackupSection platform notes",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Backup on Android vs iOS",
      titleEs: "Copia en Android frente a iOS",
      bodyEn:
          "The encrypted backup file, password rules, and restore-replaces-everything warning are identical. Only where you save and pick the file differs by platform.",
      bodyEs:
          "El archivo cifrado, reglas de contraseña y aviso de restauración que reemplaza todo son idénticos. Solo difiere dónde guardas y eliges el archivo según la plataforma.",
      stepsEn: [
        "Export from Care on either platform.",
        "Save the file where you control it.",
        "Restore by picking that file and entering its password.",
      ],
      stepsEs: [
        "Exporta desde Cuidado en cualquier plataforma.",
        "Guarda el archivo donde tú controles.",
        "Restaura eligiendo ese archivo e introduciendo su contraseña.",
      ],
      tipsEn: [
        "A backup you cannot find or unlock is not a backup; test the password memory.",
      ],
      tipsEs: [
        "Una copia que no encuentras o no puedes abrir no es copia; comprueba que recuerdas la contraseña.",
      ],
      keywordsEn: ["backup android ios", "restore", "file"],
      keywordsEs: ["copia android ios", "restaurar", "archivo"],
      platformNotesEn: [
        "Android: Files, Drive, downloads, or email share targets. iOS: Files, iCloud Drive, AirDrop, or Mail. Same file format both ways, so a backup can move between platforms.",
      ],
      platformNotesEs: [
        "Android: Archivos, Drive, descargas o correo. iOS: Archivos, iCloud Drive, AirDrop o Mail. Mismo formato en ambos, así una copia puede moverse entre plataformas.",
      ],
      relatedIds: ["care-backup-export", "care-backup-restore"],
    ),
    HelpEntry(
      id: "share-export-platform",
      category: HelpCategory.privacyAccess,
      zaraContext: "careReport",
      source: "share_plus surfaces",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Share and export on Android vs iOS",
      titleEs: "Compartir y exportar en Android frente a iOS",
      bodyEn:
          "Reports, PDFs, CSV, FHIR, daily summaries, and the privacy ledger generate identically; the system share sheet offers your installed destinations.",
      bodyEs:
          "Informes, PDF, CSV, FHIR, resúmenes diarios y registro de privacidad se generan idénticos; la hoja de compartir del sistema ofrece tus destinos instalados.",
      stepsEn: [
        "Build the report or export in Care.",
        "Tap share, copy, or print.",
        "Choose the destination yourself, every time.",
      ],
      stepsEs: [
        "Crea el informe o exportación en Cuidado.",
        "Toca compartir, copiar o imprimir.",
        "Elige el destino tú mismo, cada vez.",
      ],
      tipsEn: ["Nothing shares itself; every send is your tap."],
      tipsEs: ["Nada se comparte solo; cada envío es tu toque."],
      keywordsEn: ["share", "export", "print", "copy"],
      keywordsEs: ["compartir", "exportar", "imprimir", "copiar"],
      platformNotesEn: [
        "Android: share sheet, print service, and Files/Drive targets. iOS: share sheet, AirPrint, Files/iCloud/AirDrop targets. Same generated files.",
      ],
      platformNotesEs: [
        "Android: hoja de compartir, impresión y Archivos/Drive. iOS: hoja de compartir, AirPrint, Archivos/iCloud/AirDrop. Mismos archivos generados.",
      ],
      relatedIds: ["care-exports", "care-doctor-pdf"],
    ),
    HelpEntry(
      id: "troubleshooting-scan",
      category: HelpCategory.privacyAccess,
      zaraContext: "pantryScan",
      source: "ScanPage error states",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Troubleshooting: scanning",
      titleEs: "Solución de problemas: escaneo",
      bodyEn:
          "Barcode not found, camera denied, and lookup failed are different states with different fixes. Manual number entry and logging by hand always remain open.",
      bodyEs:
          "Código no encontrado, cámara denegada y búsqueda fallida son estados distintos con soluciones distintas. Escribir el número y registrar a mano siempre quedan abiertos.",
      stepsEn: [
        "Read which error state is shown.",
        "Type the barcode number to bypass the camera.",
        "Log the food by hand and read its label.",
      ],
      stepsEs: [
        "Lee qué estado de error se muestra.",
        "Escribe el número para saltar la cámara.",
        "Registra la comida a mano y lee su etiqueta.",
      ],
      tipsEn: ["Not in the database never means safe or unsafe."],
      tipsEs: [
        "No estar en la base de datos nunca significa seguro o inseguro.",
      ],
      keywordsEn: ["scan failed", "not found", "camera denied"],
      keywordsEs: ["escaneo fallido", "no encontrado", "cámara denegada"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["pantry-manual-barcode", "permissions-camera"],
    ),
    HelpEntry(
      id: "troubleshooting-voice",
      category: HelpCategory.privacyAccess,
      zaraContext: "logSymptom",
      source: "SpeechService unavailable states",
      platform: HelpPlatform.all,
      parity: HelpParity.labelledDifference,
      titleEn: "Troubleshooting: voice dictation",
      titleEs: "Solución de problemas: dictado por voz",
      bodyEn:
          "Heard nothing, permission denied, and recognizer unavailable each say so and keep your typed text. Speaking until Stop and reviewing the transcript fixes most misses.",
      bodyEs:
          "No escuchó nada, permiso denegado y reconocedor no disponible lo dicen y conservan tu texto escrito. Hablar hasta Detener y revisar la transcripción arregla la mayoría de fallos.",
      stepsEn: [
        "Check microphone and speech permissions.",
        "Speak closer, then press Stop.",
        "Type the entry; it saves identically.",
      ],
      stepsEs: [
        "Revisa permisos de micrófono y voz.",
        "Habla más cerca y pulsa Detener.",
        "Escribe la entrada; se guarda idéntica.",
      ],
      tipsEn: ["A failed dictation never deletes words you already typed."],
      tipsEs: ["Un dictado fallido nunca borra palabras ya escritas."],
      keywordsEn: ["voice failed", "heard nothing", "mic"],
      keywordsEs: ["voz fallida", "no escuchó", "micrófono"],
      platformNotesEn: [
        "Android: check the on-device language pack for English/Spanish. iOS: check Speech Recognition permission and device language support. Typing fallback identical.",
      ],
      platformNotesEs: [
        "Android: revisa el paquete de idioma en dispositivo para inglés/español. iOS: revisa permiso de reconocimiento y soporte de idioma. Escribir como alternativa es idéntico.",
      ],
      relatedIds: ["voice-dictation", "permissions-mic-speech"],
    ),
    HelpEntry(
      id: "troubleshooting-import",
      category: HelpCategory.privacyAccess,
      zaraContext: "connections",
      source: "Import error states",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Troubleshooting: imports and photos",
      titleEs: "Solución de problemas: importaciones y fotos",
      bodyEn:
          "Unreadable file, no medications found, no recipe found, and no text found are stated plainly with the manual path beside them. Nothing half-imports silently.",
      bodyEs:
          "Archivo ilegible, sin medicamentos, sin receta y sin texto se dicen claramente con la ruta manual al lado. Nada se importa a medias en silencio.",
      stepsEn: [
        "Re-photograph flat, lit, and closer.",
        "Try the PDF or gallery version instead.",
        "Enter it by hand; manual always works.",
      ],
      stepsEs: [
        "Vuelve a fotografiar plano, iluminado y cerca.",
        "Prueba la versión PDF o de galería.",
        "Introdúcelo a mano; lo manual siempre funciona.",
      ],
      tipsEn: [
        "Review screens are the safety net; use them, do not rush them.",
      ],
      tipsEs: [
        "Las pantallas de revisión son la red de seguridad; úsalas, no las apures.",
      ],
      keywordsEn: ["import failed", "unreadable", "no text"],
      keywordsEs: ["importación fallida", "ilegible", "sin texto"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["import-universal", "import-photo-capture"],
    ),
    HelpEntry(
      id: "data-rights",
      category: HelpCategory.privacyAccess,
      zaraContext: "general",
      source: "Log edit/delete/export core",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Your data: edit, delete, export, leave",
      titleEs: "Tus datos: editar, borrar, exportar, irte",
      bodyEn:
          "Edit, delete, history, basic report, CSV export, and encrypted backup are core, never held hostage. You can take your record and go at any time.",
      bodyEs:
          "Editar, borrar, historial, informe básico, exportación CSV y copia cifrada son básicos, nunca rehenes. Puedes llevarte tu registro e irte cuando quieras.",
      stepsEn: [
        "Export CSV or a backup from Care.",
        "Delete entries, or the whole app data, as you choose.",
        "Keep the backup password if you may return.",
      ],
      stepsEs: [
        "Exporta CSV o una copia desde Cuidado.",
        "Borra entradas, o todos los datos de la app, como elijas.",
        "Conserva la contraseña de la copia si puedes volver.",
      ],
      tipsEn: ["Data portability is a feature, not a favour."],
      tipsEs: ["La portabilidad de datos es una función, no un favor."],
      keywordsEn: ["your data", "delete", "export", "leave"],
      keywordsEs: ["tus datos", "borrar", "exportar", "irte"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["log-edit-delete", "care-exports", "care-backup-export"],
    ),
    HelpEntry(
      id: "splash-loading",
      category: HelpCategory.gettingStarted,
      zaraContext: "general",
      source: "_SplashPage",
      platform: HelpPlatform.all,
      parity: HelpParity.identical,
      titleEn: "Splash and loading screen",
      titleEs: "Pantalla de inicio y carga",
      bodyEn:
          "Zara and a progress indicator while your encrypted record opens. If it lingers, the phone is busy or storage is slow; your data is not being sent anywhere.",
      bodyEs:
          "Zara y un indicador de progreso mientras se abre tu registro cifrado. Si tarda, el teléfono está ocupado o el almacenamiento lento; tus datos no se envían a ninguna parte.",
      stepsEn: [
        "Wait for Today or onboarding to appear.",
        "If stuck for minutes, force-close and reopen.",
        "Your saved log is on the phone either way.",
      ],
      stepsEs: [
        "Espera a que aparezca Hoy o la bienvenida.",
        "Si se atasca minutos, ciérrala y reabre.",
        "Tu registro guardado está en el teléfono en cualquier caso.",
      ],
      tipsEn: [
        "First open after an update can take longer while data migrates.",
      ],
      tipsEs: [
        "La primera apertura tras actualizar puede tardar mientras migran datos.",
      ],
      keywordsEn: ["splash", "loading", "stuck", "open"],
      keywordsEs: ["inicio", "cargando", "atascado", "abrir"],
      platformNotesEn: ["Works the same on Android and iOS."],
      platformNotesEs: ["Funciona igual en Android e iOS."],
      relatedIds: ["privacy-on-device", "start-log-first"],
    ),
  ];

  static HelpEntry? byId(String id) {
    for (final entry in entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  static List<HelpEntry> byCategory(HelpCategory category) => [
    for (final entry in entries)
      if (entry.category == category) entry,
  ];

  /// Topics for a Zara context id (`ZaraContextId.name` from
  /// zara_bubble.dart; string contract, no import cycle).
  static List<HelpEntry> forZaraContext(String contextId) => [
    for (final entry in entries)
      if (entry.zaraContext == contextId) entry,
  ];

  /// Parity matrix rows: entry id -> parity class, in registry
  /// order. External docs render the same matrix as a table.
  static Map<String, HelpParity> get parityMatrix => {
    for (final entry in entries) entry.id: entry.parity,
  };

  /// Accent-insensitive bilingual search. Every query token must
  /// match somewhere (title, keywords, body, steps, platform
  /// notes, in either language); title hits rank first, then
  /// keyword hits, then registry order. Empty query returns the
  /// filtered registry in order.
  static List<HelpEntry> search(
    String query, {
    HelpCategory? category,
    HelpPlatform platform = HelpPlatform.all,
    String? zaraContext,
  }) {
    final tokens = _normalize(
      query,
    ).split(RegExp(r'[^a-z0-9]+')).where((token) => token.isNotEmpty).toList();
    final scored = <(int, int, HelpEntry)>[];
    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      if (category != null && entry.category != category) continue;
      if (!entry.platform.appliesTo(platform)) continue;
      if (zaraContext != null && entry.zaraContext != zaraContext) {
        continue;
      }
      if (tokens.isEmpty) {
        scored.add((0, i, entry));
        continue;
      }
      final title = _normalize('${entry.titleEn} ${entry.titleEs}');
      final keywords = _normalize(
        '${entry.keywordsEn.join(' ')} ${entry.keywordsEs.join(' ')}',
      );
      final rest = _normalize(
        [
          entry.bodyEn,
          entry.bodyEs,
          ...entry.stepsEn,
          ...entry.stepsEs,
          ...entry.platformNotesEn,
          ...entry.platformNotesEs,
          entry.id.replaceAll('-', ' '),
        ].join(' '),
      );
      var score = 0;
      var matched = true;
      for (final token in tokens) {
        if (title.contains(token)) {
          score += 4;
        } else if (keywords.contains(token)) {
          score += 2;
        } else if (rest.contains(token)) {
          score += 1;
        } else {
          matched = false;
          break;
        }
      }
      if (matched) scored.add((-score, i, entry));
    }
    scored.sort((a, b) {
      final byScore = a.$1.compareTo(b.$1);
      return byScore != 0 ? byScore : a.$2.compareTo(b.$2);
    });
    return [for (final row in scored) row.$3];
  }

  static String _normalize(String text) {
    const fold = {
      'á': 'a',
      'à': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ë': 'e',
      'í': 'i',
      'ì': 'i',
      'ï': 'i',
      'ó': 'o',
      'ò': 'o',
      'ö': 'o',
      'ú': 'u',
      'ù': 'u',
      'ü': 'u',
      'ñ': 'n',
      'ç': 'c',
    };
    final lower = text.toLowerCase();
    return lower.split('').map((c) => fold[c] ?? c).join();
  }
}
