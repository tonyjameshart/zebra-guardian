import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'editable_entries.dart';

/// History: view and edit everything previously entered (owner
/// direction, 2026-12-09). Edit-logs existed in the Daily Report
/// but was not findable, so this is a named, searchable home for
/// it. Patterns borrowed: Flair's searchable history and 30-day
/// heatmap (missing days stay visibly missing), Bearable's
/// day-grouped timeline with edit-in-place. Our nav, scales and
/// canon stay.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final spanish = Localizations.localeOf(context).languageCode == 'es';
    return Scaffold(
      appBar: AppBar(title: Text(s.historyTitle)),
      body: EntryStreams(
        repository: widget.repository,
        builder: (symptoms, pains, bristols, meals, meds) {
          final rows = editableEntries(
            context: context,
            repository: widget.repository,
            symptoms: symptoms,
            pains: pains,
            bristols: bristols,
            meals: meals,
            meds: meds,
            query: _query,
          );
          return ListView(
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              pageBottomInset(context, 24),
            ),
            children: [
              _Heatmap(symptoms: symptoms),
              const SizedBox(height: AppSpacing.md),
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: s.historySearchHint,
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
              const SizedBox(height: AppSpacing.md),
              if (rows.isEmpty)
                Text(s.historyEmpty)
              else
                for (final group in _byDay(rows)) ...[
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.md,
                      bottom: AppSpacing.sm,
                    ),
                    child: Text(
                      _dayLabel(group.first.when, spanish),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: entryCardPadding,
                      child: Column(
                        children: [
                          for (final row in group)
                            EditableEntryTile(entry: row),
                        ],
                      ),
                    ),
                  ),
                ],
            ],
          );
        },
      ),
    );
  }

  List<List<EditableEntry>> _byDay(List<EditableEntry> rows) {
    final groups = <List<EditableEntry>>[];
    for (final row in rows.take(200)) {
      if (groups.isEmpty || !_sameDay(groups.last.first.when, row.when)) {
        groups.add([row]);
      } else {
        groups.last.add(row);
      }
    }
    return groups;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dayLabel(DateTime day, bool spanish) {
    const monthsEn = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const monthsEs = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sept',
      'oct',
      'nov',
      'dic',
    ];
    final months = spanish ? monthsEs : monthsEn;
    return '${months[day.month - 1]} ${day.day}, ${day.year}';
  }
}

/// Last 30 days at a glance: one cell per day, filled by the
/// day's worst symptom severity, hollow when nothing was logged
/// (missing is shown as missing, never as fine).
class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.symptoms});

  final List<SymptomEntry> symptoms;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = DateTime.now();
    final worst = <int, int>{};
    for (final e in symptoms) {
      final key =
          e.timestamp.year * 10000 + e.timestamp.month * 100 + e.timestamp.day;
      if (e.severity > (worst[key] ?? -1)) worst[key] = e.severity;
    }
    return Card(
      child: Padding(
        padding: entryCardPadding,
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 29; i >= 0; i--)
              Builder(
                builder: (context) {
                  final day = DateTime(today.year, today.month, today.day - i);
                  final key = day.year * 10000 + day.month * 100 + day.day;
                  final severity = worst[key];
                  return Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: severity == null
                          ? Colors.transparent
                          : scheme.error.withValues(
                              alpha: 0.15 + severity * 0.17,
                            ),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${day.day}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
