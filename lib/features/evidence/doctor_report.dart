import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/digest.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';

import 'report_language.dart';

/// Builds the Doctor Report as markdown: a plain-language summary of what
/// was logged and the candidate patterns detected, ready to print or to
/// feed the FHIR R4 exporter (evidence layer).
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
}) {
  final episodes =
      symptoms.where((e) => e.severity >= PatternDetector.minSeverity).length;
  final buffer = StringBuffer()
    ..writeln('# ${s.title}')
    ..writeln()
    ..writeln('${s.patientLabel}: $displayName')
    ..writeln('${s.generatedLabel}: ${generatedAt.toIso8601String()}')
    ..writeln()
    ..writeln('## ${s.overviewTitle}')
    ..writeln()
    ..writeln('- ${s.symptomsLogged(symptoms.length)}')
    ..writeln('- ${s.episodesLine(episodes)}')
    ..writeln('- ${s.mealsLogged(meals.length)}')
    ..writeln();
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
  buffer
    ..writeln()
    ..writeln(s.footerShort);
  return buffer.toString();
}
