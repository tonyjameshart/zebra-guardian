import 'dart:convert';

import '../../core/models/log_entries.dart';
import '../../core/patterns/pattern_detector.dart';

/// FHIR R4 export, ported from the GG_PRO hardening branch mapping and
/// adapted to this app's models, then extended for research use
/// (BCBI readiness pass, 2026-11-03). Maps health logs (symptoms),
/// meals, medications, and vitals to a FHIR R4 collection Bundle that
/// clinicians and researchers can ingest:
///
/// - one Patient, carrying only the anonymous id
///   [FhirExportService.anonymousPatientId] (de-identified by default);
/// - one Observation per logged symptom, with severity as a structured
///   component (not only note text), plus a flare Condition for severe
///   episodes (severity >= 4);
/// - one Observation per meal, with type and ingredient components;
/// - one MedicationStatement per logged medication entry; a dose the
///   user logged as skipped exports with status "not-taken";
/// - LOINC-coded vitals Observations: heart rate (8867-4) and the
///   blood pressure panel (85354-9, components 8480-6 / 8462-4), in
///   UCUM units, categorized as vital-signs, with body position as a
///   component so positional (POTS-style) readings stay interpretable;
/// - one Observation per candidate pattern finding, with hits,
///   episodes, and share as structured components;
/// - a Provenance resource recording the on-device generation, when a
///   generation time is supplied.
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
      'https://zebraguardian.app/fhir/CodeSystem/patient-log';

  /// Standard code systems used alongside the local one.
  static const String loincSystem = 'http://loinc.org';
  static const String ucumSystem = 'http://unitsofmeasure.org';
  static const String observationCategorySystem =
      'http://terminology.hl7.org/CodeSystem/observation-category';

  /// Severity at or above which a symptom also becomes a flare Condition.
  static const int flareSeverityThreshold = 4;

  /// Builds a FHIR R4 collection Bundle as a JSON-ready map.
  Map<String, dynamic> buildBundle({
    String patientId = anonymousPatientId,
    String? patientDisplayName,
    required List<SymptomEntry> symptoms,
    required List<MealEntry> meals,
    required List<MedicationEntry> medications,
    List<VitalsEntry> vitals = const [],
    List<PatternFinding> findings = const [],
    DateTime? generatedAt,
    bool demoData = false,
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

    for (final reading in vitals) {
      for (final obs in _vitalsObservations(
        patientRef: patientRef,
        entry: reading,
      )) {
        entries.add({
          'fullUrl': 'urn:uuid:${obs['id']}',
          'resource': obs,
        });
      }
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

    if (generatedAt != null) {
      entries.add({
        'fullUrl': 'urn:uuid:provenance-export',
        'resource': _provenance(patientRef: patientRef, generatedAt: generatedAt),
      });
    }

    return {
      'resourceType': 'Bundle',
      'type': 'collection',
      if (generatedAt != null) ...{
        'id': 'zg-export-${generatedAt.millisecondsSinceEpoch}',
        'meta': {
          'lastUpdated': generatedAt.toUtc().toIso8601String(),
          'tag': [
            {
              'system': codeSystem,
              'code': 'de-identified',
              'display': 'De-identified export',
            },
            if (demoData)
              {
                'system': codeSystem,
                'code': 'demo-data',
                'display':
                    'Demo data: modeled dataset, not a real patient log',
              },
          ],
        },
        'timestamp': generatedAt.toUtc().toIso8601String(),
      },
      if (generatedAt == null && demoData)
        'meta': {
          'tag': [
            {
              'system': codeSystem,
              'code': 'demo-data',
              'display': 'Demo data: modeled dataset, not a real patient log',
            },
          ],
        },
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
    List<VitalsEntry> vitals = const [],
    List<PatternFinding> findings = const [],
    DateTime? generatedAt,
    bool demoData = false,
  }) {
    final bundle = buildBundle(
      patientId: patientId,
      patientDisplayName: patientDisplayName,
      symptoms: symptoms,
      meals: meals,
      medications: medications,
      vitals: vitals,
      findings: findings,
      generatedAt: generatedAt,
      demoData: demoData,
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

  Map<String, dynamic> _category(String code, String display) {
    return {
      'coding': [
        {'system': observationCategorySystem, 'code': code, 'display': display},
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
      'category': [_category('survey', 'Survey')],
      'code': {
        'coding': [
          {'system': codeSystem, 'code': 'symptom-log', 'display': 'Symptom log'},
        ],
        // The user's own symptom name is preserved as the concept text,
        // so nothing is lost while standard tooling can still group by
        // the local code. A SNOMED CT mapping is future, licensed work.
        'text': entry.symptom,
      },
      'subject': {'reference': patientRef},
      'effectiveDateTime': entry.timestamp.toUtc().toIso8601String(),
      'valueString': entry.symptom,
      'component': [
        {
          'code': _codeableConcept('severity-score', 'Severity score'),
          'valueInteger': entry.severity,
        },
      ],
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
      'category': [_category('survey', 'Survey')],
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
      // "not-taken" is a valid FHIR R4 MedicationStatement status, and
      // it keeps adherence computable: a skipped dose must not export
      // as an active, taken one.
      'status': entry.status == 'skipped' ? 'not-taken' : 'active',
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

  /// LOINC-coded vital sign Observations for one reading. Heart rate
  /// and the blood pressure panel are separate Observations, matching
  /// the FHIR vital signs profiles; body position rides as a component
  /// on each, because a standing versus lying reading is the whole
  /// point of logging position at all (orthostatic / POTS checks).
  List<Map<String, dynamic>> _vitalsObservations({
    required String patientRef,
    required VitalsEntry entry,
  }) {
    final positionComponent = {
      'code': _codeableConcept('body-position', 'Body position'),
      'valueString': entry.position,
    };
    Map<String, dynamic> base(String id, Map<String, dynamic> code) => {
          'resourceType': 'Observation',
          'id': id,
          'status': 'final',
          'category': [_category('vital-signs', 'Vital Signs')],
          'code': code,
          'subject': {'reference': patientRef},
          'effectiveDateTime': entry.timestamp.toUtc().toIso8601String(),
        };
    Map<String, dynamic> loinc(String code, String display) => {
          'coding': [
            {'system': loincSystem, 'code': code, 'display': display},
          ],
          'text': display,
        };
    Map<String, dynamic> quantity(num value, String unit, String code) => {
          'value': value,
          'unit': unit,
          'system': ucumSystem,
          'code': code,
        };

    final out = <Map<String, dynamic>>[];
    if (entry.heartRate != null) {
      final obs = base('obs-hr-${entry.id}', loinc('8867-4', 'Heart rate'));
      obs['valueQuantity'] = quantity(entry.heartRate!, 'beats/minute', '/min');
      obs['component'] = [positionComponent];
      if (entry.notes.isNotEmpty) {
        obs['note'] = [
          {'text': entry.notes},
        ];
      }
      out.add(obs);
    }
    if (entry.systolic != null && entry.diastolic != null) {
      final obs = base(
        'obs-bp-${entry.id}',
        loinc('85354-9', 'Blood pressure panel with all children optional'),
      );
      obs['component'] = [
        {
          'code': loinc('8480-6', 'Systolic blood pressure'),
          'valueQuantity': quantity(entry.systolic!, 'mmHg', 'mm[Hg]'),
        },
        {
          'code': loinc('8462-4', 'Diastolic blood pressure'),
          'valueQuantity': quantity(entry.diastolic!, 'mmHg', 'mm[Hg]'),
        },
        positionComponent,
      ];
      if (entry.notes.isNotEmpty) {
        obs['note'] = [
          {'text': entry.notes},
        ];
      }
      out.add(obs);
    } else if (entry.systolic != null || entry.diastolic != null) {
      final systolicOnly = entry.systolic != null;
      final obs = base(
        'obs-bp-${entry.id}',
        systolicOnly
            ? loinc('8480-6', 'Systolic blood pressure')
            : loinc('8462-4', 'Diastolic blood pressure'),
      );
      obs['valueQuantity'] = quantity(
        systolicOnly ? entry.systolic! : entry.diastolic!,
        'mmHg',
        'mm[Hg]',
      );
      obs['component'] = [positionComponent];
      out.add(obs);
    }
    return out;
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
      'category': [_category('survey', 'Survey')],
      'code': _codeableConcept('candidate-pattern', 'Candidate pattern'),
      'subject': {'reference': patientRef},
      if (generatedAt != null)
        'effectiveDateTime': generatedAt.toUtc().toIso8601String(),
      'valueString': finding.summary,
      'component': [
        {
          'code': _codeableConcept('episodes-with-factor', 'Episodes with factor'),
          'valueInteger': finding.hits,
        },
        {
          'code': _codeableConcept('episodes-examined', 'Episodes examined'),
          'valueInteger': finding.episodes,
        },
        if (finding.episodes > 0)
          {
            'code': _codeableConcept('factor-share', 'Factor share'),
            'valueDecimal': finding.hits / finding.episodes,
          },
      ],
      'note': [
        {'text': 'Candidate pattern for discussion, not a diagnosis.'},
      ],
    };
  }

  Map<String, dynamic> _provenance({
    required String patientRef,
    required DateTime generatedAt,
  }) {
    return {
      'resourceType': 'Provenance',
      'id': 'provenance-export',
      'target': [
        {'reference': patientRef},
      ],
      'recorded': generatedAt.toUtc().toIso8601String(),
      'agent': [
        {
          'type': {'text': 'Software'},
          'who': {'display': 'Zebra Guardian app (on-device export)'},
        },
      ],
      'entity': [
        {
          'role': 'source',
          'what': {'reference': patientRef},
        },
      ],
    };
  }
}
