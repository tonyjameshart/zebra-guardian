import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/packs/condition_pack.dart';

void main() {
  group('packsWithWatchlist (T4, scope §4.3)', () {
    test('one section per active pack with a watchlist, display order', () {
      final packs = packsWithWatchlist({'celiac', 'mcas', 'mastocytosis'});
      expect(
        packs.map((p) => p.id).toList(),
        ['mcas', 'mastocytosis'],
      );
    });

    test('a pack without a watchlist shows nothing', () {
      expect(packsWithWatchlist({'celiac'}), isEmpty);
      expect(packsWithWatchlist({'pots'}), isEmpty);
    });

    test('an inactive pack with a watchlist is excluded', () {
      expect(
        packsWithWatchlist({'celiac', 'mcas'}),
        [packById('mcas')],
      );
      expect(packsWithWatchlist({'celiac'}), isEmpty);
    });

    test('unknown pack ids contribute nothing', () {
      expect(packsWithWatchlist({'nope'}), isEmpty);
    });
  });

  group('activeWatchlistTriggerNames (T4, scope §4.3/§4.5)', () {
    test('union across active packs, shared trigger once', () {
      final names = activeWatchlistTriggerNames({'mcas', 'mastocytosis'});
      expect(names, contains('alcohol'));
      expect(names.where((n) => n == 'alcohol'), hasLength(1));
      expect(names, contains('chocolate')); // MCAS only
      expect(names, contains('spicy foods')); // mastocytosis only
    });

    test('a pack with no watchlist contributes nothing', () {
      expect(activeWatchlistTriggerNames({'celiac'}), isEmpty);
      expect(activeWatchlistTriggerNames({'pots'}), isEmpty);
    });

    test('unknown pack ids contribute nothing', () {
      expect(activeWatchlistTriggerNames({'nope'}), isEmpty);
    });

    test('names are lowercased for case-insensitive matching', () {
      final names = activeWatchlistTriggerNames({'mcas'});
      expect(names, contains('aged cheese'));
      expect(names, isNot(contains('Aged cheese')));
    });
  });

  group('off-pack watched triggers stay stored, reappear on re-enable', () {
    test('hidden while the pack is off, visible again when it is on', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      // Watch an MCAS trigger, as the Profile watchlist section does.
      await repository.setTriggerWatched(
        name: 'Chocolate',
        category: 'Foods',
        watched: true,
      );

      // The row is stored regardless of which packs are active.
      final stored = await repository.watchedTriggers();
      expect(stored.map((w) => w.name), contains('Chocolate'));

      // The Log tab's visibility rule is the active trigger names:
      // hidden while only celiac is active, shown again with MCAS.
      bool visible(Set<String> activeIds) {
        final names = activeWatchlistTriggerNames(activeIds);
        return stored.any((w) => names.contains(w.name.toLowerCase()));
      }

      expect(visible({'celiac'}), isFalse);
      expect(visible({'celiac', 'mcas'}), isTrue);
      expect(visible({'celiac'}), isFalse); // off again: hidden, not deleted
      expect(visible({'mastocytosis'}), isFalse); // other pack: still hidden
      expect(visible({'celiac', 'mastocytosis'}), isFalse);
      expect(visible({'mcas', 'mastocytosis'}), isTrue);

      // And the stored row survived all of that untouched.
      final storedAgain = await repository.watchedTriggers();
      expect(storedAgain.map((w) => w.name), contains('Chocolate'));

      await db.close();
    });

    test('a shared trigger stays visible while either pack is active', () {
      // 'Alcohol' is defined by both MCAS and mastocytosis.
      expect(
        activeWatchlistTriggerNames({'mcas'}),
        contains('alcohol'),
      );
      expect(
        activeWatchlistTriggerNames({'mastocytosis'}),
        contains('alcohol'),
      );
      expect(
        activeWatchlistTriggerNames({'celiac'}),
        isNot(contains('alcohol')),
      );
    });
  });
}
