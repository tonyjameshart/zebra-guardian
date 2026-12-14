import 'package:zebra_guardian/core/models/episode.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/digest.dart';
import 'package:zebra_guardian/core/patterns/episode_summary.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';

import 'report_language.dart';
import 'symptom_stats.dart';
import 'yao_report_lines.dart';

/// Builds the Doctor Report as markdown: a plain-language summary of what
/// was logged and the candidate patterns detected, ready to print.
///
/// The report presents patterns for the care team to consider. It never
/// diagnoses and never recommends treatment.
///
/// [language] is the per-report language choice (v16): English,
/// Spanish, or both (English first, then Spanish, separated by a
/// rule). Only the report's own words change; the logged data in it
/// stays exactly as stored.
String buildDoctorReport({
  required String displayName,
  required List<SymptomEntry> symptoms,
  required List<MealEntry> meals,
  required List<PatternFinding> findings,
  required DateTime generatedAt,
  ReportLanguage language = ReportLanguage.english,
  WeeklyDigest? digest,
  bool demoData = false,
  List<FlareEpisode> flareEpisodes = const [],
  List<EpisodeMedResponse> medResponses = const [],
  EpisodeSummary? episodeSummary,
  List<PainEntry> pains = const [],
  List<BristolEntry> bristols = const [],
}) {
  return language.parts
      .map(
        (part) => _buildOne(
          ReportStrings.of(part),
          displayName: displayName,
          symptoms: symptoms,
          meals: meals,
          findings: findings,
          generatedAt: generatedAt,
          digest: digest,
          demoData: demoData,
          flareEpisodes: flareEpisodes,
          medResponses: medResponses,
          episodeSummary: episodeSummary,
          pains: pains,
          bristols: bristols,
        ),
      )
      .join('\n---\n\n');
}

String _buildOne(
  ReportStrings s, {
  required String displayName,
  required List<SymptomEntry> symptoms,
  required List<MealEntry> meals,
  required List<PatternFinding> findings,
  required DateTime generatedAt,
  WeeklyDigest? digest,
  bool demoData = false,
  List<FlareEpisode> flareEpisodes = const [],
  List<EpisodeMedResponse> medResponses = const [],
  EpisodeSummary? episodeSummary,
  List<PainEntry> pains = const [],
  List<BristolEntry> bristols = const [],
}) {
  final episodes = symptoms
      .where((e) => e.severity >= PatternDetector.minSeverity)
      .length;
  final buffer = StringBuffer()
    ..writeln('# ${s.title}')
    ..writeln()
    ..writeln(
      displayName.isEmpty ? s.patientLabel : '${s.patientLabel}: $displayName',
    )
    ..writeln('${s.generatedLabel}: ${generatedAt.toIso8601String()}')
    ..writeln()
    ..writeln('## ${s.overviewTitle}')
    ..writeln()
    // Ailments only: severity 0 "feeling well" logs (2026-12-04)
    // are check-ins, not symptoms.
    ..writeln(
      '- ${s.symptomsLogged(symptoms.where((e) => e.severity > 0).length)}',
    )
    ..writeln('- ${s.episodesLine(episodes)}')
    ..writeln('- ${s.mealsLogged(meals.length)}')
    ..writeln();
  if (demoData) {
    buffer
      ..writeln('**${s.demoDataBanner}**')
      ..writeln();
  }
  if (digest != null) {
    buffer
      ..writeln('## ${s.digestTitle}')
      ..writeln()
      ..writeln(
        '- ${s.digestLine(digest.symptomCount, digest.flareCount, digest.mealCount)}',
      )
      ..writeln(
        digest.topFinding == null
            ? '- ${s.digestNone}'
            : '- ${s.digestTopLine(digest.topFinding!.summary)}',
      )
      ..writeln();
  }
  // Per-symptom stats (2026-12-07, Flair borrow): the table a
  // clinician skims. Same helper as the PDF builder, so the
  // markdown and the PDF never disagree.
  final stats = symptomStats(symptoms);
  if (stats.isNotEmpty) {
    buffer
      ..writeln('## ${s.statsTitle()}')
      ..writeln();
    for (final st in stats) {
      buffer.writeln(
        '- ${s.statLine(st.name, st.count, st.avg.toStringAsFixed(1), st.peak, st.lowest)}',
      );
    }
    buffer.writeln();
  }
  buffer
    ..writeln('## ${s.patternsTitle}')
    ..writeln();
  if (findings.isEmpty) {
    buffer.writeln(s.noPatterns);
  } else {
    for (final finding in findings) {
      buffer.writeln('- ${finding.summary}');
      buffer.writeln('  - ${s.findingEvidenceLine(finding)}');
    }
  }
  // The Yao episode layer (Q12.6), after the background patterns and
  // visibly separate from them: confirmed episodes with the episode
  // summary, then the medication trial history covering episode
  // trials and standalone trials alike (Q12.4).
  final hasConfirmed = flareEpisodes.any(
    (e) => e.status == FlareEpisode.kStatusConfirmed,
  );
  if (hasConfirmed && episodeSummary != null) {
    buffer
      ..writeln()
      ..writeln('## ${s.yaoSectionTitle}')
      ..writeln();
    for (final line in yaoEpisodeLines(
      s,
      episodes: flareEpisodes,
      summary: episodeSummary,
    )) {
      buffer.writeln('- $line');
    }
  }
  if (medResponses.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln('## ${s.yaoTrialsTitle}')
      ..writeln();
    for (final line in yaoTrialLines(
      s,
      episodes: flareEpisodes,
      responses: medResponses,
    )) {
      buffer.writeln('- $line');
    }
  }
  if (pains.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln('## ${s.painTitle()}')
      ..writeln();
    for (final e in pains.take(20)) {
      buffer.writeln(
        '- ${s.painLine(e.timestamp.toIso8601String(), e.level)}'
        '${s.correctionSuffix(e.corrections)}',
      );
    }
  }
  if (bristols.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln('## ${s.bristolTitle()}')
      ..writeln();
    for (final e in bristols.take(20)) {
      buffer.writeln(
        '- ${s.bristolLine(e.timestamp.toIso8601String(), e.type, e.color)}'
        '${s.correctionSuffix(e.corrections)}',
      );
    }
  }
  buffer
    ..writeln()
    ..writeln(s.footerShort);
  return buffer.toString();
}
