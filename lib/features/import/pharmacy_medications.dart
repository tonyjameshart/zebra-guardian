/// Loose medication parsing for pharmacy printouts and information
/// sheets (the paper that comes stapled to the bag), read from a
/// photo's recognized text lines. Pharmacy sheets have no single
/// layout, so the rule is deliberately simple and the review screen
/// does the rest: a line carrying a strength segment starts an
/// entry, and following instruction lines ("Take 1 tablet by mouth
/// twice daily", "Use as directed") attach to it until the next
/// entry or a sheet header line.
///
/// The strength pattern and sig-to-times derivation mirror the
/// MyChart parser on purpose; pharmacy text is noisier (photo OCR),
/// so this variant errs toward producing an entry the user can
/// edit rather than dropping it.
library;

import 'mychart_medications.dart';

final _strength = RegExp(
  r'\d+(?:\.\d+)?(?:\s*[-/]\s*\d+(?:\.\d+)?)?\s*'
  r'(?:mg|mcg|meq|ml|units?|%|g)\b',
  caseSensitive: false,
);

final _formWord = RegExp(
  r'\b(tablet|tablets|capsule|capsules|cap|caps|inhaler|injection|'
  r'injector|solution|suspension|cream|ointment|patch|spray|drops|'
  r'pen|syringe|suppository|powder|liquid|aerosol)\b',
  caseSensitive: false,
);

final _sigHint = RegExp(
  r'^(take|inhale|apply|use|inject|chew|dissolve|place)\b|'
  r'\b(by mouth|daily|twice|as needed|at bedtime|every morning|'
  r'every evening)\b',
  caseSensitive: false,
);

bool _isSheetNoise(String line) {
  final lower = line.toLowerCase();
  if (lower.startsWith('rx')) return true;
  if (lower.contains('pharmacy')) return true;
  if (lower.startsWith('patient')) return true;
  if (lower.startsWith('prescriber')) return true;
  if (lower.startsWith('qty')) return true;
  if (lower.startsWith('refill')) return true;
  if (lower.startsWith('discard')) return true;
  if (lower.startsWith('drug information')) return true;
  if (RegExp(r'^\d{3}-\d{3}-\d{4}$').hasMatch(line)) return true;
  return false;
}

/// Parses recognized lines from a pharmacy sheet photo into
/// medications. Returns an empty list when nothing medication-like
/// is found.
List<ParsedMedication> parsePharmacyMedications(List<String> rawLines) {
  final meds = <ParsedMedication>[];
  String? heading;
  var sig = '';

  void flush() {
    if (heading == null) return;
    meds.add(_build(heading!, sig));
    heading = null;
    sig = '';
  }

  for (final raw in rawLines) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    if (_isSheetNoise(line)) continue;

    final isHeading = _strength.hasMatch(line) &&
        _formWord.hasMatch(line) &&
        !_sigHint.hasMatch(line) &&
        line.length < 90;

    if (isHeading) {
      flush();
      heading = line;
      continue;
    }
    if (heading != null && _sigHint.hasMatch(line)) {
      sig = sig.isEmpty ? line : '$sig $line';
      continue;
    }
    // Unattached text: possible heading continuation for a wrapped
    // name, when the current entry has no sig yet.
    if (heading != null && sig.isEmpty && line.length < 60) {
      heading = '$heading $line';
    }
  }
  flush();
  return meds;
}

ParsedMedication _build(String heading, String sig) {
  final match = _strength.firstMatch(heading);
  final name = match == null
      ? heading
      : heading.substring(0, match.start).trim().replaceAll(
          RegExp(r'[,(]+$'),
          '',
        );
  final strengthPart =
      match == null ? '' : heading.substring(match.start).trim();
  return ParsedMedication(
    name: name.isEmpty ? heading : name,
    heading: heading,
    dose: sig.isNotEmpty ? sig : strengthPart,
    sig: sig,
    times: _timesFromSig(sig),
    asNeeded: sig.toLowerCase().contains('as needed'),
  );
}

List<String> _timesFromSig(String sig) {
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
