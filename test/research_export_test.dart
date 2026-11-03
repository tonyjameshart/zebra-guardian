import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/evidence/research_export_service.dart';

void main() {
  const service = ResearchExportService();

  final symptom = SymptomEntry(
    id: 's1',
    timestamp: DateTime.utc(2026, 9, 10, 14),
    symptom: 'Bloating, severe',
    severity: 5,
    notes: 'private note text',
  );
  final meal = MealEntry(
    id: 'm1',
    timestamp: DateTime.utc(2026, 9, 10, 12),
    mealType: 'Dinner',
    foods: const ['pasta', 'tomato'],
    glutenFree: false,
    ateOut: true,
  );
  final taken = MedicationEntry(
    id: 'med1',
    timestamp: DateTime.utc(2026, 9, 10, 8),
    name: 'Vitamin D3',
    dose: '1000 IU',
  );
  final skipped = MedicationEntry(
    id: 'med2',
    timestamp: DateTime.utc(2026, 9, 10, 20),
    name: 'Midodrine',
    dose: '5 mg',
    status: 'skipped',
  );
  final vitals = VitalsEntry(
    id: 'v1',
    timestamp: DateTime.utc(2026, 9, 10, 9),
    position: 'Standing',
    heartRate: 104,
    systolic: 118,
    diastolic: 76,
  );

  group('ResearchExportService.buildResearchCsv', () {
    test('emits the stable header and one row per record', () {
      final csv = service.buildResearchCsv(
        symptoms: [symptom],
        meals: [meal],
        medications: [taken, skipped],
        vitals: [vitals],
      );
      final lines = csv.split('\n');
      expect(lines.first, ResearchExportService.csvColumns.join(','));
      // Header + 1 symptom + 1 meal + 2 meds + HR row + BP row = 7.
      expect(lines, hasLength(7));
      expect(lines[1], contains('symptom'));
      expect(lines[1], contains('2026-09-10T14:00:00.000Z'));
      expect(lines[3], contains('taken'));
      expect(lines[4], contains('skipped'));
      expect(lines[5], contains('8867-4'));
      expect(lines[5], contains('Standing'));
      expect(lines[6], contains('118/76'));
    });

    test('never includes free-text notes, only the flag', () {
      final csv = service.buildResearchCsv(
        symptoms: [symptom],
        meals: const [],
        medications: const [],
      );
      expect(csv, isNot(contains('private note text')));
      expect(csv, contains('true'));
    });

    test('quotes values containing commas', () {
      final csv = service.buildResearchCsv(
        symptoms: [symptom],
        meals: const [],
        medications: const [],
      );
      expect(csv, contains('"Bloating, severe"'));
    });
  });

  group('ResearchExportService.buildDataDictionaryCsv', () {
    test('defines every CSV column and names the code systems', () {
      final dict = service.buildDataDictionaryCsv();
      for (final column in ResearchExportService.csvColumns) {
        expect(dict, contains(column), reason: column);
      }
      expect(dict, contains('LOINC'));
      expect(dict, contains('UCUM'));
      expect(dict, contains('8867-4'));
    });
  });

  group('ResearchExportService.buildDataQualityReport', () {
    test('measures coverage, adherence and completeness', () {
      final report = service.buildDataQualityReport(
        symptoms: [symptom],
        meals: [meal],
        medications: [taken, skipped],
        vitals: [vitals],
        findingsCount: 2,
        fhirResourceCounts: const {'Observation': 5, 'Patient': 1},
        generatedAt: DateTime.utc(2026, 10, 1, 12),
      );
      expect(report, contains('# Zebra Guardian: Data Quality Report'));
      expect(report, contains('Records: 5 total'));
      expect(report, contains('Significant episodes (severity 3+): 1 of 1'));
      expect(report, contains('Taken: 1, skipped: 1'));
      expect(report, contains('with full blood pressure: 1'));
      expect(report, contains('Observation: 5'));
      expect(report, contains('Candidate pattern findings: 2'));
    });

    test('handles the empty log without dividing by zero', () {
      final report = service.buildDataQualityReport(
        symptoms: const [],
        meals: const [],
        medications: const [],
        generatedAt: DateTime.utc(2026, 10, 1, 12),
      );
      expect(report, contains('nothing to measure'));
    });
  });
}
