/// Pure-Dart snapshot for the whole Zebra Guardian widget suite.
///
/// One computation feeds every surface: the 1x1, 2x1, 2x2 and 4x2 phone
/// widgets, the Wear OS Tile, and the watch-face complication. All
/// label wording lives here so it is unit-testable and identical
/// everywhere. Data assembly from the repository lives in
/// zebra_home_widget_suite.dart; this file works on plain values.
///
/// Privacy rule (suite-wide): times and counts only. No med names, no
/// symptoms, no food verdicts on any glanceable surface.
library;

import '../../l10n/app_language.dart';
import 'zebra_widget_data.dart';

/// Count of pantry items expiring within [withinDays] days from [now],
/// today included. Already-expired items are NOT counted here: they
/// are a different problem ("expired") than "expiring this week", and
/// folding them in would make the number lie quietly.
int pantryExpiringSoon(
  Iterable<DateTime?> expiryDates,
  DateTime now, {
  int withinDays = 7,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final last = today.add(Duration(days: withinDays));
  var count = 0;
  for (final expiry in expiryDates) {
    if (expiry == null) continue;
    final day = DateTime(expiry.year, expiry.month, expiry.day);
    if (!day.isBefore(today) && !day.isAfter(last)) count++;
  }
  return count;
}

/// Everything any widget surface needs, as ready-to-render labels.
class ZebraWidgetSnapshot {
  const ZebraWidgetSnapshot({
    required this.streakDays,
    required this.nextMedTime,
    required this.dueCount,
    required this.mealsToday,
    required this.symptomsToday,
    required this.pantryCount,
    required this.pantryExpiring,
    this.strings,
  });

  /// Days since the last logged gluten slip; null = none ever logged.
  final int? streakDays;

  /// Next due/upcoming med time, formatted ("8:00 PM"), or null.
  final String? nextMedTime;

  /// Doses still due or upcoming today.
  final int dueCount;

  final int mealsToday;
  final int symptomsToday;
  final int pantryCount;

  /// Pantry items expiring within 7 days (see [pantryExpiringSoon]).
  final int pantryExpiring;

  /// The app language for the streak and next-med labels (the
  /// audited widget data layer surface). Null reads as English.
  final AppStrings? strings;

  ZebraWidgetData get _base => ZebraWidgetData(
        streakDays: streakDays,
        nextMedTime: nextMedTime,
        strings: strings,
      );

  String get streakLabel => _base.streakLabel;

  /// Complication-sized streak: "12d", or "GF" when nothing is logged.
  String get streakShort => switch (streakDays) {
        null => 'GF',
        0 => '0d',
        final days => '${days}d',
      };

  String get nextMedLabel => _base.todaySubtitle;

  String get dueLabel => switch (dueCount) {
        0 => 'All doses taken',
        1 => '1 dose still due',
        final n => '$n doses still due',
      };

  String get loggedLabel {
    final meal = mealsToday == 1 ? '1 meal' : '$mealsToday meals';
    final symptom =
        symptomsToday == 1 ? '1 symptom' : '$symptomsToday symptoms';
    return '$meal · $symptom';
  }

  String get pantryLabel {
    final items = pantryCount == 1 ? '1 item' : '$pantryCount items';
    if (pantryExpiring == 0) return items;
    final expiring =
        pantryExpiring == 1 ? '1 expiring' : '$pantryExpiring expiring';
    return '$items · $expiring this week';
  }

  /// The full key/value map. Keys are the contract shared with every
  /// Android provider and the watch (see ../README.md).
  Map<String, Object> toWidgetStorage() => {
        ..._base.toWidgetStorage(),
        'streak_short': streakShort,
        'next_med_label': nextMedLabel,
        'due_label': dueLabel,
        'logged_label': loggedLabel,
        'pantry_label': pantryLabel,
      };
}
