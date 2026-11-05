import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';
import 'package:zebra_guardian/features/evidence/doctor_report_pdf.dart';

void main() {
  SymptomEntry symptom(String name, int severity, DateTime at) =>
      SymptomEntry(
        id: 's-$name-${at.minute}',
        timestamp: at,
        symptom: name,
        severity: severity,
      );

  MealEntry meal(DateTime at) => MealEntry(
        id: 'm-${at.minute}',
        timestamp: at,
        mealType: 'Lunch',
        foods: const ['rice bowl'],
        glutenFree: true,
        ateOut: false,
      );

  test('model mirrors the report counts and carries the disclaimer', () {
    final symptoms = [
      symptom('Bloating', 4, DateTime(2026, 10, 30, 12, 30)),
      symptom('Fatigue', 2, DateTime(2026, 10, 31, 9, 0)),
    ];
    final meals = [meal(DateTime(2026, 10, 30, 12, 0))];
    final model = buildDoctorReportModel(
      displayName: 'Me',
      symptoms: symptoms,
      meals: meals,
      findings: const [],
      generatedAt: DateTime(2026, 11, 1, 10, 0),
    );

    expect(model.title, 'Doctor Report');
    expect(model.overviewLines, contains('Symptoms logged: 2'));
    expect(model.overviewLines,
        contains('Significant episodes (severity 3+): 1'));
    expect(model.overviewLines, contains('Meals logged: 1'));
    expect(model.dateRangeLine, 'Covers: 2026-10-30 to 2026-10-31');
    expect(model.patternLines, ['No candidate patterns detected yet.']);
    expect(model.symptomRows, hasLength(2));
    expect(model.symptomRows.first, contains('Bloating'));
    expect(model.footerLine, contains('not a diagnosis'));
  });

  test('model surfaces candidate pattern summaries verbatim', () {
    final finding = PatternFinding(
      factor: 'Ate out',
      hits: 3,
      episodes: 4,
    );
    final model = buildDoctorReportModel(
      displayName: 'Me',
      symptoms: const [],
      meals: const [],
      findings: [finding],
      generatedAt: DateTime(2026, 11, 1),
    );
    // v17: each summary is followed by its shown-work evidence line.
    expect(model.patternLines.first, finding.summary);
    expect(model.patternLines, hasLength(2));
    expect(model.patternLines[1], contains('3 of 4'));
    expect(model.dateRangeLine, 'Covers: No entries logged yet');
  });

  test('PDF generation produces real PDF bytes on-device', () async {
    final model = buildDoctorReportModel(
      displayName: 'Me',
      symptoms: [symptom('Headache', 3, DateTime(2026, 10, 31, 8, 15))],
      meals: [meal(DateTime(2026, 10, 31, 12, 0))],
      findings: const [],
      generatedAt: DateTime(2026, 11, 1, 10, 0),
    );
    final bytes = await buildDoctorReportPdf(model);
    expect(bytes.length, greaterThan(800));
    // PDF magic header.
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
