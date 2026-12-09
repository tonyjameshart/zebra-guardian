/// One upcoming (or past) care appointment (owner request,
/// 2026-12-09): who it is with, when, where, and anything to
/// bring up. Stored only in the encrypted on-device store, like
/// the care team it usually points at.
class Appointment {
  const Appointment({
    required this.id,
    required this.title,
    required this.providerName,
    required this.startsAt,
    required this.location,
    required this.notes,
    required this.createdAt,
  });

  final String id;

  /// What the visit is for ('Echo', 'Follow-up', ...). May be ''.
  final String title;

  /// Who it is with, as the user typed or picked it. A data value,
  /// displayed as stored in both languages.
  final String providerName;

  final DateTime startsAt;
  final String location;
  final String notes;
  final DateTime createdAt;

  bool isUpcoming(DateTime now) => !startsAt.isBefore(now);

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'providerName': providerName,
    'startsAt': startsAt.toUtc().toIso8601String(),
    'location': location,
    'notes': notes,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
    id: json['id'] as String,
    title: (json['title'] as String?) ?? '',
    providerName: (json['providerName'] as String?) ?? '',
    startsAt: DateTime.parse(json['startsAt'] as String),
    location: (json['location'] as String?) ?? '',
    notes: (json['notes'] as String?) ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
