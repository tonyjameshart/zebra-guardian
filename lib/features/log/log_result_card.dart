import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import 'log_entry_editor.dart';
import 'log_shared.dart';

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
/// live in history for review and sharing — and since
/// 2026-12-07 the daily report offers the same edit/remove
/// actions (shared dialogs in log_entry_editor.dart), so a
/// mistake found after this card closes can still be fixed.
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

  // The edit dialogs themselves live in log_entry_editor.dart,
  // shared with the daily report (owner request, 2026-12-07:
  // edit logs after the card closes too). The card's part is
  // only keeping its local copies in step with the result.
  Future<void> _remove({
    required Future<void> Function() delete,
    required void Function() drop,
  }) async {
    if (!await confirmRemoveEntry(context) || !mounted) return;
    await delete();
    if (!mounted) return;
    setState(drop);
  }

  Future<void> _editSymptom(SymptomEntry entry) async {
    final updated = await editSymptomEntry(
      context,
      repository: widget.repository,
      entry: entry,
    );
    if (updated == null || !mounted) return;
    setState(() {
      final i = _symptoms.indexWhere((e) => e.id == entry.id);
      if (i >= 0) _symptoms[i] = updated;
    });
  }

  Future<void> _editMedication(MedicationEntry entry) async {
    final updated = await editMedicationEntry(
      context,
      repository: widget.repository,
      entry: entry,
    );
    if (updated == null || !mounted) return;
    setState(() {
      final i = _medications.indexWhere((e) => e.id == entry.id);
      if (i >= 0) _medications[i] = updated;
    });
  }

  Future<void> _editMeal(MealEntry entry) async {
    final updated = await editMealEntry(
      context,
      repository: widget.repository,
      entry: entry,
    );
    if (updated == null || !mounted) return;
    setState(() {
      final i = _meals.indexWhere((e) => e.id == entry.id);
      if (i >= 0) _meals[i] = updated;
    });
  }

  Future<void> _editPain(PainEntry entry) async {
    final updated = await editPainEntry(
      context,
      repository: widget.repository,
      entry: entry,
    );
    if (updated == null || !mounted) return;
    setState(() {
      final i = _pains.indexWhere((e) => e.id == entry.id);
      if (i >= 0) _pains[i] = updated;
    });
  }

  Future<void> _editBristol(BristolEntry entry) async {
    final updated = await editBristolEntry(
      context,
      repository: widget.repository,
      entry: entry,
    );
    if (updated == null || !mounted) return;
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
                          // Notes (the full Factors list) on their
                          // own line so severity can never read
                          // as a factor count (2026-12-09).
                          '${entry.notes.isEmpty ? '' : '\n${entry.notes}'}'
                          '${s.correctionLines(entry.corrections).isEmpty ? '' : '\n${s.correctionLines(entry.corrections)}'}',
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
                          '${entry.notes.isEmpty ? '' : ' · ${entry.notes}'}'
                          '${s.correctionLines(entry.corrections).isEmpty ? '' : '\n${s.correctionLines(entry.corrections)}'}',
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
                          '${entry.notes.isEmpty ? '' : ' · ${entry.notes}'}'
                          '${s.correctionLines(entry.corrections).isEmpty ? '' : '\n${s.correctionLines(entry.corrections)}'}',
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
                          '${s.painLevelDescription(entry.level)}'
                          '${s.correctionLines(entry.corrections).isEmpty ? '' : '\n${s.correctionLines(entry.corrections)}'}',
                      onEdit: () => _editPain(entry),
                      onRemove: () => _remove(
                        delete: () => widget.repository.deletePain(entry.id),
                        drop: () => _pains.removeWhere((e) => e.id == entry.id),
                      ),
                    ),
                  for (final entry in _bristols)
                    _row(
                      icon: Icons.wc,
                      title: s.bristolTypeLine(entry.type, entry.color),
                      detail:
                          '${formatLogTime(entry.timestamp)} · '
                          '${s.bristolTypeDescription(entry.type)}'
                          '${s.correctionLines(entry.corrections).isEmpty ? '' : '\n${s.correctionLines(entry.corrections)}'}',
                      onEdit: () => _editBristol(entry),
                      onRemove: () => _remove(
                        delete: () => widget.repository.deleteBristol(entry.id),
                        drop: () =>
                            _bristols.removeWhere((e) => e.id == entry.id),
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
