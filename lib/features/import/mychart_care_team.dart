/// Parses care team data out of the text lines of a MyChart printout
/// (v16 change set 3): who provides the patient's care, with role or
/// specialty and any contact detail the export carries.
///
/// Where the data lives depends on the print type, and this parser
/// covers the places MyChart prints put it:
///
/// - A Medications print has no care-team section at all. Its care
///   team data is the PCP named in the page header line (the PCP
///   field of the Name / DOB / MRN header) and the prescriber on
///   each medication's "Approved by" detail line.
/// - Summary-style prints (Health Summary, After Visit Summary) add
///   a "Care Team" section: a provider line carrying a credential
///   after the name, followed by role/specialty lines and sometimes
///   a phone number.
///
/// Pure function over lines, fixture-testable like the medications
/// parser. Roles assigned here are canonical data values
/// ([pcpRole], [prescriberRole], [pharmacyRole], or the specialty text
/// as printed).
library;

/// Canonical role for the provider named as PCP in the print header.
const String pcpRole = 'Primary care provider';

/// Canonical role for a provider known only as a medication's
/// prescriber.
const String prescriberRole = 'Prescriber';

/// Canonical role for a dispensing pharmacy (v17).
const String pharmacyRole = 'Pharmacy';

class ParsedCareTeamMember {
  const ParsedCareTeamMember({
    required this.name,
    required this.role,
    required this.contact,
  });

  final String name;
  final String role;
  final String contact;
}

final _phoneLine = RegExp(r'^\d{3}-\d{3}-\d{4}$');
final _credential = RegExp(
  r',\s*(MD|DO|PhD|RN|NP|DNP|APRN|FNP|PA|PA-C|LCSW|LMFT|RD|PT|OT)\b',
);

const _sectionStops = {
  'Medications',
  'Current Medications',
  'Personal Notes About My Medications',
  'Allergies',
  'Problem List',
  'Visit Information',
  'Immunizations',
  'Lab Results',
  'Procedures',
};

bool _isCareTeamHeading(String line) =>
    line == 'Care Team' ||
    line == 'Your Care Team' ||
    line == 'My Care Team' ||
    line == 'Care Team Members';

/// The prescriber names on "Approved by" detail lines, in both the
/// inline form ("Approved by X, MD") and the two-line label/value
/// form the portal layout uses.
List<String> _approvedByNames(List<String> lines) {
  final names = <String>[];
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (line == 'Approved by') {
      if (i + 1 < lines.length) names.add(lines[i + 1]);
    } else if (line.startsWith('Approved by ')) {
      names.add(
        line.substring('Approved by '.length).split(' Quantity ').first.trim(),
      );
    }
  }
  return names;
}

/// Parses extracted text lines into care team members. Returns an
/// empty list when the document carries no care team data.
List<ParsedCareTeamMember> parseMyChartCareTeam(List<String> rawLines) {
  final lines = [
    for (final raw in rawLines)
      if (raw.trim().isNotEmpty) raw.trim(),
  ];
  final members = <ParsedCareTeamMember>[];
  final seen = <String>{};

  void add(String name, String role, String contact) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    if (!seen.add(clean.toLowerCase())) return;
    members.add(
      ParsedCareTeamMember(name: clean, role: role, contact: contact),
    );
  }

  // 1. The PCP in the page header line.
  for (final line in lines) {
    if (!line.startsWith('Name: ')) continue;
    final pcpAt = line.indexOf('PCP:');
    if (pcpAt < 0) continue;
    var pcp = line.substring(pcpAt + 'PCP:'.length).trim();
    final bar = pcp.indexOf('|');
    if (bar >= 0) pcp = pcp.substring(0, bar).trim();
    add(pcp, pcpRole, '');
  }

  // 2. A "Care Team" section, when the print type carries one:
  //    a credential line starts a member; following lines are the
  //    role/specialty and an optional phone, until the next member
  //    or the section ends.
  var inSection = false;
  String? pendingName;
  var pendingRole = '';
  var pendingContact = '';

  void flushSection() {
    if (pendingName != null) {
      add(pendingName!, pendingRole, pendingContact);
    }
    pendingName = null;
    pendingRole = '';
    pendingContact = '';
  }

  for (final line in lines) {
    if (_isCareTeamHeading(line)) {
      inSection = true;
      continue;
    }
    if (!inSection) continue;
    if (_sectionStops.contains(line)) {
      flushSection();
      inSection = false;
      continue;
    }
    if (_credential.hasMatch(line)) {
      flushSection();
      pendingName = line;
      continue;
    }
    if (pendingName == null) continue;
    if (_phoneLine.hasMatch(line)) {
      pendingContact = line;
    } else if (pendingRole.isEmpty) {
      pendingRole = line;
    }
  }
  flushSection();

  // 3. Prescribers from the medication detail lines, for anyone not
  //    already found above.
  for (final name in _approvedByNames(lines)) {
    add(name, prescriberRole, '');
  }

  return members;
}
