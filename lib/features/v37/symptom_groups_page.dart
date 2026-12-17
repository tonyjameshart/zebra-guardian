import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../theme.dart';
import '../shared/collapsible_section.dart';
import 'v37_core.dart';
import 'v37_ui.dart';

/// Log a symptom with groups (Tony UI picks 2026-12-17).
/// Persisted: added groups, custom groups, pins, hidden, renames.
class SymptomGroupsPage extends StatefulWidget {
  const SymptomGroupsPage({super.key, required this.repository});
  final LogRepository repository;
  @override
  State<SymptomGroupsPage> createState() => _SymptomGroupsPageState();
}

class _SymptomGroupsPageState extends State<SymptomGroupsPage> {
  String _query = '';
  String _groupId = 'all';
  final Set<String> _selected = {};
  Set<String> _addedGroups = {'tummy'};
  List<Map<String, dynamic>> _customGroups = [];
  Set<String> _pins = {};
  Set<String> _hidden = {};
  Map<String, String> _renames = {};
  ({int daysAgo, List<String> symptoms})? _copy;
  bool _editMode = false;

  V37Store get _store => V37Store(widget.repository);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final state = await _store.readMap('v37_symptom_groups');
    final symptoms = await widget.repository.symptoms();
    if (!mounted) return;
    setState(() {
      _addedGroups = {
        for (final e in (state['added'] as List? ?? ['tummy'])) '$e',
      };
      _customGroups = [
        for (final e in (state['custom'] as List? ?? []))
          Map<String, dynamic>.from(e as Map),
      ];
      _pins = {for (final e in (state['pins'] as List? ?? [])) '$e'};
      _hidden = {for (final e in (state['hidden'] as List? ?? [])) '$e'};
      _renames = {
        for (final e in (state['renames'] as Map? ?? {}).entries)
          '${e.key}': '${e.value}',
      };
      _copy = copyCandidate(symptoms);
    });
  }

  Future<void> _persist() => _store.write('v37_symptom_groups', {
    'added': _addedGroups.toList(),
    'custom': _customGroups,
    'pins': _pins.toList(),
    'hidden': _hidden.toList(),
    'renames': _renames,
  });

  List<SymptomGroupDef> get _groups => [
    for (final g in kSymptomGroups)
      if (_addedGroups.contains(g.id)) g,
    for (final c in _customGroups)
      SymptomGroupDef(
        '${c['id']}',
        '${c['name']}',
        '${c['name']}',
        'everyday',
        [for (final s in (c['symptoms'] as List? ?? [])) '$s'],
      ),
  ];

  String _display(String canonical) =>
      _renames[canonical] ?? symptomDisplay(canonical, v37Es(context));

  List<String> get _visible {
    List<String> base;
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      base = allCatalogSymptoms
          .where(
            (s) =>
                s.toLowerCase().contains(q) ||
                _display(s).toLowerCase().contains(q),
          )
          .toList();
      if (base.isEmpty) base = [_query];
    } else if (_groupId == 'all') {
      base = [..._pins, ...allCatalogSymptoms.where((s) => !_pins.contains(s))];
    } else {
      final g = _groups.where((g) => g.id == _groupId);
      base = g.isEmpty ? [] : [...g.first.symptoms];
      base.sort(
        (a, b) => (_pins.contains(b) ? 1 : 0) - (_pins.contains(a) ? 1 : 0),
      );
    }
    return base.where((s) => !_hidden.contains(s)).toList();
  }

  Future<bool> _confirmDiscard() async {
    if (_selected.isEmpty) return true;
    final es = v37Es(context);
    final result = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.close, size: 36),
              Text(
                es ? '¿Descartar este registro?' : 'Discard this log?',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              Text(
                es
                    ? 'Tus ${_selected.length} síntomas no se guardarán.'
                    : 'Your ${_selected.length} symptoms will not be saved.',
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: v37Pill(
                      ctx,
                      es ? 'Seguir editando' : 'Keep editing',
                      filled: false,
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: v37Pill(
                      ctx,
                      es ? 'Descartar' : 'Discard',
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return result ?? false;
  }

  Future<void> _groupsSheet() async {
    final es = v37Es(context);
    var filter = 'all';
    var query = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final groups = kSymptomGroups.where((g) {
            final kindOk = filter == 'all' || g.kind == filter;
            final q = query.toLowerCase();
            final match =
                q.isEmpty ||
                g.nameEn.toLowerCase().contains(q) ||
                g.nameEs.toLowerCase().contains(q) ||
                g.symptoms.any((s) => s.toLowerCase().contains(q));
            return kindOk && match;
          }).toList();
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.85,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Text(
                    es ? 'Grupos' : 'Groups',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  ListTile(
                    minTileHeight: 64,
                    leading: const Icon(Icons.add),
                    title: Text(es ? 'Crea el tuyo' : 'Make your own'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      Navigator.pop(ctx);
                      await _makeOwnGroup();
                    },
                  ),
                  Text(
                    es
                        ? 'GRUPOS LISTOS — un toque lo añade. Puedes cambiarlo luego.'
                        : 'READY-MADE GROUPS — one tap adds it. You can change it later.',
                    style: Theme.of(ctx).textTheme.labelLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: es
                          ? 'Busca una condición o síntoma'
                          : 'Search a condition or symptom',
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (v) => setSheet(() => query = v.trim()),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final f in [
                        ('all', 'All', 'Todos'),
                        ('everyday', 'Everyday', 'Diario'),
                        ('condition', 'Conditions', 'Condiciones'),
                      ])
                        ChoiceChip(
                          label: Text(es ? f.$3 : f.$2),
                          selected: filter == f.$1,
                          onSelected: (_) => setSheet(() => filter = f.$1),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CollapsibleSection(
                    title: es ? 'Grupos listos' : 'Ready-made groups',
                    storageKey: 'symptom-ready-groups',
                    icon: Icons.group_work_outlined,
                    count: groups.length,
                    initiallyExpanded: query.isNotEmpty,
                    children: [
                      for (final g in groups)
                        Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ListTile(
                            minTileHeight: 72,
                            leading: const Icon(Icons.group_work_outlined),
                            title: Text(g.name(es)),
                            subtitle: Text(
                              '${g.symptoms.take(3).map((s) => symptomDisplay(s, es)).join(', ')}'
                              '${g.symptoms.length > 3 ? ' +${g.symptoms.length - 3} ${es ? 'más' : 'more'}' : ''}',
                            ),
                            trailing: _addedGroups.contains(g.id)
                                ? const Icon(Icons.check_circle)
                                : FilledButton(
                                    onPressed: () async {
                                      setState(() {
                                        _addedGroups.add(g.id);
                                        _groupId = g.id;
                                      });
                                      await _persist();
                                      if (ctx.mounted) Navigator.pop(ctx);
                                    },
                                    child: Text(es ? 'Añadir' : 'Add'),
                                  ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _makeOwnGroup() async {
    final es = v37Es(context);
    final nameCtl = TextEditingController();
    final picked = <String>{..._selected};
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.8,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text(
                  es ? 'Crea tu grupo' : 'Make your own group',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                TextField(
                  controller: nameCtl,
                  decoration: InputDecoration(
                    hintText: es ? 'Nombre del grupo' : 'Group name',
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in allCatalogSymptoms.take(40))
                      FilterChip(
                        label: Text(symptomDisplay(s, es)),
                        selected: picked.contains(s),
                        onSelected: (v) => setSheet(
                          () => v ? picked.add(s) : picked.remove(s),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                v37Pill(
                  ctx,
                  es ? 'Guardar grupo' : 'Save group',
                  onPressed: () async {
                    final name = nameCtl.text.trim();
                    if (name.isEmpty || picked.isEmpty) return;
                    final id =
                        'custom_${DateTime.now().millisecondsSinceEpoch}';
                    setState(() {
                      _customGroups.add({
                        'id': id,
                        'name': name,
                        'symptoms': picked.toList(),
                      });
                      _groupId = id;
                    });
                    await _persist();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _symptomMenu(String symptom) async {
    final es = v37Es(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(_display(symptom))),
            ListTile(
              leading: const Icon(Icons.push_pin_outlined),
              title: Text(
                _pins.contains(symptom)
                    ? (es ? 'Desfijar' : 'Unpin')
                    : (es ? 'Fijar' : 'Pin'),
              ),
              onTap: () => Navigator.pop(ctx, 'pin'),
            ),
            ListTile(
              leading: const Icon(Icons.group_work_outlined),
              title: Text(es ? 'Añadir a un grupo' : 'Add to a group'),
              onTap: () => Navigator.pop(ctx, 'group'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(es ? 'Renombrar' : 'Rename'),
              onTap: () => Navigator.pop(ctx, 'rename'),
            ),
            ListTile(
              leading: const Icon(Icons.visibility_off_outlined),
              title: Text(es ? 'Ocultar de la lista' : 'Hide from list'),
              onTap: () => Navigator.pop(ctx, 'hide'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'pin') {
      setState(
        () => _pins.contains(symptom)
            ? _pins.remove(symptom)
            : _pins.add(symptom),
      );
      await _persist();
    } else if (action == 'hide') {
      setState(() {
        _hidden.add(symptom);
        _selected.remove(symptom);
      });
      await _persist();
    } else if (action == 'rename') {
      final ctl = TextEditingController(text: _display(symptom));
      final name = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(es ? 'Renombrar' : 'Rename'),
          content: TextField(controller: ctl, autofocus: true),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(es ? 'Cancelar' : 'Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, ctl.text.trim()),
              child: Text(es ? 'Guardar' : 'Save'),
            ),
          ],
        ),
      );
      if (name != null && name.isNotEmpty) {
        setState(() => _renames[symptom] = name);
        await _persist();
      }
    } else if (action == 'group') {
      if (_customGroups.isEmpty) {
        await _makeOwnGroup();
      } else {
        final picked = await showModalBottomSheet<String>(
          context: context,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final c in _customGroups)
                  ListTile(
                    title: Text('${c['name']}'),
                    onTap: () => Navigator.pop(ctx, '${c['id']}'),
                  ),
              ],
            ),
          ),
        );
        if (picked != null) {
          setState(() {
            for (final c in _customGroups) {
              if (c['id'] == picked) {
                final list = [for (final s in (c['symptoms'] as List)) '$s'];
                if (!list.contains(symptom)) list.add(symptom);
                c['symptoms'] = list;
              }
            }
          });
          await _persist();
        }
      }
    }
  }

  Future<void> _logSelected() async {
    for (final s in _selected) {
      await widget.repository.logSymptom(symptom: s, severity: 1);
    }
    if (!mounted) return;
    final n = _selected.length;
    setState(() => _selected.clear());
    v37Snack(
      context,
      v37T(
        context,
        'Logged $n symptom${n == 1 ? '' : 's'}.',
        'Registrados $n síntomas.',
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final es = v37Es(context);
    final visible = _visible;
    final groupName = _groupId == 'all'
        ? (es ? 'TUS SÍNTOMAS' : 'YOUR SYMPTOMS')
        : _groups
              .where((g) => g.id == _groupId)
              .map((g) => g.name(es).toUpperCase())
              .firstOrNull;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(es ? 'Registrar un síntoma' : 'Log a symptom'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: es ? 'Cerrar' : 'Close',
            onPressed: () async {
              if (await _confirmDiscard() && context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: v37Pill(
              context,
              _selected.isEmpty
                  ? (es ? 'Elige tus síntomas' : 'Pick your symptoms')
                  : (es
                        ? 'Registrar ${_selected.length} síntomas'
                        : 'Log ${_selected.length} symptom${_selected.length == 1 ? '' : 's'}'),
              onPressed: _selected.isEmpty ? null : _logSelected,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('1 of 4', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: es
                    ? 'Busca o añade el tuyo'
                    : 'Search or add your own',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
              onSubmitted: (v) {
                if (v.trim().isNotEmpty) {
                  setState(() => _selected.add(v.trim()));
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(es ? 'Todos' : 'All'),
                    selected: _groupId == 'all',
                    onSelected: (_) => setState(() => _groupId = 'all'),
                  ),
                  for (final g in _groups)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(g.name(es)),
                        selected: _groupId == g.id,
                        onSelected: (_) => setState(() => _groupId = g.id),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ActionChip(
                      avatar: const Icon(Icons.add, size: 18),
                      label: Text(es ? 'Grupo' : 'Group'),
                      onPressed: _groupsSheet,
                    ),
                  ),
                ],
              ),
            ),
            if (_copy != null && _query.isEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ListTile(
                  minTileHeight: 64,
                  leading: const Icon(Icons.replay),
                  title: Text(
                    es
                        ? 'Copiar de hace ${_copy!.daysAgo} días'
                        : 'Copy from ${_copy!.daysAgo} day${_copy!.daysAgo == 1 ? '' : 's'} ago',
                  ),
                  subtitle: Text(
                    _copy!.symptoms
                        .map((s) => symptomDisplay(s, es))
                        .join(', '),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      setState(() => _selected.addAll(_copy!.symptoms)),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              _query.isNotEmpty
                  ? (es ? 'RESULTADOS' : 'RESULTS')
                  : '${groupName ?? ''} · ${visible.length} '
                        '${es ? 'SÍNTOMAS' : 'SYMPTOMS'}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            Text(
              es
                  ? '${_selected.length} de ${visible.length} elegidos'
                  : '${_selected.length} of ${visible.length} selected',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  label: Text(es ? 'Elegir todos' : 'Select all'),
                  onPressed: () => setState(() => _selected.addAll(visible)),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  label: Text(
                    _editMode
                        ? (es ? 'Listo' : 'Done')
                        : (es ? 'Editar' : 'Edit'),
                  ),
                  onPressed: () => setState(() => _editMode = !_editMode),
                ),
                if (_hidden.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  ActionChip(
                    label: Text(
                      es
                          ? 'Mostrar ocultos (${_hidden.length})'
                          : 'Show hidden (${_hidden.length})',
                    ),
                    onPressed: () async {
                      setState(() => _hidden.clear());
                      await _persist();
                    },
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            for (final s in visible)
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: _selected.contains(s)
                      ? BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        )
                      : BorderSide.none,
                ),
                child: ListTile(
                  minTileHeight: 64,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.healing_outlined),
                  ),
                  title: Text(_display(s)),
                  subtitle: _pins.contains(s)
                      ? Text(es ? 'Fijado' : 'Pinned')
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _selected.contains(s)
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        semanticLabel: _selected.contains(s)
                            ? (es ? 'Elegido' : 'Selected')
                            : (es ? 'No elegido' : 'Not selected'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.more_vert),
                        tooltip: es ? 'Opciones' : 'Options',
                        onPressed: () => _symptomMenu(s),
                      ),
                    ],
                  ),
                  onTap: () => setState(
                    () => _selected.contains(s)
                        ? _selected.remove(s)
                        : _selected.add(s),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
