import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';
import 'package:zebra_guardian/features/demo/demo_config.dart';
import 'package:zebra_guardian/features/demo/demo_date_shift.dart';
import 'package:zebra_guardian/features/demo/demo_seeder.dart';

/// Demo seed QA (demo-build-spec.md section 8.2 and 8.3).
///
/// The public expectations are the dataset's own ground truth: the
/// seed-42 Demo Patient set was generated with known correlations,
/// and the sample Doctor Report beside the dataset records the
/// three candidate patterns it must produce. Severity uses the
/// identity map (spec 4.3), so the histogram must match exactly.
void main() {
  late AppDatabase db;
  late LogRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LogRepository(db);
  });

  tearDown(() async => db.close());

  Map<String, dynamic> loadPublicSeed() {
    final file = File('assets/demo/seed_public.json');
    return (jsonDecode(file.readAsStringSync()) as Map)
        .cast<String, dynamic>();
  }

  test('production config has no demo seeding', () async {
    // Tests run without --dart-define=DEMO_SEED, i.e. as production.
    expect(DemoConfig.seedMode, isEmpty);
    expect(DemoConfig.isDemo, isFalse);
    expect(DemoConfig.bannerText, isNull);
    expect(await DemoSeeder.seedIfNeeded(repo), isFalse);
    expect(await repo.meals(), isEmpty);
  });

  group('public seed (seed-42 Demo Patient)', () {
    test('loads exactly 314 meals, 78 symptoms, 90 medication doses',
        () async {
      await repo.restoreAllData(loadPublicSeed());
      expect((await repo.meals()).length, 314);
      expect((await repo.symptoms()).length, 78);
      expect((await repo.medications()).length, 90);
      expect((await repo.recipes()).length, 53);
      expect((await repo.pantryItems()).length, 14);
      final profile = await repo.profile();
      expect(profile.packId, 'celiac');
      expect(profile.allergenKeys, containsAll(<String>['gluten', 'wheat']));
    });

    test('severity histogram after import matches the source exactly',
        () async {
      final seed = loadPublicSeed();
      final sourceHistogram = <int, int>{};
      for (final raw in (seed['symptoms'] as List)) {
        final severity = (raw as Map)['severity'] as int;
        sourceHistogram[severity] = (sourceHistogram[severity] ?? 0) + 1;
      }
      await repo.restoreAllData(seed);
      final importedHistogram = <int, int>{};
      for (final entry in await repo.symptoms()) {
        importedHistogram[entry.severity] =
            (importedHistogram[entry.severity] ?? 0) + 1;
      }
      expect(importedHistogram, sourceHistogram);
      // The dataset's own histogram, pinned so a seed edit cannot
      // quietly change the demo's ground truth.
      expect(importedHistogram, {1: 5, 2: 6, 3: 21, 4: 23, 5: 23});
    });

    test('detector reproduces the sample Doctor Report patterns',
        () async {
      await repo.restoreAllData(loadPublicSeed());
      final symptoms = await repo.symptoms();
      final meals = await repo.meals();
      final findings = PatternDetector().detect(
        symptoms: symptoms,
        meals: meals,
      );
      // Patterns 1 and 2 from the sample report: suspected gluten
      // exposure and restaurant meals, each 7 of the last 10.
      final byFactor = {for (final f in findings) f.factor: f};
      expect(byFactor.keys, containsAll(<String>[
        'Non-gluten-free meals',
        'Restaurant meals',
      ]));
      expect(byFactor['Non-gluten-free meals']!.hits, 7);
      expect(byFactor['Non-gluten-free meals']!.episodes, 10);
      expect(byFactor['Restaurant meals']!.hits, 7);
      expect(byFactor['Restaurant meals']!.episodes, 10);

      // Pattern 3, symptom context: most logged symptom is Fatigue
      // (16), and the longest symptom-free stretch is 4 days. All
      // seed dates fall in EDT (UTC-4), so day keys use that offset.
      final counts = <String, int>{};
      final symptomDays = <DateTime>{};
      for (final entry in symptoms) {
        counts[entry.symptom] = (counts[entry.symptom] ?? 0) + 1;
        final local = entry.timestamp.toUtc().subtract(
              const Duration(hours: 4),
            );
        symptomDays.add(DateTime.utc(local.year, local.month, local.day));
      }
      final mostFrequent = counts.entries.reduce(
        (a, b) => a.value >= b.value ? a : b,
      );
      expect(mostFrequent.key, 'Fatigue');
      expect(mostFrequent.value, 16);

      final sortedDays = symptomDays.toList()..sort();
      var longestGap = 0;
      for (var i = 1; i < sortedDays.length; i++) {
        final gap = sortedDays[i].difference(sortedDays[i - 1]).inDays - 1;
        if (gap > longestGap) longestGap = gap;
      }
      expect(longestGap, 4);
    });
  });

  group('private seed mechanics (invented fixture only)', () {
    Map<String, dynamic> fixture() => {
          'symptoms': [
            {
              'id': 'fx-s1',
              'timestamp': '2026-10-25T19:30:00.000Z',
              'symptom': 'Bloating',
              'severity': 3,
              'notes': '',
            },
          ],
          'meals': [
            {
              'id': 'fx-m1',
              'timestamp': '2026-10-25T17:00:00.000Z',
              'mealType': 'dinner',
              'foods': ['fixture curry', 'rice'],
              'glutenFree': true,
              'ateOut': false,
              'notes': '',
            },
            {
              'id': 'fx-m2',
              'timestamp': '2026-10-26T17:30:00.000Z',
              'mealType': 'dinner',
              'foods': ['fixture bean soup'],
              'glutenFree': true,
              'ateOut': false,
              'notes': '',
            },
          ],
          'medications': [
            {
              'id': 'fx-d1',
              'timestamp': '2026-10-26T12:05:00.000Z',
              'name': 'Fixture Daily Tablet',
              'dose': '1 tablet',
              'notes': '',
              'status': 'taken',
            },
          ],
          'vitals': <dynamic>[],
          'profile': {
            'packId': 'celiac',
            'allergenKeys': ['gluten', 'wheat'],
            'customAllergens': <String>[],
          },
          'pantryItems': [
            {
              'id': 'fx-p1',
              'name': 'Fixture rice',
              'quantity': 2,
              'barcode': null,
              'expiryDate': null,
              'addedAt': '2026-10-20T10:00:00.000Z',
            },
          ],
          'recipes': [
            {
              'id': 'fx-r1',
              'title': 'Fixture Curry',
              'source': 'Fixture',
              'ingredients': ['fixture beans'],
              'steps': ['Simmer.'],
              'notes': '',
              'createdAt': '2026-10-20T15:00:00.000Z',
            },
          ],
        };

    test('date shift lands the last day on the install day', () {
      final installDay = DateTime(2026, 11, 4);
      final shifted = shiftSeedDataToEndOn(fixture(), installDay);
      final meals = (shifted['meals'] as List).cast<Map<String, dynamic>>();
      final lastMeal = DateTime.parse(meals.last['timestamp'] as String);
      expect(
        DateTime.utc(lastMeal.year, lastMeal.month, lastMeal.day),
        DateTime.utc(2026, 11, 4),
      );
      // Intervals preserved: the two fixture dinners are 24.5h apart.
      final firstMeal = DateTime.parse(meals.first['timestamp'] as String);
      expect(
        lastMeal.difference(firstMeal),
        const Duration(hours: 24, minutes: 30),
      );
      // The caller's map is not mutated.
      final original = fixture();
      expect(
        (original['meals'] as List).first['timestamp'],
        '2026-10-25T17:00:00.000Z',
      );
    });

    test('shifted fixture restores with matching counts', () async {
      final shifted = shiftSeedDataToEndOn(fixture(), DateTime(2026, 11, 4));
      await repo.restoreAllData(shifted);
      expect((await repo.meals()).length, 2);
      expect((await repo.symptoms()).length, 1);
      expect((await repo.medications()).length, 1);
      expect((await repo.recipes()).length, 1);
      expect((await repo.pantryItems()).length, 1);
      final meds = await repo.medications();
      expect(meds.single.name, 'Fixture Daily Tablet');
    });
  });

  test('celiac resources asset holds the 28 Book 1 entries', () {
    final file = File('assets/demo/celiac_resources.json');
    final rows = (jsonDecode(file.readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    expect(rows.length, 28);
    // URLs exist only where the manuscript prints one (8 entries).
    expect(rows.where((r) => r['url'] != null).length, 8);
    expect(
      rows.map((r) => r['name']),
      containsAll(<String>['Beyond Celiac', 'Celiac Disease Foundation']),
    );
  });
}
