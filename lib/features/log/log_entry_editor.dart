import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import 'log_shared.dart';
import 'stool_color_picker.dart';

/// Shared log-entry editors (owner request, 2026-12-07: "need to
/// be able to edit logs if a mistake is made"). The edit dialogs
/// lived in the log-result card only — a mistake found after the
/// card closed could not be fixed. They now live here, one
/// function per entry type, and both the card (immediate
/// post-save review) and the daily report (the history view, any
/// day, any time after logging) call the same dialogs, so a fix
/// made in one place behaves the same in the other. Each editor
/// shows the dialog, persists through the repository, and returns
/// the updated entry on save, or null when the user cancels (or,
/// for meals, when the foods field is left empty — the card's
/// rule, kept). Callers that already watch the repository
/// (the daily report) need no refresh; the card replaces its
/// local copy from the return value.
const _vitalsPositions = ['Lying', 'Sitting', 'Standing'];

Future<bool> confirmRemoveEntry(BuildContext context) async {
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
  return confirmed == true;
}

Future<SymptomEntry?> editSymptomEntry(
  BuildContext context, {
  required LogRepository repository,
  required SymptomEntry entry,
}) async {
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
                        onSelected: (_) =>
                            setDialogState(() => severity = i),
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
  if (saved != true) return null;
  final updated = SymptomEntry(
    id: entry.id,
    timestamp: entry.timestamp,
    symptom: entry.symptom,
    severity: severity,
    notes: notes.text.trim(),
    photoId: entry.photoId,
  );
  await repository.updateSymptomEntry(updated);
  return updated;
}

Future<MedicationEntry?> editMedicationEntry(
  BuildContext context, {
  required LogRepository repository,
  required MedicationEntry entry,
}) async {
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
                    onSelected: (_) =>
                        setDialogState(() => status = 'taken'),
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
  if (saved != true) return null;
  final updated = MedicationEntry(
    id: entry.id,
    timestamp: entry.timestamp,
    name: entry.name,
    dose: entry.dose,
    notes: notes.text.trim(),
    status: status,
    photoId: entry.photoId,
  );
  await repository.updateMedicationEntry(updated);
  return updated;
}

Future<MealEntry?> editMealEntry(
  BuildContext context, {
  required LogRepository repository,
  required MealEntry entry,
}) async {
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
  if (saved != true) return null;
  final parsedFoods = foods.text
      .split(',')
      .map((f) => f.trim())
      .where((f) => f.isNotEmpty)
      .toList();
  if (parsedFoods.isEmpty) return null;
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
  await repository.updateMealEntry(updated);
  return updated;
}

Future<PainEntry?> editPainEntry(
  BuildContext context, {
  required LogRepository repository,
  required PainEntry entry,
}) async {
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
  if (saved != true) return null;
  final updated = PainEntry(
    id: entry.id,
    timestamp: entry.timestamp,
    level: level,
  );
  await repository.updatePainEntry(updated);
  return updated;
}

Future<BristolEntry?> editBristolEntry(
  BuildContext context, {
  required LogRepository repository,
  required BristolEntry entry,
}) async {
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
  if (saved != true) return null;
  final updated = BristolEntry(
    id: entry.id,
    timestamp: entry.timestamp,
    type: type,
    color: color,
  );
  await repository.updateBristolEntry(updated);
  return updated;
}

Future<VitalsEntry?> editVitalsEntry(
  BuildContext context, {
  required LogRepository repository,
  required VitalsEntry entry,
}) async {
  final s = context.strings;
  var position = entry.position;
  final heartRate =
      TextEditingController(text: entry.heartRate?.toString() ?? '');
  final systolic =
      TextEditingController(text: entry.systolic?.toString() ?? '');
  final diastolic =
      TextEditingController(text: entry.diastolic?.toString() ?? '');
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
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _vitalsPositions.length; i++)
                    ChoiceChip(
                      label: Text(s.vitalsPositions[i]),
                      selected: position == _vitalsPositions[i],
                      onSelected: (_) => setDialogState(
                        () => position = _vitalsPositions[i],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: heartRate,
                decoration: InputDecoration(labelText: s.heartRate),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: systolic,
                decoration: InputDecoration(labelText: s.systolic),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: diastolic,
                decoration: InputDecoration(labelText: s.diastolic),
                keyboardType: TextInputType.number,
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
  if (saved != true) return null;
  final updated = VitalsEntry(
    id: entry.id,
    timestamp: entry.timestamp,
    position: position,
    heartRate: int.tryParse(heartRate.text.trim()),
    systolic: int.tryParse(systolic.text.trim()),
    diastolic: int.tryParse(diastolic.text.trim()),
    notes: notes.text.trim(),
    photoId: entry.photoId,
  );
  await repository.updateVitalsEntry(updated);
  return updated;
}
