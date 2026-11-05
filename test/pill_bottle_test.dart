import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/import/pill_bottle.dart';
import 'package:zebra_guardian/features/medications/medication_schedule.dart';

/// Pill-bottle label parsing (v17 change set 1). ALL fixtures are
/// synthetic: an invented patient, an invented pharmacy, an invented
/// prescriber, in the shape of a real bottle label.
void main() {
  // Two overlapping "shots" of one bottle, stitched in order. The
  // patient lines are the point of the test: they must be read only
  // to be skipped.
  const shotLines = [
    // Shot 1: pharmacy block and patient block.
    'Sample Pharmacy',
    '123 Main St, Johnston, RI 02919',
    '(401) 555-0143',
    'For: Jane Q Public',
    'JANE Q PUBLIC',
    'DOB: 01/15/1980',
    'Rx# 7654321',
    // Shot 2: the drug block (with the pharmacy name repeated by the
    // overlap, collapsed by the parser).
    'Sample Pharmacy',
    'Lisinopril 10 MG TAB',
    'Take 1 tablet by mouth once daily.',
    'Qty: 30',
    'Refills: 3',
    'Dr. Pat Sample',
    'Discard after 12/31/2026',
    'Mfg: Acme Generics',
  ];

  test('parses the medication, pharmacy, and label bookkeeping', () {
    final result = parsePillBottleLabel(shotLines);
    expect(result.medication.name, 'Lisinopril');
    expect(result.medication.heading, 'Lisinopril 10 MG TAB');
    expect(result.medication.sig, 'Take 1 tablet by mouth once daily.');
    expect(result.medication.times, ['08:00']);
    expect(result.medication.prescriber, 'Pat Sample');
    expect(result.weak, isFalse);
    expect(result.pharmacyName, 'Sample Pharmacy');
    expect(result.pharmacyPhone, '(401) 555-0143');
    expect(result.pharmacyAddress, '123 Main St, Johnston, RI 02919');
    expect(result.quantity, '30');
    expect(result.refills, '3');
  });

  test('the patient name line is parsed only to be discarded', () {
    final result = parsePillBottleLabel(shotLines);
    // Serialize every field the parse produces, the way a careless
    // downstream could: the patient's name and birth date must be
    // in NONE of it.
    final serialized = jsonEncode({
      'name': result.medication.name,
      'heading': result.medication.heading,
      'dose': result.medication.dose,
      'sig': result.medication.sig,
      'prescriber': result.medication.prescriber,
      'pharmacyName': result.pharmacyName,
      'pharmacyPhone': result.pharmacyPhone,
      'pharmacyAddress': result.pharmacyAddress,
      'quantity': result.quantity,
      'refills': result.refills,
    });
    expect(serialized.contains('Jane'), isFalse);
    expect(serialized.contains('Public'), isFalse);
    expect(serialized.contains('JANE'), isFalse);
    expect(serialized.contains('01/15/1980'), isFalse);
    expect(serialized.contains('7654321'), isFalse);
  });

  test('a label with no strength or sig parses weak', () {
    final result = parsePillBottleLabel([
      'Some Cream',
      'Apply to the affected area.',
    ]);
    expect(result.weak, isTrue);
  });

  test('a heading with a strength but no sig parses weak', () {
    final result = parsePillBottleLabel(['Samplezole 5 MG capsule']);
    expect(result.medication.name, 'Samplezole');
    expect(result.weak, isTrue);
  });

  MedicationSchedule schedule(String name) => MedicationSchedule(
        id: name,
        name: name,
        dose: '10 mg',
        times: const ['08:00'],
        glutenStatus: MedGlutenStatus.notChecked,
        active: true,
        createdAt: DateTime(2026, 1, 1),
      );

  test('schedule matching: one strong match, ambiguity, and none', () {
    final schedules = [schedule('Lisinopril 10 mg'), schedule('Metformin')];
    expect(
      matchScheduleByName('Lisinopril', schedules).map((s) => s.name),
      ['Lisinopril 10 mg'],
    );
    final ambiguous = [
      schedule('Lisinopril 10 mg'),
      schedule('Lisinopril 20 mg'),
    ];
    expect(matchScheduleByName('Lisinopril', ambiguous), hasLength(2));
    expect(matchScheduleByName('Warfarin', schedules), isEmpty);
    expect(matchScheduleByName('', schedules), isEmpty);
  });
}
