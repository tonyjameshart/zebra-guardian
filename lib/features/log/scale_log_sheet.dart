import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'log_result_card.dart';
import 'stool_color_picker.dart';

/// The Pain and Bristol scale cards (owner request, 2026-12-06):
/// two buttons on the Log hub, each opening a card whose rows
/// are themselves the buttons — one tap on a row logs that value
/// and lands on the standard log result card, like every other
/// logging flow.
///
/// Pain: the 1–10 chronic pain scale (Center for Complex
/// Neurology, EDS & POTS). Bristol: the 1–7 Bristol Stool
/// Scale, paired with the stool-color spectrum from the Stool
/// Color Spectrum & Bristol Stool Scale Guide — the color is
/// picked first (optional) and the type tap logs both together
/// as one complete digestive observation; a type tap with no
/// color picked still logs the type on its own.
///
/// Stool swatch fills live with the shared picker
/// ([stool_color_picker.dart]); the row colors below approximate
/// the reference charts (color is the charts' language, one
/// color per row).
const List<Color> kPainRowColors = [
  Color(0xFF9AA3AD), // 1 No pain — grey
  Color(0xFFF2C230), // 2 Minimal — yellow
  Color(0xFFF28C28), // 3 Uncomfortable — orange
  Color(0xFF7A4A21), // 4 Moderate — brown
  Color(0xFF1E8E3E), // 5 Distracting — green
  Color(0xFFE91E8C), // 6 Distressing — pink
  Color(0xFF7B2FBE), // 7 Unmanageable — purple
  Color(0xFF1565C0), // 8 Intense — blue
  Color(0xFFC62828), // 9 Severe — red
  Color(0xFF37474F), // 10 Unable to move — slate
];

const List<Color> kBristolRowColors = [
  Color(0xFF6D4C41), // Type 1 — brown
  Color(0xFFA67C37), // Type 2 — tan
  Color(0xFF8A9A3B), // Type 3 — olive
  Color(0xFF43A047), // Type 4 — green
  Color(0xFF4A90A4), // Type 5 — teal
  Color(0xFFF28C28), // Type 6 — orange
  Color(0xFFD32F2F), // Type 7 — red
];

/// Opens the pain scale card. The sheet returns the entry the
/// row tap logged (null when the card is dismissed without
/// logging); the result card is shown here, with the caller's
/// context — the sheet's own context is gone once it pops.
Future<void> showPainScaleSheet(
  BuildContext context, {
  required LogRepository repository,
}) async {
  final entry = await showModalBottomSheet<PainEntry>(
    context: context,
    isScrollControlled: true,
    builder: (_) => PainScaleSheet(repository: repository),
  );
  if (entry == null || !context.mounted) return;
  await showLogResultCard(context, repository: repository, pains: [entry]);
}

/// Opens the Bristol scale card. Same return-an-entry pattern
/// as the pain card.
Future<void> showBristolScaleSheet(
  BuildContext context, {
  required LogRepository repository,
}) async {
  final entry = await showModalBottomSheet<BristolEntry>(
    context: context,
    isScrollControlled: true,
    builder: (_) => BristolScaleSheet(repository: repository),
  );
  if (entry == null || !context.mounted) return;
  await showLogResultCard(context, repository: repository, bristols: [entry]);
}

/// A failed scale save (the symptom pages' rule, 2026-12-04):
/// the failure is shown, with its reason — never a silent drop.
Future<void> _showScaleSaveError(BuildContext context, String reason) {
  final s = context.strings;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(s.scaleSaveFailedTitle),
      content: Text(s.symptomSaveFailedMessage(reason)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(s.doneAction),
        ),
      ],
    ),
  );
}

/// The shared sheet chrome: drag handle, title row with close,
/// and a scrollable body. The sheets follow the med-response
/// bottom sheet's pattern (showModalBottomSheet, scroll
/// controlled).
class _ScaleSheetShell extends StatelessWidget {
  const _ScaleSheetShell({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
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
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}

/// One scale row: the whole row is the tap target — the colored
/// number chip, the label, and the description all log the row's
/// value when tapped.
class _ScaleRow extends StatelessWidget {
  const _ScaleRow({
    required this.color,
    required this.number,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final Color color;
  final String number;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(description),
        onTap: onTap,
      ),
    );
  }
}

/// The pain scale card: ten rows, one tap logs the level.
class PainScaleSheet extends StatelessWidget {
  const PainScaleSheet({super.key, required this.repository});

  final LogRepository repository;

  Future<void> _log(BuildContext context, int level) async {
    try {
      final entry = await repository.logPain(level: level);
      if (!context.mounted) return;
      Navigator.of(context).pop(entry);
    } catch (e) {
      if (!context.mounted) return;
      await _showScaleSaveError(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return _ScaleSheetShell(
      title: s.painCardTitle,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          for (var level = 1; level <= 10; level++)
            _ScaleRow(
              color: kPainRowColors[level - 1],
              number: '$level',
              title: s.painLevelLabel(level),
              description: s.painLevelDescription(level),
              onTap: () => _log(context, level),
            ),
        ],
      ),
    );
  }
}

/// The Bristol scale card: the color picker first, then the
/// seven type rows. A type tap logs the type together with the
/// picked color — or the type on its own when no color is
/// picked. The flag-color guidance sits under the picker as a
/// small note, in the guide's own plain language.
class BristolScaleSheet extends StatefulWidget {
  const BristolScaleSheet({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<BristolScaleSheet> createState() => _BristolScaleSheetState();
}

class _BristolScaleSheetState extends State<BristolScaleSheet> {
  String? _color;

  Future<void> _log(BuildContext context, int type) async {
    try {
      final entry = await widget.repository.logBristol(
        type: type,
        color: _color,
      );
      if (!context.mounted) return;
      Navigator.of(context).pop(entry);
    } catch (e) {
      if (!context.mounted) return;
      await _showScaleSaveError(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return _ScaleSheetShell(
      title: s.bristolCardTitle,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Text(
              s.bristolColorTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Text(
              s.bristolColorHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: StoolColorPicker(
              selected: _color,
              onSelected: (key) => setState(() => _color = key),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                s.bristolFlagNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (var type = 1; type <= 7; type++)
            _ScaleRow(
              color: kBristolRowColors[type - 1],
              number: '$type',
              title: s.bristolTypeLabel(type),
              description: s.bristolTypeDescription(type),
              onTap: () => _log(context, type),
            ),
        ],
      ),
    );
  }
}
