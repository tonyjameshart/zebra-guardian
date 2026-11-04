/// Logging streaks: consecutive days with at least one log entry.
///
/// Pure and deterministic so it can be unit-tested. The streak counts
/// the run of days ending today; if today has no entry yet but
/// yesterday does, the streak still counts through yesterday (the day
/// is not over, so the streak is not broken yet).
class StreakCalculator {
  static DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

  static int currentStreak(Iterable<DateTime> timestamps, {DateTime? now}) {
    final days = timestamps.map(_dayOf).toSet();
    if (days.isEmpty) return 0;
    final today = _dayOf(now ?? DateTime.now());
    var cursor = today;
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(cursor)) return 0;
    }
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Whole days since the most recent gluten slip, where a slip is a
  /// meal logged as not gluten-free. Returns null when no slip has
  /// ever been logged: the UI then says "No slips logged" instead of
  /// inventing a streak that starts from an unknown date. A slip
  /// logged today reads as 0, honestly. Same definition as the
  /// home-screen widget snapshot (staged in widgets-suite), now in
  /// the app proper for the Today header pill (v14 design pass).
  static int? daysSinceLastGlutenSlip(
    Iterable<DateTime> slipTimestamps, {
    DateTime? now,
  }) {
    DateTime? latest;
    for (final t in slipTimestamps) {
      final day = _dayOf(t);
      if (latest == null || day.isAfter(latest)) latest = day;
    }
    if (latest == null) return null;
    return _dayOf(now ?? DateTime.now()).difference(latest).inDays;
  }

  /// Entry counts for each of the last [days] days, oldest first,
  /// for the Insights weekly view.
  static List<int> countsPerDay(
    Iterable<DateTime> timestamps, {
    int days = 7,
    DateTime? now,
  }) {
    final today = _dayOf(now ?? DateTime.now());
    final counts = List<int>.filled(days, 0);
    for (final t in timestamps) {
      final age = today.difference(_dayOf(t)).inDays;
      if (age >= 0 && age < days) counts[days - 1 - age]++;
    }
    return counts;
  }
}
