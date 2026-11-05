/// Date shifting for the private demo seed (spec section 4.4).
///
/// The private flavor's modeled history is generated ending on the
/// build day, then shifted again at seed time so its last day lands
/// on the install day: streaks, Insights windows, and "days since
/// last slip" read as live whenever Tony installs it. The shift is a
/// single uniform offset applied to every timestamp in the seed, so
/// all intervals (and therefore the detector's ground truth) are
/// preserved exactly. The offset is computed at seed time, never
/// hard-coded.
library;

/// The timestamp-bearing collections in a restoreAllData-format seed,
/// mapped to the keys that hold their timestamps.
const Map<String, List<String>> _timestampKeys = {
  'symptoms': ['timestamp'],
  'meals': ['timestamp'],
  'medications': ['timestamp'],
  'vitals': ['timestamp'],
  'pantryItems': ['addedAt'],
  'recipes': ['createdAt'],
  'medicationSchedules': ['createdAt'],
};

/// Returns a copy of [seed] with every timestamp shifted so the
/// latest timestamp in the data falls on [endDay] (same time of day
/// as that latest timestamp). Returns [seed] unchanged when it has
/// no timestamps.
Map<String, dynamic> shiftSeedDataToEndOn(
  Map<String, dynamic> seed,
  DateTime endDay,
) {
  DateTime? latest;
  for (final entry in _timestampKeys.entries) {
    for (final raw in (seed[entry.key] as List?) ?? const []) {
      final row = (raw as Map).cast<String, dynamic>();
      for (final key in entry.value) {
        final value = row[key];
        if (value is String) {
          final parsed = DateTime.parse(value);
          if (latest == null || parsed.isAfter(latest)) latest = parsed;
        }
      }
    }
  }
  if (latest == null) return seed;
  final target = DateTime.utc(
    endDay.year,
    endDay.month,
    endDay.day,
    latest.hour,
    latest.minute,
    latest.second,
  );
  final offset = target.difference(latest);
  if (offset == Duration.zero) return seed;

  final shifted = <String, dynamic>{};
  for (final entry in seed.entries) {
    final keys = _timestampKeys[entry.key];
    final value = entry.value;
    if (keys == null || value is! List) {
      shifted[entry.key] = value;
      continue;
    }
    shifted[entry.key] = [
      for (final raw in value)
        _shiftRow((raw as Map).cast<String, dynamic>(), keys, offset),
    ];
  }
  return shifted;
}

Map<String, dynamic> _shiftRow(
  Map<String, dynamic> row,
  List<String> keys,
  Duration offset,
) {
  final copy = Map<String, dynamic>.of(row);
  for (final key in keys) {
    final value = copy[key];
    if (value is String) {
      copy[key] = DateTime.parse(value).add(offset).toUtc().toIso8601String();
    }
  }
  return copy;
}
