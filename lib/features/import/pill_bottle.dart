/// Pill-bottle label parsing (v17 change set 1): the highest-value
/// capture path in the app, because the bottle is the one document
/// every patient definitely has. Input is the stitched OCR lines of
/// 2-3 photos taken around the bottle; output is a medication in the
/// shared [ParsedMedication] shape, the pharmacy as a care-team
/// candidate, and a weak-parse flag the review screen surfaces as
/// "Check this one".
///
/// PATIENT-NAME RULE (hard principle): a bottle label prints the
/// patient's name, and that name is never kept. Lines that carry it
/// (a "For:" line, a DOB line, a name-and-date header line) are
/// removed before any other processing, and nothing downstream ever
/// sees them. The rest of the label is medication data the patient
/// is choosing to import; the name is not data, it is print layout.
library;

import '../../features/medications/medication_schedule.dart';
import 'mychart_medications.dart';
import 'sig_times.dart';

class BottleLabelResult {
  const BottleLabelResult({
    required this.medication,
    required this.pharmacyName,
    required this.pharmacyPhone,
    required this.pharmacyAddress,
    required this.quantity,
    required this.refills,
    required this.weak,
  });

  final ParsedMedication medication;

  /// The dispensing pharmacy, for the care-team side of the import.
  final String pharmacyName;
  final String pharmacyPhone;
  final String pharmacyAddress;
  final String quantity;
  final String refills;

  /// True when the parse could not anchor on the drug heading, a
  /// strength, or a sig: the review screen flags the row "Check
  /// this one" and sorts it first.
  final bool weak;
}

final _strength = RegExp(
  r'\d+(?:\.\d+)?(?:\s*[-/]\s*\d+(?:\.\d+)?)?\s*'
  r'(?:mg|mcg|meq|ml|units?|%|g)\b',
  caseSensitive: false,
);

final _formWord = RegExp(
  r'\b(tablets?|capsules?|tab|caps|inhaler|injection|injector|'
  r'solution|suspension|cream|ointment|patch|spray|drops|pen|'
  r'syringe|suppository|powder|liquid|aerosol|lozenges?)\b',
  caseSensitive: false,
);

final _sigStart = RegExp(
  r'^(take|inhale|apply|use|inject|chew|dissolve|place)\b',
  caseSensitive: false,
);

final _phone = RegExp(r'\(?\d{3}\)?[\s.-]\d{3}[\s.-]\d{4}');
final _dateLike = RegExp(r'\b\d{1,2}[/-]\d{1,2}[/-]\d{2,4}\b');

/// Lines that exist only to name the patient, plus the fill-data
/// lines that belong to the label's bookkeeping rather than to the
/// medication. Removed up front; the patient-name lines are the
/// reason this pass exists and runs first.
bool _isPatientOrBookkeepingLine(String line) {
  final lower = line.toLowerCase();
  if (lower.startsWith('for:') || lower.startsWith('for ')) return true;
  if (lower.contains('date of birth') || lower.startsWith('dob')) {
    return true;
  }
  if (lower.startsWith('patient')) return true;
  if (lower.startsWith('rx#') ||
      lower.startsWith('rx #') ||
      RegExp(r'^rx[:\s#]').hasMatch(lower)) {
    return true;
  }
  if (lower.startsWith('fill date') ||
      lower.startsWith('filled') ||
      lower.startsWith('refill date')) {
    return true;
  }
  if (lower.startsWith('mfg') || lower.startsWith('manufacturer')) {
    return true;
  }
  if (lower.startsWith('ndc')) return true;
  // A line that is only a date (discard-after with no label text).
  if (_dateLike.hasMatch(line) && line.replaceAll(_dateLike, '').trim().length < 4) {
    return true;
  }
  return false;
}

/// An all-caps name line: two or more words, letters and spaces
/// only, no digits. Bottle labels print the patient's name this way
/// on its own line; a pharmacy line in the same style would name
/// the business, so lines carrying a business word are exempt.
bool _isAllCapsNameLine(String line) {
  if (line.length < 5 || line != line.toUpperCase()) return false;
  if (!RegExp(r"^[A-Z][A-Z .'-]+$").hasMatch(line)) return false;
  if (line.trim().split(RegExp(r'\s+')).length < 2) return false;
  final lower = line.toLowerCase();
  for (final word in ['pharmacy', 'drug', 'store', 'health', 'care']) {
    if (lower.contains(word)) return false;
  }
  return true;
}

/// Parses stitched bottle-label lines. [lines] may come from several
/// photos concatenated in shooting order; near-duplicate lines from
/// overlapping shots are collapsed first.
BottleLabelResult parsePillBottleLabel(List<String> rawLines) {
  // Collapse exact/near duplicates from overlapping shots.
  final seen = <String>{};
  final collapsed = <String>[];
  for (final raw in rawLines) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    if (!seen.add(line.toLowerCase())) continue;
    collapsed.add(line);
  }

  // Drug heading: the first line carrying a strength. Bottle labels
  // also print abbreviated forms (TAB/CAPS), which _formWord covers.
  var headingIndex = -1;
  for (var i = 0; i < collapsed.length; i++) {
    if (_strength.hasMatch(collapsed[i])) {
      headingIndex = i;
      break;
    }
  }

  // Drop the patient-name and bookkeeping lines before anything
  // else looks at the text: the explicit patterns, plus an all-caps
  // name line printed before the drug heading.
  final lines = <String>[];
  for (var i = 0; i < collapsed.length; i++) {
    final line = collapsed[i];
    if (_isPatientOrBookkeepingLine(line)) continue;
    if (headingIndex >= 0 && i < headingIndex && _isAllCapsNameLine(line)) {
      continue;
    }
    lines.add(line);
  }
  headingIndex = headingIndex < 0
      ? -1
      : lines.indexWhere((l) => _strength.hasMatch(l));

  String heading = '';
  String sig = '';
  var prescriber = '';
  var quantity = '';
  var refills = '';
  final pharmacyLines = <String>[];

  final qtyMatch = RegExp(r'qty[:\s]*(\d+)', caseSensitive: false);
  final refillMatch = RegExp(
    r'refills?[:\s]*(\d+)',
    caseSensitive: false,
  );
  final discardMatch = RegExp(
    r'discard (?:after|by)[:\s]*',
    caseSensitive: false,
  );

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final lower = line.toLowerCase();
    if (i == headingIndex) {
      heading = line;
      continue;
    }
    if (discardMatch.hasMatch(line)) continue;
    final qty = qtyMatch.firstMatch(line);
    if (qty != null && quantity.isEmpty) quantity = qty.group(1)!;
    final refill = refillMatch.firstMatch(line);
    if (refill != null && refills.isEmpty) refills = refill.group(1)!;
    if (lower.startsWith('dr.') ||
        lower.startsWith('prescriber') ||
        lower.startsWith('prescribed by')) {
      prescriber = line
          .replaceFirst(
            RegExp(r'^(dr\.|prescriber:?|prescribed by)\s*', caseSensitive: false),
            '',
          )
          .trim();
      continue;
    }
    if (_sigStart.hasMatch(line) ||
        (sig.isNotEmpty && !sig.endsWith('.'))) {
      sig = sig.isEmpty ? line : '$sig $line';
      continue;
    }
    if (i != headingIndex) pharmacyLines.add(line);
  }

  // Pharmacy: the line naming the pharmacy (contains "Pharmacy" or a
  // known chain shape), with phone and address from their own lines.
  var pharmacyName = '';
  var pharmacyPhone = '';
  var pharmacyAddress = '';
  for (final line in pharmacyLines) {
    if (pharmacyPhone.isEmpty && _phone.hasMatch(line)) {
      pharmacyPhone = _phone.firstMatch(line)!.group(0)!;
    }
    if (pharmacyName.isEmpty &&
        (line.toLowerCase().contains('pharmacy') ||
            line.toLowerCase().contains('drug'))) {
      pharmacyName = line;
      continue;
    }
    if (pharmacyAddress.isEmpty &&
        RegExp(r'^\d+\s+\w+').hasMatch(line) &&
        (line.contains(',') || line.toLowerCase().contains('ave') ||
            line.toLowerCase().contains('st') ||
            line.toLowerCase().contains('rd') ||
            line.toLowerCase().contains('blvd'))) {
      pharmacyAddress = line;
    }
  }

  // Build the medication in the shared shape.
  final strengthMatch = heading.isEmpty ? null : _strength.firstMatch(heading);
  final name = strengthMatch == null
      ? heading
      : heading.substring(0, strengthMatch.start).trim().replaceAll(
            RegExp(r'[,(]+$'),
            '',
          );
  final strengthPart =
      strengthMatch == null ? '' : heading.substring(strengthMatch.start).trim();
  final medication = ParsedMedication(
    name: name.isEmpty ? heading : name,
    heading: heading,
    dose: sig.isNotEmpty ? sig : strengthPart,
    sig: sig,
    times: sigToTimes(sig),
    asNeeded: sig.toLowerCase().contains('as needed'),
    prescriber: prescriber.isEmpty ? null : prescriber,
  );

  final weak = heading.isEmpty ||
      strengthMatch == null ||
      sig.isEmpty ||
      !_formWord.hasMatch(heading);

  return BottleLabelResult(
    medication: medication,
    pharmacyName: pharmacyName,
    pharmacyPhone: pharmacyPhone,
    pharmacyAddress: pharmacyAddress,
    quantity: quantity,
    refills: refills,
    weak: weak,
  );
}

/// Matches a parsed bottle drug name against the user's schedules
/// (dose-by-bottle, change set 2). A match is name containment in
/// either direction on the normalized name, so "Lisinopril" on the
/// label matches the schedule "Lisinopril 10 mg" and the reverse.
/// Returns every candidate; the caller decides what one strong
/// match versus ambiguity means.
List<MedicationSchedule> matchScheduleByName(
  String drugName,
  List<MedicationSchedule> schedules,
) {
  String norm(String s) => s.toLowerCase().replaceAll(
        RegExp(r'[^a-z0-9 ]'),
        ' ',
      ).replaceAll(RegExp(r'\s+'), ' ').trim();
  final needle = norm(drugName);
  if (needle.isEmpty) return const [];
  return [
    for (final schedule in schedules)
      if (norm(schedule.name).contains(needle) ||
          needle.contains(norm(schedule.name)))
        schedule,
  ];
}
