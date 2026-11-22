import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'log_flow.dart';
import 'log_shared.dart';
import 'quick_note_page.dart';

/// The Log tab: a chooser for the four log types, one dedicated
/// page each (Tony, 2026-11-07: "Instead of one page with each type
/// of log, have a page per log type"). This hub replaced the single
/// all-in-one LogPage; the type pages carry the exact forms, save
/// logic, and repository calls the old sections had.
///
/// The types are listed in the old page's section order (symptom,
/// meal, medication, vitals), which is also the guided order.
///
/// Guided mode (the `guided_mode` setting): the chooser entries are
/// numbered in step order, and each type page shows its "Step X of
/// 4" header plus Back / Next that walk the types in this same
/// order. Tapping any entry here is how a guided user jumps straight
/// to a step, as the old guided step chips allowed. Made for brain
/// fog, fatigue, and bad days: one tap, one focused form.
class LogHubPage extends StatefulWidget {
  const LogHubPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<LogHubPage> createState() => _LogHubPageState();
}

class _LogHubPageState extends State<LogHubPage> {
  bool _guided = false;

  @override
  void initState() {
    super.initState();
    loadGuidedMode(widget.repository).then((guided) {
      if (mounted && guided) setState(() => _guided = true);
    });
  }

  void _open(int step) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => logTypePage(step, widget.repository),
      ),
    );
  }

  void _openQuickNote() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuickNotePage(repository: widget.repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ListView(
      padding: EdgeInsets.fromLTRB(24, 24, 24, pageBottomInset(context, 24)),
      children: [
        // Quick Note first: one plain sentence, typed or dictated,
        // parsed into log entries with confirm-before-save chips.
        // It is not a log type, so it sits above the four type
        // entries instead of joining their guided order.
        Card(
          child: ListTile(
            leading: const Icon(Icons.note_add),
            title: Text(s.quickNoteTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openQuickNote,
          ),
        ),
        const SizedBox(height: 12),
        for (var step = 0; step < logTypeCount; step++) ...[
          if (step > 0) const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(logTypeIcon(step)),
              title: Text(
                _guided
                    ? '${step + 1}. ${logTypeTitle(s, step)}'
                    : logTypeTitle(s, step),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(step),
            ),
          ),
        ],
      ],
    );
  }
}
