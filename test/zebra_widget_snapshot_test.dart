import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/widget/zebra_widget_snapshot.dart';

void main() {
  group('pantryExpiringSoon', () {
    final now = DateTime(2026, 11, 3, 9, 0);

    test('counts expiries from today through 7 days out', () {
      expect(
        pantryExpiringSoon([
          DateTime(2026, 11, 3), // today
          DateTime(2026, 11, 10), // exactly 7 days
          DateTime(2026, 11, 11), // 8 days: too far
          null, // no expiry recorded
        ], now),
        2,
      );
    });

    test('already-expired items are not counted as expiring', () {
      expect(pantryExpiringSoon([DateTime(2026, 11, 1)], now), 0);
    });
  });

  group('ZebraWidgetSnapshot labels', () {
    ZebraWidgetSnapshot snap({
      int? streakDays = 12,
      String? nextMedTime = '8:00 PM',
      int dueCount = 1,
      int mealsToday = 3,
      int symptomsToday = 1,
      int pantryCount = 42,
      int pantryExpiring = 2,
    }) =>
        ZebraWidgetSnapshot(
          streakDays: streakDays,
          nextMedTime: nextMedTime,
          dueCount: dueCount,
          mealsToday: mealsToday,
          symptomsToday: symptomsToday,
          pantryCount: pantryCount,
          pantryExpiring: pantryExpiring,
        );

    test('complication short text', () {
      expect(snap().streakShort, '12d');
      expect(snap(streakDays: null).streakShort, 'GF');
      expect(snap(streakDays: 0).streakShort, '0d');
    });

    test('due label pluralizes and reports all taken', () {
      expect(snap().dueLabel, '1 dose still due');
      expect(snap(dueCount: 3).dueLabel, '3 doses still due');
      expect(snap(dueCount: 0).dueLabel, 'All doses taken');
    });

    test('logged and pantry labels', () {
      expect(snap().loggedLabel, '3 meals · 1 symptom');
      expect(snap(mealsToday: 1, symptomsToday: 0).loggedLabel,
          '1 meal · 0 symptoms');
      expect(snap().pantryLabel, '42 items · 2 expiring this week');
      expect(snap(pantryExpiring: 0).pantryLabel, '42 items');
      expect(snap(pantryCount: 1, pantryExpiring: 1).pantryLabel,
          '1 item · 1 expiring this week');
    });

    test('storage carries every surface key', () {
      expect(
        snap().toWidgetStorage().keys,
        containsAll([
          'streak_label',
          'streak_short',
          'today_subtitle',
          'next_med_label',
          'due_label',
          'logged_label',
          'pantry_label',
        ]),
      );
    });
  });
}
