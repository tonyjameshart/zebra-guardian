import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'log_shared.dart';

/// The per-day symptom log report (owner request, 2026-12-04):
/// every symptom entry actually stored for one day, in the order
/// recorded — name, severity, recorded time, notes, and where the
/// entry came from (symptom log / check-in / feeling-well). It
/// exists so "what did the app record?" is always answerable from
/// inside the app: before this page, the only per-entry read-back
/// was Today's list, which shows today only, and a 4-second
/// snackbar was the only save confirmation.
class SymptomLogReportPage extends StatefulWidget {
  const SymptomLogReportPage({
    super.key,
    required this.repository,
    required this.day,
  });

  final LogRepository repository;

  /// The day to show first (any moment within it).
  final DateTime day;

  @override
  State<SymptomLogReportPage> createState() => _SymptomLogReportPageState();
}

class _SymptomLogReportPageState extends State<SymptomLogReportPage> {
  late DateTime _day;

  /// The watch stream, created once: handing StreamBuilder a new
  /// stream on every build resubscribes endlessly (each emission
  /// rebuilds, each rebuild resubscribes).
  late final Stream<List<SymptomEntry>> _symptomsStream;

  @override
  void initState() {
    super.initState();
    _symptomsStream = widget.repository.watchSymptoms();
    final d = widget.day;
    _day = DateTime(d.year, d.month, d.day);
  }

  bool get _isToday {
    final now = DateTime.now();
    return _day.year == now.year &&
        _day.month == now.month &&
        _day.day == now.day;
  }

  void _shift(int days) =>
      setState(() => _day = _day.add(Duration(days: days)));

  String _sourceLabel(AppStrings s, SymptomEntry entry) =>
      switch (symptomEntrySource(entry)) {
        SymptomEntrySource.manual => s.sourceManualLabel,
        SymptomEntrySource.checkIn => s.flareTitle,
        SymptomEntrySource.feelingWell => s.sourceFeelingWellLabel,
      };

  IconData _sourceIcon(SymptomEntry entry) =>
      switch (symptomEntrySource(entry)) {
        SymptomEntrySource.manual => Icons.healing,
        SymptomEntrySource.checkIn => Icons.check_circle_outline,
        SymptomEntrySource.feelingWell => Icons.sentiment_very_satisfied,
      };

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.symptomReportTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  tooltip: s.reportPreviousDay,
                  onPressed: () => _shift(-1),
                ),
                Text(
                  s.reportDayLabel(_day),
                  style: theme.textTheme.titleMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  tooltip: s.reportNextDay,
                  onPressed: _isToday ? null : () => _shift(1),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<SymptomEntry>>(
              stream: _symptomsStream,
              builder: (context, snapshot) {
                final all = snapshot.data ?? const <SymptomEntry>[];
                final rows = symptomEntriesForDay(all, _day);
                if (rows.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        s.symptomReportEmpty,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    pageBottomInset(context, 16),
                  ),
                  children: [
                    for (final entry in rows)
                      ListTile(
                        leading: Icon(_sourceIcon(entry)),
                        title: Text(symptomDisplayName(s, entry)),
                        subtitle: Text(
                          '${formatLogTime(entry.timestamp)} · '
                          '${symptomSeverityLine(s, entry)} · '
                          '${_sourceLabel(s, entry)}'
                          '${entry.notes.isEmpty ? '' : '\n${entry.notes}'}',
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
