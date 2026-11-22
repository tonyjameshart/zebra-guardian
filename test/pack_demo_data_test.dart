import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/models/product.dart';
import 'package:zebra_guardian/core/patterns/digest.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';
import 'package:zebra_guardian/features/demo/pack_demo_data.dart';
import 'package:zebra_guardian/features/scan/verdict_engine.dart';
import 'package:zebra_guardian/features/widget/zebra_home_widget_suite.dart';

void main() {
  // The sandbox test deliberately runs two AppDatabase instances
  // side by side (real + demo), which is also the production layout.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final today = DateTime(2026, 11, 9);

  group('modeled demo dataset', () {
    test('covers a 90-day span ending today, across the log types', () {
      final data = PackDemoData.buildModeledData(today: today);
      final stamps = <DateTime>[
        for (final key in ['symptoms', 'meals', 'medications', 'vitals'])
          for (final row in (data[key] as List).cast<Map<String, dynamic>>())
            DateTime.parse(row['timestamp'] as String),
      ];
      expect(stamps, isNotEmpty);
      stamps.sort();
      final span = stamps.last.difference(stamps.first);
      expect(span.inDays, greaterThanOrEqualTo(88));
      expect(span.inDays, lessThanOrEqualTo(90));
      // The newest entries land on "today", so Today and the
      // weekly digest read as live.
      expect(
        DateTime(stamps.last.year, stamps.last.month, stamps.last.day),
        DateTime(today.year, today.month, today.day),
      );
      // Density: three meals a day, two supplement logs a day,
      // a real symptom history, vitals every third day.
      expect((data['meals'] as List).length, greaterThanOrEqualTo(270));
      expect((data['medications'] as List).length, 180);
      expect((data['symptoms'] as List).length, greaterThan(40));
      expect((data['vitals'] as List).length, 30);
      // The modeled profile is the celiac pack, gluten watched.
      final profile = (data['profile'] as Map).cast<String, dynamic>();
      expect(profile['packId'], 'celiac');
      expect(profile['allergenKeys'], contains('gluten'));
    });

    test('the recent cluster gives the digest a real labeled pattern',
        () {
      // Tony, 2026-11-10: the demo shows clarity. The cluster that
      // used to sit at days 63-64 (outside every recent window)
      // moved to days 84-86 with exposure dinners on days 84 and
      // 85, and the evening symptoms land inside the detector's
      // meal window. Nothing here is hard-coded downstream: the
      // detector and digest compute these from the data, and this
      // test pins what they honestly produce for the fixed seed.
      final data = PackDemoData.buildModeledData(today: today);
      final symptoms = [
        for (final r in (data['symptoms'] as List).cast<Map<String, dynamic>>())
          SymptomEntry(
            id: r['id'] as String,
            timestamp: DateTime.parse(r['timestamp'] as String),
            symptom: r['symptom'] as String,
            severity: r['severity'] as int,
          ),
      ];
      final meals = [
        for (final r in (data['meals'] as List).cast<Map<String, dynamic>>())
          MealEntry(
            id: r['id'] as String,
            timestamp: DateTime.parse(r['timestamp'] as String),
            mealType: r['mealType'] as String,
            foods: (r['foods'] as List).cast<String>(),
            glutenFree: r['glutenFree'] as bool,
            ateOut: r['ateOut'] as bool,
          ),
      ];
      final findings =
          PatternDetector().detect(symptoms: symptoms, meals: meals);
      expect(findings, hasLength(2));
      final byFactor = {for (final f in findings) f.factor: f};
      // Both exposure factors clear the strongest confidence band:
      // the UI labels them "Solid pattern".
      expect(byFactor['Restaurant meals']!.hits, 6);
      expect(
        byFactor['Restaurant meals']!.confidence,
        FindingConfidence.strong,
      );
      expect(byFactor['Non-gluten-free meals']!.hits, 5);
      expect(
        byFactor['Non-gluten-free meals']!.confidence,
        FindingConfidence.strong,
      );
      final digest = buildWeeklyDigest(
        symptoms: symptoms,
        meals: meals,
        findings: findings,
        now: DateTime(today.year, today.month, today.day, 23, 59),
      );
      expect(digest.flareCount, greaterThanOrEqualTo(6));
      expect(digest.topFinding, isNotNull);
      expect(digest.topFinding!.factor, 'Restaurant meals');
    });

    test('generation is deterministic for the same seed and day', () {
      final a = PackDemoData.buildModeledData(today: today);
      final b = PackDemoData.buildModeledData(today: today);
      expect(jsonEncode(a), jsonEncode(b));
    });
  });

  test('a demo session writes only to the demo store; the real store '
      'is byte-for-byte unaffected', () async {
    final realDb = AppDatabase(NativeDatabase.memory());
    final demoDb = AppDatabase(NativeDatabase.memory());
    final realRepo = LogRepository(realDb);
    final demoRepo = LogRepository(demoDb);

    // One real entry in the real store before any demo activity.
    await realRepo.logSymptom(
      symptom: 'Headache',
      severity: 2,
      at: DateTime(2026, 11, 1, 9, 30),
    );
    final before = jsonEncode(await realRepo.dumpAllData());

    // First demo enable seeds the sandbox; a second does not.
    expect(await PackDemoData.seedIfNeeded(demoRepo, today: today), isTrue);
    expect(await PackDemoData.seedIfNeeded(demoRepo, today: today), isFalse);

    // A demo-session write: a new log entry made while demo mode
    // is on goes to the demo store.
    await demoRepo.logSymptom(
      symptom: 'Bloating',
      severity: 4,
      at: DateTime(2026, 11, 9, 10, 15),
    );
    expect((await demoRepo.symptoms()).length, greaterThan(40));

    // The real store's contents are byte-for-byte what they were.
    expect(jsonEncode(await realRepo.dumpAllData()), before);
    // Not even the seed marker leaked into the real store.
    expect(await realRepo.getSetting(PackDemoData.markerKey), isNull);

    // Exiting demo mode restores the real data view exactly: the
    // real store still holds just the one real entry.
    final realSymptoms = await realRepo.symptoms();
    expect(realSymptoms, hasLength(1));
    expect(realSymptoms.single.symptom, 'Headache');

    await realDb.close();
    await demoDb.close();
  });

  test('reset restores the pristine modeled dataset and clears session writes',
      () async {
    final demoDb = AppDatabase(NativeDatabase.memory());
    final demoRepo = LogRepository(demoDb);
    final freshDb = AppDatabase(NativeDatabase.memory());
    final freshRepo = LogRepository(freshDb);
    await PackDemoData.seedIfNeeded(demoRepo, today: today);
    await PackDemoData.seedIfNeeded(freshRepo, today: today);
    final pristineSymptoms = (await freshRepo.symptoms()).length;
    final pristineMeals = (await freshRepo.meals()).length;
    final pristineMeds = (await freshRepo.medications()).length;
    final pristineVitals = (await freshRepo.vitals()).length;

    // Demo-session writes land in the demo store only.
    await demoRepo.logSymptom(
      symptom: 'Demo session note',
      severity: 3,
      at: DateTime(2026, 11, 9, 12),
    );
    expect((await demoRepo.symptoms()).length, pristineSymptoms + 1);

    await PackDemoData.resetToSeed(demoRepo, today: today);
    expect((await demoRepo.symptoms()).length, pristineSymptoms);
    expect((await demoRepo.meals()).length, pristineMeals);
    expect((await demoRepo.medications()).length, pristineMeds);
    expect((await demoRepo.vitals()).length, pristineVitals);
    expect(
      (await demoRepo.symptoms()).any((e) => e.symptom == 'Demo session note'),
      isFalse,
    );
    // The seed marker survives a reset, so re-entering demo mode
    // does not reseed over the fresh copy.
    expect(await demoRepo.getSetting(PackDemoData.markerKey), 'true');
    expect(await PackDemoData.seedIfNeeded(demoRepo, today: today), isFalse);
    await demoDb.close();
    await freshDb.close();
  });

  test('scan verdicts in demo run the real rules engine on the demo profile',
      () async {
    final demoDb = AppDatabase(NativeDatabase.memory());
    final demoRepo = LogRepository(demoDb);
    await PackDemoData.seedIfNeeded(demoRepo, today: today);
    final profile = await demoRepo.profile();
    expect(profile.packId, 'celiac');
    const engine = VerdictEngine();
    LabelData label(String ingredients) => LabelData(
          ingredientsText: ingredients,
          allergenKeys: const {},
          traceKeys: const {},
          hasAllergenData: true,
        );
    final wheat = engine.evaluate(label('Wheat flour, water, yeast'), profile);
    expect(wheat.level, VerdictLevel.contains);
    final clean = engine.evaluate(label('Rice flour, sugar, salt'), profile);
    expect(clean.level, isNot(VerdictLevel.contains));
    await demoDb.close();
  });

  test('widget snapshots follow the store they are computed from', () async {
    final realDb = AppDatabase(NativeDatabase.memory());
    final demoDb = AppDatabase(NativeDatabase.memory());
    final realRepo = LogRepository(realDb);
    final demoRepo = LogRepository(demoDb);
    await PackDemoData.seedIfNeeded(demoRepo, today: DateTime.now());

    // Demo on: the snapshot shows the demo dataset the user is
    // looking at (10 modeled pantry items, meals logged today).
    final demoSnap = await ZebraWidgetSuite.compute(demoRepo);
    expect(demoSnap.pantryCount, 10);
    expect(demoSnap.mealsToday, greaterThan(0));

    // The real store is untouched and computes its own numbers.
    final realSnap = await ZebraWidgetSuite.compute(realRepo);
    expect(realSnap.pantryCount, 0);
    expect(realSnap.mealsToday, 0);

    // The words follow the settings store when one is supplied:
    // same demo numbers, Spanish labels.
    await realRepo.setSetting('app_language', 'es');
    final esSnap = await ZebraWidgetSuite.compute(
      demoRepo,
      settingsRepository: realRepo,
    );
    expect(esSnap.pantryCount, 10);
    expect(esSnap.streakLabel, contains('Sin'));
    await realDb.close();
    await demoDb.close();
  });
}
