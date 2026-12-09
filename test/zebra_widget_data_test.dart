import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/widget/zebra_widget_data.dart';

void main() {
  group('ZebraWidgetTiles', () {
    test('has exactly four tiles in 2x2 grid order', () {
      expect(
        ZebraWidgetTiles.all.map((t) => t.id),
        ['scan', 'log', 'pantry', 'today'],
      );
    });

    test('deep links round-trip through fromTap', () {
      for (final tile in ZebraWidgetTiles.all) {
        expect(ZebraWidgetTiles.fromTap(tile.deepLink)?.id, tile.id);
      }
    });

    test('the one-tap symptom deep link resolves to the symptom tile', () {
      final tile = ZebraWidgetTiles.fromTap(
        Uri.parse('zebraguardian://symptom'),
      );
      expect(tile?.id, 'symptom');
      expect(tile?.deepLink, ZebraWidgetTiles.symptom.deepLink);
    });

    test('the log deep link still resolves for the Wear bridge', () {
      expect(
        ZebraWidgetTiles.fromTap(Uri.parse('zebraguardian://log'))?.id,
        'log',
      );
      expect(
        ZebraWidgetTiles.fromTap(Uri.parse('zebraguardian://recipes'))?.id,
        'pantry',
      );
    });

    test('foreign URIs do not resolve', () {
      expect(ZebraWidgetTiles.fromTap(Uri.parse('https://example.com')), null);
      expect(ZebraWidgetTiles.fromTap(null), null);
    });
  });

  group('daysSinceLastSlip', () {
    final now = DateTime(2026, 11, 3, 18, 30);

    test('no slips ever logged is null, not an invented streak', () {
      expect(daysSinceLastSlip([], now), null);
    });

    test('a slip today is zero days', () {
      expect(daysSinceLastSlip([DateTime(2026, 11, 3, 9, 15)], now), 0);
    });

    test('counts whole days from the most recent slip', () {
      expect(
        daysSinceLastSlip(
          [DateTime(2026, 10, 20), DateTime(2026, 10, 22, 21, 5)],
          now,
        ),
        12,
      );
    });
  });

  group('ZebraWidgetData labels', () {
    test('streak labels cover null, zero, one, and many', () {
      expect(const ZebraWidgetData(streakDays: null).streakLabel,
          'No slips logged');
      expect(const ZebraWidgetData(streakDays: 0).streakLabel,
          'Slip logged today');
      expect(const ZebraWidgetData(streakDays: 1).streakLabel,
          'Gluten-free: 1 day');
      expect(const ZebraWidgetData(streakDays: 12).streakLabel,
          'Gluten-free: 12 days');
    });

    test('today subtitle shows a time only, never a med name', () {
      expect(
        const ZebraWidgetData(streakDays: 3, nextMedTime: '8:00 PM')
            .todaySubtitle,
        'Next med 8:00 PM',
      );
      expect(const ZebraWidgetData(streakDays: 3).todaySubtitle,
          'No meds left today');
    });

    test('storage keys match the Android provider', () {
      expect(
        const ZebraWidgetData(streakDays: 3, nextMedTime: '8:00 PM')
            .toWidgetStorage()
            .keys,
        containsAll(['streak_label', 'today_subtitle']),
      );
    });
  });

  group('formatDoseTime', () {
    test('formats morning, noon, and evening', () {
      expect(formatDoseTime(DateTime(2026, 1, 1, 8, 0)), '8:00 AM');
      expect(formatDoseTime(DateTime(2026, 1, 1, 12, 0)), '12:00 PM');
      expect(formatDoseTime(DateTime(2026, 1, 1, 20, 5)), '8:05 PM');
    });
  });
}
