import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'log_entry_editor.dart';

/// One entered log as a tappable, editable row (owner direction,
/// 2026-12-09: verify accuracy and change as needed). Shared by
/// the last-24-hours card and the History view so an entry edits
/// the same way everywhere, through the shared editor dialogs.
class EditableEntry {
  const EditableEntry({
    required this.when,
    required this.icon,
    required this.text,
    required this.onEdit,
    required this.onDelete,
    this.correctionText = '',
  });

  final DateTime when;
  final IconData icon;
  final String text;

  /// The correction audit lines for this entry in the current
  /// language (2026-12-13), '' when never corrected.
  final String correctionText;
  final Future<void> Function(BuildContext context) onEdit;
  final Future<void> Function() onDelete;
}

/// Builds editable rows for every entry type, newest first.
/// [since] limits to a window (the last 24 hours); null is all
/// history. [query] filters by the row text, case-insensitive.
List<EditableEntry> editableEntries({
  required BuildContext context,
  required LogRepository repository,
  required List<SymptomEntry> symptoms,
  required List<PainEntry> pains,
  required List<BristolEntry> bristols,
  required List<MealEntry> meals,
  required List<MedicationEntry> meds,
  DateTime? since,
  String query = '',
}) {
  final s = context.strings;
  bool keep(DateTime t, String text) =>
      (since == null || !t.isBefore(since)) &&
      (query.isEmpty || text.toLowerCase().contains(query.toLowerCase()));
  final rows = <EditableEntry>[
    for (final e in symptoms)
      if (keep(e.timestamp, e.symptom))
        EditableEntry(
          when: e.timestamp,
          icon: Icons.healing_outlined,
          text: '${e.symptom} · ${e.severity}/5',
          correctionText: s.correctionLines(e.corrections),
          onEdit: (c) => editSymptomEntry(c, repository: repository, entry: e),
          onDelete: () => repository.deleteSymptom(e.id),
        ),
    for (final e in pains)
      if (keep(e.timestamp, s.dailyPainTitle))
        EditableEntry(
          when: e.timestamp,
          icon: Icons.bolt_outlined,
          text: '${s.dailyPainTitle} · ${e.level}/10',
          correctionText: s.correctionLines(e.corrections),
          onEdit: (c) => editPainEntry(c, repository: repository, entry: e),
          onDelete: () => repository.deletePain(e.id),
        ),
    for (final e in bristols)
      if (keep(e.timestamp, s.dailyBristolTitle))
        EditableEntry(
          when: e.timestamp,
          icon: Icons.water_drop_outlined,
          text: '${s.dailyBristolTitle} · ${e.type}/7',
          correctionText: s.correctionLines(e.corrections),
          onEdit: (c) => editBristolEntry(c, repository: repository, entry: e),
          onDelete: () => repository.deleteBristol(e.id),
        ),
    for (final e in meals)
      if (keep(e.timestamp, '${e.mealType} ${e.foods.join(' ')}'))
        EditableEntry(
          when: e.timestamp,
          icon: Icons.restaurant_outlined,
          text: '${e.mealType}: ${e.foods.join(', ')}',
          correctionText: s.correctionLines(e.corrections),
          onEdit: (c) => editMealEntry(c, repository: repository, entry: e),
          onDelete: () => repository.deleteMeal(e.id),
        ),
    for (final e in meds)
      if (keep(e.timestamp, e.name))
        EditableEntry(
          when: e.timestamp,
          icon: Icons.medication_outlined,
          text: e.dose.isEmpty ? e.name : '${e.name} ${e.dose}',
          correctionText: s.correctionLines(e.corrections),
          onEdit: (c) =>
              editMedicationEntry(c, repository: repository, entry: e),
          onDelete: () => repository.deleteMedication(e.id),
        ),
  ]..sort((a, b) => b.when.compareTo(a.when));
  return rows;
}

/// Watches every entry stream and rebuilds with the latest lists.
class EntryStreams extends StatefulWidget {
  const EntryStreams({
    super.key,
    required this.repository,
    required this.builder,
  });

  final LogRepository repository;
  final Widget Function(
    List<SymptomEntry> symptoms,
    List<PainEntry> pains,
    List<BristolEntry> bristols,
    List<MealEntry> meals,
    List<MedicationEntry> meds,
  )
  builder;

  @override
  State<EntryStreams> createState() => _EntryStreamsState();
}

class _EntryStreamsState extends State<EntryStreams> {
  List<SymptomEntry> _symptoms = const [];
  List<PainEntry> _pains = const [];
  List<BristolEntry> _bristols = const [];
  List<MealEntry> _meals = const [];
  List<MedicationEntry> _meds = const [];
  final List<StreamSubscription<dynamic>> _subs = [];

  @override
  void initState() {
    super.initState();
    final repo = widget.repository;
    _subs.addAll([
      repo.watchSymptoms().listen((v) => _update(() => _symptoms = v)),
      repo.watchPains().listen((v) => _update(() => _pains = v)),
      repo.watchBristols().listen((v) => _update(() => _bristols = v)),
      repo.watchMeals().listen((v) => _update(() => _meals = v)),
      repo.watchMedications().listen((v) => _update(() => _meds = v)),
    ]);
  }

  void _update(void Function() apply) {
    if (mounted) setState(apply);
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(_symptoms, _pains, _bristols, _meals, _meds);
}

String entryTimeLabel(DateTime when, bool spanish) {
  final minute = when.minute.toString().padLeft(2, '0');
  if (spanish) return '${when.hour}:$minute';
  final hour12 = when.hour % 12 == 0 ? 12 : when.hour % 12;
  return '$hour12:$minute ${when.hour < 12 ? 'AM' : 'PM'}';
}

/// One editable entry row: tap to edit, trash to remove (with
/// confirmation). The edit affordance is explicit, not hidden
/// behind a long-press (discoverability, owner report 2026-12-09).
class EditableEntryTile extends StatelessWidget {
  const EditableEntryTile({super.key, required this.entry});

  final EditableEntry entry;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final spanish = Localizations.localeOf(context).languageCode == 'es';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(entry.icon, size: 20),
      title: Text(entry.text),
      subtitle: Text(
        entryTimeLabel(entry.when, spanish) +
            (entry.correctionText.isEmpty
                ? ''
                : '\n${entry.correctionText}'),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: s.editTooltip,
            onPressed: () => entry.onEdit(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: s.deleteTooltip,
            onPressed: () async {
              if (await confirmRemoveEntry(context)) {
                await entry.onDelete();
              }
            },
          ),
        ],
      ),
      onTap: () => entry.onEdit(context),
    );
  }
}

/// Card padding shared by the entry surfaces.
const entryCardPadding = EdgeInsets.all(AppSpacing.md);
