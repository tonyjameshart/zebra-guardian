import 'package:flutter/material.dart';

import '../../l10n/app_language.dart';
import '../../theme.dart';

/// Tony's UI picks (2026-12-17, Juno + Chronic/CareClinic
/// screenshots): Today tasks checklist, Question of the Day,
/// big Text/Talk entry, week strip. Zebra Guardian identity,
/// no premium upsell, no community feed, no pathways clutter.

class TodayTask {
  const TodayTask({
    required this.title,
    required this.subtitle,
    required this.done,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final bool done;
  final VoidCallback? onTap;
}

class TodayTasksCard extends StatelessWidget {
  const TodayTasksCard({super.key, required this.tasks});
  final List<TodayTask> tasks;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.isSpanish ? 'Tareas de hoy' : "Today's tasks",
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final task in tasks)
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 56,
                leading: Icon(
                  task.done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: task.done
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                  size: 28,
                ),
                title: Text(task.title),
                subtitle: Text(task.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: task.onTap,
              ),
          ],
        ),
      ),
    );
  }
}

/// Rotating daily prompt; answer saves as a note via [onSave].
class QuestionOfDayCard extends StatefulWidget {
  const QuestionOfDayCard({
    super.key,
    required this.onSave,
    this.now,
    this.alreadyAnswered = false,
  });
  final Future<void> Function(String question, String answer) onSave;
  final DateTime? now;
  final bool alreadyAnswered;

  static const questionsEn = [
    'What helped you most today?',
    'What was hardest today?',
    'How did you sleep last night?',
    'What are you grateful for today?',
    'What does your body need right now?',
    'What went better than expected today?',
    'What do you want your care team to know?',
  ];
  static const questionsEs = [
    '¿Qué te ayudó más hoy?',
    '¿Qué fue lo más difícil hoy?',
    '¿Cómo dormiste anoche?',
    '¿Por qué estás agradecido hoy?',
    '¿Qué necesita tu cuerpo ahora?',
    '¿Qué salió mejor de lo esperado hoy?',
    '¿Qué quieres que sepa tu equipo de cuidado?',
  ];

  static String questionFor(DateTime day, {required bool spanish}) {
    final list = spanish ? questionsEs : questionsEn;
    final epochDay = DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime.utc(2026)).inDays;
    return list[epochDay.abs() % list.length];
  }

  @override
  State<QuestionOfDayCard> createState() => _QuestionOfDayCardState();
}

class _QuestionOfDayCardState extends State<QuestionOfDayCard> {
  final _controller = TextEditingController();
  bool _saving = false;
  bool _saved = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final question = QuestionOfDayCard.questionFor(
      widget.now ?? DateTime.now(),
      spanish: s.isSpanish,
    );
    final done = _saved || widget.alreadyAnswered;
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.help_outline,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    s.isSpanish ? 'Pregunta del día' : 'Question of the day',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
                if (done)
                  Icon(
                    Icons.check_circle,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(question, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: s.isSpanish
                    ? 'Escribe tu respuesta…'
                    : 'Write your answer…',
                filled: true,
                fillColor: theme.colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton.icon(
              onPressed: _saving
                  ? null
                  : () async {
                      final answer = _controller.text.trim();
                      if (answer.isEmpty) return;
                      setState(() => _saving = true);
                      await widget.onSave(question, answer);
                      if (!mounted) return;
                      setState(() {
                        _saving = false;
                        _saved = true;
                        _controller.clear();
                      });
                    },
              icon: const Icon(Icons.save_outlined),
              label: Text(
                done
                    ? (s.isSpanish
                          ? 'Guardado — guardar otro'
                          : 'Saved — save another')
                    : (s.isSpanish ? 'Guardar respuesta' : 'Save answer'),
              ),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Big Text / Talk entry buttons.
class TextTalkButtons extends StatelessWidget {
  const TextTalkButtons({
    super.key,
    required this.onText,
    required this.onTalk,
  });
  final VoidCallback? onText;
  final VoidCallback? onTalk;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    Widget big(
      IconData icon,
      String label,
      String sub,
      VoidCallback? onTap,
      bool filled,
    ) {
      // v48 contrast: explicit button foreground. The text
      // theme styles carry onSurface (near-white in dark
      // themes), which over the pale dark-meadow primary /
      // secondaryContainer was white-on-pale-green unreadable.
      final scheme = Theme.of(context).colorScheme;
      final foreground = filled
          ? scheme.onPrimary
          : scheme.onSecondaryContainer;
      final child = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: foreground),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: foreground),
          ),
          Text(
            sub,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: foreground),
          ),
        ],
      );
      return Expanded(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 96),
          child: filled
              ? FilledButton(onPressed: onTap, child: child)
              : FilledButton.tonal(onPressed: onTap, child: child),
        ),
      );
    }

    return Row(
      children: [
        big(
          Icons.keyboard_outlined,
          s.isSpanish ? 'Escribir' : 'Text',
          s.isSpanish ? 'Escribe lo que pasó' : 'Type what happened',
          onText,
          false,
        ),
        const SizedBox(width: AppSpacing.md),
        big(
          Icons.mic,
          s.isSpanish ? 'Hablar' : 'Talk',
          s.isSpanish ? 'Zara escucha' : 'Zara listens',
          onTalk,
          true,
        ),
      ],
    );
  }
}

/// Mon–Sun strip; dot = something logged that day, ring = today.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.loggedWeekdays,
    required this.todayWeekday,
  });

  /// DateTime.weekday values (Mon=1..Sun=7) with any log this week.
  final Set<int> loggedWeekdays;
  final int todayWeekday;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final letters = s.isSpanish
        ? const ['L', 'M', 'X', 'J', 'V', 'S', 'D']
        : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            for (var day = 1; day <= 7; day++)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: day == todayWeekday
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        border: Border.all(
                          color: day == todayWeekday
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: Text(
                        letters[day - 1],
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: day == todayWeekday
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: loggedWeekdays.contains(day)
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Pacing lesson (Tony UI pick 2026-12-17, Juno Lesson):
/// short general education, no medical claims, no points.
/// Listen is honestly unavailable (no TTS engine bundled yet).
class PacingLessonCard extends StatelessWidget {
  const PacingLessonCard({
    super.key,
    required this.completed,
    required this.onComplete,
  });
  final bool completed;
  final Future<void> Function() onComplete;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final es = s.isSpanish;
    return Card(
      child: ListTile(
        minTileHeight: 72,
        leading: Icon(
          completed ? Icons.check_circle : Icons.menu_book_outlined,
          size: 32,
        ),
        title: Text(
          es
              ? 'Lección: Descansa antes de la señal de aviso'
              : 'Lesson: Rest Before the Warning Light',
        ),
        subtitle: Text(
          es
              ? 'Lectura de 6 minutos · ritmo y descanso'
              : '6 min read · pacing and rest',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                PacingLessonPage(completed: completed, onComplete: onComplete),
          ),
        ),
      ),
    );
  }
}

class PacingLessonPage extends StatefulWidget {
  const PacingLessonPage({
    super.key,
    required this.completed,
    required this.onComplete,
  });
  final bool completed;
  final Future<void> Function() onComplete;

  @override
  State<PacingLessonPage> createState() => _PacingLessonPageState();
}

class _PacingLessonPageState extends State<PacingLessonPage> {
  late bool _done = widget.completed;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final es = s.isSpanish;
    final theme = Theme.of(context);
    final paragraphs = es
        ? const [
            'El ritmo (pacing) es repartir la energía del día en partes pequeñas, con descansos planeados antes de llegar al límite.',
            'Muchas personas notan señales tempranas: pesadez, dificultad para concentrarse, irritabilidad o necesidad de acostarse. Descansar al notar la primera señal suele ser más fácil que recuperarse después de pasar el límite.',
            'Prueba esto hoy: elige una actividad, pon un temporizador corto, y descansa cuando suene, aunque te sientas bien. Anota cómo te sientes después en Zebra Guardian.',
            'Esto es educación general, no consejo médico. Habla con tu equipo de cuidado sobre qué ritmo es seguro para ti.',
          ]
        : const [
            'Pacing means spreading the day\'s energy in small parts, with planned rests before you reach your limit.',
            'Many people notice early signals: heaviness, trouble concentrating, irritability, or needing to lie down. Resting at the first signal is usually easier than recovering after pushing past it.',
            'Try this today: pick one activity, set a short timer, and rest when it rings, even if you feel fine. Note how you feel afterwards in Zebra Guardian.',
            'This is general education, not medical advice. Talk with your care team about what pace is safe for you.',
          ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          es
              ? 'Descansa antes de la señal de aviso'
              : 'Rest Before the Warning Light',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            es ? 'Lectura de 6 minutos · 2 fuentes' : '6 min read · 2 sources',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: null,
            icon: const Icon(Icons.headphones_outlined),
            label: Text(
              es ? 'Escuchar: aún no disponible' : 'Listen: not available yet',
            ),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              es
                  ? '“Descansa en la primera señal, no en la última.”'
                  : '"Rest at the first signal, not the last."',
              style: theme.textTheme.titleMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final p in paragraphs) ...[
            Text(p, style: theme.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(
            es
                ? 'Fuentes: orientación general sobre ritmo (pacing) para enfermedades crónicas; enlaces de fuentes en revisión. Verifica con tu equipo de cuidado.'
                : 'Sources: general pacing guidance for chronic illness; source links under review. Check with your care team.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: _done
                ? null
                : () async {
                    await widget.onComplete();
                    if (mounted) setState(() => _done = true);
                  },
            icon: Icon(_done ? Icons.check_circle : Icons.check),
            label: Text(
              _done
                  ? (es ? 'Completada' : 'Completed')
                  : (es ? 'Marcar completada' : 'Mark complete'),
            ),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
          ),
        ],
      ),
    );
  }
}
