/// Floating Zara bubble (Tony, 2026-12-17): a small round bubble
/// with Zara's canon face that overlays the main pages, gently
/// pulsing/blinking/bobbing like a living avatar, draggable with
/// edge snap. Tapping opens a sheet that knows which page/card the
/// user is on, offers suggested questions for that context, and
/// answers app-help plus logged-data questions on-device and
/// deterministically (ZaraAssistant). No diagnosis, no dosing, no
/// cloud, no credits. Only a context id/title/summary is used;
/// no health data leaves the phone.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'companion_models.dart';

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
    summaryEs: 'Tu día de un vistazo: tareas, registro, cucharas y dosis.',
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
    summaryEs: 'Horarios, dosis pendientes, anillo de tomadas y constancia.',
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
    summaryEs: 'Importa sueño y datos de salud de tus dispositivos.',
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

/// Context stack: the most recently reported page/card wins, and
/// popping it restores the one underneath (tab under a pushed page).
final List<(Object, ZaraPageContext)> _zaraContextStack = [];

final ValueNotifier<ZaraPageContext> zaraCurrentContext =
    ValueNotifier<ZaraPageContext>(kZaraContexts[ZaraContextId.general]!);

void _publishZaraContext() {
  final next = _zaraContextStack.isEmpty
      ? kZaraContexts[ZaraContextId.general]!
      : _zaraContextStack.last.$2;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (zaraCurrentContext.value.id != next.id) {
      zaraCurrentContext.value = next;
    }
  });
}

/// Registers [id] as the current context; keep the token and pass
/// it to [unregisterZaraContext] when the page/card goes away.
Object registerZaraContext(ZaraContextId id) {
  final token = Object();
  _zaraContextStack.add((token, kZaraContexts[id]!));
  _publishZaraContext();
  return token;
}

void unregisterZaraContext(Object token) {
  _zaraContextStack.removeWhere((e) => identical(e.$1, token));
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
    if (old.id != widget.id) {
      if (_token != null) unregisterZaraContext(_token!);
      _token = registerZaraContext(widget.id);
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

/// Deterministic app-help answers. Returns null when the question
/// is about the user's logged data, so the caller can route it to
/// [ZaraAssistant] instead.
String? zaraHelpAnswer(String question, ZaraPageContext context, bool es) {
  final q = question.toLowerCase();
  String t(String en, String esText) => es ? esText : en;
  bool has(List<String> words) => words.any(q.contains);

  if (has([
    'diagnos',
    'dose',
    'dosage',
    'should i take',
    'dosis',
    'diagnóst',
    'diagnost',
  ])) {
    return t(
      'I do not diagnose or suggest doses. I can summarize your own log '
          'to take to your clinician: try "Prepare my visit".',
      'No diagnostico ni sugiero dosis. Puedo resumir tu registro para '
          'tu médico: prueba "Prepara mi visita".',
    );
  }
  if (has(['voice', 'dictat', 'speak', 'voz', 'dictar', 'hablar'])) {
    return t(
      'Tap the mic or "Tap to dictate", speak until you press Stop, and '
          'the full transcript is kept and parsed only after Stop. '
          'Recognition stays on-device; if it fails, typing always works.',
      'Toca el micrófono, habla hasta pulsar Detener y la transcripción '
          'completa se guarda y se procesa solo al detener. El reconocimiento '
          'es en el dispositivo; si falla, escribir siempre funciona.',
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
    'medication',
    'medicine',
    'reminder',
    'medicamento',
    'recordatorio',
    'pastilla',
  ])) {
    return t(
      'In Medication, tap "Add medication" for the wizard: name, form, '
          'dose, times and notes like "with food". Reminders only ask for '
          'notification permission when you save with reminders on. '
          'You enter your own schedule; I never suggest doses.',
      'En Medicación, toca "Añadir medicamento": nombre, forma, dosis, '
          'horas y notas como "con comida". Tú introduces tu horario; '
          'yo nunca sugiero dosis.',
    );
  }
  if (has([
    'scan',
    'barcode',
    'pantry',
    'label',
    'escane',
    'código',
    'codigo',
    'despensa',
    'etiqueta',
  ])) {
    return t(
      'Scan a barcode from Today or Pantry and I check ingredients against '
          'your allergens, including gluten. Labels say safe, caution or '
          'avoid with the reason shown; when data is missing I say so '
          'instead of guessing.',
      'Escanea un código desde Hoy o Despensa y reviso los ingredientes '
          'contra tus alérgenos, incluido el gluten. Las etiquetas dicen '
          'seguro, precaución o evitar, con el motivo; si faltan datos, lo digo.',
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
          'like sleep, mood and weather. Assessments are short standard '
          'questionnaires (for example WHO-5) saved locally so you and '
          'your clinician can see trends; they are not a diagnosis.',
      'En Datos, "Añadir widgets" permite añadir, quitar y reordenar '
          'tarjetas. Las evaluaciones son cuestionarios estándar cortos '
          'guardados localmente para ver tendencias; no son un diagnóstico.',
    );
  }
  if (has([
    'report',
    'export',
    'doctor',
    'informe',
    'exportar',
    'médico',
    'medico',
  ])) {
    return t(
      'In Care, build a doctor report (PDF) or export CSV from your own '
          'log. Edit, delete, history, the basic report and CSV are never '
          'locked. Ask me "Prepare my visit" for a plain summary first.',
      'En Cuidado, crea un informe para tu médico (PDF) o exporta CSV. '
          'Editar, borrar, historial, informe básico y CSV nunca se bloquean.',
    );
  }
  if (has([
    'connect',
    'import',
    'sync',
    'watch',
    'sleep device',
    'conect',
    'importar',
    'reloj',
  ])) {
    return t(
      'Connections shows each source honestly: what it can import, last '
          'sync and errors. Today that is file/Health Connect import; '
          'I never ask for your device password and never fake a live sync.',
      'Conexiones muestra cada fuente con honestidad: qué importa, última '
          'sincronización y errores. Nunca pido tu contraseña ni finjo una '
          'sincronización en vivo.',
    );
  }
  if (has([
    'private',
    'privacy',
    'data leave',
    'cloud',
    'privad',
    'nube',
    'datos',
  ])) {
    return t(
      'Your log stays on this phone, encrypted. I answer on-device and '
          'only use a context label like "${context.title(es)}" to suggest '
          'questions; no health data leaves the phone for me. Network calls '
          'the app does make are listed in the privacy ledger in Profile.',
      'Tu registro queda en este teléfono, cifrado. Respondo en el '
          'dispositivo y solo uso una etiqueta de contexto como '
          '"${context.title(es)}"; ningún dato de salud sale del teléfono por mí.',
    );
  }
  if (has(['what can you do', 'help', 'qué puedes', 'que puedes', 'ayuda'])) {
    return t(
      'Here (${context.title(es)}): ${context.summary(es)} '
          'Ask me how something works, or about your log: '
          '"What changed?", "Any patterns?", "Prepare my visit".',
      'Aquí (${context.title(es)}): ${context.summary(es)} '
          'Pregúntame cómo funciona algo o sobre tu registro: '
          '"¿Qué cambió?", "¿Algún patrón?", "Prepara mi visita".',
    );
  }
  if (has([
    'log a symptom',
    'log symptom',
    'registrar un síntoma',
    'registrar un sintoma',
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
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  /// Bounded ambient program (like ZaraAlive): pulse/blink/bob for
  /// about 40 seconds after appearing or changing page, then settle
  /// to stillness. Calm, battery-friendly, and test-friendly.
  Timer? _settleTimer;

  bool get _motionOn =>
      !(widget.reducedMotion ?? prefersReducedMotion(context));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_motionOn && !_controller.isAnimating) {
      _controller.repeat();
      _settleTimer?.cancel();
      _settleTimer = Timer(const Duration(seconds: 40), () {
        if (mounted) _controller.stop();
      });
    } else if (!_motionOn && _controller.isAnimating) {
      _settleTimer?.cancel();
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _settleTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _layer(String name, double scale, {double opacity = 1}) {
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
          cacheWidth: (682 * scale * MediaQuery.devicePixelRatioOf(context))
              .round(),
          errorBuilder: (context, error, stack) => const SizedBox.shrink(),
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
    if (!_motionOn) return face(0);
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

/// Host that overlays the draggable Zara bubble on [child].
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

class _ZaraBubbleHostState extends State<ZaraBubbleHost> {
  static const double _bubbleSize = 56;
  static const double _margin = 16;

  /// Top-left of the bubble; null means the default corner.
  Offset? _pos;

  /// Latest layout bounds, for drag/snap math in gesture callbacks
  /// (which may hold a stale build closure).
  double _maxX = 0;
  double _maxY = 0;
  double _width = 0;

  void _openSheet(ZaraPageContext context) {
    final sheetContext = widget.navigatorKey?.currentContext ?? this.context;
    showModalBottomSheet<void>(
      context: sheetContext,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          ZaraSheet(repository: widget.repository, pageContext: context),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return widget.child;
    final es = context.appLanguage == AppLanguage.spanish;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxX = math.max(
          _margin,
          constraints.maxWidth - _bubbleSize - _margin,
        );
        final maxY = math.max(
          _margin,
          constraints.maxHeight - _bubbleSize - 104,
        );
        _maxX = maxX;
        _maxY = maxY;
        _width = constraints.maxWidth;
        final pos =
            _pos ??
            Offset(
              maxX,
              math.max(_margin, constraints.maxHeight - _bubbleSize - 118),
            );
        final clamped = Offset(
          pos.dx.clamp(_margin, maxX),
          pos.dy.clamp(_margin, maxY),
        );
        return Stack(
          children: [
            widget.child,
            if (!keyboardOpen)
              Positioned(
                left: clamped.dx,
                top: clamped.dy,
                child: ValueListenableBuilder<ZaraPageContext>(
                  valueListenable: zaraCurrentContext,
                  builder: (context, pageContext, _) {
                    return Semantics(
                      button: true,
                      label: es
                          ? 'Preguntar a Zara sobre ${pageContext.title(es)}'
                          : 'Ask Zara about ${pageContext.title(es)}',
                      child: GestureDetector(
                        key: const ValueKey('zara-bubble'),
                        onTap: () => _openSheet(pageContext),
                        onPanUpdate: (details) {
                          setState(() {
                            final current = _pos ?? clamped;
                            _pos = Offset(
                              (current.dx + details.delta.dx).clamp(
                                _margin,
                                _maxX,
                              ),
                              (current.dy + details.delta.dy).clamp(
                                _margin,
                                _maxY,
                              ),
                            );
                          });
                        },
                        onPanEnd: (_) {
                          // Snap to the nearest edge, from the live
                          // drag position (not the build closure).
                          setState(() {
                            final current = _pos ?? clamped;
                            _pos = Offset(
                              current.dx + _bubbleSize / 2 < _width / 2
                                  ? _margin
                                  : _maxX,
                              current.dy,
                            );
                          });
                        },
                        child: Container(
                          width: _bubbleSize,
                          height: _bubbleSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).colorScheme.surface,
                            border: Border.all(
                              color: context.tokens.outline,
                              width: 1.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 10,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ZaraFace(
                            key: ValueKey(pageContext.id),
                            size: _bubbleSize,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The context-aware Zara sheet: context label, suggested
/// questions, free-text question, deterministic on-device answer.
class ZaraSheet extends StatefulWidget {
  const ZaraSheet({
    super.key,
    required this.repository,
    required this.pageContext,
  });

  final LogRepository repository;
  final ZaraPageContext pageContext;

  @override
  State<ZaraSheet> createState() => _ZaraSheetState();
}

class _ZaraSheetState extends State<ZaraSheet> {
  final _question = TextEditingController();
  String? _answer;
  bool _busy = false;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask(String question) async {
    final q = question.trim();
    if (q.isEmpty || _busy) return;
    final es = context.appLanguage == AppLanguage.spanish;
    final help = zaraHelpAnswer(q, widget.pageContext, es);
    if (help != null) {
      setState(() => _answer = help);
      return;
    }
    setState(() => _busy = true);
    try {
      final repo = widget.repository;
      final symptoms = await repo.symptoms();
      final sleep = await repo.companionRepository.sleepEntries();
      final weather = await repo.companionRepository.weatherEntries();
      final profile = await repo.profile();
      final flares = await repo.episodeRepository.episodes(
        packId: profile.packId,
      );
      if (!mounted) return;
      setState(() {
        _answer = ZaraAssistant(spanish: es).answer(
          q,
          symptoms: symptoms,
          sleep: sleep,
          flares: flares,
          weather: weather,
          now: DateTime.now(),
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _answer = es
            ? 'No pude leer tu registro ahora. Inténtalo de nuevo.'
            : 'I could not read your log just now. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final es = context.appLanguage == AppLanguage.spanish;
    String t(String en, String esText) => es ? esText : en;
    final pageContext = widget.pageContext;
    return SafeArea(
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
                const ZaraFace(size: 44),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    t('Ask Zara', 'Pregunta a Zara'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Chip(
              avatar: const Icon(Icons.place_outlined, size: 18),
              label: Text(pageContext.title(es)),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(pageContext.summary(es)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              t(
                'On this phone only · context label only · no diagnosis or dosing',
                'Solo en este teléfono · solo etiqueta de contexto · sin diagnóstico ni dosis',
              ),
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
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _question,
                    minLines: 1,
                    maxLines: 3,
                    textInputAction: TextInputAction.send,
                    decoration: InputDecoration(
                      labelText: t('Your question', 'Tu pregunta'),
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: _ask,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(
                  onPressed: _busy ? null : () => _ask(_question.text),
                  child: Text(t('Ask', 'Preguntar')),
                ),
              ],
            ),
            if (_busy) ...[
              const SizedBox(height: AppSpacing.md),
              const LinearProgressIndicator(),
            ],
            if (_answer != null) ...[
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: SelectableText(_answer!),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                t(
                  'Not medical advice. Zara summarizes your own log on this phone.',
                  'No es consejo médico. Zara resume tu registro en este teléfono.',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
