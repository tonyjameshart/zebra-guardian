import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/patterns/streak.dart';

void main() {
  final now = DateTime(2026, 10, 28, 15, 30);
  DateTime day(int offset, [int hour = 9]) =>
      DateTime(2026, 10, 28 + offset, hour);

  test('empty history has no streak', () {
    expect(StreakCalculator.currentStreak(const [], now: now), 0);
  });

  test('consecutive days ending today count up', () {
    final times = [day(0), day(-1), day(-2), day(-4)];
    expect(StreakCalculator.currentStreak(times, now: now), 3);
  });

  test('a streak through yesterday survives an unlogged today', () {
    final times = [day(-1), day(-2)];
    expect(StreakCalculator.currentStreak(times, now: now), 2);
  });

  test('a gap two days back means no current streak', () {
    final times = [day(-2), day(-3)];
    expect(StreakCalculator.currentStreak(times, now: now), 0);
  });

  test('multiple entries on one day count once', () {
    final times = [day(0, 8), day(0, 12), day(0, 20), day(-1)];
    expect(StreakCalculator.currentStreak(times, now: now), 2);
  });

  test('counts per day buckets the last week, oldest first', () {
    final times = [day(0), day(0, 12), day(-6), day(-7), day(-3)];
    final counts = StreakCalculator.countsPerDay(times, days: 7, now: now);
    expect(counts, [1, 0, 0, 1, 0, 0, 2]);
  });

  group('daysSinceLastGlutenSlip', () {
    test('no slip ever logged is null, not zero', () {
      expect(
        StreakCalculator.daysSinceLastGlutenSlip(const [], now: now),
        isNull,
      );
    });

    test('a slip today is zero', () {
      expect(
        StreakCalculator.daysSinceLastGlutenSlip([day(0)], now: now),
        0,
      );
    });

    test('a slip yesterday is one', () {
      expect(
        StreakCalculator.daysSinceLastGlutenSlip([day(-1)], now: now),
        1,
      );
    });

    test('the most recent slip wins', () {
      expect(
        StreakCalculator.daysSinceLastGlutenSlip(
          [day(-9), day(-3), day(-6)],
          now: now,
        ),
        3,
      );
    });
  });
}
