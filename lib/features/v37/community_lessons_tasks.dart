import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../theme.dart';
import '../voice/zara_speak_button.dart';
import 'v37_core.dart';
import 'v37_ui.dart';

/// Community welcome rules only — no fake feed/backend (v37).
class CommunityRulesPage extends StatefulWidget {
  const CommunityRulesPage({super.key, required this.repository});
  final LogRepository repository;
  @override
  State<CommunityRulesPage> createState() => _CommunityRulesPageState();
}

class _CommunityRulesPageState extends State<CommunityRulesPage> {
  bool _ack = false;

  @override
  void initState() {
    super.initState();
    widget.repository.getSetting('v37_community_ack').then((v) {
      if (mounted) setState(() => _ack = v == '1');
    });
  }

  @override
  Widget build(BuildContext context) {
    final es = v37Es(context);
    final rules = es
        ? const [
            (
              Icons.favorite_outline,
              'Sé amable',
              'Todos aquí viven con una condición crónica. Trata a otros con empatía.',
            ),
            (
              Icons.shield_outlined,
              'Sin acoso',
              'Bullying, odio o amontonarse contra alguien nunca se tolera.',
            ),
            (
              Icons.chat_bubble_outline,
              'Comparte experiencias, no consejo médico',
              'Comparte experiencias, no recetas. Consulta a tu profesional de salud.',
            ),
            (
              Icons.lock_outline,
              'Protege la privacidad',
              'No compartas información de otros fuera de la comunidad.',
            ),
          ]
        : const [
            (
              Icons.favorite_outline,
              'Be kind',
              'Everyone here is managing a chronic condition. Treat others with empathy.',
            ),
            (
              Icons.shield_outlined,
              'No harassment',
              'Bullying, hate, or piling on anyone is never tolerated here.',
            ),
            (
              Icons.chat_bubble_outline,
              'Share experiences, not medical advice',
              'Share experiences, not prescriptions. Consult your healthcare professional.',
            ),
            (
              Icons.lock_outline,
              'Protect everyone\'s privacy',
              'Don\'t share information outside the community.',
            ),
          ];
    return Scaffold(
      appBar: AppBar(title: Text(es ? 'Comunidad' : 'Community')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: v37Pill(
            context,
            _ack
                ? (es ? 'Entendido ✓' : 'I understand ✓')
                : (es ? 'Entiendo' : 'I understand'),
            onPressed: _ack
                ? null
                : () async {
                    await widget.repository.setSetting(
                      'v37_community_ack',
                      '1',
                    );
                    if (mounted) setState(() => _ack = true);
                  },
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Progress dots.
          const Row(
            children: [
              Icon(Icons.circle, size: 10),
              SizedBox(width: 6),
              Icon(Icons.circle_outlined, size: 10),
              SizedBox(width: 6),
              Icon(Icons.circle_outlined, size: 10),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            es ? 'Bienvenido/a a la comunidad' : 'Welcome to the community',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            es
                ? 'Unas reglas básicas para que la comunidad sea de apoyo.'
                : 'Just a few ground rules to ensure our community stays supportive.',
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final r in rules)
            ListTile(
              minTileHeight: 72,
              leading: Icon(r.$1, size: 32),
              title: Text(r.$2, style: Theme.of(context).textTheme.titleMedium),
              subtitle: Text(r.$3),
            ),
          const SizedBox(height: AppSpacing.md),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () async {
              await widget.repository.setSetting(
                'community_local_report',
                DateTime.now().toIso8601String(),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      es
                          ? 'Reporte guardado en este teléfono. Aún no hay servidor.'
                          : 'Report saved on this phone. No server yet.',
                    ),
                  ),
                );
              }
            },
            icon: const Icon(Icons.flag_outlined),
            label: Text(es ? 'Reportar (local)' : 'Report (on this phone)'),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              await widget.repository.setSetting('community_local_block', '1');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      es ? 'Bloqueo local guardado.' : 'Local block saved.',
                    ),
                  ),
                );
              }
            },
            icon: const Icon(Icons.block_outlined),
            label: Text(es ? 'Bloquear (local)' : 'Block (on this phone)'),
          ),
          const SizedBox(height: AppSpacing.md),
          v37Card(
            context,
            Text(
              es
                  ? 'La comunidad aún no está abierta: no hay feed ni '
                        'mensajes todavía. Estas reglas estarán listas '
                        'cuando abra.'
                  : 'Community is not open yet: there is no feed or '
                        'messaging so far. These rules will be ready '
                        'when it opens.',
            ),
          ),
        ],
      ),
    );
  }
}

/// Lesson path: cloud nodes, unlock by completion only, no paywall.
class LessonPathPage extends StatefulWidget {
  const LessonPathPage({super.key, required this.repository});
  final LogRepository repository;
  @override
  State<LessonPathPage> createState() => _LessonPathPageState();
}

class _LessonPathPageState extends State<LessonPathPage> {
  Set<int> _done = {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final saved = await V37Store(
      widget.repository,
    ).readList('v37_lessons_done');
    if (mounted) {
      setState(() => _done = {for (final e in saved) (e as num).toInt()});
    }
  }

  bool _unlocked(LessonDef lesson) =>
      lesson.number == 1 || _done.contains(lesson.number - 1);

  LessonDef? get _next {
    for (final l in kLessons) {
      if (!_done.contains(l.number) && _unlocked(l)) return l;
    }
    return null;
  }

  Future<void> _open(LessonDef lesson) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonPage(
          repository: widget.repository,
          lesson: lesson,
          completed: _done.contains(lesson.number),
        ),
      ),
    );
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final es = v37Es(context);
    final next = _next;
    String? lastUnit;
    final children = <Widget>[];
    for (final lesson in kLessons) {
      final unit = es ? lesson.unitEs : lesson.unitEn;
      if (unit != lastUnit) {
        lastUnit = unit;
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    unit,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
          ),
        );
      }
      final unlocked = _unlocked(lesson);
      final done = _done.contains(lesson.number);
      // Winding path: alternate alignment like cloud nodes.
      final align = lesson.number.isOdd
          ? Alignment.centerLeft
          : Alignment.centerRight;
      children.add(
        Align(
          alignment: align,
          child: Semantics(
            button: unlocked,
            label:
                '${es ? 'Lección' : 'Lesson'} ${lesson.number}: '
                '${es ? lesson.titleEs : lesson.titleEn}, '
                '${done
                    ? (es ? 'completada' : 'completed')
                    : unlocked
                    ? (es ? 'desbloqueada' : 'unlocked')
                    : (es ? 'bloqueada' : 'locked')}',
            child: InkWell(
              borderRadius: BorderRadius.circular(40),
              onTap: unlocked ? () => _open(lesson) : null,
              child: Container(
                width: 150,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: done
                      ? Theme.of(context).colorScheme.primaryContainer
                      : unlocked
                      ? Theme.of(context).colorScheme.secondaryContainer
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Column(
                  children: [
                    Icon(
                      done
                          ? Icons.check_circle
                          : unlocked
                          ? Icons.cloud_outlined
                          : Icons.lock_outline,
                      size: 36,
                    ),
                    Text(
                      '${lesson.number}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      es ? lesson.titleEs : lesson.titleEn,
                      textAlign: TextAlign.center,
                    ),
                    Text('${lesson.minutes} min'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      children.add(const SizedBox(height: AppSpacing.md));
    }
    return Scaffold(
      appBar: AppBar(title: Text(es ? 'Camino de lecciones' : 'Lesson path')),
      bottomNavigationBar: next == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${es ? next.titleEs : next.titleEn}\n'
                        '${es ? 'Lección' : 'Lesson'} ${next.number} · ${next.minutes} min',
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _open(next),
                      icon: const Icon(Icons.play_arrow),
                      label: Text(es ? 'Empezar' : 'Start'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 56),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            es
                ? 'Las lecciones se desbloquean al completar la anterior. Sin pago.'
                : 'Lessons unlock by completing the one before. No paywall.',
          ),
          ...children,
        ],
      ),
    );
  }
}

class LessonPage extends StatefulWidget {
  const LessonPage({
    super.key,
    required this.repository,
    required this.lesson,
    required this.completed,
  });
  final LogRepository repository;
  final LessonDef lesson;
  final bool completed;
  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  late bool _done = widget.completed;

  @override
  Widget build(BuildContext context) {
    final es = v37Es(context);
    final lesson = widget.lesson;
    return Scaffold(
      appBar: AppBar(
        title: Text('${es ? 'Lección' : 'Lesson'} ${lesson.number}'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: v37Pill(
            context,
            _done
                ? (es ? 'Completada ✓' : 'Completed ✓')
                : (es ? 'Completar' : 'Complete'),
            onPressed: _done
                ? null
                : () async {
                    final store = V37Store(widget.repository);
                    final saved = await store.readList('v37_lessons_done');
                    final done = {
                      for (final e in saved) (e as num).toInt(),
                      lesson.number,
                    };
                    await store.write(
                      'v37_lessons_done',
                      done.toList()..sort(),
                    );
                    if (mounted) setState(() => _done = true);
                  },
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            es ? lesson.titleEs : lesson.titleEn,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            es
                ? '${lesson.minutes} min de lectura · 2 fuentes'
                : '${lesson.minutes} min read · 2 sources',
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: ZaraSpeakButton(
              text:
                  '${es ? lesson.titleEs : lesson.titleEn}. '
                  '${es ? lesson.bodyEs : lesson.bodyEn}',
              spanish: es,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              es
                  ? '“Descansa en la primera señal, no en la última.”'
                  : '"Rest at the first signal, not the last."',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontStyle: FontStyle.italic),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            es ? lesson.bodyEs : lesson.bodyEn,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          v37Card(
            context,
            Text(
              es
                  ? 'FUENTES\n1. NICE NG206, encefalomielitis miálgica / '
                        'síndrome de fatiga crónica.\n2. CDC, manejo de '
                        'EM/SFC y actividad.\nEducación general, no '
                        'consejo médico.'
                  : 'SOURCES\n1. NICE NG206, myalgic encephalomyelitis / '
                        'chronic fatigue syndrome.\n2. CDC, ME/CFS '
                        'management and activity guidance.\nGeneral '
                        'education, not medical advice.',
            ),
          ),
        ],
      ),
    );
  }
}

/// Add-task sheet: Create new / Quick Add / Nutrition / Movement.
Future<void> showAddTaskSheet(
  BuildContext context,
  LogRepository repository,
) async {
  final es = v37Es(context);
  var tab = 'quick';
  final customCtl = TextEditingController();
  final selected = <String>{};
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        final tasks = kQuickTasks.where((t) => t.$2 == tab).toList();
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.8,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text(
                  es ? 'Añadir tarea' : 'Add a task',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final t in [
                        ('new', 'Create new', 'Crear nueva'),
                        ('quick', 'Quick Add', 'Añadir rápido'),
                        ('nutrition', 'Nutrition', 'Nutrición'),
                        ('movement', 'Movement', 'Movimiento'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(es ? t.$3 : t.$2),
                            selected: tab == t.$1,
                            onSelected: (_) => setSheet(() => tab = t.$1),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (tab == 'new') ...[
                  TextField(
                    controller: customCtl,
                    decoration: InputDecoration(
                      hintText: es ? 'Tu tarea…' : 'Your task…',
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ] else
                  for (final t in tasks)
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: selected.contains(t.$1)
                            ? BorderSide(
                                color: Theme.of(ctx).colorScheme.primary,
                                width: 2,
                              )
                            : BorderSide.none,
                      ),
                      child: ListTile(
                        minTileHeight: 64,
                        leading: Icon(switch (t.$1) {
                          'water' => Icons.water_drop_outlined,
                          'medication' => Icons.medication_outlined,
                          'teeth' => Icons.brush_outlined,
                          'meal' || 'snack' => Icons.restaurant_outlined,
                          'walk' => Icons.directions_walk,
                          'rest' => Icons.bed_outlined,
                          _ => Icons.self_improvement_outlined,
                        }),
                        title: Text(es ? t.$4 : t.$3),
                        trailing: Icon(
                          selected.contains(t.$1)
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                        ),
                        onTap: () => setSheet(
                          () => selected.contains(t.$1)
                              ? selected.remove(t.$1)
                              : selected.add(t.$1),
                        ),
                      ),
                    ),
                const SizedBox(height: AppSpacing.lg),
                v37Pill(
                  ctx,
                  es ? '+ Añadir tarea' : '+ Add a task',
                  onPressed: () async {
                    final store = V37Store(repository);
                    final saved = await store.readList('v37_tasks');
                    final today = DateTime.now().toIso8601String().substring(
                      0,
                      10,
                    );
                    if (tab == 'new' && customCtl.text.trim().isNotEmpty) {
                      saved.add({
                        'id': 'custom_${DateTime.now().millisecondsSinceEpoch}',
                        'title': customCtl.text.trim(),
                        'date': today,
                        'done': false,
                      });
                    }
                    for (final id in selected) {
                      final t = kQuickTasks.firstWhere((t) => t.$1 == id);
                      saved.add({
                        'id': id,
                        'title': t.$3,
                        'date': today,
                        'done': false,
                      });
                    }
                    await store.write('v37_tasks', saved);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Today's added tasks card (persisted, checkable).
class AddedTasksCard extends StatefulWidget {
  const AddedTasksCard({super.key, required this.repository});
  final LogRepository repository;
  @override
  State<AddedTasksCard> createState() => _AddedTasksCardState();
}

class _AddedTasksCardState extends State<AddedTasksCard> {
  List<Map<String, dynamic>> _tasks = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final saved = await V37Store(widget.repository).readList('v37_tasks');
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (mounted) {
      setState(
        () => _tasks = [
          for (final e in saved)
            if ((e as Map)['date'] == today) Map<String, dynamic>.from(e),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final es = v37Es(context);
    return v37Card(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  es ? 'Tareas añadidas' : 'Added tasks',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                tooltip: es ? 'Añadir tarea' : 'Add a task',
                onPressed: () async {
                  await showAddTaskSheet(context, widget.repository);
                  unawaited(_load());
                },
              ),
            ],
          ),
          if (_tasks.isEmpty)
            Text(
              es
                  ? 'Ninguna todavía. Añade agua, descanso, un paseo…'
                  : 'None yet. Add water, rest, a walk…',
            ),
          for (var i = 0; i < _tasks.length; i++)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${_tasks[i]['title']}'),
              value: _tasks[i]['done'] == true,
              onChanged: (v) async {
                final store = V37Store(widget.repository);
                final saved = await store.readList('v37_tasks');
                final today = DateTime.now().toIso8601String().substring(0, 10);
                var seen = -1;
                for (final e in saved) {
                  if ((e as Map)['date'] == today) {
                    seen++;
                    if (seen == i) e['done'] = v ?? false;
                  }
                }
                await store.write('v37_tasks', saved);
                unawaited(_load());
              },
            ),
        ],
      ),
    );
  }
}
