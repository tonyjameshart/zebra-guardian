/// Body-system filter + symptom-group migration (v48, Tony).
///
/// Merge ruling: Stripe (condition) packs are the only pack/group
/// surface. The old ready-made symptom groups no longer have
/// their own page; inside the symptom picker the user filters
/// the active Stripe packs' symptoms by body system instead.
/// Nothing the user set up is lost: added condition groups
/// migrate to the matching Stripe pack being switched on, and
/// custom groups, pins, hidden symptoms and renames carry into
/// the picker (see SymptomLogPage).
library;

class BodySystem {
  const BodySystem(this.id, this.nameEn, this.nameEs);
  final String id;
  final String nameEn;
  final String nameEs;
  String name(bool es) => es ? nameEs : nameEn;
}

const List<BodySystem> kBodySystems = [
  BodySystem('all', 'All systems', 'Todos los sistemas'),
  BodySystem('gi', 'Gut & digestion', 'Intestino y digestión'),
  BodySystem(
    'pain',
    'Pain, muscle & joints',
    'Dolor, músculo y articulaciones',
  ),
  BodySystem('neuro', 'Head, nerves & senses', 'Cabeza, nervios y sentidos'),
  BodySystem('heart_lungs', 'Heart & lungs', 'Corazón y pulmones'),
  BodySystem('skin_allergy', 'Skin & allergy', 'Piel y alergia'),
  BodySystem('energy_sleep', 'Energy & sleep', 'Energía y sueño'),
  BodySystem('mood_mind', 'Mood & mind', 'Ánimo y mente'),
  BodySystem('immune', 'Immune & infection', 'Inmune e infección'),
  BodySystem('pelvic_urinary', 'Pelvic & urinary', 'Pélvico y urinario'),
  BodySystem('other', 'Other', 'Otro'),
];

/// Keyword classification of a canonical symptom into one body
/// system. Display/filter only: stored values never change, and
/// an unclassified symptom lands in Other, never hidden.
String bodySystemForSymptom(String canonical) {
  final s = canonical.toLowerCase();
  bool has(List<String> words) => words.any(s.contains);
  if (has([
    'abdominal',
    'bloat',
    'diarrhea',
    'constipation',
    'nausea',
    'vomit',
    'reflux',
    'bowel',
    'gut',
    'stomach',
    'early fullness',
    'gluten',
    'urgency',
    'mouth sore',
  ])) {
    return 'gi';
  }
  if (has([
    'pelvic',
    'menstrual',
    'period',
    'bladder',
    'urination',
    'urinary',
  ])) {
    return 'pelvic_urinary';
  }
  if (has([
    'rash',
    'hives',
    'itch',
    'flush',
    'skin',
    'dermatitis',
    'eczema',
    'acne',
    'swelling',
    'angioedema',
  ])) {
    return 'skin_allergy';
  }
  if (has([
    'palpitation',
    'heartbeat',
    'heart',
    'breath',
    'chest',
    'cough',
    'congestion',
    'faint',
    'dizz',
    'lightheaded',
    'blood pressure',
  ])) {
    return 'heart_lungs';
  }
  if (has([
    'headache',
    'migraine',
    'brain fog',
    'tingling',
    'numbness',
    'weakness',
    'vision',
    'aura',
    'sensitivity',
    'seizure',
    'tremor',
    'focusing',
  ])) {
    return 'neuro';
  }
  if (has(['anxiety', 'mood', 'irritab', 'depress', 'panic'])) {
    return 'mood_mind';
  }
  if (has([
    'fatigue',
    'sleep',
    'insomnia',
    'sleepiness',
    'post-exertional',
    'malaise',
    'energy',
  ])) {
    return 'energy_sleep';
  }
  if (has(['fever', 'infection', 'sore throat', 'cold', 'flu', 'sinus'])) {
    return 'immune';
  }
  if (has([
    'pain',
    'muscle',
    'joint',
    'back',
    'neck',
    'stiffness',
    'subluxation',
    'sprain',
    'cramp',
  ])) {
    return 'pain';
  }
  return 'other';
}

List<String> filterByBodySystem(List<String> symptoms, String systemId) {
  if (systemId == 'all') return symptoms;
  return [
    for (final s in symptoms)
      if (bodySystemForSymptom(s) == systemId) s,
  ];
}

/// Old ready-made symptom-group id -> Stripe pack id, where a
/// pack exists. Groups with no pack (everyday sets, fibro,
/// lupus, ...) keep their symptoms reachable through the body
/// system filter and the user's pins/custom groups; no symptom
/// vocabulary is deleted.
const Map<String, String> kGroupToStripePack = {
  'celiac': 'celiac',
  'pots': 'pots',
  'mcas': 'mcas',
  'cvid': 'cvid',
  'yao': 'yao',
  'long_covid': 'long_covid',
  'heds': 'eds',
};

/// Active pack ids after migrating the user's added groups:
/// union, never removal, so migration cannot lose a pack the
/// user already had on.
Set<String> migratedActivePackIds(
  Set<String> activePackIds,
  Iterable<String> addedGroupIds,
) {
  return {
    ...activePackIds,
    for (final g in addedGroupIds)
      if (kGroupToStripePack[g] != null) kGroupToStripePack[g]!,
  };
}
