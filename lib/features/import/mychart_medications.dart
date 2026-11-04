/// Parses the text lines of a MyChart "Current Medications" printout
/// (the PDF patients download from the portal) into medication
/// entries ready for review and import as schedules.
///
/// The printout's extracted text has a regular shape per medication:
/// a heading line (name, strength, form), an optional "Commonly known
/// as:" or "Generic name:" line, and a sig line ("Take 1 (one)
/// tablet ... by mouth once daily."). Detail boxes (prescription,
/// refill, pharmacy) float between entries in extraction order and
/// are skipped. Pure function over lines, so it is fixture-testable.
library;

class ParsedMedication {
  const ParsedMedication({
    required this.name,
    required this.heading,
    required this.dose,
    required this.sig,
    required this.times,
    required this.asNeeded,
    this.alsoKnownAs,
    this.genericName,
    this.prescriber,
  });

  /// Medication name with the strength segment removed, e.g.
  /// "lamoTRIgine" from "lamoTRIgine 200 MG tablet". Falls back to
  /// the full heading when no strength segment is recognized.
  final String name;

  /// The full heading line as printed, strength and form included.
  final String heading;

  /// What goes into the schedule's dose field: the sig when the
  /// printout has one, otherwise the heading's strength segment.
  final String dose;

  /// The full sig ("Take 1 (one) tablet ..."), or '' when the entry
  /// has none (documented supplements and patient-reported items).
  final String sig;

  /// Suggested times of day as "HH:mm", derived from the sig.
  /// Empty for as-needed and interval dosing, which the review
  /// screen leaves for the user to set.
  final List<String> times;

  final bool asNeeded;
  final String? alsoKnownAs;
  final String? genericName;

  /// The prescriber from the entry's "Approved by" detail line
  /// (v16 change set 3), when the printout carries one. Feeds the
  /// care-team side of the unified import.
  final String? prescriber;

  bool get hasSig => sig.isNotEmpty;
}

const _formWords = {
  'tablet', 'tablets', 'capsule', 'capsules', 'cap', 'caps',
  'inhaler', 'injection', 'injector', 'solution', 'suspension',
  'cream', 'ointment', 'patch', 'spray', 'drops', 'pen', 'syringe',
  'suppository', 'powder', 'liquid', 'aerosol', 'lozenge', 'lozenges',
};

const _sectionLabels = {
  'Prescription Details',
  'Refill Details',
  'Pharmacy Details',
  'Details',
  'Medications',
  'Current Medications',
};

const _detailPrefixes = [
  'Prescribed ',
  'Approved by ',
  'Quantity ',
  'Day supply',
  'Started taking',
  'Documented by ',
];

final _phoneLine = RegExp(r'^\d{3}-\d{3}-\d{4}$');
final _sigStart = RegExp(
  r'^(take|inhale|apply|use|inject)\b',
  caseSensitive: false,
);
final _strength = RegExp(
  r'\d+(?:\.\d+)?(?:\s*[-/]\s*\d+(?:\.\d+)?)?\s*'
  r'(?:mg|mcg|meq|ml|units?|%|g)\b',
  caseSensitive: false,
);

bool _isNoiseLine(String line) {
  if (_sectionLabels.contains(line)) return true;
  if (line.startsWith('Name: ')) return true;
  if (line.startsWith('Please review')) return true;
  if (line.contains('©')) return true;
  if (line.startsWith('MyChart')) return true;
  if (line.startsWith('Notes entered here')) return true;
  if (line.contains('MyChart® licensed')) return true;
  if (line.contains('MyChart(R) licensed')) return true;
  for (final prefix in _detailPrefixes) {
    if (line.startsWith(prefix)) return true;
  }
  return false;
}

bool _endsWithFormWord(String heading) {
  final tokens = heading.trim().split(RegExp(r'\s+'));
  if (tokens.isEmpty) return false;
  final last = tokens.last.replaceAll(RegExp(r'[^A-Za-z]'), '').toLowerCase();
  return _formWords.contains(last);
}

/// Detail-box labels whose value sits on the following line
/// ("Prescribed" / "November 2, 2026"). Both lines are skipped.
const _labelLines = {
  'Prescribed',
  'Approved by',
  'Quantity',
  'Day supply',
  'Started taking',
  'Documented by',
};

String _normalizeLine(String line) => line
    .replaceAll('\uFB00', 'ff')
    .replaceAll('\uFB01', 'fi')
    .replaceAll('\uFB02', 'fl')
    .replaceAll('\uFB03', 'ffi')
    .replaceAll('\uFB04', 'ffl');

/// Parses extracted text lines into medications. Returns an empty
/// list when the text does not look like a medications printout.
List<ParsedMedication> parseMyChartMedications(List<String> rawLines) {
  final meds = <ParsedMedication>[];
  String? heading;
  String? alsoKnownAs;
  String? genericName;
  String? prescriber;
  var sig = '';
  var inPharmacyBlock = false;
  var pharmacyLines = 0;
  var skipNext = false;
  var capturePrescriber = false;
  // Front matter (portal header, review notice) contains no
  // strength segment; nothing counts until the first real heading.
  var started = false;

  void flush() {
    if (heading == null) return;
    // Drop pseudo-entries glued together from page furniture: a real
    // entry always carries a strength, a sig, or an alias line.
    if (_strength.hasMatch(heading!) ||
        sig.isNotEmpty ||
        alsoKnownAs != null ||
        genericName != null) {
      meds.add(_build(heading!, alsoKnownAs, genericName, sig, prescriber));
    }
    heading = null;
    alsoKnownAs = null;
    genericName = null;
    prescriber = null;
    sig = '';
  }

  for (final raw in rawLines) {
    final line = _normalizeLine(raw.trim());
    if (line.isEmpty) continue;
    if (line.startsWith('Personal Notes About My Medications')) break;

    if (capturePrescriber) {
      // The value line of a two-line "Approved by" detail label.
      capturePrescriber = false;
      prescriber = line;
      continue;
    }
    if (skipNext) {
      skipNext = false;
      continue;
    }
    if (line == 'Approved by') {
      capturePrescriber = true;
      continue;
    }
    if (_labelLines.contains(line)) {
      skipNext = true;
      continue;
    }

    if (!started) {
      if (_strength.hasMatch(line) && !_isNoiseLine(line)) {
        started = true;
        heading = line;
      }
      continue;
    }

    if (line == 'Pharmacy Details') {
      inPharmacyBlock = true;
      pharmacyLines = 0;
      continue;
    }
    if (inPharmacyBlock) {
      pharmacyLines++;
      if (_phoneLine.hasMatch(line) || pharmacyLines > 5) {
        inPharmacyBlock = false;
      }
      continue;
    }
    if (line.startsWith('Approved by ')) {
      // The prescriber for the entry above (change set 3). A merged
      // layout line can glue the quantity column on; cut it off.
      prescriber = line
          .substring('Approved by '.length)
          .split(' Quantity ')
          .first
          .trim();
      continue;
    }
    if (_isNoiseLine(line)) continue;

    if (line.startsWith('This prescription cannot be refilled')) {
      // A documented entry with no sig; the heading alone is the med.
      continue;
    }

    final aka = _splitAlias(line, 'Commonly known as:');
    final generic = _splitAlias(line, 'Generic name:');
    if (aka != null || generic != null) {
      if (aka != null) alsoKnownAs = aka.value;
      if (generic != null) genericName = generic.value;
      final rest = (aka ?? generic)!.rest;
      if (rest != null && _sigStart.hasMatch(rest)) {
        sig = rest;
      }
      continue;
    }

    if (_sigStart.hasMatch(line)) {
      if (sig.isEmpty) {
        sig = line;
      } else if (!sig.endsWith('.')) {
        sig = '$sig $line';
      }
      continue;
    }

    if (sig.isNotEmpty && !sig.endsWith('.')) {
      // Wrapped sig continuation (the all-caps entries wrap mid-sig).
      sig = '$sig $line';
      continue;
    }

    if (heading != null &&
        !_endsWithFormWord(heading!) &&
        !_strength.hasMatch(line)) {
      // Wrapped heading continuation. A line carrying its own
      // strength segment is a new heading, never a continuation
      // (keeps "...extended release" entries from swallowing the
      // next medication).
      heading = '$heading $line';
      continue;
    }

    // A fresh heading starts a new entry.
    flush();
    heading = line;
  }
  flush();
  return meds;
}

/// Splits "Commonly known as: X" (optionally followed on the same
/// line by a sig) into alias value and any remainder.
({String value, String? rest})? _splitAlias(String line, String label) {
  if (!line.startsWith(label)) return null;
  final body = line.substring(label.length).trim();
  final sigMatch = RegExp(
    r'^(.*?)\s+(Take|Inhale|Apply|Use|Inject|TAKE)\s',
  ).firstMatch(body);
  if (sigMatch != null) {
    return (
      value: sigMatch.group(1)!.trim(),
      rest: body.substring(sigMatch.start + sigMatch.group(1)!.length).trim(),
    );
  }
  return (value: body, rest: null);
}

ParsedMedication _build(
  String heading,
  String? alsoKnownAs,
  String? genericName,
  String sig,
  String? prescriber,
) {
  final strengthMatch = _strength.firstMatch(heading);
  final name = strengthMatch == null
      ? heading
      : heading.substring(0, strengthMatch.start).trim().replaceAll(
          RegExp(r'[,(]+$'),
          '',
        );
  final strengthPart = strengthMatch == null
      ? ''
      : heading.substring(strengthMatch.start).trim();
  return ParsedMedication(
    name: name.isEmpty ? heading : name,
    heading: heading,
    dose: sig.isNotEmpty ? sig : strengthPart,
    sig: sig,
    times: _timesFromSig(sig),
    asNeeded: sig.toLowerCase().contains('as needed'),
    alsoKnownAs: alsoKnownAs,
    genericName: genericName,
    prescriber: prescriber,
  );
}

List<String> _timesFromSig(String sig) {
  if (sig.isEmpty) return const [];
  final s = sig.toLowerCase();
  if (s.contains('as needed')) return const [];
  if (RegExp(r'every \d+').hasMatch(s)) return const []; // interval dosing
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
