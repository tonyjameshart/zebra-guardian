import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/billing/entitlement.dart';

/// T1 (scope §4.2): the real active-pack set. The demo overlay
/// proves the toggle mechanics; these tests pin the real set's own
/// semantics: it defaults to {packId}, toggles add/remove one pack
/// at a time, and it never shares a key with the demo set.
void main() {
  group('active-pack set defaults to the primary pack', () {
    test('nothing stored yet reads as {packId}', () {
      expect(
        ActivePackSet.fromSettings(primaryPackId: 'pots').packIds,
        {'pots'},
      );
      expect(
        ActivePackSet.fromSettings(
          packIdsRaw: null,
          primaryPackId: 'celiac',
        ).packIds,
        {'celiac'},
      );
      expect(
        ActivePackSet.fromSettings(
          packIdsRaw: '',
          primaryPackId: 'celiac',
        ).packIds,
        {'celiac'},
      );
    });

    test('a stored set is read as-is; the primary is not forced in', () {
      final set = ActivePackSet.fromSettings(
        packIdsRaw: 'mcas,pots',
        primaryPackId: 'celiac',
      );
      expect(set.packIds, {'pots', 'mcas'});
      expect(set.contains('celiac'), isFalse);
    });

    test('the const default is the empty set', () {
      expect(const ActivePackSet().packIds, isEmpty);
    });
  });

  group('toggle-add and toggle-remove touch one pack only', () {
    test('toggling a pack on adds it; the others stay active', () {
      var set = const ActivePackSet(packIds: {'celiac'});
      set = set.withPackToggled('pots', true);
      expect(set.packIds, {'celiac', 'pots'});
      set = set.withPackToggled('mcas', true);
      expect(set.packIds, {'celiac', 'pots', 'mcas'});
    });

    test('toggling a pack off removes only that one', () {
      var set = const ActivePackSet(packIds: {'celiac', 'pots', 'mcas'});
      set = set.withPackToggled('pots', false);
      expect(set.packIds, {'celiac', 'mcas'});
      expect(set.contains('pots'), isFalse);
    });

    test('toggling an absent pack off is a no-op', () {
      const set = ActivePackSet(packIds: {'celiac'});
      expect(set.withPackToggled('pots', false).packIds, {'celiac'});
    });
  });

  group('settings encoding round-trips', () {
    test('the set encodes sorted and comma-joined, and decodes back', () {
      const set = ActivePackSet(packIds: {'pots', 'mcas'});
      expect(set.encoded, 'mcas,pots');
      expect(
        ActivePackSet.fromSettings(
          packIdsRaw: set.encoded,
          primaryPackId: 'celiac',
        ).packIds,
        {'pots', 'mcas'},
      );
    });

    test('the encoding is the same comma-joined form as the demo key', () {
      expect(encodeDemoPackIds({'pots', 'mcas'}), 'mcas,pots');
      expect(decodeDemoPackIds('mcas,pots'), {'pots', 'mcas'});
    });
  });

  group('the set persists in the repository', () {
    test('set then read returns the same set', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);

      await repository.setActivePackSet(
        const ActivePackSet(packIds: {'celiac', 'pots'}),
      );
      final read = await repository.getActivePackSet('celiac');
      expect(read.packIds, {'celiac', 'pots'});

      // Toggling through the repository keeps the rest of the set.
      await repository.setActivePackSet(read.withPackToggled('mcas', true));
      expect(
        (await repository.getActivePackSet('celiac')).packIds,
        {'celiac', 'pots', 'mcas'},
      );
      await db.close();
    });

    test('a fresh store with no key reads as {packId}', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      expect(
        (await repository.getActivePackSet('pots')).packIds,
        {'pots'},
      );
      await db.close();
    });

    test('the real set and the demo set never share a key', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);

      // Writing the real set leaves the demo key untouched.
      await repository.setActivePackSet(
        const ActivePackSet(packIds: {'celiac', 'pots'}),
      );
      expect(
        await repository.getSetting(kDemoActivePackIdsKey),
        isNull,
      );
      expect(
        await repository.getSetting(kActivePackIdsKey),
        'celiac,pots',
      );

      // Writing the demo key leaves the real set untouched.
      await repository.setSetting(
        kDemoActivePackIdsKey,
        encodeDemoPackIds({'mcas'}),
      );
      expect(
        (await repository.getActivePackSet('celiac')).packIds,
        {'celiac', 'pots'},
      );
      expect(
        decodeDemoPackIds(
          await repository.getSetting(kDemoActivePackIdsKey),
        ),
        {'mcas'},
      );
      await db.close();
    });
  });
}
