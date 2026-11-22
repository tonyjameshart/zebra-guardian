import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/import/document_import.dart';
import 'package:zebra_guardian/features/import/mychart_care_team.dart';

/// Generic document import (v17 change set 1): the classifier, the
/// summary medication-section path, the loose care-team pass, and
/// the pharmacy contact. ALL fixtures are synthetic.
void main() {
  const avsLines = [
    'After Visit Summary',
    'Discharge Medications',
    'TestMed Alpha 10 MG tablet',
    'Take 1 tablet by mouth once daily.',
    'Samplezole 5 MG capsule',
    'Take 1 capsule by mouth twice daily.',
    'Follow Up',
    'See Dr. Robin Demo, MD in 2 weeks.',
    'Robin Demo, MD',
    'Cardiology',
    '401-555-0199',
  ];

  test('classifies the document shapes', () {
    expect(
      classifyDocument([
        'Name: Test Person | DOB: 1/1/1970 | PCP: Pat Sample, MD',
        'Current Medications',
      ]),
      DocumentKind.myChart,
    );
    expect(classifyDocument(avsLines), DocumentKind.summary);
    expect(
      classifyDocument([
        'Sample Pharmacy (401) 555-0143',
        'Rx# 1234567',
        'Lisinopril 10 MG TAB',
      ]),
      DocumentKind.pharmacySheet,
    );
    expect(
      classifyDocument(['Dear patient,', 'Thank you for your visit.']),
      DocumentKind.generic,
    );
  });

  test('a summary document yields its discharge medications', () {
    final parsed = parseGenericDocument(avsLines);
    expect(parsed.medications.map((m) => m.name), [
      'TestMed Alpha',
      'Samplezole',
    ]);
    expect(parsed.medications[0].times, ['08:00']);
    expect(parsed.medications[1].times, ['08:00', '20:00']);
  });

  test('the loose care-team pass takes the card, not the sentence', () {
    final parsed = parseGenericDocument(avsLines);
    // "See Dr. Robin Demo, MD in 2 weeks." mentions a provider; the
    // signature block IS one. Only the block becomes a member.
    expect(parsed.careTeam.map((m) => m.name), ['Robin Demo, MD']);
    final robin = parsed.careTeam.single;
    expect(robin.role, 'Cardiology');
    expect(robin.contact, '401-555-0199');
  });

  test('a provider card yields a member with specialty and phone', () {
    final team = parseLooseCareTeam([
      'Robin Demo, MD',
      'Cardiology',
      '401-555-0199',
      'Sample Clinic',
    ]);
    expect(team, hasLength(1));
    expect(team.single.role, 'Cardiology');
    expect(team.single.contact, '401-555-0199');
  });

  test('the pharmacy on a document becomes a Pharmacy member', () {
    final pharmacy = pharmacyContactFromLines([
      'Sample Pharmacy',
      '123 Main St, Johnston, RI',
      '(401) 555-0143',
    ]);
    expect(pharmacy, isNotNull);
    expect(pharmacy!.name, 'Sample Pharmacy');
    expect(pharmacy.role, pharmacyRole);
    expect(pharmacy.contact, contains('555-0143'));
    expect(pharmacy.contact, contains('123 Main St'));
  });

  test('a drug information leaflet yields nothing to import', () {
    const leaflet = [
      'Drug Information: Samplezole',
      'This leaflet tells you about your medicine.',
      'How to take it: follow the label.',
      'Possible side effects include headache.',
    ];
    final parsed = parseGenericDocument(leaflet);
    expect(parsed.medications, isEmpty);
    expect(parsed.careTeam, isEmpty);
  });

  test('a MyChart-shaped document routes to the MyChart parsers', () {
    final parsed = parseGenericDocument([
      'Name: Test Person | DOB: 1/1/1970 | MRN: 1 | PCP: Pat Sample, MD',
      'Current Medications',
      'TestMed Alpha 10 MG tablet',
      'Take 1 tablet by mouth once daily.',
      'Approved by Jamie Example, MD',
    ]);
    expect(parsed.medications.map((m) => m.name), ['TestMed Alpha']);
    expect(parsed.careTeam.map((m) => m.name), [
      'Pat Sample, MD',
      'Jamie Example, MD',
    ]);
  });
}
