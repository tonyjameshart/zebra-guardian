import '../../core/models/log_entries.dart';
import '../../core/patterns/pattern_detector.dart';
import '../../core/time_utils.dart';
import 'doctor_report_pdf.dart';
import 'report_language.dart';
import 'symptom_stats.dart';

/// The daily log report (owner request, 2026-12-04): one day's
/// entries as a presentable patient report — the day's symptoms
/// with severities, medications taken and skipped, meals, vitals,
/// and whether a feeling-well check-in was logged, closed by a
/// simple summary. It renders through the Doctor Report's model
/// and PDF builder on purpose: one report format in the app, not
/// two — the daily report is the Doctor Report narrowed to a day,
/// with the patterns section replaced by a pointer to the full
/// report (patterns are computed over time, never from one day).
DoctorReportModel buildDailyReportModel({
  required String displayName,
  required DateTime day,
  required List<SymptomEntry> symptoms,
  required List<MedicationEntry> medications,
  required List<MealEntry> meals,
  required List<VitalsEntry> vitals,
  required DateTime generatedAt,
  ReportLanguage language = ReportLanguage.english,
  List<PainEntry> pains = const [],
  List<BristolEntry> bristols = const [],
}) {
  final parts = [
    for (final part in language.parts)
      _buildPart(
        ReportStrings.of(part),
        displayName: displayName,
        day: day,
        symptoms: symptoms,
        medications: medications,
        meals: meals,
        vitals: vitals,
        generatedAt: generatedAt,
        pains: pains,
        bristols: bristols,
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
    statsTitle: en.statLines.isEmpty ? '' : join2(en.statsTitle, es.statsTitle),
    statLines: [...en.statLines, ...es.statLines],
    painTitle: en.painLines.isEmpty ? '' : join2(en.painTitle, es.painTitle),
    painLines: [...en.painLines, ...es.painLines],
    bristolTitle: en.bristolLines.isEmpty
        ? ''
        : join2(en.bristolTitle, es.bristolTitle),
    bristolLines: [...en.bristolLines, ...es.bristolLines],
  );
}

DoctorReportModel _buildPart(
  ReportStrings s, {
  required String displayName,
  required DateTime day,
  required List<SymptomEntry> symptoms,
  required List<MedicationEntry> medications,
  required List<MealEntry> meals,
  required List<VitalsEntry> vitals,
  required DateTime generatedAt,
  List<PainEntry> pains = const [],
  List<BristolEntry> bristols = const [],
}) {
  final ailments = symptoms.where((e) => e.severity > 0).toList();
  final episodes = ailments
      .where((e) => e.severity >= PatternDetector.minSeverity)
      .length;
  // Per-symptom stats (Flair borrow, 2026-12-07): one day's
  // numbers, same helper as the Doctor Report. No trend chart —
  // a 30-day chart from one day's data would be 29 empty days.
  final stats = symptomStats(ailments);
  final wellLogged = symptoms.any((e) => e.severity == 0);
  final taken = medications.where((m) => m.status != 'skipped').length;
  final skipped = medications.length - taken;
  final dayLabel = formatDateYmd(day);
  return DoctorReportModel(
    title: s.dailyTitle(dayLabel),
    patientLine: displayName.isEmpty
        ? s.patientLabel
        : '${s.patientLabel}: $displayName',
    generatedLine: '${s.generatedLabel}: ${formatDateTimeYmdHm(generatedAt)}',
    dateRangeLine: '${s.coversLabel}: $dayLabel',
    overviewTitle: s.overviewTitle,
    patternsTitle: s.patternsTitle,
    symptomsTitle: s.symptomsTitle,
    mealsTitle: s.mealsTitle,
    tableHeaders: [s.whenHeader, s.symptomHeader, s.severityHeader],
    overviewLines: [
      s.symptomsLogged(ailments.length),
      s.episodesLine(episodes),
      s.mealsLogged(meals.length),
      s.dailyMedsLine(taken, skipped),
      s.dailyWellLine(wellLogged),
      for (final v in vitals)
        s.dailyVitalLine(
              formatDateTimeYmdHm(v.timestamp),
              [
                if (v.heartRate != null) '${v.heartRate} bpm',
                if (v.systolic != null && v.diastolic != null)
                  '${v.systolic}/${v.diastolic} mmHg',
              ].join(', '),
              v.position,
            ) +
            s.correctionSuffix(v.corrections),
    ],
    patternLines: [s.dailyPatternsNote()],
    digestTitle: medications.isEmpty ? '' : s.dailyMedsTitle(),
    digestLines: [
      for (final m in medications)
        s.dailyMedLine(
              formatDateTimeYmdHm(m.timestamp),
              m.name,
              m.dose,
              m.status != 'skipped',
            ) +
            (m.notes.isEmpty ? '' : ' - ${m.notes}') +
            s.correctionSuffix(m.corrections),
    ],
    symptomRows: [
      for (final e in symptoms)
        [
          formatDateTimeYmdHm(e.timestamp),
          (e.notes.isEmpty ? e.symptom : '${e.symptom} - ${e.notes}') +
              s.correctionSuffix(e.corrections),
          s.severityOf5(e.severity),
        ],
    ],
    mealLines: [
      for (final m in meals)
        '${formatDateTimeYmdHm(m.timestamp)}: ${s.mealTypeDisplay(m.mealType)}'
            '${m.foods.isEmpty ? '' : ': ${m.foods.join(', ')}'}'
            '${m.glutenFree ? ' (${s.glutenFreeTag})' : ''}'
            '${m.ateOut ? ' (${s.ateOutTag})' : ''}'
            '${m.notes.isEmpty ? '' : ' - ${m.notes}'}'
            '${s.correctionSuffix(m.corrections)}',
    ],
    painTitle: pains.isEmpty ? '' : s.painTitle(),
    painLines: [
      for (final e in pains)
        s.painLine(formatDateTimeYmdHm(e.timestamp), e.level) +
            s.correctionSuffix(e.corrections),
    ],
    bristolTitle: bristols.isEmpty ? '' : s.bristolTitle(),
    bristolLines: [
      for (final e in bristols)
        s.bristolLine(formatDateTimeYmdHm(e.timestamp), e.type, e.color) +
            s.correctionSuffix(e.corrections),
    ],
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
    footerLine: s.footer,
  );
}
