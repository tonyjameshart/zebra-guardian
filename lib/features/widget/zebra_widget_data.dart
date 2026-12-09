/// Pure-Dart data layer for the Zebra Guardian 2x2 home-screen widget.
///
/// No plugins, no Flutter widgets: tile definitions, deep links, and the
/// formatting of the two dynamic values the widget shows (gluten-free
/// streak and next-med time). Kept separate so it can be unit-tested
/// without the `home_widget` platform channel.
///
/// Privacy rule: the widget surface is visible without unlocking, so it
/// carries a streak count and a time only. Never a med name, never a
/// symptom, and never a food verdict (a glance must not be able to call
/// something "Safe" — missing data is Caution, and Caution needs the
/// full scan screen to explain itself).
library;

import '../../l10n/app_language.dart';

/// One tile of the 2x2 grid.
class ZebraWidgetTile {
  const ZebraWidgetTile({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.deepLink,
  });

  /// Stable id, also the value the native side sends back on a tap.
  final String id;

  final String label;
  final String subtitle;

  /// The route this tile opens in the app.
  final Uri deepLink;
}

abstract final class ZebraWidgetTiles {
  static final Uri _base = Uri(scheme: 'zebraguardian');

  /// The four tiles, in grid order (left-to-right, top-to-bottom).
  static final List<ZebraWidgetTile> all = [
    ZebraWidgetTile(
      id: 'scan',
      label: 'Scan',
      subtitle: 'Check a barcode before you eat it',
      deepLink: _base.replace(path: '/scan'),
    ),
    ZebraWidgetTile(
      id: 'log',
      label: 'Quick Log',
      subtitle: 'Meal, symptom, or flare in one tap',
      deepLink: _base.replace(path: '/log'),
    ),
    ZebraWidgetTile(
      id: 'pantry',
      label: 'Pantry',
      subtitle: 'What is safe on your shelf',
      deepLink: _base.replace(path: '/pantry'),
    ),
    ZebraWidgetTile(
      id: 'today',
      label: 'Today',
      subtitle: 'Meds, streak & today at a glance',
      deepLink: _base.replace(path: '/today'),
    ),
  ];

  /// The four tiles with their labels in the app language
  /// (accessibility pass 2026-11-09). Ids and deep links are
  /// language-independent, so they are taken from [all]; only the
  /// visible words change. [all] itself stays the English set,
  /// which is what tap resolution and the older tests use.
  static List<ZebraWidgetTile> allFor(AppStrings s) => [
        for (final tile in all)
          ZebraWidgetTile(
            id: tile.id,
            label: switch (tile.id) {
              'scan' => s.widgetScanLabel,
              'log' => s.widgetLogLabel,
              'pantry' => s.navPantry,
              'today' => s.navToday,
              _ => tile.label,
            },
            subtitle: switch (tile.id) {
              'scan' => s.widgetScanSubtitle,
              'log' => s.widgetLogSubtitle,
              'pantry' => s.widgetPantrySubtitle,
              'today' => s.widgetTodaySubtitle,
              _ => tile.subtitle,
            },
            deepLink: tile.deepLink,
          ),
      ];

  /// The one-tap symptom tile (Novellia borrow, 2026-12-08). Not
  /// part of the 2x2 grid: the 1x1 symptom widget and the Quick Log
  /// tiles on the 2x2 and 4x2 widgets fire this deep link, landing
  /// straight on the symptom log page instead of the Log hub — one
  /// tap from the home screen to logging. The 'log' tile above
  /// stays: the Wear bridge's open_log action resolves through it
  /// to the Log tab.
  static final ZebraWidgetTile symptom = ZebraWidgetTile(
    id: 'symptom',
    label: 'Log a symptom',
    subtitle: 'Straight to the symptom log, one tap',
    deepLink: _base.replace(path: '/symptom'),
  );

  /// The symptom tile with its words in the app language, the same
  /// way [allFor] localizes the 2x2 four.
  static ZebraWidgetTile symptomFor(AppStrings s) => ZebraWidgetTile(
        id: symptom.id,
        label: s.widgetSymptomLabel,
        subtitle: s.widgetSymptomSubtitle,
        deepLink: symptom.deepLink,
      );

  /// Resolves a tile tap (deep link or bare id) to a tile, or null when
  /// the tap did not come from this widget.
  static ZebraWidgetTile? fromTap(Uri? uri) {
    if (uri == null) return null;
    final id = uri.pathSegments.isNotEmpty
        ? uri.pathSegments.last
        : (uri.host.isNotEmpty ? uri.host : null);
    if (id == null) return null;
    // Alias from the widget suite: the 4x2 Dashboard has a Recipes
    // shortcut, and Recipes live under the Pantry tab (v12), so the
    // recipes deep link resolves to the Pantry tile.
    final resolved = id == 'recipes' ? 'pantry' : id;
    for (final tile in [...all, symptom]) {
      if (tile.id == resolved) return tile;
    }
    return null;
  }
}

/// Whole days since the most recent logged gluten exposure, based only
/// on meals the user logged as not gluten-free (`MealEntry.glutenFree`
/// is false). Returns null when no slip has ever been logged — the
/// widget then says "No slips logged" instead of inventing a streak
/// that starts from an unknown date.
int? daysSinceLastSlip(Iterable<DateTime> slipTimestamps, DateTime now) {
  DateTime? latest;
  for (final t in slipTimestamps) {
    final day = DateTime(t.year, t.month, t.day);
    if (latest == null || day.isAfter(latest)) latest = day;
  }
  if (latest == null) return null;
  final today = DateTime(now.year, now.month, now.day);
  return today.difference(latest).inDays;
}

/// Formats a dose time the way the widget shows it: "8:00 PM".
/// (No `intl` dependency; the app does not carry one for this.)
String formatDoseTime(DateTime t) {
  final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final minute = t.minute.toString().padLeft(2, '0');
  final suffix = t.hour < 12 ? 'AM' : 'PM';
  return '$hour12:$minute $suffix';
}

/// The dynamic values rendered on the widget.
class ZebraWidgetData {
  const ZebraWidgetData({
    required this.streakDays,
    this.nextMedTime,
    this.strings,
  });

  /// Whole days since the last logged gluten slip, from
  /// [daysSinceLastSlip]. Null means no slip has ever been logged.
  /// Zero is honest, not hidden: a slip today reads as a slip today.
  final int? streakDays;

  /// Next scheduled med time, time only (e.g. "8:00 PM"). Null when no
  /// med is still due or upcoming today.
  final String? nextMedTime;

  /// The app language for the labels below. Null reads as English,
  /// which keeps every existing construction and test unchanged;
  /// the publishers pass the stored app language so what is handed
  /// to the native widget follows it (2026-11-09).
  final AppStrings? strings;

  AppStrings get _strings => strings ?? AppStrings.en;

  String get streakLabel => switch (streakDays) {
        null => _strings.widgetStreakNone,
        0 => _strings.widgetStreakToday,
        1 => _strings.widgetStreakOneDay,
        final days => _strings.widgetStreakDays(days),
      };

  String get todaySubtitle => nextMedTime == null
      ? _strings.widgetNoMedsLeft
      : _strings.widgetNextMed(nextMedTime!);

  /// Key/value pairs handed to the native widget through `home_widget`.
  /// Keys must match ZebraWidget2x2Provider.kt.
  Map<String, Object> toWidgetStorage() => {
        'streak_label': streakLabel,
        'today_subtitle': todaySubtitle,
      };
}
