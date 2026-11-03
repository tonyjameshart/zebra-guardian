import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';
import 'package:zebra_guardian/features/evidence/fhir_export_service.dart';

/// Adapted from the GG_PRO hardening branch FHIR tests (14) to this
/// app's models: the Bristol tests do not apply (no Bristol log type
/// yet), and tests for the anonymous id and candidate findings were
/// added in their place.
void main() {
  const service = FhirExportService();

  final flare = SymptomEntry(
    id: 's1',
    timestamp: DateTime.utc(2026, 9, 10, 14),
    symptom: 'Bloating',
    severity: 5,
    notes: 'after restaurant',
  );
  final mild = SymptomEntry(
    id: 's2',
    timestamp: DateTime.utc(2026, 9, 12, 9),
    symptom: 'Fatigue',
    severity: 2,
  );
  final meal = MealEntry(
    id: 'm1',
    timestamp: DateTime.utc(2026, 9, 10, 12),
    mealType: 'Dinner',
    foods: const ['pasta', 'tomato'],
    glutenFree: false,
    ateOut: true,
    notes: '',
  );
  final med = MedicationEntry(
    id: 'med1',
    timestamp: DateTime.utc(2026, 9, 10, 8),
    name: 'Vitamin D3',
    dose: '1000 IU',
  );
  final skippedMed = MedicationEntry(
    id: 'med2',
    timestamp: DateTime.utc(2026, 9, 10, 20),
    name: 'Midodrine',
    dose: '5 mg',
    status: 'skipped',
  );
  final vitalsReading = VitalsEntry(
    id: 'v1',
    timestamp: DateTime.utc(2026, 9, 10, 9),
    position: 'Standing',
    heartRate: 104,
    systolic: 118,
    diastolic: 76,
  );
  const finding = PatternFinding(
    factor: 'Restaurant meals',
    hits: 4,
    episodes: 6,
  );

  Map<String, dynamic> build({
    List<SymptomEntry>? symptoms,
    List<MealEntry>? meals,
    List<MedicationEntry>? medications,
    List<VitalsEntry>? vitals,
    List<PatternFinding> findings = const [],
    bool withTimestamp = true,
    String? patientId,
    String? displayName,
  }) {
    return service.buildBundle(
      patientId: patientId ?? FhirExportService.anonymousPatientId,
      patientDisplayName: displayName,
      symptoms: symptoms ?? [flare, mild],
      meals: meals ?? [meal],
      medications: medications ?? [med, skippedMed],
      vitals: vitals ?? const [],
      findings: findings,
      generatedAt: withTimestamp ? DateTime.utc(2026, 10, 1, 12) : null,
    );
  }

  List<dynamic> entriesOf(Map<String, dynamic> bundle) =>
      bundle['entry'] as List<dynamic>;

  List<Map<String, dynamic>> resourcesOf(
    Map<String, dynamic> bundle,
    String resourceType,
  ) {
    return entriesOf(bundle)
        .map((e) => (e as Map<String, dynamic>)['resource'])
        .whereType<Map<String, dynamic>>()
        .where((r) => r['resourceType'] == resourceType)
        .toList();
  }

  group('FhirExportService.buildBundle', () {
    test('produces a collection bundle with the patient first', () {
      final bundle = build();
      expect(bundle['resourceType'], 'Bundle');
      expect(bundle['type'], 'collection');
      expect(bundle['timestamp'], '2026-10-01T12:00:00.000Z');
      final first = entriesOf(bundle).first as Map<String, dynamic>;
      final patient = first['resource'] as Map<String, dynamic>;
      expect(patient['resourceType'], 'Patient');
      expect(first['fullUrl'], 'urn:uuid:zebra-guardian-user');
    });

    test('the default export is de-identified: anonymous id, no name', () {
      final bundle = build();
      final patient = resourcesOf(bundle, 'Patient').single;
      expect(patient['id'], 'zebra-guardian-user');
      expect(patient.containsKey('name'), isFalse);
    });

    test('a display name is included only when supplied', () {
      final bundle = build(displayName: 'Demo Patient');
      final patient = resourcesOf(bundle, 'Patient').single;
      expect((patient['name'] as List<dynamic>).single['text'], 'Demo Patient');
    });

    test('omits the timestamp when generatedAt is not supplied', () {
      final bundle = build(withTimestamp: false);
      expect(bundle.containsKey('timestamp'), isFalse);
    });

    test('maps every record type with the expected entry count', () {
      final bundle = build(findings: const [finding]);
      // Patient + 2 symptom obs + 1 flare Condition + 1 meal obs +
      // 2 medication statements + 1 finding obs + Provenance = 9.
      expect(entriesOf(bundle), hasLength(9));
      expect(resourcesOf(bundle, 'Observation'), hasLength(4));
      expect(resourcesOf(bundle, 'Condition'), hasLength(1));
      expect(resourcesOf(bundle, 'MedicationStatement'), hasLength(2));
      expect(resourcesOf(bundle, 'Provenance'), hasLength(1));
    });

    test('every clinical resource references the patient', () {
      final bundle = build(findings: const [finding]);
      for (final entry in entriesOf(bundle).skip(1)) {
        final resource =
            (entry as Map<String, dynamic>)['resource'] as Map<String, dynamic>;
        // Provenance references the patient by target, not subject.
        if (!resource.containsKey('subject')) continue;
        expect(
          (resource['subject'] as Map<String, dynamic>)['reference'],
          'urn:uuid:zebra-guardian-user',
          reason: resource['resourceType'] as String,
        );
      }
    });

    test('fullUrls are unique and match their resource ids', () {
      final bundle = build(findings: const [finding]);
      final urls = entriesOf(bundle)
          .map((e) => (e as Map<String, dynamic>)['fullUrl'] as String)
          .toList();
      expect(urls.toSet().length, urls.length);
      for (final entry in entriesOf(bundle)) {
        final e = entry as Map<String, dynamic>;
        final resource = e['resource'] as Map<String, dynamic>;
        expect(e['fullUrl'], 'urn:uuid:${resource['id']}');
      }
    });

    test('symptom observations carry the symptom and severity', () {
      final bundle = build();
      final obs = resourcesOf(bundle, 'Observation')
          .firstWhere((r) => r['id'] == 'obs-symptom-s1');
      expect(obs['valueString'], 'Bloating');
      final notes = (obs['note'] as List<dynamic>)
          .map((n) => (n as Map<String, dynamic>)['text'])
          .toList();
      expect(notes, contains('Severity: 5'));
      expect(notes, contains('after restaurant'));
      expect(obs['effectiveDateTime'], '2026-09-10T14:00:00.000Z');
    });

    test('only severe logs become flare conditions', () {
      final bundle = build();
      final conditions = resourcesOf(bundle, 'Condition');
      expect(conditions, hasLength(1));
      expect(conditions.single['id'], 'cond-flare-s1');
      expect(
        (conditions.single['code'] as Map<String, dynamic>)['text'],
        'Symptom flare: Bloating',
      );
    });

    test('meal observations expose type, ingredients and tags', () {
      final bundle = build();
      final obs = resourcesOf(bundle, 'Observation')
          .firstWhere((r) => r['id'] == 'obs-meal-m1');
      final components = (obs['component'] as List<dynamic>)
          .map((c) => c as Map<String, dynamic>)
          .toList();
      String componentValue(String code) => components
          .firstWhere(
            (c) => ((c['code'] as Map<String, dynamic>)['coding']
                    as List<dynamic>)
                .any((coding) =>
                    (coding as Map<String, dynamic>)['code'] == code),
          )['valueString'] as String;
      expect(componentValue('meal-type'), 'Dinner');
      expect(componentValue('ingredients'), 'pasta, tomato');
      expect(componentValue('meal-tags'), contains('ate-out'));
      expect(componentValue('meal-tags'), contains('not-marked-gluten-free'));
    });

    test('medications map to statements with status and dosage', () {
      final bundle = build();
      final statements = resourcesOf(bundle, 'MedicationStatement');
      final vitamin = statements.firstWhere((r) => r['id'] == 'med-med1');
      expect(vitamin['status'], 'active');
      expect(
        (vitamin['medicationCodeableConcept']
            as Map<String, dynamic>)['text'],
        'Vitamin D3',
      );
      expect(
        (vitamin['dosage'] as List<dynamic>).single['text'],
        '1000 IU',
      );
      final skipped = statements.firstWhere((r) => r['id'] == 'med-med2');
      final skippedNotes = (skipped['note'] as List<dynamic>)
          .map((n) => (n as Map<String, dynamic>)['text'])
          .toList();
      expect(skippedNotes, contains('Dose logged as skipped'));
    });

    test('findings become candidate pattern observations', () {
      final bundle = build(findings: const [finding]);
      final obs = resourcesOf(bundle, 'Observation')
          .firstWhere((r) => r['id'] == 'obs-finding-0');
      expect(obs['valueString'], contains('Restaurant meals'));
      final notes = (obs['note'] as List<dynamic>)
          .map((n) => (n as Map<String, dynamic>)['text'])
          .toList();
      expect(notes.single, contains('not a diagnosis'));
    });

    test('symptom severity is a structured component, not only a note', () {
      final bundle = build();
      final obs = resourcesOf(bundle, 'Observation')
          .firstWhere((r) => r['id'] == 'obs-symptom-s1');
      final components = (obs['component'] as List<dynamic>)
          .map((c) => c as Map<String, dynamic>)
          .toList();
      final severity = components.single;
      final coding = ((severity['code'] as Map<String, dynamic>)['coding']
          as List<dynamic>)
          .single as Map<String, dynamic>;
      expect(coding['code'], 'severity-score');
      expect(severity['valueInteger'], 5);
      expect((obs['code'] as Map<String, dynamic>)['text'], 'Bloating');
      final category = ((obs['category'] as List<dynamic>).single
          as Map<String, dynamic>);
      final catCoding = ((category['coding'] as List<dynamic>).single
          as Map<String, dynamic>);
      expect(catCoding['code'], 'survey');
    });

    test('skipped medications export as not-taken', () {
      final bundle = build();
      final statements = resourcesOf(bundle, 'MedicationStatement');
      final skipped = statements.firstWhere((r) => r['id'] == 'med-med2');
      expect(skipped['status'], 'not-taken');
    });

    test('vitals map to LOINC observations with UCUM quantities', () {
      final bundle = build(vitals: [vitalsReading]);
      final obs = resourcesOf(bundle, 'Observation');
      final hr = obs.firstWhere((r) => r['id'] == 'obs-hr-v1');
      final hrCoding = ((hr['code'] as Map<String, dynamic>)['coding']
          as List<dynamic>)
          .single as Map<String, dynamic>;
      expect(hrCoding['system'], 'http://loinc.org');
      expect(hrCoding['code'], '8867-4');
      final hrQty = hr['valueQuantity'] as Map<String, dynamic>;
      expect(hrQty['value'], 104);
      expect(hrQty['code'], '/min');
      expect(hrQty['system'], 'http://unitsofmeasure.org');
      final hrCategory = ((hr['category'] as List<dynamic>).single
          as Map<String, dynamic>);
      expect(
        ((hrCategory['coding'] as List<dynamic>).single
            as Map<String, dynamic>)['code'],
        'vital-signs',
      );
      final hrComponents = (hr['component'] as List<dynamic>)
          .map((c) => c as Map<String, dynamic>)
          .toList();
      expect(hrComponents.single['valueString'], 'Standing');

      final bp = obs.firstWhere((r) => r['id'] == 'obs-bp-v1');
      final bpCoding = ((bp['code'] as Map<String, dynamic>)['coding']
          as List<dynamic>)
          .single as Map<String, dynamic>;
      expect(bpCoding['code'], '85354-9');
      final bpComponents = (bp['component'] as List<dynamic>)
          .map((c) => c as Map<String, dynamic>)
          .toList();
      Map<String, dynamic> byCode(String code) => bpComponents.firstWhere(
            (c) => ((c['code'] as Map<String, dynamic>)['coding']
                    as List<dynamic>)
                .any((coding) =>
                    (coding as Map<String, dynamic>)['code'] == code),
          );
      expect(
        (byCode('8480-6')['valueQuantity']
            as Map<String, dynamic>)['value'],
        118,
      );
      expect(
        (byCode('8462-4')['valueQuantity']
            as Map<String, dynamic>)['code'],
        'mm[Hg]',
      );
    });

    test('findings carry structured hits, episodes and share', () {
      final bundle = build(findings: const [finding]);
      final obs = resourcesOf(bundle, 'Observation')
          .firstWhere((r) => r['id'] == 'obs-finding-0');
      final components = (obs['component'] as List<dynamic>)
          .map((c) => c as Map<String, dynamic>)
          .toList();
      Map<String, dynamic> byCode(String code) => components.firstWhere(
            (c) => ((c['code'] as Map<String, dynamic>)['coding']
                    as List<dynamic>)
                .any((coding) =>
                    (coding as Map<String, dynamic>)['code'] == code),
          );
      expect(byCode('episodes-with-factor')['valueInteger'], 4);
      expect(byCode('episodes-examined')['valueInteger'], 6);
      expect(byCode('factor-share')['valueDecimal'], closeTo(4 / 6, 0.001));
    });

    test('provenance and bundle meta appear only with a timestamp', () {
      final withTs = build();
      final prov = resourcesOf(withTs, 'Provenance').single;
      expect(prov['recorded'], '2026-10-01T12:00:00.000Z');
      expect(withTs['id'], isNotNull);
      expect(withTs['meta'], isNotNull);
      final without = build(withTimestamp: false);
      expect(resourcesOf(without, 'Provenance'), isEmpty);
      expect(without.containsKey('id'), isFalse);
    });

    test('empty inputs produce a patient-only bundle', () {
      final bundle = build(
        symptoms: const [],
        meals: const [],
        medications: const [],
        withTimestamp: false,
      );
      expect(entriesOf(bundle), hasLength(1));
      expect(resourcesOf(bundle, 'Patient'), hasLength(1));
    });
  });

  group('FhirExportService.buildBundleJson', () {
    test('output is valid JSON that round-trips to the same bundle', () {
      final bundle = build(findings: const [finding]);
      final json = service.buildBundleJson(
        symptoms: [flare, mild],
        meals: [meal],
        medications: [med, skippedMed],
        findings: const [finding],
        generatedAt: DateTime.utc(2026, 10, 1, 12),
      );
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      expect(decoded, bundle);
    });
  });
}
