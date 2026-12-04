import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/patterns/digest.dart';
import 'package:zebra_guardian/core/patterns/insights_engine.dart';

/// Feeling-well logging (owner request, 2026-12-04): a day with no
/// pain and no ailments can be logged as the canonical 'Feeling
/// well' entry at severity 0. It is a check-in, not a symptom:
/// storage keeps it, ailment readers (clusters, treatment effects,
/// counts) must ignore it.
void main() {
  SymptomEntry entry(String symptom, int severity, DateTime at) =>
      SymptomEntry(
        id: '${at.microsecondsSinceEpoch}-$symptom-$severity',
        timestamp: at,
        symptom: symptom,
        severity: severity,
      );

  group('storage', () {
    late AppDatabase db;
    late LogRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = LogRepository(db);
    });

    tearDown(() => db.close());

    test('a feeling-well entry round-trips at severity 0', () async {
      await repo.logSymptom(symptom: kFeelingWellSymptom, severity: 0);
      await repo.logSymptom(symptom: 'Headache', severity: 3);
      final stored = await repo.symptoms();
      expect(stored.length, 2);
      final well = stored.singleWhere((e) => e.symptom == kFeelingWellSymptom);
      expect(well.severity, 0);
    });
  });

  group('SymptomClusterDetector', () {
    final detector = SymptomClusterDetector();
    final day1 = DateTime(2026, 11, 2, 9);

    test('three good days in a row are not a symptom cluster', () {
      final symptoms = [
        for (var i = 0; i < 3; i++)
          entry(kFeelingWellSymptom, 0, day1.add(Duration(days: i))),
      ];
      expect(detector.detect(symptoms), isEmpty);
    });

    test('a well-only day does not extend a symptom run', () {
      final symptoms = [
        entry('Fatigue', 3, day1),
        entry('Fatigue', 3, day1.add(const Duration(days: 1))),
        entry(kFeelingWellSymptom, 0, day1.add(const Duration(days: 2))),
        entry('Fatigue', 3, day1.add(const Duration(days: 3))),
      ];
      expect(detector.detect(symptoms), isEmpty);
    });

    test('well entries sharing a symptom day change nothing', () {
      final symptoms = [
        for (var i = 0; i < 3; i++) ...[
          entry('Fatigue', 3, day1.add(Duration(days: i))),
          entry(kFeelingWellSymptom, 0, day1.add(Duration(days: i, hours: 2))),
        ],
      ];
      final clusters = detector.detect(symptoms);
      expect(clusters.length, 1);
      expect(clusters.single.dayCount, 3);
      expect(clusters.single.averageSeverity, 3.0);
      expect(clusters.single.symptomTypes, {'Fatigue'});
    });
  });

  group('TreatmentEffectivenessAnalyzer', () {
    final analyzer = TreatmentEffectivenessAnalyzer();
    final start = DateTime(2026, 11, 15, 8);

    List<MedicationEntry> meds() => [
          for (var i = 0; i < 3; i++)
            MedicationEntry(
              id: 'med-$i',
              timestamp: start.add(Duration(hours: i)),
              name: 'MedX',
              dose: '5 mg',
            ),
        ];

    test('well-only days after a medication are not an improvement',
        () {
      final symptoms = [
        entry('Fatigue', 4, start.subtract(const Duration(days: 5))),
        entry('Fatigue', 4, start.subtract(const Duration(days: 2))),
        entry(kFeelingWellSymptom, 0, start.add(const Duration(days: 3))),
        entry(kFeelingWellSymptom, 0, start.add(const Duration(days: 6))),
      ];
      expect(
        analyzer.analyzeMedications(symptoms: symptoms, medications: meds()),
        isEmpty,
      );
    });

    test('well entries do not dilute the after-window average', () {
      final symptoms = [
        entry('Fatigue', 4, start.subtract(const Duration(days: 5))),
        entry('Fatigue', 4, start.subtract(const Duration(days: 2))),
        entry('Fatigue', 2, start.add(const Duration(days: 3))),
        entry(kFeelingWellSymptom, 0, start.add(const Duration(days: 4))),
      ];
      final results =
          analyzer.analyzeMedications(symptoms: symptoms, medications: meds());
      expect(results.length, 1);
      expect(results.single.severityBefore, 4.0);
      expect(results.single.severityAfter, 2.0);
    });
  });

  group('weekly digest counts', () {
    final now = DateTime(2026, 11, 20, 12);

    test('feeling-well logs are not counted as symptoms', () {
      final digest = buildWeeklyDigest(
        symptoms: [
          entry(kFeelingWellSymptom, 0, now),
          entry(kFeelingWellSymptom, 0, now.subtract(const Duration(days: 1))),
          entry('Fatigue', 2, now),
        ],
        meals: const [],
        findings: const [],
        now: now,
      );
      expect(digest.symptomCount, 1);
      expect(digest.flareCount, 0);
    });
  });
}
