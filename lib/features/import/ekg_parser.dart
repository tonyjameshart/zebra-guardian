/// EKG/ECG report parsing (owner request, 2026-12-04): the first
/// structured parser on the generic document import. It reads the
/// machine-printed measurement block of an electrocardiogram
/// report — heart rate, rhythm, PR / QRS / QTc intervals, QRS
/// axis, the machine's interpretation statement, and the study
/// date — out of the PDF's extracted text.
///
/// The output is a DRAFT. Nothing here writes data: the import
/// review screen shows these values to the user, who edits and
/// confirms before a DocumentRecord exists. A value the parser
/// could not anchor stays null rather than being guessed, and a
/// document that does not look like an EKG at all returns null
/// (it imports as a generic report instead: original stored,
/// full text extracted, no structured fields).
library;

/// The machine-read fields of one EKG report, as parsed. Every
/// field is nullable: absence means "not found in the text",
/// never zero.
class EkgMeasurements {
  const EkgMeasurements({
    this.heartRateBpm,
    this.rhythm,
    this.prIntervalMs,
    this.qrsDurationMs,
    this.qtcIntervalMs,
    this.axisDegrees,
    this.interpretation,
    this.documentDate,
  });

  final int? heartRateBpm;
  final String? rhythm;
  final int? prIntervalMs;
  final int? qrsDurationMs;
  final int? qtcIntervalMs;
  final int? axisDegrees;
  final String? interpretation;
  final DateTime? documentDate;

  bool get hasAnyField =>
      heartRateBpm != null ||
      rhythm != null ||
      prIntervalMs != null ||
      qrsDurationMs != null ||
      qtcIntervalMs != null ||
      axisDegrees != null ||
      interpretation != null;
}

final _hrPattern = RegExp(
  r'(?:ventricular\s+rate|vent\.?\s*rate|heart\s+rate|atrial\s+rate|\bhr\b)'
  r'\s*:?\s*(\d{2,3})\s*(?:bpm|/min)?',
  caseSensitive: false,
);
final _prPattern = RegExp(
  r'(?:p-?r\s+interval|\bpr\b)\s*:?\s*(\d{2,3})\s*ms',
  caseSensitive: false,
);
final _qrsPattern = RegExp(
  r'qrs\s+duration\s*:?\s*(\d{2,3})\s*ms',
  caseSensitive: false,
);
final _qtcPairPattern = RegExp(
  r'qt\s*/\s*qtc\D{0,6}?(\d{2,3})\s*/\s*(\d{2,3})\s*(?:ms)?',
  caseSensitive: false,
);
final _qtcPattern = RegExp(
  r'qtc(?:\s*\([^)]*\))?\s*:?\s*(\d{2,3})\s*ms',
  caseSensitive: false,
);
final _qrsAxisPattern = RegExp(
  r'qrs\s+axis\s*:?\s*(-?\d{1,3})\s*(?:degrees|deg|°)?',
  caseSensitive: false,
);
final _axisPattern = RegExp(
  r'\baxis\s*:?\s*(-?\d{1,3})\s*(?:degrees|deg|°)',
  caseSensitive: false,
);

/// Rhythm phrases, most specific first: the first phrase found in
/// the text is the rhythm, returned as printed.
const _rhythmPhrases = [
  'normal sinus rhythm',
  'sinus bradycardia',
  'sinus tachycardia',
  'sinus arrhythmia',
  'sinus rhythm',
  'atrial fibrillation',
  'atrial flutter',
  'supraventricular tachycardia',
  'junctional rhythm',
  'ventricular paced rhythm',
  'paced rhythm',
];

const _interpretationHeaders = ['interpretation', 'impression', 'conclusion'];

/// Lines that end an interpretation block: sign-offs and the
/// machine's own framing lines.
bool _endsInterpretation(String lower) =>
    lower.startsWith('confirmed') ||
    lower.startsWith('reported by') ||
    lower.startsWith('reviewed by') ||
    lower.startsWith('technician') ||
    lower.startsWith('referred') ||
    lower.startsWith('---') ||
    lower.startsWith('*** end');

/// Parses [lines] (a PDF's extracted text lines) as an EKG report,
/// or returns null when the text does not look like one.
EkgMeasurements? parseEkgReport(List<String> rawLines) {
  final lines = [
    for (final raw in rawLines)
      if (raw.trim().isNotEmpty) raw.trim(),
  ];
  if (lines.isEmpty) return null;
  final joined = lines.join('\n');
  final lower = joined.toLowerCase();

  final looksLikeEkg =
      RegExp(r'\b(ekg|ecg|electrocardiogram)\b').hasMatch(lower) ||
      (lower.contains('qrs duration') &&
          (lower.contains('qtc') || lower.contains('pr interval')));
  if (!looksLikeEkg) return null;

  int? firstInt(RegExp pattern, {int group = 1}) {
    final m = pattern.firstMatch(joined);
    return m == null ? null : int.tryParse(m.group(group)!);
  }

  // QTc: a combined "QT/QTc 380/428" line carries it as the second
  // number; otherwise its own labelled value.
  int? qtc = firstInt(_qtcPattern);
  if (qtc == null) {
    final pair = _qtcPairPattern.firstMatch(joined);
    if (pair != null) qtc = int.tryParse(pair.group(2)!);
  }

  var axis = firstInt(_qrsAxisPattern);
  axis ??= firstInt(_axisPattern);

  return EkgMeasurements(
    heartRateBpm: firstInt(_hrPattern),
    rhythm: _rhythm(lines, lower),
    prIntervalMs: firstInt(_prPattern),
    qrsDurationMs: firstInt(_qrsPattern),
    qtcIntervalMs: qtc,
    axisDegrees: axis,
    interpretation: _interpretation(lines),
    documentDate: _documentDate(lines),
  );
}

/// The rhythm as printed: the first known phrase (most specific
/// first) found in the text, sliced out of its line so the
/// original casing survives.
String? _rhythm(List<String> lines, String lowerJoined) {
  for (final phrase in _rhythmPhrases) {
    final at = lowerJoined.indexOf(phrase);
    if (at < 0) continue;
    // The joined text shares indices with the lowercased copy;
    // slice the same span out of whichever line holds it by
    // searching line by line for a casing-faithful copy.
    for (final line in lines) {
      final idx = line.toLowerCase().indexOf(phrase);
      if (idx >= 0) return line.substring(idx, idx + phrase.length);
    }
    return phrase;
  }
  return null;
}

/// The machine's interpretation statement: the lines under an
/// Interpretation / Impression / Conclusion header, up to a
/// sign-off line. Without a header, falls back to the flagged
/// summary lines machines print (*** ... ***) plus any line
/// carrying a rhythm phrase or an ECG verdict word.
String? _interpretation(List<String> lines) {
  for (var i = 0; i < lines.length; i++) {
    final lower = lines[i].toLowerCase();
    final header = _interpretationHeaders.firstWhere(
      (h) => lower == h || lower == '$h:' || lower.startsWith('$h: '),
      orElse: () => '',
    );
    if (header.isEmpty) continue;
    final collected = <String>[];
    // Text after the colon on the header line itself counts.
    final colon = lines[i].indexOf(':');
    if (colon >= 0 && colon + 1 < lines[i].length) {
      final rest = lines[i].substring(colon + 1).trim();
      if (rest.isNotEmpty) collected.add(rest);
    }
    for (var j = i + 1; j < lines.length && collected.length < 6; j++) {
      final next = lines[j];
      if (_endsInterpretation(next.toLowerCase())) break;
      collected.add(next);
    }
    if (collected.isNotEmpty) return collected.join('\n');
  }
  final flagged = <String>[];
  for (final line in lines) {
    final lower = line.toLowerCase();
    if (line.contains('***') ||
        _rhythmPhrases.any(lower.contains) ||
        lower.contains('normal ecg') ||
        lower.contains('abnormal ecg') ||
        lower.contains('borderline ecg')) {
      flagged.add(line.replaceAll('*', '').trim());
      if (flagged.length >= 4) break;
    }
  }
  if (flagged.isEmpty) return null;
  return flagged.where((l) => l.isNotEmpty).join('\n');
}

final _isoDate = RegExp(r'(\d{4})-(\d{2})-(\d{2})');
final _usDate = RegExp(r'(\d{1,2})/(\d{1,2})/(\d{4})');
final _monthDate = RegExp(
  r'(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)\w*\.?\s+'
  r'(\d{1,2}),?\s+(\d{4})',
  caseSensitive: false,
);
const _monthNumbers = {
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

DateTime? _checkedDate(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  if (year < 1990 || year > 2100) return null;
  return DateTime(year, month, day);
}

DateTime? _dateIn(String text) {
  final iso = _isoDate.firstMatch(text);
  if (iso != null) {
    return _checkedDate(
      int.parse(iso.group(1)!),
      int.parse(iso.group(2)!),
      int.parse(iso.group(3)!),
    );
  }
  final us = _usDate.firstMatch(text);
  if (us != null) {
    return _checkedDate(
      int.parse(us.group(3)!),
      int.parse(us.group(1)!),
      int.parse(us.group(2)!),
    );
  }
  final named = _monthDate.firstMatch(text);
  if (named != null) {
    return _checkedDate(
      int.parse(named.group(3)!),
      _monthNumbers[named.group(1)!.toLowerCase()]!,
      int.parse(named.group(2)!),
    );
  }
  return null;
}

/// The document's own date: prefer a line that labels it (Date,
/// Recorded, Acquired, Study), else the first date anywhere.
DateTime? _documentDate(List<String> lines) {
  for (final line in lines) {
    final lower = line.toLowerCase();
    if (lower.contains('date') ||
        lower.contains('recorded') ||
        lower.contains('acquired') ||
        lower.contains('study')) {
      final date = _dateIn(line);
      if (date != null) return date;
    }
  }
  for (final line in lines) {
    final date = _dateIn(line);
    if (date != null) return date;
  }
  return null;
}
