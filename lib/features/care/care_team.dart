/// One member of the user's care team (v16 change set 3): a provider
/// imported from a MyChart printout, with the role or specialty and
/// any contact detail the export carried. Stored only in the
/// encrypted on-device store.
class CareTeamMember {
  const CareTeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.contact,
    required this.createdAt,
  });

  final String id;
  final String name;

  /// Role or specialty as the export stated it ('Primary care
  /// provider', 'Prescriber', a specialty, ...). A data value, not
  /// UI vocabulary: it displays as stored in both languages, with
  /// the two parser-assigned roles getting display labels through
  /// the string table (the Care page maps them to display labels).
  final String role;

  /// Contact detail the export carried (a phone number in
  /// practice), or '' when it carried none.
  final String contact;

  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'contact': contact,
        'createdAt': createdAt.toUtc().toIso8601String(),
      };

  factory CareTeamMember.fromJson(Map<String, dynamic> json) =>
      CareTeamMember(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? '',
        role: (json['role'] as String?) ?? '',
        contact: (json['contact'] as String?) ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
