import '../../core/models/log_entries.dart';
import '../../core/patterns/pattern_detector.dart';
import '../../core/time_utils.dart';
import 'doctor_report_pdf.dart';
import 'report_language.dart';
import 'symptom_stats.dart';

/// The visit summary (owner order, 2026-12-07: "let's borrow" —
/// Novellia's appointment-prep flow): a one-page summary for the
/// next visit — what changed in the last 14 days plus the
/// patient's own questions — rendered through the Doctor Report's
/// model and PDF builder on purpose: one report format in the app,
/// not two. It is the Doctor Report narrowed to a visit window,
/// with the questions section added.
///
/// Honest scope, stated on the page: the window defaults to 14
/// days (the page offers 14 or 30 since the Flair borrow,
/// 2026-12-07); "new" means first logged inside the window
/// (never logged before it); the pattern line is the detector's
/// top finding, the same candidate framing as the Doctor Report —
/// never a diagnosis, never a cause.
const visitSummaryWindowDays = 14;
const visitSummaryWindowDaysLong = 30;

DoctorReportModel buildVisitSummaryModel({
  required String displayName,
  required List<SymptomEntry> symptoms,
  required List<MedicationEntry> medications,
  required List<MealEntry> meals,
  required List<PatternFinding> findings,
  required List<String> questions,
  required DateTime generatedAt,
  ReportLanguage language = ReportLanguage.english,
  DateTime? now,
  int windowDays = visitSummaryWindowDays,
}) {
  final parts = [
    for (final part in language.parts)
      _buildPart(
        ReportStrings.of(part),
        displayName: displayName,
        symptoms: symptoms,
        medications: medications,
        meals: meals,
        findings: findings,
        questions: questions,
        generatedAt: generatedAt,
        now: now ?? DateTime.now(),
        windowDays: windowDays,
      ),
  ];
  if (parts.length == 1) return parts.single;
  final en = parts[0];
  final es = parts[1];
  String join2(String a, String b) => '$a / $b';
  return DoctorReportModel(
    title: join2(en.title, es.title),
    patientLine: join2(en.patientLine, es.patientLine),
    generatedLine: join2(en.generatedLine, es.generatedLine),
    dateRangeLine: join2(en.dateRangeLine, es.dateRangeLine),
    overviewTitle: join2(en.overviewTitle, es.overviewTitle),
    patternsTitle: join2(en.patternsTitle, es.patternsTitle),
    symptomsTitle: join2(en.symptomsTitle, es.symptomsTitle),
    mealsTitle: join2(en.mealsTitle, es.mealsTitle),
    tableHeaders: [
      for (var i = 0; i < en.tableHeaders.length; i++)
        join2(en.tableHeaders[i], es.tableHeaders[i]),
    ],
    overviewLines: [...en.overviewLines, ...es.overviewLines],
    patternLines: [...en.patternLines, ...es.patternLines],
    symptomRows: en.symptomRows,
    mealLines: [...en.mealLines, ...es.mealLines],
    footerLine: '${en.footerLine} ${es.footerLine}',
    digestTitle: join2(en.digestTitle, es.digestTitle),
    digestLines: [...en.digestLines, ...es.digestLines],
    questionsTitle: en.questionLines.isEmpty
        ? ''
        : join2(en.questionsTitle, es.questionsTitle),
    // Questions are the patient's own words, language-neutral:
    // they appear once, not once per language part.
    questionLines: en.questionLines,
    statsTitle:
        en.statLines.isEmpty ? '' : join2(en.statsTitle, es.statsTitle),
    statLines: [...en.statLines, ...es.statLines],
    trendTitle:
        en.trendPoints.isEmpty ? '' : join2(en.trendTitle, es.trendTitle),
    trendPoints: en.trendPoints,
    trendStartLabel: en.trendStartLabel,
    trendEndLabel: en.trendEndLabel,
  );
}

DoctorReportModel _buildPart(
  ReportStrings s, {
  required String displayName,
  required List<SymptomEntry> symptoms,
  required List<MedicationEntry> medications,
  required List<MealEntry> meals,
  required List<PatternFinding> findings,
  required List<String> questions,
  required DateTime generatedAt,
  required DateTime now,
  int windowDays = visitSummaryWindowDays,
}) {
  final startOfToday = dayOf(now);
  final start = startOfToday.subtract(
    Duration(days: windowDays - 1),
  );
  bool inWindow(DateTime t) =>
      !t.isBefore(start) &&
      t.isBefore(startOfToday.add(const Duration(days: 1)));
  // Plain hyphen: the PDF builder's built-in Helvetica has no
  // Unicode support, and an en dash renders as a missing glyph.
  final rangeLabel =
      '${formatDateYmd(start)} - ${formatDateYmd(startOfToday)}';

  // Ailments only: severity 0 "feeling well" logs are check-ins,
  // not symptoms.
  final windowAilments = symptoms
      .where((e) => e.severity > 0 && inWindow(e.timestamp))
      .toList();
  final beforeNames = symptoms
      .where((e) => e.severity > 0 && e.timestamp.isBefore(start))
      .map((e) => e.symptom)
      .toSet();
  final newNames = <String, DateTime>{};
  for (final e in windowAilments) {
    if (!beforeNames.contains(e.symptom)) {
      final first = newNames[e.symptom];
      if (first == null || e.timestamp.isBefore(first)) {
        newNames[e.symptom] = e.timestamp;
      }
    }
  }
  final newSymptoms = newNames.entries.toList()
    ..sort((a, b) => a.value.compareTo(b.value));

  final counts = <String, _TopSymptom>{};
  for (final e in windowAilments) {
    final top = counts.putIfAbsent(
      e.symptom,
      () => _TopSymptom(
        name: e.symptom,
        count: 0,
        worst: 0,
        latest: e.timestamp,
      ),
    );
    top.count++;
    if (e.severity > top.worst) top.worst = e.severity;
    if (e.timestamp.isAfter(top.latest)) top.latest = e.timestamp;
  }
  final topSymptoms = counts.values.toList()
    ..sort((a, b) {
      final byCount = b.count.compareTo(a.count);
      if (byCount != 0) return byCount;
      return b.latest.compareTo(a.latest);
    });

  final windowMeds =
      medications.where((m) => inWindow(m.timestamp)).toList();
  final taken = windowMeds.where((m) => m.status != 'skipped').length;
  final episodes = windowAilments
      .where((e) => e.severity >= PatternDetector.minSeverity)
      .length;
  final windowMeals = meals.where((m) => inWindow(m.timestamp)).length;

  // Per-symptom stats and the trend chart (Flair borrow,
  // 2026-12-07): same helpers as the Doctor Report, computed over
  // this window, so the summary and the report never disagree.
  final stats = symptomStats(windowAilments);
  final trend = dailyWorstSeverity(
    windowAilments,
    days: windowDays,
    end: now,
  );

  return DoctorReportModel(
    title: s.visitTitle(rangeLabel),
    patientLine: '${s.patientLabel}: $displayName',
    generatedLine: '${s.generatedLabel}: ${formatDateTimeYmdHm(generatedAt)}',
    dateRangeLine: '${s.coversLabel}: $rangeLabel',
    overviewTitle: s.overviewTitle,
    patternsTitle: s.patternsTitle,
    symptomsTitle: s.symptomsTitle,
    mealsTitle: s.mealsTitle,
    tableHeaders: [s.whenHeader, s.symptomHeader, s.severityHeader],
    overviewLines: [
      s.symptomsLogged(windowAilments.length),
      s.episodesLine(episodes),
      s.mealsLogged(windowMeals),
      s.dailyMedsLine(taken, windowMeds.length - taken),
    ],
    digestTitle: s.visitWhatChangedTitle(),
    digestLines: [
      if (newSymptoms.isEmpty)
        s.visitNoNewSymptoms()
      else
        for (final e in newSymptoms)
          s.visitNewSymptomLine(e.key, formatDateYmd(e.value)),
      for (final top in topSymptoms.take(5))
        s.visitTopSymptomLine(top.name, top.count, top.worst),
    ],
    patternLines: findings.isEmpty
        ? [s.visitNoPatterns()]
        : [
            findings.first.summary,
            s.findingEvidenceLine(findings.first),
          ],
    symptomRows: [
      for (final top in topSymptoms.take(5))
        [
          formatDateYmd(top.latest),
          top.name,
          s.severityOf5(top.worst),
        ],
    ],
    mealLines: const [],
    questionsTitle: questions.isEmpty ? '' : s.visitQuestionsTitle(),
    questionLines: questions,
    statsTitle: stats.isEmpty ? '' : s.statsTitle(),
    statLines: [
      for (final st in stats)
        s.statLine(
          st.name,
          st.count,
          st.avg.toStringAsFixed(1),
          st.peak,
          st.lowest,
        ),
    ],
    trendTitle: trend.any((v) => v > 0) ? s.trendTitle(windowDays) : '',
    trendPoints: trend.any((v) => v > 0) ? trend : const [],
    trendStartLabel:
        trend.any((v) => v > 0) ? formatDateYmd(start) : '',
    trendEndLabel:
        trend.any((v) => v > 0) ? formatDateYmd(startOfToday) : '',
    footerLine: s.footer,
  );
}

class _TopSymptom {
  _TopSymptom({
    required this.name,
    required this.count,
    required this.worst,
    required this.latest,
  });

  final String name;
  int count;
  int worst;
  DateTime latest;
}
