import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'editable_entries.dart';

/// What was entered in the last 24 hours, editable in place
/// (owner direction, 2026-12-09): shown while adding symptoms
/// and again after a symptom save as the verification step —
/// check accuracy, tap any row to change it, trash to remove.
/// All entry types ride the one card, newest first, live.
class Last24HoursCard extends StatelessWidget {
  const Last24HoursCard({super.key, required this.repository});

  final LogRepository repository;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: entryCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.history, size: 20),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    s.last24Title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            EntryStreams(
              repository: repository,
              builder: (symptoms, pains, bristols, meals, meds) {
                final rows = editableEntries(
                  context: context,
                  repository: repository,
                  symptoms: symptoms,
                  pains: pains,
                  bristols: bristols,
                  meals: meals,
                  meds: meds,
                  since: DateTime.now().subtract(const Duration(hours: 24)),
                );
                if (rows.isEmpty) return Text(s.last24Empty);
                return Column(
                  children: [
                    for (final row in rows.take(8))
                      EditableEntryTile(entry: row),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// The after-logging verification step (owner clarification,
/// 2026-12-09): after the result card, the last 24 hours as an
/// editable sheet so the user can verify accuracy and change
/// anything before moving on.
Future<void> showLast24Verification(
  BuildContext context, {
  required LogRepository repository,
}) async {
  final s = context.strings;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.verify24Body,
              style: Theme.of(sheetContext).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: SingleChildScrollView(
                child: Last24HoursCard(repository: repository),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: Text(s.doneAction),
            ),
          ],
        ),
      ),
    ),
  );
}
