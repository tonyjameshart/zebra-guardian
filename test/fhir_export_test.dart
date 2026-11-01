import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';
import 'package:zebra_guardian/features/evidence/fhir_export_service.dart';

void main() {
  test('FhirExportService generates valid FHIR R4 bundle JSON', () {
    const service = FhirExportService();
    final now = DateTime.utc(2026, 10, 28, 12);
    final symptoms = [
      SymptomEntry(
        id: 's1',
        timestamp: now,
        symptom: 'Bloating',
        severity: 4,
        notes: 'after lunch',
      ),
    ];
    final meals = [
      MealEntry(
        id: 'm1',
        timestamp: now,
        mealType: 'Lunch',
        foods: const ['pizza'],
        glutenFree: false,
        ateOut: true,
      ),
    ];
    final medications = [
      MedicationEntry(
        id: 'med1',
        timestamp: now,
        name: 'Enzyme',
        dose: '1 cap',
      ),
    ];
    final findings = [
      const PatternFinding(
        factor: 'Restaurant meals',
        hits: 3,
        episodes: 5,
        symptomCategory: 'gastrointestinal',
      ),
    ];

    final jsonString = service.exportJson(
      patientName: 'Jane Doe',
      symptoms: symptoms,
      meals: meals,
      medications: medications,
      findings: findings,
      generatedAt: now,
    );

    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    expect(decoded['resourceType'], 'Bundle');
    expect(decoded['type'], 'collection');

    final entries = (decoded['entry'] as List).cast<Map<String, dynamic>>();
    expect(
      entries.length,
      5,
    ); // Patient + Symptom + Meal + Medication + Finding

    final patient = entries.first['resource'] as Map<String, dynamic>;
    expect(patient['resourceType'], 'Patient');
    expect(patient['name'][0]['text'], 'Jane Doe');

    final symptomObs = entries[1]['resource'] as Map<String, dynamic>;
    expect(symptomObs['resourceType'], 'Observation');
    expect(symptomObs['code']['text'], 'Bloating');
    expect(symptomObs['valueInteger'], 4);

    final mealObs = entries[2]['resource'] as Map<String, dynamic>;
    expect(mealObs['resourceType'], 'Observation');
    expect(mealObs['code']['text'], 'Lunch');

    final medStmt = entries[3]['resource'] as Map<String, dynamic>;
    expect(medStmt['resourceType'], 'MedicationStatement');
    expect(medStmt['medicationCodeableConcept']['text'], 'Enzyme');

    final findingObs = entries[4]['resource'] as Map<String, dynamic>;
    expect(findingObs['resourceType'], 'Observation');
    expect(findingObs['code']['text'], 'Restaurant meals');
  });
}
