import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/database/log_repository.dart';
import '../../theme.dart';
import '../companion/zara_bubble.dart';
import '../medications/medication_schedule.dart';
import '../medications/meds_log_page.dart';
import 'v37_core.dart';
import 'v37_ui.dart';

/// Medication hub + add wizard (Tony UI picks 2026-12-17).
/// No dosing advice: the user enters their own schedule.
class MedicationHubPage extends StatefulWidget {
  const MedicationHubPage({super.key, required this.repository});
  final LogRepository repository;
  @override
  State<MedicationHubPage> createState() => _MedicationHubPageState();
}

class _MedicationHubPageState extends State<MedicationHubPage> {
  List<MedicationSchedule> _schedules = const [];
  List<DueDose> _doses = const [];
  List<double?> _consistency = const [];
  Object? _zaraContextToken;

  @override
  void initState() {
    super.initState();
    _zaraContextToken = registerZaraContext(ZaraContextId.medication);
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
    final schedules = await widget.repository.medicationSchedules();
    final logs = await widget.repository.medications();
    if (!mounted) return;
    setState(() {
      _schedules = schedules;
      _doses = computeDueList(
        schedules: schedules,
        medicationLogs: logs,
        now: DateTime.now(),
      );
      _consistency = medConsistency30(schedules: schedules, logs: logs);
    });
  }

  Future<void> _quickAdd(String name) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddMedicationWizard(
          repository: widget.repository,
          initialName: name,
        ),
      ),
    );
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final es = v37Es(context);
    final now = DateTime.now();
    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final taken = _doses.where((d) => d.state == DoseState.taken).length;
    final dueNext = _doses
        .where((d) => d.state == DoseState.due || d.state == DoseState.upcoming)
        .firstOrNull;
    final dayLetters = es
        ? const ['L', 'M', 'X', 'J', 'V', 'S', 'D']
        : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Scaffold(
      appBar: AppBar(
        title: Text(es ? 'Medicación' : 'Medication'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: es ? 'Recordatorios' : 'Reminders',
            onPressed: () => v37Snack(
              context,
              es
                  ? 'Los recordatorios se activan al guardar una medicación.'
                  : 'Reminders turn on when you save a medication.',
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: es ? 'Añadir medicación' : 'Add medication',
            onPressed: () => _quickAdd(''),
          ),
        ],
      ),
      bottomNavigationBar: logWithZaraPill(context, widget.repository),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Week strip.
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    children: [
                      Text(dayLetters[i]),
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: monday.add(Duration(days: i)).day == now.day
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                        ),
                        child: Text(
                          '${monday.add(Duration(days: i)).day}',
                          style: TextStyle(
                            color: monday.add(Duration(days: i)).day == now.day
                                ? Theme.of(context).colorScheme.onPrimary
                                : null,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_schedules.isEmpty) ...[
            const Icon(Icons.local_florist_outlined, size: 64),
            const SizedBox(height: AppSpacing.md),
            Text(
              es
                  ? 'Termina de configurar tu medicación'
                  : 'Finish setting up your medication',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ] else ...[
            v37Card(
              context,
              Row(
                children: [
                  SizedBox(
                    width: 84,
                    height: 84,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: _doses.isEmpty ? 0 : taken / _doses.length,
                          strokeWidth: 8,
                        ),
                        Text(
                          '$taken/${_doses.length}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          es ? 'Tomadas hoy' : 'Taken today',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          dueNext == null
                              ? (es
                                    ? 'Nada pendiente hoy.'
                                    : 'Nothing due next today.')
                              : (es
                                    ? 'Siguiente: ${dueNext.schedule.name} '
                                          '${dueNext.scheduledAt.hour.toString().padLeft(2, '0')}:'
                                          '${dueNext.scheduledAt.minute.toString().padLeft(2, '0')}'
                                    : 'Due next: ${dueNext.schedule.name} '
                                          '${dueNext.scheduledAt.hour.toString().padLeft(2, '0')}:'
                                          '${dueNext.scheduledAt.minute.toString().padLeft(2, '0')}'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            v37Pill(
              context,
              es ? 'Marcar todas como tomadas' : 'Mark all as taken',
              icon: Icons.check,
              onPressed: () async {
                final n = await widget.repository.logAllDueMedicationsTaken();
                await _load();
                if (context.mounted) {
                  v37Snack(
                    context,
                    es
                        ? 'Marcadas $n dosis debidas.'
                        : 'Marked $n due dose${n == 1 ? '' : 's'} taken.',
                  );
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            for (final d in _doses)
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ListTile(
                  minTileHeight: 64,
                  leading: const Icon(Icons.medication_outlined),
                  title: Text(d.schedule.name),
                  subtitle: Text(
                    '${d.schedule.dose} · ${d.scheduledAt.hour.toString().padLeft(2, '0')}:${d.scheduledAt.minute.toString().padLeft(2, '0')} · ${d.state.name}',
                  ),
                  trailing: Icon(
                    d.state == DoseState.taken
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    semanticLabel: d.state.name,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            _consistencyCard(context),
            v37Pill(
              context,
              es ? 'Ver todas las medicaciones' : 'See all meds',
              filled: false,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MedsLogPage(repository: widget.repository),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          v37Card(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  es ? 'Añadir rápido' : 'Quick add',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final name in [
                      'Magnesium',
                      'Omega-3 fish oil',
                      'Vitamin B12',
                    ])
                      ActionChip(
                        avatar: const Icon(Icons.add, size: 18),
                        label: Text(name),
                        onPressed: () => _quickAdd(name),
                      ),
                  ],
                ),
                Text(
                  es
                      ? 'Sin consejo de dosis: tú introduces tu horario.'
                      : 'No dosing advice: you enter your own schedule.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _consistencyCard(BuildContext context) {
    final es = v37Es(context);
    String label(double? v) => v == null
        ? (es ? 'sin horario' : 'not scheduled')
        : v == 0
        ? (es ? 'ninguna tomada' : 'missed all')
        : v >= 1
        ? (es ? 'todas tomadas' : 'all taken')
        : '${(v * 100).round()}%';
    return v37Card(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            es ? 'Constancia' : 'Consistency',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(es ? 'Últimos 30 días' : 'Last 30 days'),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < _consistency.length; i++)
                Semantics(
                  label:
                      '${es ? 'Día' : 'Day'} ${i + 1}: ${label(_consistency[i])}',
                  child: Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _consistency[i] == null
                          ? Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest
                          : Color.lerp(
                              Theme.of(context).colorScheme.errorContainer,
                              Theme.of(context).colorScheme.primaryContainer,
                              _consistency[i]!,
                            ),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    child: Icon(
                      _consistency[i] == null
                          ? Icons.remove
                          : _consistency[i]! >= 1
                          ? Icons.check
                          : _consistency[i] == 0
                          ? Icons.close
                          : Icons.remove,
                      size: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            es
                ? '✕ ninguna tomada · − parcial o sin horario · ✓ todas tomadas'
                : '✕ missed all · − partial or not scheduled · ✓ all taken',
          ),
        ],
      ),
    );
  }
}

class AddMedicationWizard extends StatefulWidget {
  const AddMedicationWizard({
    super.key,
    required this.repository,
    this.initialName = '',
  });
  final LogRepository repository;
  final String initialName;
  @override
  State<AddMedicationWizard> createState() => _AddMedicationWizardState();
}

class _AddMedicationWizardState extends State<AddMedicationWizard> {
  int _step = 0;
  late final _name = TextEditingController(text: widget.initialName);
  final _nickname = TextEditingController();
  final _dose = TextEditingController();
  final _notes = TextEditingController();
  final _formSearch = TextEditingController();
  String _form = 'Tablet';
  String _frequency = 'Every day';
  final List<TimeOfDay> _times = [const TimeOfDay(hour: 8, minute: 0)];
  DateTime _start = DateTime.now();
  DateTime? _end;
  bool _reminders = true;
  final Set<String> _noteChips = {};

  static const _commonForms = ['Capsule', 'Tablet', 'Pill', 'Syrup'];
  static const _moreForms = [
    'Caplet',
    'Chewable',
    'Lozenge',
    'Patch',
    'Drops',
    'Cream',
    'Inhaler',
    'Injection',
    'Powder',
    'Spray',
  ];
  static const _frequencies = [
    'Every day',
    'Every other day',
    'Weekly',
    'As needed',
  ];

  String _formEs(String f) => switch (f) {
    'Capsule' => 'Cápsula',
    'Tablet' => 'Tableta',
    'Pill' => 'Pastilla',
    'Syrup' => 'Jarabe',
    'Caplet' => 'Capleta',
    'Chewable' => 'Masticable',
    'Lozenge' => 'Pastilla para chupar',
    'Patch' => 'Parche',
    'Drops' => 'Gotas',
    'Cream' => 'Crema',
    'Inhaler' => 'Inhalador',
    'Injection' => 'Inyección',
    'Powder' => 'Polvo',
    'Spray' => 'Aerosol',
    _ => f,
  };

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final schedule = await widget.repository.addMedicationSchedule(
      name: _nickname.text.trim().isEmpty
          ? name
          : '${_nickname.text.trim()} ($name)',
      dose: _dose.text.trim().isEmpty
          ? '1 ${_form.toLowerCase()}'
          : _dose.text.trim(),
      times: [
        for (final t in _times)
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
      ],
    );
    final store = V37Store(widget.repository);
    final meta = await store.readMap('v37_med_meta');
    meta[schedule.id] = {
      'name': name,
      'nickname': _nickname.text.trim(),
      'form': _form,
      'dose': _dose.text.trim(),
      'frequency': _frequency,
      'start': _start.toIso8601String(),
      'end': _end?.toIso8601String(),
      'notes': _notes.text.trim(),
      'noteChips': _noteChips.toList(),
      'reminders': _reminders,
    };
    await store.write('v37_med_meta', meta);
    // Notification permission is requested only now, at save, and
    // only when reminders are on (Tony UI pick).
    if (_reminders) {
      try {
        await const MethodChannel(
          'zebraguardian/notifications',
        ).invokeMethod<bool>('requestPermission');
      } catch (_) {
        // Platform without the channel: reminders stay a saved
        // preference; nothing is faked.
      }
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final es = v37Es(context);
    final titles = es
        ? [
            'Añadir medicación',
            'Elige la forma',
            '¿Cuándo la tomas?',
            '¿Alguna nota?',
          ]
        : [
            'Add medication',
            'Choose the form',
            'When do you take it?',
            'Any notes?',
          ];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_step]),
        leading: IconButton(
          icon: Icon(_step == 0 ? Icons.close : Icons.arrow_back),
          onPressed: () =>
              _step == 0 ? Navigator.pop(context) : setState(() => _step--),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: v37Pill(
            context,
            _step < 3
                ? (es ? 'Continuar' : 'Continue')
                : (es
                      ? 'Añadir ${_name.text.trim()}'
                      : 'Add ${_name.text.trim()}'),
            onPressed: _name.text.trim().isEmpty
                ? null
                : () => _step < 3 ? setState(() => _step++) : _save(),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Progress dots with count text.
          Row(
            children: [
              for (var i = 0; i < 4; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(
                    i <= _step
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 18,
                  ),
                ),
              Text('${_step + 1}/4'),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_step == 0) ...[
            TextField(
              controller: _name,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: es ? 'p. ej. Ibuprofeno' : 'e.g. Ibuprofen',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _nickname,
              decoration: InputDecoration(
                hintText: es ? '+ Añade un apodo' : '+ Add a nickname',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
          if (_step == 1) ...[
            TextField(
              controller: _formSearch,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: es ? 'Buscar formas' : 'Search forms',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            for (final (label, forms) in [
              (es ? 'FORMAS COMUNES' : 'COMMON FORMS', _commonForms),
              (es ? 'MÁS FORMAS' : 'MORE FORMS', _moreForms),
            ]) ...[
              const SizedBox(height: AppSpacing.md),
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              for (final f in forms.where(
                (f) =>
                    _formSearch.text.isEmpty ||
                    f.toLowerCase().contains(_formSearch.text.toLowerCase()),
              ))
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: _form == f
                        ? BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          )
                        : BorderSide.none,
                  ),
                  child: ListTile(
                    minTileHeight: 64,
                    leading: const Icon(Icons.medication_outlined),
                    title: Text(es ? _formEs(f) : f),
                    trailing: _form == f
                        ? const Icon(Icons.check_circle)
                        : null,
                    onTap: () => setState(() => _form = f),
                  ),
                ),
            ],
          ],
          if (_step == 2) ...[
            TextField(
              controller: _dose,
              decoration: InputDecoration(
                hintText: es
                    ? 'Dosis (como te la recetaron)'
                    : 'Dose (as prescribed for you)',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              es ? 'Con qué frecuencia' : 'How often',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in _frequencies)
                  ChoiceChip(
                    label: Text(
                      es
                          ? switch (f) {
                              'Every day' => 'Cada día',
                              'Every other day' => 'Día por medio',
                              'Weekly' => 'Semanal',
                              _ => 'Según necesidad',
                            }
                          : f,
                    ),
                    selected: _frequency == f,
                    onSelected: (_) => setState(() => _frequency = f),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              es ? 'Horas' : 'Times',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (var i = 0; i < _times.length; i++)
              ListTile(
                minTileHeight: 64,
                leading: const Icon(Icons.schedule),
                title: Text(_times[i].format(context)),
                subtitle: Text(
                  '1 ${es ? _formEs(_form).toLowerCase() : _form.toLowerCase()}',
                ),
                trailing: _times.length > 1
                    ? IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: es ? 'Quitar hora' : 'Remove time',
                        onPressed: () => setState(() => _times.removeAt(i)),
                      )
                    : null,
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _times[i],
                  );
                  if (picked != null) {
                    setState(() => _times[i] = picked);
                  }
                },
              ),
            TextButton.icon(
              onPressed: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 20, minute: 0),
                );
                if (picked != null) setState(() => _times.add(picked));
              },
              icon: const Icon(Icons.add),
              label: Text(es ? 'Añadir otra hora' : 'Add another time'),
            ),
            ListTile(
              minTileHeight: 64,
              title: Text(es ? 'Fecha de inicio' : 'Start date'),
              subtitle: Text(
                '${_start.year}-${_start.month.toString().padLeft(2, '0')}-${_start.day.toString().padLeft(2, '0')}',
              ),
              trailing: const Icon(Icons.calendar_month_outlined),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _start,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                );
                if (picked != null) setState(() => _start = picked);
              },
            ),
            ListTile(
              minTileHeight: 64,
              title: Text(es ? 'Fecha de fin' : 'End date'),
              subtitle: Text(
                _end == null
                    ? (es ? 'No fijada' : 'Not set')
                    : '${_end!.year}-${_end!.month.toString().padLeft(2, '0')}-${_end!.day.toString().padLeft(2, '0')}',
              ),
              trailing: const Icon(Icons.calendar_month_outlined),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _end ?? _start,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                );
                if (picked != null) setState(() => _end = picked);
              },
            ),
            SwitchListTile(
              title: Text(es ? 'Recordatorios' : 'Reminders'),
              subtitle: Text(
                es
                    ? 'El permiso se pide al guardar.'
                    : 'Permission is asked when you save.',
              ),
              value: _reminders,
              onChanged: (v) => setState(() => _reminders = v),
            ),
          ],
          if (_step == 3) ...[
            TextField(
              controller: _notes,
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: es
                    ? 'Con comida, antes de dormir, después del desayuno…'
                    : 'Take with food, before bed, after breakfast…',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final chip in [
                  ('With food', 'Con comida'),
                  ('Empty stomach', 'Estómago vacío'),
                  ('Before bed', 'Antes de dormir'),
                ])
                  FilterChip(
                    label: Text('+ ${es ? chip.$2 : chip.$1}'),
                    selected: _noteChips.contains(chip.$1),
                    onSelected: (v) => setState(
                      () => v
                          ? _noteChips.add(chip.$1)
                          : _noteChips.remove(chip.$1),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              es
                  ? 'Sin consejo de dosis. Sigue a tu equipo de cuidado.'
                  : 'No dosing advice. Follow your care team.',
            ),
          ],
        ],
      ),
    );
  }
}
