/// Shared date/time helpers: one spelling for the date shapes the app
/// uses, so no page hand-rolls its own padLeft chain.
library;

/// Parses an "HH:MM" 24-hour time, or null when the text is not one.
/// Hours must be 0-23 and minutes 0-59: out-of-range values such as
/// "25:99" return null instead of a time callers could silently
/// normalise (Dart's DateTime constructor wraps overflow forward).
({int hour, int minute})? parseHHMM(String time) {
  final parts = time.split(':');
  if (parts.length != 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return null;
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return (hour: hour, minute: minute);
}

/// The calendar day of [t]: same date, midnight.
DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

/// "2026-11-21".
String formatDateYmd(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-'
    '${t.month.toString().padLeft(2, '0')}-'
    '${t.day.toString().padLeft(2, '0')}';

/// "2026-11-21 08:30".
String formatDateTimeYmdHm(DateTime t) =>
    '${formatDateYmd(t)} ${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}';

/// "20261121", for filenames.
String formatDateStampYmd(DateTime t) =>
    '${t.year}${t.month.toString().padLeft(2, '0')}'
    '${t.day.toString().padLeft(2, '0')}';
