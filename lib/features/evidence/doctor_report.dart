import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';

/// Builds the Doctor Report as markdown: a plain-language summary of what
/// was logged and the candidate patterns detected, ready to print or to
/// feed the FHIR R4 exporter (evidence layer).
///
/// The report presents patterns for the care team to consider. It never
/// diagnoses and never recommends treatment.
String buildDoctorReport({
  required String displayName,
  required List<SymptomEntry> symptoms,
  required List<MealEntry> meals,
  required List<PatternFinding> findings,
  required DateTime generatedAt,
}) {
  final episodes =
      symptoms.where((s) => s.severity >= PatternDetector.minSeverity).length;
  final buffer = StringBuffer()
    ..writeln('# Doctor Report')
    ..writeln()
    ..writeln('Patient: $displayName')
    ..writeln('Generated: ${generatedAt.toIso8601String()}')
    ..writeln()
    ..writeln('## Overview')
    ..writeln()
    ..writeln('- Symptoms logged: ${symptoms.length}')
    ..writeln('- Significant episodes (severity 3+): $episodes')
    ..writeln('- Meals logged: ${meals.length}')
    ..writeln()
    ..writeln('## Candidate patterns')
    ..writeln();
  if (findings.isEmpty) {
    buffer.writeln('No candidate patterns detected yet.');
  } else {
    for (final finding in findings) {
      buffer.writeln('- ${finding.summary}');
    }
  }
  buffer
    ..writeln()
    ..writeln('Patterns are candidates for discussion, not a diagnosis.');
  return buffer.toString();
}
