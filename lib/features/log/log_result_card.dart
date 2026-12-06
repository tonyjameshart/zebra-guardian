import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import 'log_shared.dart';
import 'stool_color_picker.dart';

/// The log result card (owner spec, 2026-12-04, refined the same
/// day): after ANY save — voice or manual — a card pops up for
/// accuracy review, with the same content as the sample log
/// report the owner approved (entries as recorded, with the
/// "heard" line for voice entries). It shows exactly what was
/// just logged (each entry's type, name, severity or status, and
/// time; for voice logs, the transcribed text the entries were
/// parsed from), the user can correct an entry in place — change
/// a severity, flip a medication's status, fix a meal's foods,
/// edit notes — or remove a wrong entry outright, and the card
/// closes easily back to what they were doing. This is the
/// standard post-log landing for every logging path; it extends
/// the cc3479f confirmation dialog, which could be read but not
/// corrected. The full patient log report and the daily report
/// live in history for review and sharing.
Future<void> showLogResultCard(
  BuildContext context, {
  required LogRepository repository,
  List<SymptomEntry> symptoms = const [],
  List<MedicationEntry> medications = const [],
  List<MealEntry> meals = const [],
  List<PainEntry> pains = const [],
  List<BristolEntry> bristols = const [],
  String? sourceText,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => LogResultCard(
      repository: repository,
      symptoms: symptoms,
      medications: medications,
      meals: meals,
      pains: pains,
      bristols: bristols,
      sourceText: sourceText,
    ),
  );
}

class LogResultCard extends StatefulWidget {
  const LogResultCard({
    super.key,
    required this.repository,
    this.symptoms = const [],
    this.medications = const [],
    this.meals = const [],
    this.pains = const [],
    this.bristols = const [],
    this.sourceText,
  });

  final LogRepository repository;
  final List<SymptomEntry> symptoms;
  final List<MedicationEntry> medications;
  final List<MealEntry> meals;
  final List<PainEntry> pains;
  final List<BristolEntry> bristols;

  /// The words the entries were parsed from, when the save came
  /// from the voice log: shown verbatim so the user can check the
  /// parse against what they actually said.
  final String? sourceText;

  @override
  State<LogResultCard> createState() => _LogResultCardState();
}

class _LogResultCardState extends State<LogResultCard> {
  late final List<SymptomEntry> _symptoms = [...widget.symptoms];
  late final List<MedicationEntry> _medications = [...widget.medications];
  late final List<MealEntry> _meals = [...widget.meals];
  late final List<PainEntry> _pains = [...widget.pains];
  late final List<BristolEntry> _bristols = [...widget.bristols];

  bool get _isEmpty =>
      _symptoms.isEmpty &&
      _medications.isEmpty &&
      _meals.isEmpty &&
      _pains.isEmpty &&
      _bristols.isEmpty;

  Future<void> _remove({
    required Future<void> Function() delete,
    required void Function() drop,
  }) async {
    final s = context.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.logResultRemoveTitle),
        content: Text(s.logResultRemoveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.removeAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await delete();
    if (!mounted) return;
    setState(drop);
  }

  Future<void> _editSymptom(SymptomEntry entry) async {
    final s = context.strings;
    final isFeelingWell = entry.symptom == kFeelingWellSymptom;
    var severity = entry.severity;
    final notes = TextEditingController(text: entry.notes);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(s.logResultEditTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  symptomDisplayName(s, entry),
                  style: Theme.of(dialogContext).textTheme.titleMedium,
                ),
                // The feeling-well entry's severity is 0 by
                // definition; it is not offered for editing.
                if (!isFeelingWell) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i <= 5; i++)
                        ChoiceChip(
                          label: Text(
                            i == 0
                                ? s.severityNoneWord
                                : '$i · ${s.severityWord(i)}',
                          ),
                          selected: severity == i,
                          onSelected: (_) => setDialogState(() => severity = i),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: notes,
                  decoration: InputDecoration(labelText: s.notesOptional),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(s.cancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(s.saveAction),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;
    final updated = SymptomEntry(
      id: entry.id,
      timestamp: entry.timestamp,
      symptom: entry.symptom,
      severity: severity,
      notes: notes.text.trim(),
      photoId: entry.photoId,
    );
    await widget.repository.updateSymptomEntry(updated);
    if (!mounted) return;
    setState(() {
      final i = _symptoms.indexWhere((e) => e.id == entry.id);
      if (i >= 0) _symptoms[i] = updated;
    });
  }

  Future<void> _editMedication(MedicationEntry entry) async {
    final s = context.strings;
    var status = entry.status;
    final notes = TextEditingController(text: entry.notes);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(s.logResultEditTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.dose.isEmpty
                      ? entry.name
                      : '${entry.name} · ${entry.dose}',
                  style: Theme.of(dialogContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(s.takenChip),
                      selected: status == 'taken',
                      onSelected: (_) => setDialogState(() => status = 'taken'),
                    ),
                    ChoiceChip(
                      label: Text(s.skippedChip),
                      selected: status == 'skipped',
                      onSelected: (_) =>
                          setDialogState(() => status = 'skipped'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notes,
                  decoration: InputDecoration(labelText: s.notesOptional),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(s.cancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(s.saveAction),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;
    final updated = MedicationEntry(
      id: entry.id,
      timestamp: entry.timestamp,
      name: entry.name,
      dose: entry.dose,
      notes: notes.text.trim(),
      status: status,
      photoId: entry.photoId,
    );
    await widget.repository.updateMedicationEntry(updated);
    if (!mounted) return;
    setState(() {
      final i = _medications.indexWhere((e) => e.id == entry.id);
      if (i >= 0) _medications[i] = updated;
    });
  }

  Future<void> _editMeal(MealEntry entry) async {
    final s = context.strings;
    final foods = TextEditingController(text: entry.foods.join(', '));
    final notes = TextEditingController(text: entry.notes);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.logResultEditTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.mealType,
                style: Theme.of(dialogContext).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: foods,
                decoration: InputDecoration(labelText: s.foodsLabel),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notes,
                decoration: InputDecoration(labelText: s.notesOptional),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.saveAction),
          ),
        ],
      ),
    );
    if (saved != true || !mounted) return;
    final parsedFoods = foods.text
        .split(',')
        .map((f) => f.trim())
        .where((f) => f.isNotEmpty)
        .toList();
    if (parsedFoods.isEmpty) return;
    final updated = MealEntry(
      id: entry.id,
      timestamp: entry.timestamp,
      mealType: entry.mealType,
      foods: parsedFoods,
      glutenFree: entry.glutenFree,
      ateOut: entry.ateOut,
      notes: notes.text.trim(),
      photoId: entry.photoId,
    );
    await widget.repository.updateMealEntry(updated);
    if (!mounted) return;
    setState(() {
      final i = _meals.indexWhere((e) => e.id == entry.id);
      if (i >= 0) _meals[i] = updated;
    });
  }

  Future<void> _editPain(PainEntry entry) async {
    final s = context.strings;
    var level = entry.level;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(s.logResultEditTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.painLevelLine(entry.level),
                  style: Theme.of(dialogContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 1; i <= 10; i++)
                      ChoiceChip(
                        label: Text('$i · ${s.painLevelLabel(i)}'),
                        selected: level == i,
                        onSelected: (_) => setDialogState(() => level = i),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(s.cancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(s.saveAction),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;
    final updated = PainEntry(
      id: entry.id,
      timestamp: entry.timestamp,
      level: level,
    );
    await widget.repository.updatePainEntry(updated);
    if (!mounted) return;
    setState(() {
      final i = _pains.indexWhere((e) => e.id == entry.id);
      if (i >= 0) _pains[i] = updated;
    });
  }

  Future<void> _editBristol(BristolEntry entry) async {
    final s = context.strings;
    var type = entry.type;
    var color = entry.color;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(s.logResultEditTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.bristolTypeLine(entry.type, entry.color),
                  style: Theme.of(dialogContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 1; i <= 7; i++)
                      ChoiceChip(
                        label: Text(s.bristolTypeLabel(i)),
                        selected: type == i,
                        onSelected: (_) => setDialogState(() => type = i),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  s.bristolColorTitle,
                  style: Theme.of(dialogContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                StoolColorPicker(
                  selected: color,
                  onSelected: (picked) =>
                      setDialogState(() => color = picked),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(s.cancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(s.saveAction),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;
    final updated = BristolEntry(
      id: entry.id,
      timestamp: entry.timestamp,
      type: type,
      color: color,
    );
    await widget.repository.updateBristolEntry(updated);
    if (!mounted) return;
    setState(() {
      final i = _bristols.indexWhere((e) => e.id == entry.id);
      if (i >= 0) _bristols[i] = updated;
    });
  }

  Widget _row({
    required IconData icon,
    required String title,
    required String detail,
    required VoidCallback onEdit,
    required VoidCallback onRemove,
  }) {
    final s = context.strings;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  Text(detail),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: s.logResultEditTitle,
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: s.removeAction,
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final source = widget.sourceText?.trim() ?? '';
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.logResultTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: s.doneAction,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                children: [
                  Text(s.logResultIntro),
                  if (source.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.logResultFromVoice,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text('“$source”'),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (_isEmpty) Text(s.logResultEmpty),
                  for (final entry in _symptoms)
                    _row(
                      icon: Icons.healing,
                      title: symptomDisplayName(s, entry),
                      detail:
                          '${formatLogTime(entry.timestamp)} · '
                          '${symptomSeverityLine(s, entry)}'
                          '${entry.notes.isEmpty ? '' : ' · ${entry.notes}'}',
                      onEdit: () => _editSymptom(entry),
                      onRemove: () => _remove(
                        delete: () => widget.repository.deleteSymptom(entry.id),
                        drop: () =>
                            _symptoms.removeWhere((e) => e.id == entry.id),
                      ),
                    ),
                  for (final entry in _medications)
                    _row(
                      icon: Icons.medication,
                      title: entry.dose.isEmpty
                          ? entry.name
                          : '${entry.name} · ${entry.dose}',
                      detail:
                          '${formatLogTime(entry.timestamp)} · '
                          '${entry.status == 'skipped' ? s.skippedChip : s.takenChip}'
                          '${entry.notes.isEmpty ? '' : ' · ${entry.notes}'}',
                      onEdit: () => _editMedication(entry),
                      onRemove: () => _remove(
                        delete: () =>
                            widget.repository.deleteMedication(entry.id),
                        drop: () =>
                            _medications.removeWhere((e) => e.id == entry.id),
                      ),
                    ),
                  for (final entry in _meals)
                    _row(
                      icon: Icons.restaurant,
                      title: entry.mealType,
                      detail:
                          '${formatLogTime(entry.timestamp)} · '
                          '${entry.foods.join(', ')}'
                          '${entry.notes.isEmpty ? '' : ' · ${entry.notes}'}',
                      onEdit: () => _editMeal(entry),
                      onRemove: () => _remove(
                        delete: () => widget.repository.deleteMeal(entry.id),
                        drop: () => _meals.removeWhere((e) => e.id == entry.id),
                      ),
                    ),
                  for (final entry in _pains)
                    _row(
                      icon: Icons.favorite,
                      title: s.painLevelLine(entry.level),
                      detail:
                          '${formatLogTime(entry.timestamp)} · '
                          '${s.painLevelDescription(entry.level)}',
                      onEdit: () => _editPain(entry),
                      onRemove: () => _remove(
                        delete: () => widget.repository.deletePain(entry.id),
                        drop: () =>
                            _pains.removeWhere((e) => e.id == entry.id),
                      ),
                    ),
                  for (final entry in _bristols)
                    _row(
                      icon: Icons.wc,
                      title: s.bristolTypeLine(entry.type, entry.color),
                      detail:
                          '${formatLogTime(entry.timestamp)} · '
                          '${s.bristolTypeDescription(entry.type)}',
                      onEdit: () => _editBristol(entry),
                      onRemove: () => _remove(
                        delete: () =>
                            widget.repository.deleteBristol(entry.id),
                        drop: () => _bristols.removeWhere(
                          (e) => e.id == entry.id,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
                child: Text(s.doneAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
