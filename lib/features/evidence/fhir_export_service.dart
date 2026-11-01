import 'dart:convert';

import '../../core/models/log_entries.dart';
import '../../core/patterns/pattern_detector.dart';

/// FHIR R4 export, ported from the GG_PRO hardening branch mapping and
/// adapted to this app's models. Maps health logs (symptoms), meals,
/// and medications to a FHIR R4 collection Bundle that clinicians and
/// researchers can ingest:
///
/// - one Patient, carrying only the anonymous id
///   [FhirExportService.anonymousPatientId] (de-identified by default);
/// - one Observation per logged symptom, plus a flare Condition for
///   severe episodes (severity >= 4);
/// - one Observation per meal, with type and ingredient components;
/// - one MedicationStatement per logged medication entry;
/// - one Observation per candidate pattern finding.
///
/// Bristol entries are part of the GG_PRO mapping, but this app has no
/// Bristol log type yet (it is a Tier 2 pack), so none are emitted.
/// Fully on-device: building the bundle makes no network calls.
class FhirExportService {
  const FhirExportService();

  /// The de-identified patient id used unless a caller supplies one.
  static const String anonymousPatientId = 'zebra-guardian-user';

  /// Code system for the app's patient-log concepts.
  static const String codeSystem =
      'http://zebraguardians.us/fhir/CodeSystem/patient-log';

  /// Severity at or above which a symptom also becomes a flare Condition.
  static const int flareSeverityThreshold = 4;

  /// Builds a FHIR R4 collection Bundle as a JSON-ready map.
  Map<String, dynamic> buildBundle({
    String patientId = anonymousPatientId,
    String? patientDisplayName,
    required List<SymptomEntry> symptoms,
    required List<MealEntry> meals,
    required List<MedicationEntry> medications,
    List<PatternFinding> findings = const [],
    DateTime? generatedAt,
  }) {
    final patientRef = 'urn:uuid:$patientId';
    final entries = <Map<String, dynamic>>[
      {
        'fullUrl': patientRef,
        'resource': _patient(patientId, patientDisplayName),
      },
    ];

    for (final symptom in symptoms) {
      final id = 'obs-symptom-${symptom.id}';
      entries.add({
        'fullUrl': 'urn:uuid:$id',
        'resource': _symptomObservation(
          id: id,
          patientRef: patientRef,
          entry: symptom,
        ),
      });
      if (symptom.severity >= flareSeverityThreshold) {
        final flareId = 'cond-flare-${symptom.id}';
        entries.add({
          'fullUrl': 'urn:uuid:$flareId',
          'resource': _flareCondition(
            id: flareId,
            patientRef: patientRef,
            entry: symptom,
          ),
        });
      }
    }

    for (final meal in meals) {
      final id = 'obs-meal-${meal.id}';
      entries.add({
        'fullUrl': 'urn:uuid:$id',
        'resource': _mealObservation(id: id, patientRef: patientRef, meal: meal),
      });
    }

    for (final medication in medications) {
      final id = 'med-${medication.id}';
      entries.add({
        'fullUrl': 'urn:uuid:$id',
        'resource': _medicationStatement(
          id: id,
          patientRef: patientRef,
          entry: medication,
        ),
      });
    }

    for (var i = 0; i < findings.length; i++) {
      final id = 'obs-finding-$i';
      entries.add({
        'fullUrl': 'urn:uuid:$id',
        'resource': _findingObservation(
          id: id,
          patientRef: patientRef,
          finding: findings[i],
          generatedAt: generatedAt,
        ),
      });
    }

    return {
      'resourceType': 'Bundle',
      'type': 'collection',
      if (generatedAt != null)
        'timestamp': generatedAt.toUtc().toIso8601String(),
      'entry': entries,
    };
  }

  /// Builds the Bundle and encodes it as pretty-printed JSON.
  String buildBundleJson({
    String patientId = anonymousPatientId,
    String? patientDisplayName,
    required List<SymptomEntry> symptoms,
    required List<MealEntry> meals,
    required List<MedicationEntry> medications,
    List<PatternFinding> findings = const [],
    DateTime? generatedAt,
  }) {
    final bundle = buildBundle(
      patientId: patientId,
      patientDisplayName: patientDisplayName,
      symptoms: symptoms,
      meals: meals,
      medications: medications,
      findings: findings,
      generatedAt: generatedAt,
    );
    return const JsonEncoder.withIndent('  ').convert(bundle);
  }

  Map<String, dynamic> _patient(String id, String? displayName) {
    return {
      'resourceType': 'Patient',
      'id': id,
      if (displayName != null && displayName.isNotEmpty)
        'name': [
          {'text': displayName},
        ],
    };
  }

  Map<String, dynamic> _codeableConcept(String code, String display) {
    return {
      'coding': [
        {'system': codeSystem, 'code': code, 'display': display},
      ],
    };
  }

  Map<String, dynamic> _symptomObservation({
    required String id,
    required String patientRef,
    required SymptomEntry entry,
  }) {
    return {
      'resourceType': 'Observation',
      'id': id,
      'status': 'final',
      'code': _codeableConcept('symptom-log', 'Symptom log'),
      'subject': {'reference': patientRef},
      'effectiveDateTime': entry.timestamp.toUtc().toIso8601String(),
      'valueString': entry.symptom,
      'note': [
        {'text': 'Severity: ${entry.severity}'},
        if (entry.notes.isNotEmpty) {'text': entry.notes},
      ],
    };
  }

  Map<String, dynamic> _flareCondition({
    required String id,
    required String patientRef,
    required SymptomEntry entry,
  }) {
    return {
      'resourceType': 'Condition',
      'id': id,
      'clinicalStatus': {
        'coding': [
          {
            'system':
                'http://terminology.hl7.org/CodeSystem/condition-clinical',
            'code': 'active',
            'display': 'Active',
          },
        ],
      },
      'code': {'text': 'Symptom flare: ${entry.symptom}'},
      'subject': {'reference': patientRef},
      'onsetDateTime': entry.timestamp.toUtc().toIso8601String(),
      'note': [
        {'text': 'Severity: ${entry.severity}'},
      ],
    };
  }

  Map<String, dynamic> _mealObservation({
    required String id,
    required String patientRef,
    required MealEntry meal,
  }) {
    final tags = <String>[
      if (meal.glutenFree) 'gluten-free' else 'not-marked-gluten-free',
      if (meal.ateOut) 'ate-out',
    ];
    return {
      'resourceType': 'Observation',
      'id': id,
      'status': 'final',
      'code': _codeableConcept('meal-log', 'Meal log'),
      'subject': {'reference': patientRef},
      'effectiveDateTime': meal.timestamp.toUtc().toIso8601String(),
      'valueString': meal.foods.join(', '),
      'component': [
        {
          'code': _codeableConcept('meal-type', 'Meal type'),
          'valueString': meal.mealType,
        },
        {
          'code': _codeableConcept('ingredients', 'Ingredients'),
          'valueString': meal.foods.join(', '),
        },
        {
          'code': _codeableConcept('meal-tags', 'Meal tags'),
          'valueString': tags.join(', '),
        },
      ],
      if (meal.notes.isNotEmpty)
        'note': [
          {'text': meal.notes},
        ],
    };
  }

  Map<String, dynamic> _medicationStatement({
    required String id,
    required String patientRef,
    required MedicationEntry entry,
  }) {
    return {
      'resourceType': 'MedicationStatement',
      'id': id,
      'status': 'active',
      'medicationCodeableConcept': {'text': entry.name},
      'subject': {'reference': patientRef},
      'effectiveDateTime': entry.timestamp.toUtc().toIso8601String(),
      if (entry.dose.isNotEmpty)
        'dosage': [
          {'text': entry.dose},
        ],
      'note': [
        if (entry.status == 'skipped') {'text': 'Dose logged as skipped'},
        if (entry.notes.isNotEmpty) {'text': entry.notes},
      ],
    };
  }

  Map<String, dynamic> _findingObservation({
    required String id,
    required String patientRef,
    required PatternFinding finding,
    required DateTime? generatedAt,
  }) {
    return {
      'resourceType': 'Observation',
      'id': id,
      'status': 'final',
      'code': _codeableConcept('candidate-pattern', 'Candidate pattern'),
      'subject': {'reference': patientRef},
      if (generatedAt != null)
        'effectiveDateTime': generatedAt.toUtc().toIso8601String(),
      'valueString': finding.summary,
      'note': [
        {'text': 'Candidate pattern for discussion, not a diagnosis.'},
      ],
    };
  }
}
