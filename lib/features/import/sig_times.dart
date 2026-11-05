/// Sig-to-times derivation, shared by the v17 import parsers (pill
/// bottle labels, generic documents). The MyChart and pharmacy-sheet
/// parsers carry their own copies of this exact logic from v16; this
/// is the same rule set, lifted into one place for the new parsers:
///
/// - as-needed, interval ("every 6 hours"), and weekly sigs get no
///   suggested times; the review screen leaves them for the user;
/// - twice daily is 08:00 and 20:00; three times adds 14:00;
/// - morning / evening / bedtime map to 08:00 / 21:00 / 22:00;
/// - a plain daily sig defaults to 08:00.
library;

List<String> sigToTimes(String sig) {
  if (sig.isEmpty) return const [];
  final s = sig.toLowerCase();
  if (s.contains('as needed')) return const [];
  if (RegExp(r'every \d+').hasMatch(s)) return const [];
  if (s.contains('weekly') || s.contains('every week')) return const [];

  final times = <String>{};
  final morning = s.contains('every morning') ||
      s.contains('each morning') ||
      s.contains('in the morning') ||
      s.contains('after breakfast') ||
      s.contains('before breakfast');
  final evening = s.contains('every evening') ||
      s.contains('each evening') ||
      s.contains('in the evening');
  final bedtime = s.contains('bedtime');
  final twice = s.contains('twice') ||
      s.contains('2 times a day') ||
      s.contains('two times a day') ||
      s.contains('2 (two) times');
  final threeTimes = s.contains('three times') ||
      s.contains('3 times a day') ||
      s.contains('3 (three) times');

  if (threeTimes) {
    times.addAll(['08:00', '14:00', '20:00']);
  } else if (twice) {
    times.addAll(['08:00', '20:00']);
  } else {
    if (morning) times.add('08:00');
    if (evening) times.add('21:00');
    if (bedtime) times.add('22:00');
    if (times.isEmpty &&
        (s.contains('once daily') ||
            s.contains('once a day') ||
            s.contains(' daily') ||
            s.contains('every day'))) {
      times.add('08:00');
    }
  }
  return times.toList()..sort();
}
