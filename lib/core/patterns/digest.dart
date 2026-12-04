import '../models/log_entries.dart';
import '../time_utils.dart';
import 'pattern_detector.dart';

/// The weekly plain-language digest (v17): a small, fixed-shape
/// summary of the last seven days, rendered identically on Today and
/// inside the Doctor Report. Deterministic by design: same logs in,
/// same digest out. It contains counts and the top pattern finding
/// only; it invents nothing and interprets nothing beyond what the
/// pattern engine already computed.
class WeeklyDigest {
  const WeeklyDigest({
    required this.days,
    required this.symptomCount,
    required this.flareCount,
    required this.mealCount,
    required this.topFinding,
  });

  /// Window covered, in days.
  final int days;

  /// Symptom entries logged in the window.
  final int symptomCount;

  /// Symptom entries at severity 3+ (a significant episode) in the
  /// window.
  final int flareCount;

  /// Meal entries logged in the window.
  final int mealCount;

  /// The highest-ranked possible pattern (the detector already ranks
  /// by hits, then episodes), or null when nothing was detected.
  final PatternFinding? topFinding;
}

/// Builds the digest from the full logs. The window is the last
/// [days] calendar days ending today, matching how the rest of the
/// app frames "this week".
WeeklyDigest buildWeeklyDigest({
  required List<SymptomEntry> symptoms,
  required List<MealEntry> meals,
  required List<PatternFinding> findings,
  DateTime? now,
  int days = 7,
}) {
  final today = now ?? DateTime.now();
  final startOfToday = dayOf(today);
  final start = startOfToday.subtract(Duration(days: days - 1));
  bool inWindow(DateTime t) =>
      !t.isBefore(start) && t.isBefore(startOfToday.add(const Duration(days: 1)));
  // Severity 0 "feeling well" logs (2026-12-04) are check-ins, not
  // symptoms: the digest's symptom count counts ailments only.
  final windowSymptoms = symptoms
      .where((s) => s.severity > 0 && inWindow(s.timestamp))
      .toList();
  return WeeklyDigest(
    days: days,
    symptomCount: windowSymptoms.length,
    flareCount: windowSymptoms
        .where((s) => s.severity >= PatternDetector.minSeverity)
        .length,
    mealCount: meals.where((m) => inWindow(m.timestamp)).length,
    topFinding: findings.isEmpty ? null : findings.first,
  );
}
