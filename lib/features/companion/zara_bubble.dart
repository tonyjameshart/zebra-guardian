/// Floating Zara bubble (Tony, 2026-12-17): a small round bubble
/// with Zara's canon face that overlays the main pages, gently
/// pulsing/blinking/bobbing like a living avatar, draggable with
/// edge snap. Tapping opens a sheet that knows which page/card the
/// user is on, offers suggested questions for that context, and
/// answers app-help plus logged-data questions on-device and
/// deterministically (ZaraAssistant). No diagnosis, no dosing, no
/// cloud, no credits. Only a context id/title/summary is used;
/// no health data leaves the phone.
///
/// Placement (v41, Grok H1): the bubble is an [OverlayEntry] in
/// the app Navigator's overlay, inserted once when the host first
/// becomes visible. Routes pushed later — dialogs, sheets, menus —
/// therefore render *above* the bubble, and their modal barriers
/// block its taps, focus and semantics, instead of the bubble
/// floating over them and stacking a second sheet. A sheet-open
/// guard also makes double-taps / semantics activation idempotent.
///
/// Parity (Tony, 2026-12-17): identical layout, copy, flow and
/// order on Android and iOS — the same Material sheet on both,
/// no Cupertino redesign. The only platform differences are
/// labelled in the help copy itself (Health Connect vs HealthKit,
/// permissions, notifications, backup, home-screen widgets,
/// share/export, on-device voice), because those features really
/// do differ; see [zaraHelpAnswer].
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../core/models/episode.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../help/help.dart';
import '../voice/speech_service.dart';
import '../voice/tts_service.dart';
import '../voice/voice_text_field.dart';
import '../voice/zara_speak_button.dart';
import '../voice/zara_voice_command.dart';
import 'companion_models.dart';

/// Which platform's labelled differences a help answer should
/// describe. [other] (desktop/tests/unknown) shows both labels.
enum ZaraPlatform {
  android,
  ios,
  other;

  static ZaraPlatform get current => switch (defaultTargetPlatform) {
    TargetPlatform.android => ZaraPlatform.android,
    TargetPlatform.iOS => ZaraPlatform.ios,
    _ => ZaraPlatform.other,
  };

  /// Short label shown in the sheet and in help answers. The
  /// layout around it is identical on every platform.
  String label(bool es) => switch (this) {
    ZaraPlatform.android => 'Android',
    ZaraPlatform.ios => 'iOS',
    ZaraPlatform.other => es ? 'Android e iOS' : 'Android & iOS',
  };
}

/// Bubble/sheet chrome strings, EN/ES parity by construction:
/// every field is required in both const instances and the test
/// asserts none is empty and Spanish is not English copied over.
/// (Kept beside the bubble instead of in AppStrings so this lane
/// does not collide with the help-registry lane editing
/// app_language.dart; moving them is a mechanical follow-up.)
class ZaraBubbleStrings {
  const ZaraBubbleStrings({
    required this.askZara,
    required this.bubbleLabelPrefix,
    required this.hideBubble,
    required this.showBubble,
    required this.moveBubbleSide,
    required this.moveBubbleUp,
    required this.moveBubbleDown,
    required this.privacyLine,
    required this.yourQuestion,
    required this.ask,
    required this.close,
    required this.loading,
    required this.answerLabel,
    required this.notMedicalAdvice,
    required this.readError,
    required this.coverSubtitle,
    required this.voiceHint,
  });

  final String askZara;
  final String bubbleLabelPrefix;
  final String hideBubble;
  final String showBubble;
  final String moveBubbleSide;
  final String moveBubbleUp;
  final String moveBubbleDown;
  final String privacyLine;
  final String yourQuestion;
  final String ask;
  final String close;
  final String loading;
  final String answerLabel;
  final String notMedicalAdvice;
  final String readError;
  final String coverSubtitle;
  final String voiceHint;

  String bubbleLabel(String contextTitle) => '$bubbleLabelPrefix $contextTitle';

  /// Every string, for the parity test.
  List<String> get all => [
    askZara,
    bubbleLabelPrefix,
    hideBubble,
    showBubble,
    moveBubbleSide,
    moveBubbleUp,
    moveBubbleDown,
    privacyLine,
    yourQuestion,
    ask,
    close,
    loading,
    answerLabel,
    notMedicalAdvice,
    readError,
    coverSubtitle,
    voiceHint,
  ];

  static const ZaraBubbleStrings en = ZaraBubbleStrings(
    askZara: 'Ask Zara',
    bubbleLabelPrefix: 'Ask Zara about',
    hideBubble: 'Hide Zara bubble',
    showBubble: 'Show Zara bubble',
    moveBubbleSide: 'Move Zara bubble to the other side',
    moveBubbleUp: 'Move Zara bubble up',
    moveBubbleDown: 'Move Zara bubble down',
    privacyLine:
        'On this phone only · context label only · no diagnosis or dosing',
    yourQuestion: 'Your question',
    ask: 'Ask',
    close: 'Close',
    loading: 'Zara is reading your log on this phone…',
    answerLabel: 'Zara answer',
    notMedicalAdvice:
        'Not medical advice. Zara summarizes your own log on this phone.',
    readError: 'I could not read your log just now. Please try again.',
    coverSubtitle: 'Your log stays private',
    voiceHint:
        'Tap the mic, speak, then tap Stop — or say "Zara stop", "Zara log it" to ask, "Zara read it" to hear the answer.',
  );

  static const ZaraBubbleStrings es = ZaraBubbleStrings(
    askZara: 'Pregunta a Zara',
    bubbleLabelPrefix: 'Preguntar a Zara sobre',
    hideBubble: 'Ocultar la burbuja de Zara',
    showBubble: 'Mostrar la burbuja de Zara',
    moveBubbleSide: 'Mover la burbuja de Zara al otro lado',
    moveBubbleUp: 'Mover la burbuja de Zara hacia arriba',
    moveBubbleDown: 'Mover la burbuja de Zara hacia abajo',
    privacyLine:
        'Solo en este teléfono · solo etiqueta de contexto · sin diagnóstico ni dosis',
    yourQuestion: 'Tu pregunta',
    ask: 'Preguntar',
    close: 'Cerrar',
    loading: 'Zara está leyendo tu registro en este teléfono…',
    answerLabel: 'Respuesta de Zara',
    notMedicalAdvice:
        'No es consejo médico. Zara resume tu registro en este teléfono.',
    readError: 'No pude leer tu registro ahora. Inténtalo de nuevo.',
    coverSubtitle: 'Tu registro se mantiene privado',
    voiceHint:
        'Toca el micrófono, habla y toca Detener — o di «Zara detente», «Zara regístralo» para preguntar, «Zara léelo» para oír la respuesta.',
  );

  static ZaraBubbleStrings of(bool spanish) => spanish ? es : en;
}

/// Where the user currently is, at page/card granularity.
enum ZaraContextId {
  todayTasks,
  logSymptom,
  medication,
  pantryScan,
  insightsWidgets,
  insightsAssessments,
  careReport,
  connections,
  general,
}

class ZaraPageContext {
  const ZaraPageContext({
    required this.id,
    required this.titleEn,
    required this.titleEs,
    required this.summaryEn,
    required this.summaryEs,
    required this.suggestedEn,
    required this.suggestedEs,
  });

  final ZaraContextId id;
  final String titleEn;
  final String titleEs;
  final String summaryEn;
  final String summaryEs;
  final List<String> suggestedEn;
  final List<String> suggestedEs;

  String title(bool es) => es ? titleEs : titleEn;
  String summary(bool es) => es ? summaryEs : summaryEn;
  List<String> suggested(bool es) => es ? suggestedEs : suggestedEn;
}

const Map<ZaraContextId, ZaraPageContext> kZaraContexts = {
  ZaraContextId.todayTasks: ZaraPageContext(
    id: ZaraContextId.todayTasks,
    titleEn: 'Today · tasks',
    titleEs: 'Hoy · tareas',
    summaryEn: 'Your day at a glance: tasks, check-in, spoons and meds due.',
    summaryEs:
        'Tu día de un vistazo: tareas, registro, cucharas y medicamentos pendientes.',
    suggestedEn: [
      'How do I add a task?',
      'What changed this week?',
      'How does voice logging work?',
    ],
    suggestedEs: [
      '¿Cómo añado una tarea?',
      '¿Qué cambió esta semana?',
      '¿Cómo funciona el registro por voz?',
    ],
  ),
  ZaraContextId.logSymptom: ZaraPageContext(
    id: ZaraContextId.logSymptom,
    titleEn: 'Log · symptoms',
    titleEs: 'Registrar · síntomas',
    summaryEn: 'Log symptoms, pain, meals and notes by tap, type or voice.',
    summaryEs:
        'Registra síntomas, dolor, comidas y notas por toque, texto o voz.',
    suggestedEn: [
      'How do I log a symptom by voice?',
      'Any patterns in my log?',
      'What changed?',
    ],
    suggestedEs: [
      '¿Cómo registro un síntoma por voz?',
      '¿Algún patrón en mi registro?',
      '¿Qué cambió?',
    ],
  ),
  ZaraContextId.medication: ZaraPageContext(
    id: ZaraContextId.medication,
    titleEn: 'Medication',
    titleEs: 'Medicación',
    summaryEn: 'Schedules, doses due, taken ring and 30-day consistency.',
    summaryEs:
        'Horarios, dosis pendientes, anillo de tomadas y constancia de 30 días.',
    suggestedEn: [
      'How do I add a medication?',
      'How do reminders work?',
      'Prepare my visit',
    ],
    suggestedEs: [
      '¿Cómo añado un medicamento?',
      '¿Cómo funcionan los recordatorios?',
      'Prepara mi visita',
    ],
  ),
  ZaraContextId.pantryScan: ZaraPageContext(
    id: ZaraContextId.pantryScan,
    titleEn: 'Pantry · scan',
    titleEs: 'Despensa · escaneo',
    summaryEn:
        'Scan barcodes for gluten/allergen safety and keep a pantry list.',
    summaryEs:
        'Escanea códigos para seguridad sin gluten/alérgenos y tu despensa.',
    suggestedEn: [
      'How does barcode scanning work?',
      'What do the safety labels mean?',
      'Any patterns in my log?',
    ],
    suggestedEs: [
      '¿Cómo funciona el escaneo de códigos?',
      '¿Qué significan las etiquetas de seguridad?',
      '¿Algún patrón en mi registro?',
    ],
  ),
  ZaraContextId.insightsWidgets: ZaraPageContext(
    id: ZaraContextId.insightsWidgets,
    titleEn: 'Insights · widgets',
    titleEs: 'Datos · widgets',
    summaryEn: 'Customizable widgets: sleep, mood, weather, pressure and more.',
    summaryEs: 'Widgets personalizables: sueño, ánimo, clima, presión y más.',
    suggestedEn: [
      'How do I add a widget?',
      'Any patterns in my log?',
      'What changed?',
    ],
    suggestedEs: [
      '¿Cómo añado un widget?',
      '¿Algún patrón en mi registro?',
      '¿Qué cambió?',
    ],
  ),
  ZaraContextId.insightsAssessments: ZaraPageContext(
    id: ZaraContextId.insightsAssessments,
    titleEn: 'Insights · assessments',
    titleEs: 'Datos · evaluaciones',
    summaryEn: 'Short standard questionnaires you can track over time.',
    summaryEs: 'Cuestionarios estándar cortos para seguir en el tiempo.',
    suggestedEn: [
      'What are assessments for?',
      'Prepare my visit',
      'What changed?',
    ],
    suggestedEs: [
      '¿Para qué sirven las evaluaciones?',
      'Prepara mi visita',
      '¿Qué cambió?',
    ],
  ),
  ZaraContextId.careReport: ZaraPageContext(
    id: ZaraContextId.careReport,
    titleEn: 'Care · report',
    titleEs: 'Cuidado · informe',
    summaryEn: 'Doctor-ready reports and exports from your own log.',
    summaryEs: 'Informes para tu médico y exportaciones de tu registro.',
    suggestedEn: [
      'How do I make a doctor report?',
      'Prepare my visit',
      'What changed?',
    ],
    suggestedEs: [
      '¿Cómo hago un informe para mi médico?',
      'Prepara mi visita',
      '¿Qué cambió?',
    ],
  ),
  ZaraContextId.connections: ZaraPageContext(
    id: ZaraContextId.connections,
    titleEn: 'Connections',
    titleEs: 'Conexiones',
    summaryEn:
        'Import sleep and health data from your devices, honestly labelled.',
    summaryEs:
        'Importa sueño y datos de salud de tus dispositivos, con etiquetas honestas.',
    suggestedEn: [
      'How do connections work?',
      'Is my data private?',
      'Any patterns in my log?',
    ],
    suggestedEs: [
      '¿Cómo funcionan las conexiones?',
      '¿Mis datos son privados?',
      '¿Algún patrón en mi registro?',
    ],
  ),
  ZaraContextId.general: ZaraPageContext(
    id: ZaraContextId.general,
    titleEn: 'Zebra Guardian',
    titleEs: 'Zebra Guardian',
    summaryEn: 'Ask about the app or your own log. I answer on this phone.',
    summaryEs:
        'Pregunta sobre la app o tu registro. Respondo en este teléfono.',
    suggestedEn: ['What can you do?', 'What changed?', 'Prepare my visit'],
    suggestedEs: ['¿Qué puedes hacer?', '¿Qué cambió?', 'Prepara mi visita'],
  ),
};

/// Context lookup that never throws: an unknown/missing id falls
/// back to the general context instead of crashing the bubble.
ZaraPageContext zaraContextFor(ZaraContextId id) =>
    kZaraContexts[id] ?? kZaraContexts[ZaraContextId.general]!;

/// Context stack: the most recently reported page/card wins, and
/// popping it restores the one underneath (tab under a pushed page).
final List<(Object, ZaraPageContext)> _zaraContextStack = [];

final ValueNotifier<ZaraPageContext> zaraCurrentContext =
    ValueNotifier<ZaraPageContext>(zaraContextFor(ZaraContextId.general));

void _publishZaraContext() {
  final next = _zaraContextStack.isEmpty
      ? zaraContextFor(ZaraContextId.general)
      : _zaraContextStack.last.$2;
  void apply() {
    // Skip a stale publish: if the stack moved on after this was
    // scheduled, the newer publish owns the value.
    final current = _zaraContextStack.isEmpty
        ? zaraContextFor(ZaraContextId.general)
        : _zaraContextStack.last.$2;
    if (!identical(current, next)) return;
    if (zaraCurrentContext.value.id != next.id) {
      zaraCurrentContext.value = next;
    }
  }

  // Publish synchronously outside the build phase so a tap right
  // after navigation never reads a stale context; during build,
  // defer to post-frame (notifying listeners mid-build is illegal).
  if (WidgetsBinding.instance.schedulerPhase == SchedulerPhase.idle) {
    apply();
  } else {
    WidgetsBinding.instance.addPostFrameCallback((_) => apply());
  }
}

/// Registers [id] as the current context; keep the token and pass
/// it to [unregisterZaraContext] when the page/card goes away.
Object registerZaraContext(ZaraContextId id) {
  final token = Object();
  _zaraContextStack.add((token, zaraContextFor(id)));
  _publishZaraContext();
  return token;
}

void unregisterZaraContext(Object token) {
  _zaraContextStack.removeWhere((e) => identical(e.$1, token));
  _publishZaraContext();
}

/// Atomically swaps the context behind [token] (no flicker through
/// the context underneath when a page changes its own id).
void _replaceZaraContext(Object token, ZaraContextId id) {
  final index = _zaraContextStack.indexWhere((e) => identical(e.$1, token));
  if (index < 0) {
    _zaraContextStack.add((token, zaraContextFor(id)));
  } else {
    _zaraContextStack[index] = (token, zaraContextFor(id));
  }
  _publishZaraContext();
}

/// Reports [id] as the current Zara context while mounted.
class ZaraContextReporter extends StatefulWidget {
  const ZaraContextReporter({super.key, required this.id, required this.child});

  final ZaraContextId id;
  final Widget child;

  @override
  State<ZaraContextReporter> createState() => _ZaraContextReporterState();
}

class _ZaraContextReporterState extends State<ZaraContextReporter> {
  Object? _token;

  @override
  void initState() {
    super.initState();
    _token = registerZaraContext(widget.id);
  }

  @override
  void didUpdateWidget(ZaraContextReporter old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id && _token != null) {
      _replaceZaraContext(_token!, widget.id);
    }
  }

  @override
  void dispose() {
    if (_token != null) unregisterZaraContext(_token!);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Lowercase + strip accents/punctuation so keyword matching works
/// the same for "conexiones", "¿Qué cambió?" and "que cambio".
String _normalizeQuestion(String question) {
  const accents = {
    'á': 'a',
    'à': 'a',
    'é': 'e',
    'è': 'e',
    'í': 'i',
    'ì': 'i',
    'ó': 'o',
    'ò': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'ñ': 'n',
  };
  final buffer = StringBuffer();
  for (final rune in question.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(accents[char] ?? char);
  }
  return buffer
      .toString()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// Deterministic app-help answers. Returns null when the question
/// is about the user's logged data, so the caller can route it to
/// [ZaraAssistant] instead.
///
/// Routing order matters (Grok M2/M3): a recommendation/diagnosis
/// request is refused first; then explicit logged-data intent
/// ("doctor visit", "what helped", "my import…", "did I take…")
/// wins over topic keywords, unless the question is an explicit
/// how-to for a feature ("how do I import…?"). Topic keywords are
/// matched on the accent-stripped question, so Spanish chips like
/// "¿Cómo funcionan las conexiones?" route correctly.
///
/// Platform differences are labelled in the answer (Tony parity
/// ruling): layout/copy/flow are identical, but where Android and
/// iOS genuinely differ the answer says "Android: …" / "iOS: …"
/// for the current platform (both, on other platforms).
String? zaraHelpAnswer(
  String question,
  ZaraPageContext context,
  bool es, {
  ZaraPlatform? platform,
}) {
  final plat = platform ?? ZaraPlatform.current;
  final q = _normalizeQuestion(question);
  String t(String en, String esText) => es ? esText : en;
  bool has(List<String> words) => words.any(q.contains);

  /// Labelled platform difference, in the answer's language.
  String platNote(
    String androidEn,
    String iosEn,
    String androidEs,
    String iosEs,
  ) {
    final android = es ? androidEs : androidEn;
    final ios = es ? iosEs : iosEn;
    return switch (plat) {
      ZaraPlatform.android => ' Android: $android',
      ZaraPlatform.ios => ' iOS: $ios',
      ZaraPlatform.other => ' Android: $android iOS: $ios',
    };
  }

  // 1) Diagnosis / dosing recommendation: always refused, even
  //    when phrased with data words around it.
  if (has([
    'diagnos',
    'should i take',
    'what dose should',
    'which dose',
    'dose should i',
    'recommend',
    'debo tomar',
    'deberia tomar',
    'que dosis debo',
    'recomienda',
    'recomiendas',
  ])) {
    return t(
      'I do not diagnose or suggest doses. I can summarize your own log '
          'to take to your clinician: try "Prepare my visit".',
      'No diagnostico ni sugiero dosis. Puedo resumir tu registro para '
          'tu médico: prueba "Prepara mi visita".',
    );
  }

  // 2) Explicit logged-data intent beats topic keywords, unless
  //    it is a feature how-to ("how do I import…?" is help;
  //    "what did my import show?" is data).
  final howToFeature = RegExp(
    r'\b(how do i|how can i|how to|where do i|como puedo|como|donde)\b.*'
    r'\b(add|create|make|export|import|connect|scan|log|share|back up|'
    r'backup|turn on|change|set up|anado|anadir|creo|crear|hago|hacer|'
    r'exporto|exportar|importo|importar|conecto|conectar|escaneo|'
    r'escanear|registro|registrar|comparto|compartir|activo|activar|'
    r'cambio|cambiar|configuro|configurar)\b',
  ).hasMatch(q);
  final dataIntent = has([
    'prepare my visit',
    'prepara mi visita',
    'doctor visit',
    'visita al medico',
    'visita con mi medico',
    'appointment summary',
    'resumen para mi medico',
    'what helped',
    'helped my',
    'helped me',
    'was helpful',
    'que me ayudo',
    'me ayudo',
    'ayudaron',
    'what changed',
    'que cambio',
    'any patterns',
    'pattern in my',
    'patterns in my',
    'algun patron',
    'patron en mi',
    'patrones en mi',
    'trend',
    'tendencia',
    'correlation',
    'correlacion',
    'my import',
    'imported',
    'import show',
    'datos importados',
    'que importe',
    'did i',
    'have i taken',
    'when did i',
    'how often',
    'how many times',
    'cuantas veces',
    'average',
    'promedio',
    'last night',
    'anoche',
    'last week',
    'la semana pasada',
    'yesterday',
    'ayer',
    'tome mi',
    'my sleep data',
    'my symptoms',
    'mis sintomas',
    'how is my',
    'como va mi',
    'como estan mis',
    'show my',
    'list my',
    'what is my',
    'what are my',
    'when is my',
    'when was my',
    'my reminders',
    'my medication',
    'my medicines',
    'my sleep',
    'my weather',
    'my patterns',
    'my report',
    'my scans',
    'my tasks',
    'muestra mi',
    'muestra mis',
    'cual es mi',
    'cuando es mi',
    'mis recordatorios',
    'mi medicamento',
    'mis medicamentos',
    'mi sueno',
    'mis patrones',
    'mi informe',
    'mis tareas',
  ]);
  if (dataIntent && !howToFeature) return null;

  // 3) Topics. Order: specific surfaces before generic words.
  if (has([
    'voice',
    'dictat',
    'speak',
    'voz',
    'dictar',
    'hablar',
    'microfono',
    'microphone',
  ])) {
    return t(
          'Tap the mic or "Tap to dictate", speak until you press Stop, and '
              'the full transcript is kept and parsed only after Stop. '
              'The app asks for on-device recognition only; if it is not '
              'available for your language, typing always works.',
          'Toca el micrófono, habla hasta pulsar Detener y la transcripción '
              'completa se guarda y se procesa solo al detener. La app pide '
              'reconocimiento solo en el dispositivo; si no está disponible '
              'para tu idioma, escribir siempre funciona.',
        ) +
        platNote(
          'the microphone permission is asked the first time you dictate; '
              'on-device recognition depends on the language pack on the phone.',
          'microphone and speech-recognition permissions are asked the first '
              'time you dictate; on-device recognition depends on the '
              'language support on the phone.',
          'el permiso de micrófono se pide la primera vez que dictas; el '
              'reconocimiento en el dispositivo depende del paquete de '
              'idioma del teléfono.',
          'los permisos de micrófono y reconocimiento de voz se piden la '
              'primera vez que dictas; el reconocimiento en el dispositivo '
              'depende del soporte de idioma del teléfono.',
        );
  }
  if (has([
    'connect',
    'conexion',
    'conexiones',
    'conect',
    'health connect',
    'healthkit',
    'apple health',
    'import',
    'importar',
    'sync',
    'sincroniz',
    'watch',
    'reloj',
    'wearable',
  ])) {
    return t(
          'Open Connections from Care > Connections or Profile > Connections (same page/state). It shows each source honestly: what it can import, last '
              'sync and errors. Today that is file/paste import of an export '
              'from the source app; I never ask for your device password and '
              'never fake a live sync.',
          'Conexiones muestra cada fuente con honestidad: qué importa, última '
              'sincronización y errores. Hoy es importación por archivo o '
              'pegado de una exportación de la app de origen; nunca pido tu '
              'contraseña ni finjo una sincronización en vivo.',
        ) +
        platNote(
          'export from Health Connect (or the wearable app) and import the '
              'file here; there is no direct Health Connect sync yet.',
          'HealthKit / Apple Health is not connected in this build yet, so '
              'there is no Apple Health sync; import an export file from the '
              'source app if it offers one.',
          'exporta desde Health Connect (o la app del reloj) e importa el '
              'archivo aquí; aún no hay sincronización directa con Health Connect.',
          'HealthKit / Apple Health aún no está conectado en esta versión, '
              'así que no hay sincronización con Apple Health; importa un '
              'archivo de exportación de la app de origen si lo ofrece.',
        );
  }
  if (has([
    'backup',
    'back up',
    'copia de seguridad',
    'respaldo',
    'restore',
    'restaurar',
    'new phone',
    'telefono nuevo',
  ])) {
    return t(
          'In Care, make a password-encrypted backup file and keep it where '
              'you choose; restore it on the new phone with the same '
              'password. The automatic system backup does not carry your '
              'log, so this file is the restore path.',
          'En Cuidado, crea un archivo de copia cifrado con contraseña y '
              'guárdalo donde elijas; restáuralo en el teléfono nuevo con la '
              'misma contraseña. La copia automática del sistema no lleva tu '
              'registro, así que este archivo es la vía de restauración.',
        ) +
        platNote(
          'Android auto-backup is off for this app; the backup file leaves '
              'only through the share sheet, to a destination you pick.',
          'your log is excluded from iCloud/device backup; the backup file '
              'leaves only through the share sheet, to a destination you pick.',
          'la copia automática de Android está desactivada para esta app; el '
              'archivo solo sale por la hoja de compartir, a un destino que elijas.',
          'tu registro está excluido de la copia de iCloud/dispositivo; el '
              'archivo solo sale por la hoja de compartir, a un destino que elijas.',
        );
  }
  if (has([
    'home screen widget',
    'home-screen widget',
    'widget de pantalla',
    'widgets de pantalla',
    'pantalla de inicio',
  ])) {
    return t(
          'Home-screen widgets show glanceable tiles (streak, next med, '
              'quick log) from your own log.',
          'Los widgets de pantalla de inicio muestran datos rápidos (racha, '
              'siguiente medicamento, registro rápido) de tu registro.',
        ) +
        platNote(
          'add them from the launcher widget picker; tapping a tile opens '
              'the matching screen.',
          'there is no iOS home-screen widget yet; the in-app Insights '
              'widgets work the same on both platforms.',
          'añádelos desde el selector de widgets del lanzador; tocar una '
              'tarjeta abre la pantalla correspondiente.',
          'aún no hay widget de pantalla de inicio en iOS; los widgets '
              'dentro de la app en Datos funcionan igual en ambas plataformas.',
        );
  }
  if (has([
    'notification',
    'notificacion',
    'reminder',
    'recordatorio',
    'alarm',
    'alarma',
  ])) {
    return t(
          'Reminders are a saved preference on each medication today; '
              'scheduled notifications are not wired up yet on either '
              'platform, so check the due list on Today. I never suggest '
              'doses; you enter your own schedule.',
          'Hoy los recordatorios son una preferencia guardada en cada '
              'medicamento; las notificaciones programadas aún no están '
              'activadas en ninguna plataforma, así que revisa la lista de '
              'pendientes en Hoy. Nunca sugiero dosis; tú introduces tu horario.',
        ) +
        platNote(
          'saving a medication with reminders on asks the Android '
              'notification permission (Android 13+), ready for when '
              'scheduling lands.',
          'no notification permission is asked yet, because there is no '
              'iOS notification scheduling in this build.',
          'guardar un medicamento con recordatorios pide el permiso de '
              'notificaciones de Android (Android 13+), listo para cuando '
              'llegue la programación.',
          'aún no se pide permiso de notificaciones, porque esta versión no '
              'programa notificaciones en iOS.',
        );
  }
  if (has([
        'medication',
        'medicine',
        'medicamento',
        'medicacion',
        'pastilla',
      ]) ||
      (has(['dose', 'dosis']) && howToFeature)) {
    return t(
      'In Medication, tap "Add medication" for the wizard: name, form, '
          'dose, times and notes like "with food". You enter your own '
          'schedule; I never suggest doses. Ask me about reminders for '
          'how notifications work today.',
      'En Medicación, toca "Añadir medicamento": nombre, forma, dosis, '
          'horas y notas como "con comida". Tú introduces tu horario; '
          'yo nunca sugiero dosis. Pregúntame por los recordatorios para '
          'saber cómo funcionan hoy las notificaciones.',
    );
  }
  if (has(['dose', 'dosage', 'dosis'])) {
    return t(
      'I do not diagnose or suggest doses. I can summarize your own log '
          'to take to your clinician: try "Prepare my visit".',
      'No diagnostico ni sugiero dosis. Puedo resumir tu registro para '
          'tu médico: prueba "Prepara mi visita".',
    );
  }
  if (has(['task', 'tarea'])) {
    return t(
      'On Today, tap "Add task" for quick adds (water, medication, walk, '
          'rest) or create your own. Tap a task circle to mark it done.',
      'En Hoy, toca "Añadir tarea" para accesos rápidos o crea la tuya. '
          'Toca el círculo para marcarla hecha.',
    );
  }
  if (has([
    'scan',
    'barcode',
    'pantry',
    'label',
    'escane',
    'codigo',
    'despensa',
    'etiqueta',
    'camara',
    'camera',
  ])) {
    return t(
          'Scan a barcode from Today or Pantry and I check ingredients against '
              'your allergens, including gluten. Labels say safe, caution or '
              'avoid with the reason shown; when data is missing I say so '
              'instead of guessing.',
          'Escanea un código desde Hoy o Despensa y reviso los ingredientes '
              'contra tus alérgenos, incluido el gluten. Las etiquetas dicen '
              'seguro, precaución o evitar, con el motivo; si faltan datos, lo digo.',
        ) +
        platNote(
          'the camera permission is asked when you first scan or take a photo.',
          'the camera permission is asked when you first scan or take a '
              'photo, and the photo-library permission only if you choose a '
              'photo instead.',
          'el permiso de cámara se pide la primera vez que escaneas o haces una foto.',
          'el permiso de cámara se pide la primera vez que escaneas o haces '
              'una foto, y el de la fototeca solo si eliges una foto.',
        );
  }
  if (has([
    'widget',
    'assessment',
    'questionnaire',
    'evaluaci',
    'cuestionario',
  ])) {
    return t(
      'In Insights, "Add widgets" lets you add, remove and reorder cards '
          'like sleep, mood and weather — the same in-app widgets on '
          'Android and iOS. Assessments are short standard questionnaires '
          '(for example WHO-5) saved locally so you and your clinician '
          'can see trends; they are not a diagnosis.',
      'En Datos, "Añadir widgets" permite añadir, quitar y reordenar '
          'tarjetas como sueño, ánimo y clima: los mismos widgets dentro '
          'de la app en Android e iOS. Las evaluaciones son cuestionarios '
          'estándar cortos guardados localmente para ver tendencias; no '
          'son un diagnóstico.',
    );
  }
  if (has(['share', 'compartir', 'send my', 'enviar mi'])) {
    return t(
          'Sharing always goes through the system share sheet, only when '
              'you tap share, with exactly the file or summary you picked. '
              'Nothing is sent in the background.',
          'Compartir siempre pasa por la hoja de compartir del sistema, '
              'solo cuando tocas compartir, con exactamente el archivo o '
              'resumen que elegiste. Nada se envía en segundo plano.',
        ) +
        platNote(
          'the Android share sheet lists your apps; you pick the destination.',
          'the iOS share sheet lists your apps and actions (for example '
              'Files or AirDrop when available); you pick the destination.',
          'la hoja de compartir de Android muestra tus apps; tú eliges el destino.',
          'la hoja de compartir de iOS muestra tus apps y acciones (por '
              'ejemplo Archivos o AirDrop cuando están disponibles); tú '
              'eliges el destino.',
        );
  }
  if (has(['report', 'export', 'informe', 'exportar'])) {
    return t(
      'In Care, build a doctor report (PDF) or export CSV from your own '
          'log, then share it through the system share sheet. Edit, '
          'delete, history, the basic report and CSV are never locked. '
          'Ask me "Prepare my visit" for a plain summary first.',
      'En Cuidado, crea un informe para tu médico (PDF) o exporta CSV '
          'desde tu registro y compártelo por la hoja de compartir del '
          'sistema. Editar, borrar, historial, informe básico y CSV '
          'nunca se bloquean. Pídeme "Prepara mi visita" para un resumen primero.',
    );
  }
  if (has([
    'permission',
    'permiso',
    'location',
    'ubicacion',
    'photo library',
    'fototeca',
    'galeria',
    'gallery',
  ])) {
    return t(
          'Permissions are asked only when you use the feature: camera for '
              'scanning/photos, microphone for dictation, and approximate '
              'location only if you turn on weather by location (rounded '
              'before sending). You can change them any time in system '
              'settings.',
          'Los permisos se piden solo cuando usas la función: cámara para '
              'escanear/fotos, micrófono para dictar y ubicación aproximada '
              'solo si activas el clima por ubicación (redondeada antes de '
              'enviar). Puedes cambiarlos en los ajustes del sistema.',
        ) +
        platNote(
          'Settings → Apps → Zebra Guardian → Permissions.',
          'Settings → Zebra Guardian, then the permission you want to change.',
          'Ajustes → Aplicaciones → Zebra Guardian → Permisos.',
          'Ajustes → Zebra Guardian, y luego el permiso que quieras cambiar.',
        );
  }
  if (has([
    'private',
    'privacy',
    'data leave',
    'cloud',
    'privad',
    'nube',
    'mis datos',
    'my data',
  ])) {
    return t(
          'Your log stays on this phone, encrypted. I answer on-device and '
              'only use a context label like "${context.title(es)}" to suggest '
              'questions; no health data leaves the phone for me. The only '
              'network calls are the ones you start — a barcode lookup, or '
              'coarse weather if you turned it on — and they are listed in '
              'the privacy ledger in Profile.',
          'Tu registro queda en este teléfono, cifrado. Respondo en el '
              'dispositivo y solo uso una etiqueta de contexto como '
              '"${context.title(es)}"; ningún dato de salud sale del teléfono '
              'por mí. Las únicas llamadas de red son las que tú inicias: '
              'buscar un código o el clima aproximado si lo activaste, y '
              'están en el registro de privacidad en Perfil.',
        ) +
        platNote(
          'Android auto-backup is off for this app, so the log is not '
              'copied to Google backup either.',
          'the log is excluded from iCloud/device backup, so it is not '
              'copied to iCloud either.',
          'la copia automática de Android está desactivada para esta app, '
              'así que el registro tampoco se copia a la copia de Google.',
          'el registro está excluido de la copia de iCloud/dispositivo, '
              'así que tampoco se copia a iCloud.',
        );
  }
  if (has([
    'log a symptom',
    'log symptom',
    'registrar un sintoma',
    'registrar sintomas',
  ])) {
    return t(
      'In Log, pick a symptom group, tap symptoms to select several, then '
          '"Log N symptoms". Or use voice: speak until Stop and I parse '
          'the whole transcript, then show a result card you can edit.',
      'En Registrar, elige un grupo, toca varios síntomas y luego '
          '"Registrar N síntomas". O usa la voz: habla hasta Detener y '
          'proceso todo, con una tarjeta de resultado editable.',
    );
  }
  if (has(['what can you do', 'que puedes', 'que sabes hacer']) ||
      RegExp(r'\b(help|ayuda)\b').hasMatch(q)) {
    return t(
      'Here (${context.title(es)}): ${context.summary(es)} '
          'Ask me how something works, or about your log: '
          '"What changed?", "Any patterns?", "Prepare my visit".',
      'Aquí (${context.title(es)}): ${context.summary(es)} '
          'Pregúntame cómo funciona algo o sobre tu registro: '
          '"¿Qué cambió?", "¿Algún patrón?", "Prepara mi visita".',
    );
  }
  return null;
}

/// Zara's canon face, cropped from the layered artwork (head +
/// ears + blink lids), gently pulsing/bobbing unless reduced
/// motion is on. Face only: no generic zebra, no body.
class ZaraFace extends StatefulWidget {
  const ZaraFace({super.key, this.size = 56, this.reducedMotion});

  final double size;

  /// Test/caller override; null follows the platform setting.
  final bool? reducedMotion;

  @override
  State<ZaraFace> createState() => _ZaraFaceState();
}

class _ZaraFaceState extends State<ZaraFace>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  /// Bounded ambient program (like ZaraAlive): pulse/blink/bob for
  /// about 40 seconds after appearing, then settle to stillness.
  /// Calm, battery-friendly, and test-friendly.
  Timer? _settleTimer;

  /// Last motion setting acted on. didChangeDependencies fires for
  /// *any* inherited change (theme, locale, text scale…); only a
  /// real motion change may restart the ambient program.
  bool? _motionApplied;

  bool _motionOn(BuildContext context) =>
      !(widget.reducedMotion ?? prefersReducedMotion(context));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _applyMotion(_motionOn(context));
  }

  @override
  void didUpdateWidget(ZaraFace old) {
    super.didUpdateWidget(old);
    if (old.reducedMotion != widget.reducedMotion) {
      _applyMotion(_motionOn(context));
    }
  }

  void _applyMotion(bool motionOn) {
    if (_motionApplied == motionOn) return;
    _motionApplied = motionOn;
    if (motionOn) {
      if (!_controller.isAnimating) _controller.repeat();
      _settleTimer?.cancel();
      _settleTimer = Timer(const Duration(seconds: 40), () {
        if (mounted) _controller.stop();
      });
    } else {
      _settleTimer?.cancel();
      _controller.stop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // No ambient animation (or battery use) while backgrounded.
    if (state != AppLifecycleState.resumed) {
      _controller.stop();
    } else if (_motionApplied == true && _settleTimer?.isActive == true) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _settleTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _layer(String name, double scale, {double opacity = 1}) {
    // View.devicePixelRatio, not MediaQuery: reading MediaQuery
    // here would rebuild (and once restarted) the face on every
    // MediaQuery change, including the keyboard opening.
    final dpr = View.of(context).devicePixelRatio;
    return Positioned(
      left: -20 * scale,
      top: -30 * scale,
      width: 682 * scale,
      height: 1248 * scale,
      child: Opacity(
        opacity: opacity,
        child: Image.asset(
          'assets/mascot/zara/$name',
          fit: BoxFit.fill,
          cacheWidth: math.max(1, (682 * scale * dpr).round()),
          // Asset failure must not leave an invisible bubble:
          // show a plain marker instead of shrinking to nothing.
          errorBuilder: (context, error, stack) => Icon(
            Icons.pets_outlined,
            size: widget.size * 0.6,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    // Head layer alpha bbox is x 33..471, y 46..637 on a 682x1248
    // canvas; crop a 470px square around the face.
    final scale = size / 470;
    Widget face(double blink) => ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            _layer('layer_ear_far.png', scale),
            _layer('layer_head.png', scale),
            if (blink > 0) _layer('ov_lids_closed.png', scale, opacity: blink),
            _layer('layer_ear_near.png', scale),
          ],
        ),
      ),
    );
    if (!_motionOn(context)) return face(0);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final pulse = 1 + 0.035 * math.sin(2 * math.pi * t);
        final bob = 1.6 * math.sin(2 * math.pi * t + 0.6);
        // One soft blink per cycle.
        final blinkPhase = (t - 0.72).abs();
        final blink = blinkPhase < 0.025 ? 1 - blinkPhase / 0.025 : 0.0;
        return Transform.translate(
          offset: Offset(0, bob),
          child: Transform.scale(scale: pulse, child: face(blink)),
        );
      },
    );
  }
}

/// Safe drag bounds for the bubble in the current overlay size.
class _BubbleBounds {
  const _BubbleBounds({
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    required this.width,
  });

  final double minX;
  final double maxX;
  final double minY;
  final double maxY;
  final double width;

  Offset clamp(Offset pos) => Offset(
    pos.dx.clamp(minX, math.max(minX, maxX)),
    pos.dy.clamp(minY, math.max(minY, maxY)),
  );
}

/// Tracks popup routes (dialogs, bottom sheets, menus) on the
/// app Navigator so the bubble can hide while one is open.
///
/// The bubble lives in a raw [OverlayEntry] in the Navigator's
/// overlay, below routes pushed later: a dialog's barrier blocks
/// its pointer input, but nothing blocks its semantics, so a
/// screen-reader user could still activate it and stack a Zara
/// sheet over the dialog. Register this observer in
/// `MaterialApp.navigatorObservers` (main.dart does) and the
/// host removes the bubble — pointer and semantics — whenever
/// any popup route is on the stack, including a page pushed
/// from inside the Zara sheet. Identical on Android and iOS.
class ZaraRouteObserver extends NavigatorObserver {
  final List<Route<dynamic>> _routes = [];
  NavigatorState? _navigator;
  VoidCallback? _onChanged;

  Route<dynamic>? get topRoute => _routes.isEmpty ? null : _routes.last;

  /// Hide only while a popup is the top route. A page pushed
  /// over a popup (e.g. Help) is a normal page: the bubble
  /// rearranges above it instead of disappearing (Grok H1).
  bool get hasPopupRoute => topRoute is PopupRoute;

  void _notify() => _onChanged?.call();

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (navigator != _navigator) {
      // A new Navigator (app restart, next widget test): routes
      // from the old one must not keep the bubble hidden.
      _routes.clear();
      _navigator = navigator;
    }
    _routes
      ..remove(route)
      ..add(route);
    _notify();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _notify();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _notify();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = oldRoute == null ? -1 : _routes.indexOf(oldRoute);
    if (index >= 0 && newRoute != null) {
      _routes[index] = newRoute;
    } else if (newRoute != null) {
      _routes.add(newRoute);
    }
    _notify();
  }
}

/// The one observer instance the app registers; see
/// [ZaraRouteObserver].
final zaraRouteObserver = ZaraRouteObserver();

/// Top-bar Zara (v48, Tony): sits left of the help (?) icon in
/// the app bar AND the floating bubble is retained (default
/// top, draggable). Both open the same context-aware sheet.
/// 48dp target, tooltip + semantics label EN/ES.
class ZaraTopBarButton extends StatelessWidget {
  const ZaraTopBarButton({super.key, required this.repository});
  final LogRepository repository;

  @override
  Widget build(BuildContext context) {
    final es = context.appLanguage == AppLanguage.spanish;
    final strings = ZaraBubbleStrings.of(es);
    return ValueListenableBuilder<ZaraPageContext>(
      valueListenable: zaraCurrentContext,
      builder: (context, pageContext, _) {
        final label = strings.bubbleLabel(pageContext.title(es));
        return Semantics(
          container: true,
          button: true,
          label: label,
          child: IconButton(
            key: const ValueKey('zara-top-bar-button'),
            tooltip: label,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const ZaraFace(size: 32),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) =>
                  ZaraSheet(repository: repository, pageContext: pageContext),
            ),
          ),
        );
      },
    );
  }
}

/// Host that overlays the draggable Zara bubble on [child].
///
/// The bubble itself lives in the Navigator overlay (see library
/// doc); the host additionally owns the app-switcher privacy
/// cover, which must sit above *everything* including dialogs,
/// so it is rendered here, above [child].
class ZaraBubbleHost extends StatefulWidget {
  const ZaraBubbleHost({
    super.key,
    required this.repository,
    required this.child,
    this.navigatorKey,
    this.visible = true,
  });

  final LogRepository repository;
  final Widget child;
  final GlobalKey<NavigatorState>? navigatorKey;
  final bool visible;

  @override
  State<ZaraBubbleHost> createState() => _ZaraBubbleHostState();
}

class _ZaraBubbleHostState extends State<ZaraBubbleHost>
    with WidgetsBindingObserver {
  static const double _bubbleSize = 56;
  static const double _tabWidth = 48; // 48dp minimum target
  static const double _margin = 16;

  /// Bottom reserve so the bubble never covers the bottom
  /// navigation bar (80dp) plus a margin, on either platform.
  static const double _bottomReserve = 96;

  OverlayEntry? _entry;
  bool _syncScheduled = false;
  int _entryRetries = 0;
  bool _sheetOpen = false;
  bool _covered = false;
  bool _hidden = false;

  /// v48: while the page scrolls the bubble leaves the stage
  /// entirely, so it can never cover a button the user is
  /// scrolling to (Tony screenshot: bubble over Connect). When
  /// scrolling stops it returns as the minimized edge tab, not
  /// the full bubble; one tap on the tab brings Zara back.
  bool _scrolling = false;
  bool _focused = false;
  final FocusNode _focusNode = FocusNode(debugLabel: 'zara-bubble');

  /// Position as edge + vertical fraction, so rotation/resize
  /// keeps the bubble on the same edge at the same relative
  /// height instead of stranding it at stale absolute offsets.
  bool _onRight = true;

  /// v48 final placement (Tony): default at the TOP, just
  /// below the app bar next to the help icon area, draggable
  /// with edge snap — never down over the bottom nav.
  double _yFraction = 0;

  /// Absolute position while a drag is in flight.
  Offset? _dragPos;

  /// Latest layout bounds/position, for gesture callbacks (which
  /// may hold a stale build closure).
  _BubbleBounds? _bounds;
  Offset _lastPos = Offset.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    zaraRouteObserver._onChanged = _handleRouteChange;
    _scheduleEntrySync();
  }

  void _handleRouteChange() {
    if (zaraRouteObserver.hasPopupRoute) _focusNode.unfocus();
    // Grok H1 regression: the entry was inserted once, below
    // every route pushed later, so pushed pages covered the
    // bubble. Rearrange it to the top on every route change;
    // _buildBubbleOverlay still hides it while a popup is top.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final entry = _entry;
      final overlay =
          widget.navigatorKey?.currentState?.overlay ??
          Navigator.maybeOf(context)?.overlay;
      if (entry != null && overlay != null) {
        try {
          overlay.rearrange([entry], below: entry);
        } catch (_) {
          // Overlay teardown race; next route change retries.
        }
      }
      _refreshEntry();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Language/theme/text-scale changes rebuild the host; push
    // them into the overlay entry (it has its own element tree).
    _entry?.markNeedsBuild();
  }

  @override
  void didUpdateWidget(ZaraBubbleHost old) {
    super.didUpdateWidget(old);
    if (!widget.visible) {
      _removeEntry();
    } else if (!old.visible ||
        old.repository != widget.repository ||
        old.navigatorKey != widget.navigatorKey) {
      _entryRetries = 0;
      _scheduleEntrySync();
      _entry?.markNeedsBuild();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (zaraRouteObserver._onChanged == _handleRouteChange) {
      zaraRouteObserver._onChanged = null;
    }
    _removeEntry();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // App-switcher / recents privacy cover: anything but resumed
    // (inactive is where the iOS snapshot is taken) covers the
    // whole app, dialogs included. The bubble hides too.
    final covered = state != AppLifecycleState.resumed;
    if (covered == _covered) return;
    if (covered) _focusNode.unfocus();
    if (mounted) setState(() => _covered = covered);
    _entry?.markNeedsBuild();
  }

  void _scheduleEntrySync() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      _syncEntry();
    });
  }

  void _syncEntry() {
    if (!mounted) return;
    if (!widget.visible) {
      _removeEntry();
      return;
    }
    if (_entry != null) {
      _entry!.markNeedsBuild();
      return;
    }
    // In the app shell the host wraps the Navigator, so the
    // overlay comes from the navigator key; in tests/pages the
    // host may sit inside a Navigator, where the ancestor is it.
    final overlay =
        widget.navigatorKey?.currentState?.overlay ??
        Navigator.maybeOf(context)?.overlay;
    if (overlay == null) {
      // Navigator not mounted yet (first frame): retry a bounded
      // number of frames rather than spinning forever.
      if (++_entryRetries <= 30) _scheduleEntrySync();
      return;
    }
    _entryRetries = 0;
    final entry = OverlayEntry(
      opaque: false,
      maintainState: true,
      builder: _buildBubbleOverlay,
    );
    _entry = entry;
    overlay.insert(entry);
  }

  void _removeEntry() {
    final entry = _entry;
    _entry = null;
    if (entry == null) return;
    // Teardown order is not guaranteed: the Navigator/Overlay may
    // unmount before this host, in which case remove() has
    // nothing left to remove. Never let cleanup throw.
    try {
      entry.remove();
    } catch (_) {
      // Overlay already gone; the entry went with it.
    }
    try {
      entry.dispose();
    } catch (_) {
      // Already disposed by the overlay teardown.
    }
  }

  void _refreshEntry() {
    // Scroll notifications can fire during layout (idle
    // ballistic); marking the overlay dirty then schedules a
    // build mid-frame. Defer to post-frame in that phase.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _entry?.markNeedsBuild();
      });
    } else {
      _entry?.markNeedsBuild();
    }
  }

  void _openSheet(BuildContext overlayContext, ZaraPageContext pageContext) {
    // Sheet guard: one Zara sheet at a time, however the tap,
    // semantics activation and keyboard activation race.
    if (_sheetOpen || _covered || !overlayContext.mounted) return;
    _sheetOpen = true;
    // Keyboard focus must not stay on the bubble behind the
    // modal barrier.
    _focusNode.unfocus();
    showModalBottomSheet<void>(
      context: overlayContext,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          ZaraSheet(repository: widget.repository, pageContext: pageContext),
    ).whenComplete(() {
      _sheetOpen = false;
      _refreshEntry();
    });
  }

  /// Safe insets from whichever MediaQuery field carries them:
  /// viewPadding on a real notched device, padding where a host
  /// or test supplies the inset there. Taking the larger side
  /// can only keep the bubble further from the notch/home
  /// indicator, never closer.
  EdgeInsets _safePadding(MediaQueryData mq) => EdgeInsets.fromLTRB(
    math.max(mq.viewPadding.left, mq.padding.left),
    math.max(mq.viewPadding.top, mq.padding.top),
    math.max(mq.viewPadding.right, mq.padding.right),
    math.max(mq.viewPadding.bottom, mq.padding.bottom),
  );

  _BubbleBounds _boundsFor(MediaQueryData mq) {
    final size = mq.size;
    final pad = _safePadding(mq);
    final minX = pad.left + _margin;
    final maxX = size.width - _bubbleSize - pad.right - _margin;
    final minY = pad.top + _margin;
    // Above the bottom navigation AND the home indicator /
    // gesture bar: nav height + safe inset + margin. (v48:
    // max() let the bubble overlap the Care nav label when a
    // system inset pushed the nav up.)
    final bottom = _bottomReserve + pad.bottom;
    final maxY = size.height - _bubbleSize - bottom;
    return _BubbleBounds(
      minX: minX,
      maxX: math.max(minX, maxX),
      minY: minY,
      maxY: math.max(minY, maxY),
      width: size.width,
    );
  }

  Offset _positionFor(_BubbleBounds bounds, MediaQueryData mq) {
    if (_dragPos != null && !_hidden) return bounds.clamp(_dragPos!);
    final y =
        bounds.minY + (bounds.maxY - bounds.minY) * _yFraction.clamp(0, 1);
    if (_hidden) {
      // Collapsed edge tab, flush to the safe edge.
      final safe = _safePadding(mq);
      final x = _onRight ? mq.size.width - safe.right - _tabWidth : safe.left;
      return Offset(x, y);
    }
    return Offset(_onRight ? bounds.maxX : bounds.minX, y);
  }

  void _endDrag() {
    final bounds = _bounds;
    final pos = _dragPos;
    _dragPos = null;
    if (bounds != null && pos != null) {
      _onRight = pos.dx + _bubbleSize / 2 >= bounds.width / 2;
      final range = bounds.maxY - bounds.minY;
      _yFraction = range <= 0
          ? 1
          : ((pos.dy - bounds.minY) / range).clamp(0, 1);
    }
    _refreshEntry();
  }

  Widget _buildBubbleOverlay(BuildContext overlayContext) {
    if (_covered || _scrolling) return const SizedBox.shrink();
    // A dialog/sheet/menu is open: leave the stage entirely so
    // neither pointer nor screen reader can reach the bubble
    // and stack a sheet over the popup (H1).
    if (zaraRouteObserver.hasPopupRoute) return const SizedBox.shrink();
    final mq = MediaQuery.of(overlayContext);
    // Keyboard up: get out of the way of the field and its
    // actions entirely, semantics included.
    if (mq.viewInsets.bottom > 0) return const SizedBox.shrink();
    final es = overlayContext.appLanguage == AppLanguage.spanish;
    final strings = ZaraBubbleStrings.of(es);
    final bounds = _boundsFor(mq);
    _bounds = bounds;
    final pos = _positionFor(bounds, mq);
    _lastPos = pos;
    return Positioned(
      left: pos.dx,
      top: pos.dy,
      child: ValueListenableBuilder<ZaraPageContext>(
        valueListenable: zaraCurrentContext,
        builder: (context, pageContext, _) {
          if (_hidden) return _buildTab(context, strings);
          return _buildBubble(context, strings, pageContext, es);
        },
      ),
    );
  }

  Widget _buildTab(BuildContext context, ZaraBubbleStrings strings) {
    void show() {
      _hidden = false;
      _refreshEntry();
    }

    return Semantics(
      // Own node, so the label/tap/custom action are what a
      // screen reader lands on (not the gesture detector's).
      container: true,
      button: true,
      label: strings.showBubble,
      onTap: show,
      customSemanticsActions: {
        CustomSemanticsAction(label: strings.showBubble): show,
      },
      child: ExcludeSemantics(
        child: GestureDetector(
          key: const ValueKey('zara-bubble-tab'),
          behavior: HitTestBehavior.opaque,
          onTap: show,
          child: Container(
            width: _tabWidth,
            height: _bubbleSize,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border.all(color: context.tokens.outline, width: 1.5),
              borderRadius: BorderRadius.horizontal(
                left: Radius.circular(_onRight ? 28 : 0),
                right: Radius.circular(_onRight ? 0 : 28),
              ),
            ),
            child: Icon(
              _onRight ? Icons.chevron_left : Icons.chevron_right,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBubble(
    BuildContext context,
    ZaraBubbleStrings strings,
    ZaraPageContext pageContext,
    bool es,
  ) {
    void open() => _openSheet(context, pageContext);
    void hide() {
      _hidden = true;
      _focusNode.unfocus();
      _dragPos = null;
      _refreshEntry();
    }

    void moveSide() {
      _onRight = !_onRight;
      _refreshEntry();
    }

    void moveUp() {
      _yFraction = (_yFraction - 0.25).clamp(0, 1);
      _refreshEntry();
    }

    void moveDown() {
      _yFraction = (_yFraction + 0.25).clamp(0, 1);
      _refreshEntry();
    }

    final theme = Theme.of(context);
    return Semantics(
      // Own node carrying label, tap and the hide/move custom
      // actions; the gesture/focus subtree below is excluded so
      // a screen reader sees exactly one bubble control.
      container: true,
      button: true,
      label: strings.bubbleLabel(pageContext.title(es)),
      onTap: open,
      customSemanticsActions: {
        CustomSemanticsAction(label: strings.hideBubble): hide,
        CustomSemanticsAction(label: strings.moveBubbleSide): moveSide,
        CustomSemanticsAction(label: strings.moveBubbleUp): moveUp,
        CustomSemanticsAction(label: strings.moveBubbleDown): moveDown,
      },
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focusNode,
          onFocusChange: (focused) {
            _focused = focused;
            _refreshEntry();
          },
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent &&
                (event.logicalKey == LogicalKeyboardKey.enter ||
                    event.logicalKey == LogicalKeyboardKey.space)) {
              open();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: GestureDetector(
            key: const ValueKey('zara-bubble'),
            behavior: HitTestBehavior.opaque,
            onTap: open,
            onLongPress: hide,
            onPanStart: (_) => _dragPos = _lastPos,
            onPanUpdate: (details) {
              final bounds = _bounds;
              if (bounds == null) return;
              _dragPos = bounds.clamp((_dragPos ?? _lastPos) + details.delta);
              _refreshEntry();
            },
            onPanEnd: (_) => _endDrag(),
            onPanCancel: _endDrag,
            child: Container(
              width: _bubbleSize,
              height: _bubbleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.surface,
                border: Border.all(
                  color: _focused
                      ? theme.colorScheme.primary
                      : context.tokens.outline,
                  width: _focused ? 3 : 1.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              // No key by context id: the face (and its ambient
              // animation) persists across page changes.
              child: const ZaraFace(size: _bubbleSize),
            ),
          ),
        ),
      ),
    );
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification is ScrollStartNotification ||
        notification is ScrollUpdateNotification) {
      if (!_scrolling) {
        _scrolling = true;
        _focusNode.unfocus();
        _refreshEntry();
      }
    } else if (notification is ScrollEndNotification && _scrolling) {
      _scrolling = false;
      // Return minimized: the edge tab covers far less than
      // the full bubble and never sits over a trailing
      // button at full size. Tap restores the bubble.
      _hidden = true;
      _refreshEntry();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Register language/theme dependencies so changes reach the
    // overlay entry and the cover.
    final es = context.appLanguage == AppLanguage.spanish;
    final strings = ZaraBubbleStrings.of(es);
    final theme = Theme.of(context);
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: widget.child,
        ),
        if (_covered)
          Positioned.fill(
            child: ExcludeSemantics(
              child: ColoredBox(
                key: const ValueKey('zara-privacy-cover'),
                color: theme.colorScheme.surface,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ZaraFace(size: 72, reducedMotion: true),
                      const SizedBox(height: AppSpacing.md),
                      Text('Zebra Guardian', style: theme.textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        strings.coverSubtitle,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// One consistent read of the log for a sheet session. Loaded in
/// parallel once, then reused for every question in the sheet
/// (the sheet is modal, so the log cannot change underneath it);
/// a new sheet reads fresh, so answers never go stale across
/// sessions.
class _ZaraLogSnapshot {
  const _ZaraLogSnapshot({
    required this.symptoms,
    required this.sleep,
    required this.flares,
    required this.weather,
  });

  final List<SymptomEntry> symptoms;
  final List<SleepEntry> sleep;
  final List<FlareEpisode> flares;
  final List<WeatherEntry> weather;
}

/// The context-aware Zara sheet: context label, suggested
/// questions, free-text question, deterministic on-device answer.
/// Identical layout/order/copy on Android and iOS; the platform
/// chip labels the one thing that differs.
class ZaraSheet extends StatefulWidget {
  const ZaraSheet({
    super.key,
    required this.repository,
    required this.pageContext,
    this.platform,
    this.speechService,
    this.ttsService,
    this.initialQuestion,
  });

  final LogRepository repository;
  final ZaraPageContext pageContext;

  /// Test override; null follows the running platform.
  final ZaraPlatform? platform;

  /// Test hooks for voice in/out; null uses the shared services.
  final SpeechInputService? speechService;
  final ZaraTtsService? ttsService;

  /// Asked as soon as the sheet opens ("Zara ask ..." from
  /// voice log).
  final String? initialQuestion;

  @override
  State<ZaraSheet> createState() => _ZaraSheetState();
}

class _ZaraSheetState extends State<ZaraSheet> {
  final _question = TextEditingController();
  String? _answer;
  bool _busy = false;
  int _askSeq = 0;
  Future<_ZaraLogSnapshot>? _snapshotFuture;

  @override
  void initState() {
    super.initState();
    final q = widget.initialQuestion?.trim();
    if (q != null && q.isNotEmpty) {
      _question.text = q;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ask(q);
      });
    }
  }

  bool _onVoiceCommand(ZaraVoiceCommand command, String cleaned) {
    switch (command) {
      case ZaraVoiceCommand.save:
      case ZaraVoiceCommand.ask:
        _ask(cleaned);
        return true;
      case ZaraVoiceCommand.read:
        final text = _answer ?? cleaned;
        (widget.ttsService ?? sharedZaraTts).speak(
          text,
          spanish: context.appLanguage == AppLanguage.spanish,
        );
        return true;
      case ZaraVoiceCommand.stop:
      case ZaraVoiceCommand.cancel:
        return false;
    }
  }

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<_ZaraLogSnapshot> _loadSnapshot() {
    return _snapshotFuture ??= () async {
      try {
        final repo = widget.repository;
        // Start every read before awaiting any of them.
        final symptomsFuture = repo.symptoms();
        final sleepFuture = repo.companionRepository.sleepEntries();
        final weatherFuture = repo.companionRepository.weatherEntries();
        final profile = await repo.profile();
        final flaresFuture = repo.episodeRepository.episodes(
          packId: profile.packId,
        );
        return _ZaraLogSnapshot(
          symptoms: await symptomsFuture,
          sleep: await sleepFuture,
          flares: await flaresFuture,
          weather: await weatherFuture,
        );
      } catch (_) {
        // A failed load must not poison the session cache.
        _snapshotFuture = null;
        rethrow;
      }
    }();
  }

  Future<void> _ask(String question) async {
    final q = question.trim();
    if (q.isEmpty || _busy) return;
    final seq = ++_askSeq;
    final es = context.appLanguage == AppLanguage.spanish;
    final strings = ZaraBubbleStrings.of(es);
    final platform = widget.platform ?? ZaraPlatform.current;
    try {
      final help = zaraHelpAnswer(
        q,
        widget.pageContext,
        es,
        platform: platform,
      );
      if (help != null) {
        if (!mounted || seq != _askSeq) return;
        setState(() => _answer = help);
        announceForScreenReader(context, help);
        return;
      }
      setState(() => _busy = true);
      announceForScreenReader(context, strings.loading);
      final snapshot = await _loadSnapshot();
      if (!mounted || seq != _askSeq) return;
      final answer = ZaraAssistant(spanish: es).answer(
        q,
        symptoms: snapshot.symptoms,
        sleep: snapshot.sleep,
        flares: snapshot.flares,
        weather: snapshot.weather,
        now: DateTime.now(),
      );
      setState(() => _answer = answer);
      announceForScreenReader(context, answer);
    } catch (_) {
      if (!mounted || seq != _askSeq) return;
      setState(() => _answer = strings.readError);
      announceForScreenReader(context, strings.readError);
    } finally {
      if (mounted && seq == _askSeq && _busy) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final es = context.appLanguage == AppLanguage.spanish;
    final strings = ZaraBubbleStrings.of(es);
    final platform = widget.platform ?? ZaraPlatform.current;
    final pageContext = widget.pageContext;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const ExcludeSemantics(child: ZaraFace(size: 44)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      strings.askZara,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: strings.close,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  Chip(
                    avatar: const Icon(Icons.place_outlined, size: 18),
                    label: Text(pageContext.title(es)),
                  ),
                  // Same chip, same place, both platforms; only
                  // the label names the platform whose labelled
                  // differences the answers describe.
                  Chip(
                    avatar: const Icon(Icons.smartphone_outlined, size: 18),
                    label: Text(platform.label(es)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(pageContext.summary(es)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                strings.privacyLine,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final suggestion in pageContext.suggested(es))
                    ActionChip(
                      label: Text(suggestion),
                      onPressed: _busy ? null : () => _ask(suggestion),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerLeft,
                // Flexible label so the button wraps instead of
                // overflowing at narrow width / 2x text (the
                // Spanish label is the long one). Same button,
                // same place, Android and iOS.
                child: OutlinedButton(
                  onPressed: () {
                    // Help replaces the sheet, never stacks over it.
                    final navigator = Navigator.of(context);
                    final contextId = pageContext.id.name;
                    navigator.pop();
                    navigator.push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            HelpCenterPage(initialZaraContext: contextId),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.help_outline),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          es ? 'Ayuda para esta página' : 'Help for this page',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                strings.voiceHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              // At large text scales the Ask button (longer in
              // Spanish) would squeeze the field into overflow:
              // stack field over button instead. Same order and
              // copy on Android and iOS; normal text keeps the
              // side-by-side row.
              if (MediaQuery.textScalerOf(context).scale(14) > 20) ...[
                VoiceTextField(
                  controller: _question,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  labelText: strings.yourQuestion,
                  border: const OutlineInputBorder(),
                  service: widget.speechService,
                  onSubmitted: _ask,
                  onVoiceCommand: _onVoiceCommand,
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: _busy ? null : () => _ask(_question.text),
                    child: Text(strings.ask),
                  ),
                ),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: VoiceTextField(
                        controller: _question,
                        minLines: 1,
                        maxLines: 3,
                        textInputAction: TextInputAction.send,
                        labelText: strings.yourQuestion,
                        border: const OutlineInputBorder(),
                        service: widget.speechService,
                        onSubmitted: _ask,
                        onVoiceCommand: _onVoiceCommand,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton(
                      onPressed: _busy ? null : () => _ask(_question.text),
                      child: Text(strings.ask),
                    ),
                  ],
                ),
              if (_busy) ...[
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  label: strings.loading,
                  child: const LinearProgressIndicator(),
                ),
              ],
              if (_answer != null) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    // Plain Text, deliberately not SelectableText:
                    // a copied answer would ride the system
                    // clipboard (Universal Clipboard on iOS) to
                    // other devices. The answer stays in the sheet;
                    // exports/reports are the sharing path.
                    child: Semantics(
                      container: true,
                      // No liveRegion: _ask announces explicitly
                      // once; both together spoke the answer twice.
                      label: '${strings.answerLabel}: ${_answer!}',
                      child: ExcludeSemantics(child: Text(_answer!)),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ZaraSpeakButton(
                    text: _answer!,
                    spanish: es,
                    service: widget.ttsService,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  strings.notMedicalAdvice,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
