import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/packs/condition_pack.dart';

void main() {
  group('condition packs', () {
    test('packs ship with distinct ids, celiac, POTS, MCAS first', () {
      final ids = allPacks.map((p) => p.id).toList();
      expect(ids.toSet().length, ids.length, reason: 'ids are distinct');
      expect(ids.take(3), ['celiac', 'pots', 'mcas']);
      for (final pack in allPacks) {
        expect(pack.symptomOptions, isNotEmpty);
        expect(pack.factorOptions, isNotEmpty);
      }
    });

    test('packById resolves each pack and falls back to celiac', () {
      expect(packById('pots').name, 'POTS');
      expect(packById('mcas').name, 'MCAS');
      expect(packById('celiac').id, 'celiac');
      expect(packById('nonsense').id, 'celiac');
    });

    test('POTS pack covers positional symptoms and factors', () {
      expect(potsPack.symptomOptions, contains('Dizziness'));
      expect(potsPack.symptomOptions, contains('Rapid heartbeat'));
      expect(potsPack.factorOptions, contains('Stood up quickly'));
    });

    test('MCAS pack has a grouped histamine trigger watchlist', () {
      final categoryNames =
          mcasPack.triggerCategories.map((c) => c.name).toList();
      expect(categoryNames, containsAll(['Foods', 'Environmental']));
      expect(mcasPack.allTriggers, contains('Aged cheese'));
      expect(mcasPack.allTriggers, contains('Pollen'));
      expect(mcasPack.allTriggers.length, greaterThan(20));
      expect(celiacPack.triggerCategories, isEmpty);
      expect(potsPack.triggerCategories, isEmpty);
    });
  });

  group('vitals and watchlist storage', () {
    late AppDatabase db;
    late LogRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = LogRepository(db);
    });

    tearDown(() async => db.close());

    test('vitals round-trip with position and partial values', () async {
      final saved = await repo.logVitals(
        position: 'Standing',
        heartRate: 104,
        systolic: 118,
        diastolic: 76,
        at: DateTime(2026, 11, 1, 9, 30),
      );
      expect(saved.summary, 'Standing: 104 bpm, 118/76');

      await repo.logVitals(
        position: 'Lying',
        heartRate: 68,
        at: DateTime(2026, 11, 1, 9, 25),
      );

      final all = await repo.vitals();
      expect(all, hasLength(2));
      expect(all.first.position, 'Standing'); // newest first
      expect(all.first.heartRate, 104);
      expect(all.first.systolic, 118);
      expect(all.first.diastolic, 76);
      expect(all.last.systolic, isNull);
      expect(all.last.summary, 'Lying: 68 bpm');

      await repo.deleteVitals(saved.id);
      expect(await repo.vitals(), hasLength(1));
    });

    test('watched triggers toggle on and off', () async {
      expect(await repo.watchedTriggers(), isEmpty);

      await repo.setTriggerWatched(
        name: 'Aged cheese',
        category: 'Foods',
        watched: true,
      );
      await repo.setTriggerWatched(
        name: 'Pollen',
        category: 'Environmental',
        watched: true,
      );
      var watched = await repo.watchedTriggers();
      expect(watched.map((w) => w.name), ['Aged cheese', 'Pollen']);
      expect(watched.first.category, 'Foods');

      await repo.setTriggerWatched(
        name: 'Aged cheese',
        category: 'Foods',
        watched: false,
      );
      watched = await repo.watchedTriggers();
      expect(watched.map((w) => w.name), ['Pollen']);
    });
  });
}
