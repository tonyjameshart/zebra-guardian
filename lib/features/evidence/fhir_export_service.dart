import 'dart:convert';

import '../../core/models/log_entries.dart';
import '../../core/patterns/pattern_detector.dart';

/// Ports the FHIR R4 export service from GG_PRO / Zebra Evidence.
///
/// Converts on-device symptoms, meals, medications, and candidate
/// findings into a standard FHIR R4 collection Bundle JSON format.
class FhirExportService {
  const FhirExportService();

  /// Builds a FHIR R4 collection Bundle as a Map.
  Map<String, dynamic> buildBundle({
    required String patientName,
    required List<SymptomEntry> symptoms,
    required List<MealEntry> meals,
    required List<MedicationEntry> medications,
    required List<PatternFinding> findings,
    required DateTime generatedAt,
  }) {
    const patientId = 'patient-local-1';
    final entries = <Map<String, dynamic>>[];

    // 1. Patient Resource
    entries.add({
      'resource': {
        'resourceType': 'Patient',
        'id': patientId,
        'name': [
          {'text': patientName},
        ],
      },
    });

    // 2. Symptom Observations
    for (final s in symptoms) {
      entries.add({
        'resource': {
          'resourceType': 'Observation',
          'id': 'symptom-${s.id}',
          'status': 'final',
          'category': [
            {
              'coding': [
                {
                  'system':
                      'http://terminology.hl7.org/CodeSystem/observation-category',
                  'code': 'exam',
                  'display': 'Exam / Symptom',
                },
              ],
            },
          ],
          'code': {'text': s.symptom},
          'subject': {'reference': 'Patient/$patientId'},
          'effectiveDateTime': s.timestamp.toUtc().toIso8601String(),
          'valueInteger': s.severity,
          if (s.notes.isNotEmpty)
            'note': [
              {'text': s.notes},
            ],
        },
      });
    }

    // 3. Meal Observations
    for (final m in meals) {
      entries.add({
        'resource': {
          'resourceType': 'Observation',
          'id': 'meal-${m.id}',
          'status': 'final',
          'category': [
            {
              'coding': [
                {
                  'system':
                      'http://terminology.hl7.org/CodeSystem/observation-category',
                  'code': 'dietary',
                  'display': 'Dietary',
                },
              ],
            },
          ],
          'code': {'text': m.mealType},
          'subject': {'reference': 'Patient/$patientId'},
          'effectiveDateTime': m.timestamp.toUtc().toIso8601String(),
          'component': [
            {
              'code': {'text': 'Foods'},
              'valueString': m.foods.join(', '),
            },
            {
              'code': {'text': 'Gluten-free'},
              'valueBoolean': m.glutenFree,
            },
            {
              'code': {'text': 'Ate Out'},
              'valueBoolean': m.ateOut,
            },
          ],
          if (m.notes.isNotEmpty)
            'note': [
              {'text': m.notes},
            ],
        },
      });
    }

    // 4. MedicationStatements
    for (final med in medications) {
      entries.add({
        'resource': {
          'resourceType': 'MedicationStatement',
          'id': 'med-${med.id}',
          'status': 'active',
          'medicationCodeableConcept': {'text': med.name},
          'subject': {'reference': 'Patient/$patientId'},
          'effectiveDateTime': med.timestamp.toUtc().toIso8601String(),
          if (med.dose.isNotEmpty)
            'dosage': [
              {'text': med.dose},
            ],
          if (med.notes.isNotEmpty)
            'note': [
              {'text': med.notes},
            ],
        },
      });
    }

    // 5. Pattern Findings Summary Observation
    for (var i = 0; i < findings.length; i++) {
      final f = findings[i];
      entries.add({
        'resource': {
          'resourceType': 'Observation',
          'id': 'finding-$i',
          'status': 'final',
          'category': [
            {
              'coding': [
                {
                  'system':
                      'http://terminology.hl7.org/CodeSystem/observation-category',
                  'code': 'survey',
                  'display': 'Candidate Pattern',
                },
              ],
            },
          ],
          'code': {'text': f.factor},
          'subject': {'reference': 'Patient/$patientId'},
          'effectiveDateTime': generatedAt.toUtc().toIso8601String(),
          'valueString': f.summary,
        },
      });
    }

    return {
      'resourceType': 'Bundle',
      'type': 'collection',
      'timestamp': generatedAt.toUtc().toIso8601String(),
      'entry': entries,
    };
  }

  /// Exports the FHIR R4 bundle as pretty-printed JSON string.
  String exportJson({
    required String patientName,
    required List<SymptomEntry> symptoms,
    required List<MealEntry> meals,
    required List<MedicationEntry> medications,
    required List<PatternFinding> findings,
    required DateTime generatedAt,
  }) {
    final bundle = buildBundle(
      patientName: patientName,
      symptoms: symptoms,
      meals: meals,
      medications: medications,
      findings: findings,
      generatedAt: generatedAt,
    );
    return const JsonEncoder.withIndent('  ').convert(bundle);
  }
}
