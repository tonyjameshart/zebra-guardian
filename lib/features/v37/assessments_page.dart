import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../theme.dart';
import '../companion/zara_bubble.dart';
import '../shared/collapsible_section.dart';
import 'v37_core.dart';
import 'v37_ui.dart';

class AssessmentsPage extends StatefulWidget {
  const AssessmentsPage({super.key, required this.repository});
  final LogRepository repository;
  @override
  State<AssessmentsPage> createState() => _AssessmentsPageState();
}

class _AssessmentsPageState extends State<AssessmentsPage> {
  String _category = 'foryou';
  String _query = '';
  List<dynamic> _results = const [];
  Object? _zaraContextToken;

  @override
  void initState() {
    super.initState();
    _zaraContextToken = registerZaraContext(ZaraContextId.insightsAssessments);
    unawaited(_load());
  }

  @override
  void dispose() {
    if (_zaraContextToken != null) {
      unregisterZaraContext(_zaraContextToken!);
    }
    super.dispose();
  }

  Future<void> _load() async {
    final r = await V37Store(
      widget.repository,
    ).readList('v37_assessment_results');
    if (mounted) setState(() => _results = r);
  }

  @override
  Widget build(BuildContext context) {
    final es = v37Es(context);
    final cats = <(String, String, String)>[
      ('foryou', 'For You', 'Para ti'),
      ('mental', 'Mental Health', 'Salud mental'),
      ('neuro', 'Neurological', 'Neurológico'),
      ('pain', 'Pain', 'Dolor'),
      ('gi', 'GI', 'Digestivo'),
    ];
    final items = kAssessments.where((a) {
      final inCat =
          _query.isNotEmpty ||
          a.category == _category ||
          (_category == 'foryou' && a.completable);
      final q = _query.toLowerCase();
      final match =
          q.isEmpty ||
          a.titleEn.toLowerCase().contains(q) ||
          a.titleEs.toLowerCase().contains(q) ||
          a.tagEn.toLowerCase().contains(q);
      return inCat && match;
    }).toList();
    return Scaffold(
      appBar: AppBar(title: Text(v37T(context, 'Assessments', 'Evaluaciones'))),
      bottomNavigationBar: logWithZaraPill(context, widget.repository),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: v37T(
                context,
                'Search assessments',
                'Buscar evaluaciones',
              ),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final c in cats)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(es ? c.$3 : c.$2),
                      selected: _category == c.$1,
                      onSelected: (_) => setState(() => _category = c.$1),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            v37T(
              context,
              'Screens and check-ins, not medical advice or diagnosis. '
                  'Results stay on this device and appear in your reports.',
              'Cribados, no consejo médico ni diagnóstico. Los resultados '
                  'quedan en este dispositivo y aparecen en tus informes.',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          CollapsibleSection(
            title: v37T(context, 'Assessments', 'Evaluaciones'),
            storageKey: 'assessments-list',
            icon: Icons.assignment_outlined,
            count: items.length,
            initiallyExpanded: _query.isNotEmpty,
            children: [for (final a in items) _card(context, a)],
          ),
          if (_results.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            CollapsibleSection(
              title: v37T(
                context,
                'Your results trend',
                'Tendencia de resultados',
              ),
              storageKey: 'assessments-results',
              icon: Icons.show_chart,
              count: _results.length,
              children: [
                for (final r in _results.reversed.take(10))
                  ListTile(
                    minTileHeight: 56,
                    leading: const Icon(Icons.show_chart),
                    title: Text('${(r as Map)['title']}'),
                    subtitle: Text('${r['at']}'),
                    trailing: Text(
                      '${r['score']}${r['max'] != null ? '/${r['max']}' : ''}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _card(BuildContext context, AssessmentDef a) {
    final es = v37Es(context);
    final scheme = Theme.of(context).colorScheme;
    return v37Card(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  a.completable
                      ? Icons.assignment_turned_in_outlined
                      : Icons.lock_outline,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.title(es),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(a.desc(es)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.schedule, size: 16),
                label: Text('${a.minutes} min'),
              ),
              if (a.questions > 0)
                Chip(
                  avatar: const Icon(Icons.help_outline, size: 16),
                  label: Text(
                    es
                        ? '${a.questions} preguntas'
                        : '${a.questions} questions',
                  ),
                ),
              Chip(label: Text(a.tag(es))),
              Chip(
                label: Text(
                  a.completable
                      ? v37T(context, 'Ready', 'Listo')
                      : v37T(context, 'Clinician / coming', 'Clínico / pronto'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(a.license(es), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          v37Pill(
            context,
            a.completable
                ? v37T(context, 'Start', 'Empezar')
                : v37T(
                    context,
                    'About this assessment',
                    'Acerca de esta evaluación',
                  ),
            onPressed: () async {
              if (a.completable) {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AssessmentTakePage(
                      repository: widget.repository,
                      def: a,
                    ),
                  ),
                );
                unawaited(_load());
              } else {
                unawaited(
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(a.title(es)),
                      content: Text(
                        '${a.desc(es)}\n\n${a.license(es)}\n\n'
                        '${v37T(context, 'Ask your care team if this is right for you. Zebra Guardian does not diagnose.', 'Pregunta a tu equipo de cuidado si es adecuado para ti. Zebra Guardian no diagnostica.')}',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(v37T(context, 'Close', 'Cerrar')),
                        ),
                      ],
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class AssessmentTakePage extends StatefulWidget {
  const AssessmentTakePage({
    super.key,
    required this.repository,
    required this.def,
  });
  final LogRepository repository;
  final AssessmentDef def;
  @override
  State<AssessmentTakePage> createState() => _AssessmentTakePageState();
}

class _AssessmentTakePageState extends State<AssessmentTakePage> {
  final Map<int, int> _answers = {};
  bool _saved = false;
  int? _score;
  String _detail = '';

  bool get _isHrqol => widget.def.id == 'hrqol4';
  int get _count =>
      _isHrqol ? 4 : kAssessmentForms[widget.def.id]!.itemsEn.length;
  bool get _complete => _answers.length == _count;

  Future<void> _save() async {
    final es = v37Es(context);
    final answers = [for (var i = 0; i < _count; i++) _answers[i] ?? 0];
    int score;
    int? max;
    if (_isHrqol) {
      // Unhealthy days = physical + mental, capped at 30 (CDC).
      score = (answers[1] + answers[2]).clamp(0, 30);
      max = 30;
      _detail = es
          ? 'Salud general ${answers[0]}/5 · días físicos ${answers[1]} · '
                'días mentales ${answers[2]} · días limitados ${answers[3]}'
          : 'General health ${answers[0]}/5 · physical days ${answers[1]} · '
                'mental days ${answers[2]} · limited days ${answers[3]}';
    } else {
      score = scoreAssessment(widget.def.id, answers);
      max = kAssessmentForms[widget.def.id]!.maxScore;
      _detail = assessmentBand(widget.def.id, score, es);
    }
    final store = V37Store(widget.repository);
    final results = await store.readList('v37_assessment_results');
    results.add({
      'id': widget.def.id,
      'title': widget.def.titleEn,
      'score': score,
      'max': max,
      'answers': answers,
      'at': DateTime.now().toIso8601String().substring(0, 10),
    });
    await store.write('v37_assessment_results', results);
    // Report inclusion: a dated Daily note carries the result into
    // doctor reports / visit prep that already read symptom notes.
    await widget.repository.logSymptom(
      symptom: 'Daily note',
      severity: 0,
      notes:
          'Assessment: ${widget.def.titleEn} $score/$max. $_detail '
          'Screen only, not a diagnosis.',
    );
    if (mounted) {
      setState(() {
        _saved = true;
        _score = score;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final es = v37Es(context);
    final form = kAssessmentForms[widget.def.id];
    final crisis = widget.def.id == 'phq9' && (_answers[8] ?? 0) > 0;
    return Scaffold(
      appBar: AppBar(title: Text(widget.def.title(es))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Progress dots (not color-only: count text too).
          Row(
            children: [
              for (var i = 0; i < _count; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(
                    _answers.containsKey(i)
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 18,
                  ),
                ),
              const SizedBox(width: 8),
              Text('${_answers.length}/$_count'),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (!_isHrqol)
            Text(
              es ? form!.introEs : form!.introEn,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          const SizedBox(height: AppSpacing.md),
          if (_isHrqol) ..._hrqol(context) else ..._items(context, form!),
          if (crisis) ...[
            const SizedBox(height: AppSpacing.md),
            v37Card(
              context,
              Text(
                v37T(
                  context,
                  'You deserve support right now. If you might act on '
                      'these thoughts, call your local emergency number, '
                      'or in the U.S. call or text 988. Telling a trusted '
                      'person or your care team can help too. This screen '
                      'does not diagnose.',
                  'Mereces apoyo ahora. Si podrías actuar según estos '
                      'pensamientos, llama a emergencias locales, o en '
                      'EE. UU. llama o escribe al 988. Contarlo a una '
                      'persona de confianza o a tu equipo también ayuda. '
                      'Este cribado no diagnostica.',
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (_saved)
            v37Card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    v37T(
                      context,
                      'Saved on this device',
                      'Guardado en este dispositivo',
                    ),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '${widget.def.title(es)}: $_score'
                    '${form != null ? '/${form.maxScore}' : '/30'}',
                  ),
                  if (_detail.isNotEmpty) Text(_detail),
                  Text(
                    v37T(
                      context,
                      'Not medical advice. Share it with your care team if helpful.',
                      'No es consejo médico. Compártelo con tu equipo si ayuda.',
                    ),
                  ),
                ],
              ),
            )
          else
            v37Pill(
              context,
              v37T(context, 'Save result', 'Guardar resultado'),
              onPressed: _complete ? _save : null,
            ),
          const SizedBox(height: AppSpacing.md),
          Text(
            widget.def.license(es),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  List<Widget> _items(BuildContext context, AssessmentForm form) {
    final es = v37Es(context);
    final items = es ? form.itemsEs : form.itemsEn;
    final options = es ? form.optionsEs : form.optionsEn;
    return [
      for (var i = 0; i < items.length; i++)
        v37Card(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${i + 1}. ${items[i]}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var o = 0; o < options.length; o++)
                    ChoiceChip(
                      label: Text(options[o]),
                      selected: _answers[i] == form.values[o],
                      onSelected: (_) =>
                          setState(() => _answers[i] = form.values[o]),
                    ),
                ],
              ),
            ],
          ),
        ),
    ];
  }

  List<Widget> _hrqol(BuildContext context) {
    final es = v37Es(context);
    final general = es
        ? ['Excelente', 'Muy buena', 'Buena', 'Regular', 'Mala']
        : ['Excellent', 'Very good', 'Good', 'Fair', 'Poor'];
    final dayQs = es
        ? [
            'En los últimos 30 días, ¿cuántos días tu salud física no fue buena?',
            'En los últimos 30 días, ¿cuántos días tu salud mental no fue buena?',
            'En los últimos 30 días, ¿cuántos días la mala salud te impidió tus actividades habituales?',
          ]
        : [
            'During the past 30 days, for how many days was your physical health not good?',
            'During the past 30 days, for how many days was your mental health not good?',
            'During the past 30 days, for how many days did poor health keep you from usual activities?',
          ];
    return [
      v37Card(
        context,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              es
                  ? '1. En general, tu salud es…'
                  : '1. In general, your health is…',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var o = 0; o < general.length; o++)
                  ChoiceChip(
                    label: Text(general[o]),
                    selected: _answers[0] == o + 1,
                    onSelected: (_) => setState(() => _answers[0] = o + 1),
                  ),
              ],
            ),
          ],
        ),
      ),
      for (var i = 0; i < 3; i++)
        v37Card(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${i + 2}. ${dayQs[i]}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    tooltip: es ? 'Menos' : 'Less',
                    onPressed: () => setState(
                      () => _answers[i + 1] = ((_answers[i + 1] ?? 0) - 1)
                          .clamp(0, 30),
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      value: (_answers[i + 1] ?? 0).toDouble(),
                      min: 0,
                      max: 30,
                      divisions: 30,
                      label: '${_answers[i + 1] ?? 0}',
                      onChanged: (v) =>
                          setState(() => _answers[i + 1] = v.round()),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: es ? 'Más' : 'More',
                    onPressed: () => setState(
                      () => _answers[i + 1] = ((_answers[i + 1] ?? 0) + 1)
                          .clamp(0, 30),
                    ),
                  ),
                  Text(
                    es
                        ? '${_answers[i + 1] ?? 0} días'
                        : '${_answers[i + 1] ?? 0} days',
                  ),
                ],
              ),
            ],
          ),
        ),
    ];
  }
}
