import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/evidence/doctor_report.dart';
import 'package:zebra_guardian/features/evidence/doctor_report_pdf.dart';
import 'package:zebra_guardian/features/evidence/report_language.dart';

/// Doctor Report language option (v16 change set 1): English /
/// Spanish / both per report. Spanish and Both render Spanish
/// headings; the stored data in the report (symptom names, foods)
/// is never translated.
void main() {
  SymptomEntry symptom(String name, int severity) => SymptomEntry(
        id: 's-$name',
        timestamp: DateTime(2026, 10, 30, 12, 30),
        symptom: name,
        severity: severity,
      );

  MealEntry meal() => MealEntry(
        id: 'm-1',
        timestamp: DateTime(2026, 10, 30, 12, 0),
        mealType: 'Lunch',
        foods: const ['rice bowl'],
        glutenFree: true,
        ateOut: false,
      );

  test('Spanish model renders Spanish headings, canonical data', () {
    final model = buildDoctorReportModel(
      displayName: 'Me',
      symptoms: [symptom('Bloating', 4), symptom('Fatigue', 2)],
      meals: [meal()],
      findings: const [],
      generatedAt: DateTime(2026, 11, 1, 10, 0),
      language: ReportLanguage.spanish,
    );

    expect(model.title, 'Informe para el médico');
    expect(model.overviewTitle, 'Resumen');
    expect(model.patternsTitle, 'Patrones posibles');
    expect(model.symptomsTitle, 'Síntomas recientes');
    expect(model.mealsTitle, 'Comidas recientes');
    expect(model.tableHeaders, ['Cuándo', 'Síntoma', 'Gravedad']);
    expect(model.patientLine, 'Paciente: Me');
    expect(model.dateRangeLine, startsWith('Cubre:'));
    expect(model.overviewLines, contains('Síntomas registrados: 2'));
    expect(model.overviewLines, contains('Comidas registradas: 1'));
    expect(model.patternLines, ['Aún no se detectaron patrones posibles.']);
    // Stored data stays canonical: the symptom name is the logged
    // value, and the severity format follows the report language.
    expect(model.symptomRows.first, contains('Bloating'));
    expect(model.symptomRows.first.last, '4 de 5');
    // Meal type is display vocabulary; the foods are stored data.
    expect(model.mealLines.single, contains('Almuerzo'));
    expect(model.mealLines.single, contains('rice bowl'));
    expect(model.mealLines.single, contains('(sin gluten)'));
    expect(model.footerLine, contains('no un diagnóstico'));
  });

  test('Both renders bilingual headings and both languages of lines', () {
    final model = buildDoctorReportModel(
      displayName: 'Me',
      symptoms: [symptom('Bloating', 4)],
      meals: const [],
      findings: const [],
      generatedAt: DateTime(2026, 11, 1, 10, 0),
      language: ReportLanguage.both,
    );

    expect(model.title, 'Doctor Report / Informe para el médico');
    expect(model.overviewTitle, 'Overview / Resumen');
    expect(model.tableHeaders.first, 'When / Cuándo');
    expect(model.overviewLines, contains('Symptoms logged: 1'));
    expect(model.overviewLines, contains('Síntomas registrados: 1'));
    // The symptom table renders once: its rows are stored data.
    expect(model.symptomRows, hasLength(1));
    expect(model.symptomRows.single, contains('Bloating'));
  });

  test('markdown report follows the language choice', () {
    final symptoms = [symptom('Bloating', 4)];
    final es = buildDoctorReport(
      displayName: 'Me',
      symptoms: symptoms,
      meals: const [],
      findings: const [],
      generatedAt: DateTime(2026, 11, 1, 10, 0),
      language: ReportLanguage.spanish,
    );
    expect(es, contains('# Informe para el médico'));
    expect(es, contains('## Resumen'));
    expect(es, contains('- Síntomas registrados: 1'));

    final both = buildDoctorReport(
      displayName: 'Me',
      symptoms: symptoms,
      meals: const [],
      findings: const [],
      generatedAt: DateTime(2026, 11, 1, 10, 0),
      language: ReportLanguage.both,
    );
    expect(both, contains('# Doctor Report'));
    expect(both, contains('# Informe para el médico'));
    expect(both, contains('\n---\n'));

    // Default stays the v15 English output.
    final en = buildDoctorReport(
      displayName: 'Me',
      symptoms: symptoms,
      meals: const [],
      findings: const [],
      generatedAt: DateTime(2026, 11, 1, 10, 0),
    );
    expect(en, contains('# Doctor Report'));
    expect(en, contains('## Candidate patterns'));
    expect(en, isNot(contains('Informe')));
  });
}
