import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/import/mychart_medications.dart';
import 'package:zebra_guardian/features/import/pdf_text.dart';

void main() {
  test('parses a MyChart-shaped medications list', () {
    // Synthetic fixture in the printout's shape: heading, optional
    // alias line, sig, floating detail boxes, pharmacy blocks,
    // wrapped all-caps sig, wrapped heading, documented entries.
    final lines = [
      'Name: Test Person | DOB: 1/1/1970 | MRN: 123 | PCP: A Doc, MD',
      'Medications',
      'Some University Health',
      'Current Medications',
      'Please review your medications and verify that the list is up '
          'to date. Call 911 if you have an emergency.',
      'amoxiCillin 250 MG capsule',
      'Take 1 (one) capsule (250 mg total) by mouth 2 (two) times a day.',
      'fluticasone 50 mcg/actuation nasal spray',
      'Generic name: fluticasone propionate',
      'Inhale 2 (two) puffs by mouth every morning.',
      'Prescription Details',
      'Prescribed October 1, 2026',
      'Approved by A Doc, MD',
      'Refill Details',
      'Quantity 90 capsules',
      'Day supply 90',
      'Pharmacy Details',
      'Corner Pharmacy - Anytown, RI - 1 Main St.',
      '1 Main St., Anytown RI 02919',
      '401-555-0100',
      'hydroCHLOROthiazide 25 MG tablet',
      'Commonly known as: HYDRODIURIL',
      'TAKE ONE (1) TABLET (25 MG) BY MOUTH EVERY MORNING AND ONE (1)',
      'TABLET AT BEDTIME.',
      'albuterol 90 mcg/actuation HFA inhaler',
      'Commonly known as: VENTOLIN HFA',
      'Inhale 2 (two) puffs by mouth every 4 (four) hours as needed '
          'for wheezing.',
      'vitamin b complex 100 mcg (2,000 unit)-50',
      'mg cap',
      'This prescription cannot be refilled through MyChart. Contact '
          'your pharmacy for a refill.',
      'Details',
      'Documented by A Nurse',
      'Personal Notes About My Medications',
      'Notes entered here will not be viewable by your doctor.',
    ];

    final meds = parseMyChartMedications(lines);
    expect(meds.length, 5);

    expect(meds[0].name, 'amoxiCillin');
    expect(meds[0].times, ['08:00', '20:00']);
    expect(meds[0].dose, contains('2 (two) times a day'));

    expect(meds[1].name, 'fluticasone');
    expect(meds[1].genericName, 'fluticasone propionate');
    expect(meds[1].times, ['08:00']);

    expect(meds[2].name, 'hydroCHLOROthiazide');
    expect(meds[2].alsoKnownAs, 'HYDRODIURIL');
    expect(meds[2].sig, contains('AT BEDTIME.'));
    expect(meds[2].times, ['08:00', '22:00']);

    expect(meds[3].name, 'albuterol');
    expect(meds[3].asNeeded, isTrue);
    expect(meds[3].times, isEmpty);

    expect(meds[4].heading, 'vitamin b complex 100 mcg (2,000 unit)-50 mg cap');
    expect(meds[4].hasSig, isFalse);
    expect(meds[4].dose, '100 mcg (2,000 unit)-50 mg cap');
  });

  test('returns empty for text that is not a medications list', () {
    expect(parseMyChartMedications(const ['just', 'some', 'words']),
        isEmpty);
  });

  test('parses a ToUnicode CMap with bfchar and bfrange sections', () {
    final cmap = parseToUnicodeCMap('''
/CIDInit /ProcSet findresource begin
12 dict begin
begincmap
1 begincodespacerange
<0000> <FFFF>
endcodespacerange
3 beginbfchar
<0001> <0041>
<0002> <0042>
<0020> <0020>
endbfchar
1 beginbfrange
<0030> <0032> <0030>
endbfrange
endcmap
CMapName currentdict /CMap defineresource pop
end
end
''');
    expect(cmap[0x0001], 'A');
    expect(cmap[0x0002], 'B');
    expect(cmap[0x0020], ' ');
    expect(cmap[0x0030], '0');
    expect(cmap[0x0031], '1');
    expect(cmap[0x0032], '2');
  });
}
