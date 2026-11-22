import 'dart:math';

import '../../core/database/log_repository.dart';
import '../packs/condition_pack.dart';

/// The modeled 90-day dataset behind pack demo mode (2026-11-09).
///
/// When demo mode is on, the app runs on a sandboxed demo store
/// (see AppDatabase.openEncryptedDemo). This is what fills it: a
/// 90-day history ending today, generated on device at first demo
/// enable with a fixed seed, so every install sees the same
/// modeled history and Today, the logs, Insights, and the weekly
/// digest all read as lived-in.
///
/// Modeled, never copied (Tony's standing rule, 2026-11-04): the
/// profile is the celiac pack with gluten and wheat watched, the
/// vocabulary is the celiac pack's own symptom list, and the meals,
/// supplements, and readings are generic modeled values in the
/// same style as the public demo dataset. No real record, real
/// medication, or real identifier is in here; making the dataset
/// more literally Tony's would take a modeled export he supplies
/// on purpose, run through this same generator shape.
///
/// This is separate from the demo FLAVORS (demo_config.dart): the
/// flavors seed a whole demo build from a bundled asset. Pack demo
/// mode is a runtime feature of the normal app and generates its
/// data in code, so no seed asset ships for it.
abstract final class PackDemoData {
  /// The private demo's modeled seed (2026-11-04 decision), reused
  /// so the modeled history is the same one each time.
  static const int seed = 771203;

  static const String markerKey = 'pack_demo_data_seeded_v1';

  /// Seeds [demoRepository]'s store with the modeled dataset when
  /// it has not been seeded yet. Returns true when seeding ran.
  /// Only ever called on the demo store, never the real one.
  static Future<bool> seedIfNeeded(
    LogRepository demoRepository, {
    DateTime? today,
  }) async {
    if (await demoRepository.getSetting(markerKey) == 'true') {
      return false;
    }
    await demoRepository.restoreAllData(
      buildModeledData(today: today ?? DateTime.now()),
    );
    await demoRepository.setSetting('onboarding_complete', 'true');
    await demoRepository.setSetting(markerKey, 'true');
    return true;
  }

  /// Replaces the demo store's contents with a fresh copy of
  /// the modeled dataset (the Reset demo data action in
  /// Settings): anything logged or changed during demo sessions
  /// is cleared and the pristine 90 days are restored. Restore
  /// never touches settings, so the onboarding stamp and the
  /// seed marker are re-asserted here for safety. Only ever
  /// called on the demo store, never the real one.
  static Future<void> resetToSeed(
    LogRepository demoRepository, {
    DateTime? today,
  }) async {
    await demoRepository.restoreAllData(
      buildModeledData(today: today ?? DateTime.now()),
    );
    await demoRepository.setSetting('onboarding_complete', 'true');
    await demoRepository.setSetting(markerKey, 'true');
  }

  /// The modeled dataset in restoreAllData format: 90 days of
  /// symptoms, meals, medications, and vitals ending on [today],
  /// plus the modeled profile, pantry, medication schedules, and
  /// recipes that make the pack screens read as real. Pure and
  /// deterministic for a given [today] and [seed].
  static Map<String, dynamic> buildModeledData({
    required DateTime today,
    int seed = PackDemoData.seed,
  }) {
    final rng = Random(seed);
    final day0 = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: 89));

    DateTime at(int dayIndex, int hour, int minute) =>
        DateTime(day0.year, day0.month, day0.day + dayIndex, hour, minute);

    String iso(DateTime t) => t.toUtc().toIso8601String();

    final symptoms = <Map<String, dynamic>>[];
    final meals = <Map<String, dynamic>>[];
    final medications = <Map<String, dynamic>>[];
    final vitals = <Map<String, dynamic>>[];
    var symN = 0, mealN = 0, medN = 0, vitN = 0;

    // Modeled pattern: two short symptom clusters, each built
    // around a meal out that was not gluten free, so Insights and
    // the digest have something real-shaped to find. The first
    // (days 25-27, exposure dinner on day 25) is mid-history
    // rhythm. The second sits in the last two weeks (days 84-86,
    // exposure dinners on days 84 and 85: a weekend away), timed
    // the way celiac reactions actually land and the way the
    // detector reads: the evening symptoms follow each exposure
    // dinner inside its meal window, then day 86 eases off. That
    // puts a genuine, labeled pattern in the weekly digest's
    // window instead of an empty one (Tony, 2026-11-10: the demo
    // shows clarity). Everywhere else the log is ordinary life.
    const flareDays = {25, 26, 27, 84, 85, 86};
    const exposureDays = {25, 84, 85};
    const giHeavy = [
      'Bloating',
      'Abdominal pain',
      'Diarrhea',
      'Fatigue',
      'Brain fog',
      'Nausea',
    ];

    const breakfasts = [
      ['corn grits', 'banana'],
      ['gluten-free oats', 'berries'],
      ['eggs', 'rice toast'],
      ['yogurt', 'gluten-free granola'],
    ];
    const lunches = [
      ['rice bowl', 'grilled chicken'],
      ['corn tortillas', 'beans', 'rice'],
      ['salad', 'quinoa'],
      ['rice noodles', 'vegetables'],
    ];
    const dinners = [
      ['rice', 'baked chicken', 'green beans'],
      ['potatoes', 'pork', 'carrots'],
      ['rice pasta', 'tomato sauce'],
      ['stir fry vegetables', 'rice'],
    ];
    const snacks = [
      ['rice crackers'],
      ['apple'],
      ['peanut butter', 'celery'],
      ['popcorn'],
    ];

    List<String> pick(List<List<String>> menu) =>
        menu[rng.nextInt(menu.length)];

    void addMeal(
      int day,
      String type,
      List<String> foods,
      int hour, {
      bool glutenFree = true,
      bool ateOut = false,
    }) {
      mealN++;
      meals.add({
        'id': 'demo-meal-${mealN.toString().padLeft(3, '0')}',
        'timestamp': iso(at(day, hour, 5 + rng.nextInt(50))),
        'mealType': type,
        'foods': foods,
        'glutenFree': glutenFree,
        'ateOut': ateOut,
        'notes': '',
        'photoId': null,
      });
    }

    void addSymptom(int day, String name, int severity, int hour) {
      symN++;
      symptoms.add({
        'id': 'demo-sym-${symN.toString().padLeft(3, '0')}',
        'timestamp': iso(at(day, hour, 10 + rng.nextInt(45))),
        'symptom': name,
        'severity': severity,
        'notes': '',
        'photoId': null,
      });
    }

    // A random ordinary-life symptom for the non-flare days.
    String randomSymptom() => celiacPack.symptomOptions[rng.nextInt(
      celiacPack.symptomOptions.length,
    )];

    for (var day = 0; day < 90; day++) {
      final flare = flareDays.contains(day);
      addMeal(day, 'breakfast', pick(breakfasts), 7);
      addMeal(day, 'lunch', pick(lunches), 12, ateOut: rng.nextInt(8) == 0);
      if (exposureDays.contains(day)) {
        // The modeled exposure: dinner out, not gluten free.
        addMeal(
          day,
          'dinner',
          pick(dinners),
          18,
          glutenFree: false,
          ateOut: true,
        );
      } else {
        addMeal(day, 'dinner', pick(dinners), 18, ateOut: rng.nextInt(8) == 0);
      }
      if (rng.nextInt(10) < 4) {
        addMeal(day, 'snack', pick(snacks), 15);
      }

      // Modeled supplements, the public demo's style: a daily
      // multivitamin and vitamin D on an 08:05 schedule.
      for (final med in const [
        ('Multivitamin', '1 tablet'),
        ('Vitamin D3', '1000 IU'),
      ]) {
        medN++;
        medications.add({
          'id': 'demo-med-${medN.toString().padLeft(3, '0')}',
          'timestamp': iso(at(day, 8, 5)),
          'name': med.$1,
          'dose': med.$2,
          'notes': '',
          'status': rng.nextInt(12) == 0 ? 'skipped' : 'taken',
          'photoId': null,
        });
      }

      if (flare) {
        final count = 2 + rng.nextInt(2);
        for (var i = 0; i < count; i++) {
          // Symptom hours follow the cluster's shape: the recent
          // cluster breaks in the evening, after each exposure
          // dinner (19:00, 21:00, 23:00), and eases through day 86;
          // the day-25 cluster keeps the daytime shape.
          final hour = day == 84 || day == 85
              ? const [19, 21, 23][i]
              : day == 86
                  ? const [10, 14, 17][i]
                  : 9 + i * 3;
          addSymptom(
            day,
            giHeavy[rng.nextInt(giHeavy.length)],
            3 + rng.nextInt(3),
            hour,
          );
        }
      } else {
        final roll = rng.nextInt(100);
        if (roll < 50) {
          addSymptom(
            day,
            randomSymptom(),
            1 + rng.nextInt(3),
            10 + rng.nextInt(9),
          );
        } else if (roll < 62) {
          addSymptom(
            day,
            randomSymptom(),
            1 + rng.nextInt(3),
            9,
          );
          addSymptom(
            day,
            randomSymptom(),
            1 + rng.nextInt(2),
            16,
          );
        }
      }

      if (day % 3 == 0) {
        vitN++;
        vitals.add({
          'id': 'demo-vit-${vitN.toString().padLeft(3, '0')}',
          'timestamp': iso(at(day, 9, 10)),
          'position': 'Sitting',
          'heartRate': 62 + rng.nextInt(16),
          'systolic': 104 + rng.nextInt(20),
          'diastolic': 64 + rng.nextInt(16),
          'notes': '',
          'photoId': null,
        });
      }
    }

    const pantryNames = [
      'Gluten-free flour blend',
      'Rice pasta',
      'Corn tortillas',
      'Gluten-free oats',
      'Rice crackers',
      'Canned chickpeas',
      'Peanut butter',
      'Almond milk',
      'Gluten-free soy sauce',
      'Rice noodles',
    ];
    final pantryItems = <Map<String, dynamic>>[
      for (var i = 0; i < pantryNames.length; i++)
        {
          'id': 'demo-pantry-${(i + 1).toString().padLeft(2, '0')}',
          'name': pantryNames[i],
          'quantity': 1 + (i % 3),
          'barcode': null,
          'expiryDate': i % 3 == 0
              ? iso(at(89, 10, 0).add(Duration(days: 30 + i * 11)))
              : null,
          'addedAt': iso(at((i * 7) % 80, 10, 0)),
        },
    ];

    Map<String, dynamic> demoSchedule(
      String id,
      String name,
      String dose,
    ) => {
      'id': id,
      'name': name,
      'dose': dose,
      'times': ['08:05'],
      'glutenStatus': 'not_checked',
      'active': true,
      'createdAt': iso(at(0, 8, 0)),
      'photoId': null,
    };

    Map<String, dynamic> demoRecipe(
      String id,
      String title,
      List<String> ingredients,
      List<String> steps,
      int day,
    ) => {
      'id': id,
      'title': title,
      'source': 'Modeled demo recipe',
      'ingredients': ingredients,
      'steps': steps,
      'notes': '',
      'createdAt': iso(at(day, 12, 0)),
    };

    return {
      'symptoms': symptoms,
      'meals': meals,
      'medications': medications,
      'vitals': vitals,
      'profile': {
        'packId': 'celiac',
        'allergenKeys': ['gluten', 'wheat'],
        'customAllergens': <String>[],
      },
      'productCache': const <Map<String, dynamic>>[],
      'favorites': const <Map<String, dynamic>>[],
      'watchedTriggers': const <Map<String, dynamic>>[],
      'pantryItems': pantryItems,
      'medicationSchedules': [
        demoSchedule(
          'demo-schedule-multivitamin',
          'Multivitamin',
          '1 tablet',
        ),
        demoSchedule('demo-schedule-vitamin-d', 'Vitamin D3', '1000 IU'),
      ],
      'recipes': [
        demoRecipe(
          'demo-recipe-rice-bowl',
          'Rice bowl with vegetables',
          ['rice', 'mixed vegetables', 'gluten-free soy sauce'],
          ['Cook the rice.', 'Stir fry the vegetables.', 'Combine and serve.'],
          5,
        ),
        demoRecipe(
          'demo-recipe-chicken-rice',
          'Grilled chicken and rice',
          ['chicken breast', 'rice', 'green beans'],
          ['Grill the chicken.', 'Cook the rice and beans.', 'Slice, serve.'],
          40,
        ),
      ],
      'trustedProducts': const <Map<String, dynamic>>[],
      'careTeam': const <Map<String, dynamic>>[],
      'photos': const <Map<String, dynamic>>[],
    };
  }
}
