import '../../core/models/log_entries.dart';

/// Per-symptom stats for a report window (Flair borrow, 2026-12-07):
/// log count, average severity, peak, and lowest — the table a
/// clinician skims in seconds. Severity-0 "feeling well"
/// check-ins are not symptoms and are excluded.
class SymptomStat {
  const SymptomStat({
    required this.name,
    required this.count,
    required this.avg,
    required this.peak,
    required this.lowest,
  });

  final String name;
  final int count;
  final double avg;
  final int peak;
  final int lowest;
}

/// The most-logged symptoms first (count, then peak, then name),
/// capped at [max]. Pure: no I/O, no language, so every report
/// builder (Doctor Report, visit summary, daily report) shares it.
List<SymptomStat> symptomStats(
  List<SymptomEntry> symptoms, {
  int max = 8,
}) {
  final byName = <String, List<int>>{};
  for (final e in symptoms) {
    if (e.severity <= 0) continue;
    (byName[e.symptom] ??= []).add(e.severity);
  }
  final stats = [
    for (final entry in byName.entries)
      SymptomStat(
        name: entry.key,
        count: entry.value.length,
        avg:
            entry.value.reduce((a, b) => a + b) / entry.value.length,
        peak: entry.value.reduce((a, b) => a > b ? a : b),
        lowest: entry.value.reduce((a, b) => a < b ? a : b),
      ),
  ];
  stats.sort((a, b) {
    final byCount = b.count.compareTo(a.count);
    if (byCount != 0) return byCount;
    final byPeak = b.peak.compareTo(a.peak);
    if (byPeak != 0) return byPeak;
    return a.name.compareTo(b.name);
  });
  return stats.take(max).toList();
}

/// Daily worst severity for the last [days] days ending on [end]'s
/// date: index 0 is the oldest day, the last index is [end]'s day.
/// A day with no ailment logged reads 0 — the chart shows the gap,
/// it never invents a value.
List<int> dailyWorstSeverity(
  List<SymptomEntry> symptoms, {
  required int days,
  required DateTime end,
}) {
  final endDay = DateTime(end.year, end.month, end.day);
  final worst = List<int>.filled(days, 0);
  for (final e in symptoms) {
    if (e.severity <= 0) continue;
    final day = DateTime(
      e.timestamp.year,
      e.timestamp.month,
      e.timestamp.day,
    );
    final offset = endDay.difference(day).inDays;
    if (offset < 0 || offset >= days) continue;
    final i = days - 1 - offset;
    if (e.severity > worst[i]) worst[i] = e.severity;
  }
  return worst;
}
