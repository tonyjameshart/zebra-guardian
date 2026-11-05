/// Generic document import (v17 change set 1): the fall-through
/// path for any care document that is not one of the three named
/// sources. The classifier routes by shape, not by hope:
///
/// - text with a MyChart medications/summary shape goes to the
///   MyChart parsers;
/// - text with the loose pharmacy-sheet shape goes to the pharmacy
///   parser;
/// - an after-visit or discharge summary's medication section is
///   sliced out and run through both medication parsers;
/// - anything else still gets a loose care-team pass (a provider
///   card or a letter usually carries a name with a credential, a
///   specialty, and a phone, with no heading to announce them).
///
/// Everything lands on the same review screen; a document that
/// yields nothing shows the existing "nothing found" state rather
/// than an empty review.
library;

import 'mychart_care_team.dart';
import 'mychart_medications.dart';
import 'pharmacy_medications.dart';

/// What a document's text looks like, for routing.
enum DocumentKind { myChart, pharmacySheet, summary, generic }

final _phone = RegExp(r'\(?\d{3}\)?[\s.-]\d{3}[\s.-]\d{4}');
final _credential = RegExp(
  r',\s*(MD|DO|PhD|RN|NP|DNP|APRN|FNP|PA|PA-C|LCSW|LMFT|RD|PT|OT)\b',
);

/// A line that IS a provider name with a credential ("Robin Demo,
/// MD"), as opposed to a sentence that merely mentions one ("See
/// Dr. Robin Demo, MD in 2 weeks."). The loose care-team pass uses
/// this shape: the line is short, the name comes first, and at most
/// a few characters follow the credential.
final _nameWithCredential = RegExp(
  r"^[^,]{2,40},\s*(MD|DO|PhD|RN|NP|DNP|APRN|FNP|PA|PA-C|LCSW|LMFT|"
  r'RD|PT|OT)\b(.{0,10})$',
);

const _summaryMarkers = {
  'after visit summary',
  'discharge instructions',
  'discharge summary',
  'visit summary',
  'current medications',
  'discharge medications',
  'medications at discharge',
  'home medications',
};

/// Classifies document lines into the route the import takes.
DocumentKind classifyDocument(List<String> rawLines) {
  final lines = [
    for (final raw in rawLines)
      if (raw.trim().isNotEmpty) raw.trim(),
  ];
  final joined = lines.join('\n').toLowerCase();
  if (joined.contains('mychart') ||
      lines.any((l) => l.startsWith('Name: ') && l.contains('PCP:'))) {
    return DocumentKind.myChart;
  }
  var medSectionHits = 0;
  for (final line in lines) {
    if (_summaryMarkers.contains(line.toLowerCase())) medSectionHits++;
  }
  if (medSectionHits > 0) return DocumentKind.summary;
  if (lines.any(
    (l) =>
        l.toLowerCase().startsWith('rx') ||
        (l.toLowerCase().contains('pharmacy') && _phone.hasMatch(l)) ||
        l.toLowerCase().startsWith('qty'),
  )) {
    return DocumentKind.pharmacySheet;
  }
  return DocumentKind.generic;
}

/// Slices a medication section out of a summary-style document:
/// from a section heading ("Current Medications", "Discharge
/// Medications", ...) to the next section heading or the end. The
/// heading is dropped; the parsers do not need it.
List<String> medicationSectionLines(List<String> rawLines) {
  final lines = [
    for (final raw in rawLines)
      if (raw.trim().isNotEmpty) raw.trim(),
  ];
  final start = lines.indexWhere(
    (l) => _summaryMarkers.contains(l.toLowerCase()),
  );
  if (start < 0) return const [];
  final section = <String>[];
  for (var i = start + 1; i < lines.length; i++) {
    final line = lines[i];
    // A new all-caps or title-case section heading ends the slice
    // once at least one medication-looking line was collected.
    if (section.isNotEmpty &&
        line.length > 3 &&
        line == line.toUpperCase() &&
        !RegExp(r'\d').hasMatch(line)) {
      break;
    }
    section.add(line);
  }
  return section;
}

/// Loose care-team extraction for documents with no care-team
/// section: a line carrying a credential starts a member, and the
/// next lines are scanned for a specialty (a short non-phone line)
/// and a phone. Used for provider cards, referral letters, and any
/// document the named parsers do not cover.
List<ParsedCareTeamMember> parseLooseCareTeam(List<String> rawLines) {
  final lines = [
    for (final raw in rawLines)
      if (raw.trim().isNotEmpty) raw.trim(),
  ];
  final members = <ParsedCareTeamMember>[];
  final seen = <String>{};
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (!_nameWithCredential.hasMatch(line)) continue;
    if (!seen.add(line.toLowerCase())) continue;
    var role = '';
    var contact = '';
    for (var j = i + 1; j < lines.length && j <= i + 4; j++) {
      final next = lines[j];
      if (_credential.hasMatch(next)) break;
      if (_phone.hasMatch(next)) {
        contact = _phone.firstMatch(next)!.group(0)!;
      } else if (role.isEmpty && next.length < 60) {
        role = next;
      }
    }
    members.add(
      ParsedCareTeamMember(name: line, role: role, contact: contact),
    );
  }
  return members;
}

/// The pharmacy on a document, as a care-team member with the
/// canonical 'Pharmacy' role: a line naming a pharmacy, plus the
/// phone and address nearest it. Null when the document names no
/// pharmacy.
ParsedCareTeamMember? pharmacyContactFromLines(List<String> rawLines) {
  final lines = [
    for (final raw in rawLines)
      if (raw.trim().isNotEmpty) raw.trim(),
  ];
  for (var i = 0; i < lines.length; i++) {
    final lower = lines[i].toLowerCase();
    if (!lower.contains('pharmacy') && !lower.endsWith(' drug')) {
      continue;
    }
    var phone = '';
    var address = '';
    for (var j = i; j < lines.length && j <= i + 4; j++) {
      if (phone.isEmpty && _phone.hasMatch(lines[j])) {
        phone = _phone.firstMatch(lines[j])!.group(0)!;
      }
      if (address.isEmpty &&
          j != i &&
          RegExp(r'^\d+\s+\w+').hasMatch(lines[j])) {
        address = lines[j];
      }
    }
    final contact = [
      if (phone.isNotEmpty) phone,
      if (address.isNotEmpty) address,
    ].join(' · ');
    return ParsedCareTeamMember(
      name: lines[i],
      role: pharmacyRole,
      contact: contact,
    );
  }
  return null;
}

/// Canonical care-team role for a dispensing pharmacy (v17).
const String pharmacyRole = 'Pharmacy';

/// Runs the right parsers for a generic document and returns what
/// they found, in the shared shapes the review screen consumes.
({List<ParsedMedication> medications, List<ParsedCareTeamMember> careTeam})
parseGenericDocument(List<String> lines) {
  final kind = classifyDocument(lines);
  switch (kind) {
    case DocumentKind.myChart:
      return (
        medications: parseMyChartMedications(lines),
        careTeam: parseMyChartCareTeam(lines),
      );
    case DocumentKind.pharmacySheet:
      final pharmacy = pharmacyContactFromLines(lines);
      return (
        medications: parsePharmacyMedications(lines),
        careTeam: [?pharmacy],
      );
    case DocumentKind.summary:
      final section = medicationSectionLines(lines);
      var meds = parseMyChartMedications(section);
      if (meds.isEmpty) meds = parsePharmacyMedications(section);
      final team = parseMyChartCareTeam(lines);
      final loose = parseLooseCareTeam(lines);
      final seen = team.map((m) => m.name.toLowerCase()).toSet();
      return (
        medications: meds,
        careTeam: [
          ...team,
          for (final m in loose)
            if (!seen.contains(m.name.toLowerCase())) m,
        ],
      );
    case DocumentKind.generic:
      final pharmacy = pharmacyContactFromLines(lines);
      return (
        medications: const [],
        careTeam: [
          ...parseLooseCareTeam(lines),
          ?pharmacy,
        ],
      );
  }
}
