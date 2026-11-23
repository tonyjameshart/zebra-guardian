import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/billing/entitlement.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// T3: Profile toggle UI logic — the per-pack gate (dormant while
/// everything is free for now), the lapse/grandfather rule it
/// wraps, the last-pack guard, and the one-pack-at-a-time toggle
/// semantics the switches rely on. The Profile page itself is
/// covered by these rules plus the T1 set tests; there is no page
/// widget harness in this suite.
void main() {
  const free = Entitlement();
  const plus = Entitlement(tier: EntitlementTier.plus);

  group('everything free for now (Tony, 2026-11-22)', () {
    test('kPacksFreeForNow is on: the gate is dormant, not deleted', () {
      expect(kPacksFreeForNow, isTrue);
    });

    test('toggling any pack on is free and unblocked', () {
      for (final packId in [
        'pots',
        'mcas',
        'cvid',
        'eds',
        'mastocytosis',
        'marfan',
        'loeys_dietz',
        'yao',
      ]) {
        expect(
          canTogglePackOn(free, packId: packId, activePackIds: {'celiac'}),
          isTrue,
          reason: packId,
        );
      }
    });

    test('no lapse enforcement while free for now', () {
      // A free user whose Plus lapsed (or never had it) can still
      // switch on a pack that is not in the active set.
      expect(
        canTogglePackOn(free, packId: 'pots', activePackIds: {'celiac'}),
        isTrue,
      );
      expect(
        canTogglePackOn(
          free,
          packId: 'pots',
          activePackIds: const {},
          demo: const PackDemoState(),
        ),
        isTrue,
      );
    });

    test('toggling off is always free', () {
      expect(canTogglePackOff({'celiac', 'pots'}, 'pots'), isTrue);
    });
  });

  group('gate logic stays wired (dormant, not deleted)', () {
    test('canUsePackInSet: grandfathered active pack stays usable', () {
      expect(
        canUsePackInSet(free, packId: 'pots', activePackIds: {'pots'}),
        isTrue,
      );
      expect(
        canUsePackInSet(free, packId: 'pots', activePackIds: {'celiac'}),
        isFalse,
      );
      expect(
        canUsePackInSet(free, packId: 'celiac', activePackIds: const {}),
        isTrue,
      );
      expect(
        canUsePackInSet(plus, packId: 'pots', activePackIds: const {}),
        isTrue,
      );
    });

    test('canUsePack still agrees with the set form', () {
      expect(
        canUsePack(free, packId: 'pots', activePackId: 'pots'),
        isTrue,
      );
      expect(
        canUsePack(free, packId: 'pots', activePackId: 'celiac'),
        isFalse,
      );
      expect(canUsePack(free, packId: 'pots'), isFalse);
    });

    test('demo overlay still grants access in the gate', () {
      const demo = PackDemoState(enabled: true, activePackIds: {'pots'});
      expect(demo.grantsAccessTo('pots'), isTrue);
      expect(
        canUsePackWithDemo(
          free,
          packId: 'pots',
          activePackId: 'celiac',
          demo: demo,
        ),
        isTrue,
      );
    });
  });

  group('last-pack guard (safety rule, not a paywall)', () {
    test('refuses to switch off the last active pack', () {
      expect(canTogglePackOff({'celiac'}, 'celiac'), isFalse);
      expect(canTogglePackOff({'pots'}, 'pots'), isFalse);
    });

    test('switching off one of several is fine', () {
      expect(canTogglePackOff({'celiac', 'pots'}, 'pots'), isTrue);
      expect(canTogglePackOff({'celiac', 'pots'}, 'celiac'), isTrue);
    });

    test('switching off a pack that is already off is a no-op', () {
      expect(canTogglePackOff({'celiac'}, 'pots'), isTrue);
    });
  });

  group('toggle semantics: one pack at a time', () {
    test('toggle on adds one; toggle off removes only that one', () {
      const set = ActivePackSet(packIds: {'celiac'});
      final added = set.withPackToggled('pots', true);
      expect(added.packIds, {'celiac', 'pots'});
      final removed = added.withPackToggled('celiac', false);
      expect(removed.packIds, {'pots'});
    });
  });

  group('toggle strings (EN + ES)', () {
    test('last-pack guard message exists in both languages', () {
      expect(AppStrings.en.lastPackGuardMessage, isNotEmpty);
      expect(AppStrings.es.lastPackGuardMessage, isNotEmpty);
      expect(
        AppStrings.en.lastPackGuardMessage,
        isNot(AppStrings.es.lastPackGuardMessage),
      );
    });

    test('active-set count line exists in both languages', () {
      expect(AppStrings.en.profilePacksActiveCount(2), contains('2'));
      expect(AppStrings.es.profilePacksActiveCount(2), contains('2'));
      expect(
        AppStrings.en.profilePacksActiveCount(2),
        isNot(AppStrings.es.profilePacksActiveCount(2)),
      );
    });
  });
}
