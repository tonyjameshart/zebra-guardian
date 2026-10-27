/// Groups a free-text symptom label into a broad category used by reports
/// and flare cards.
///
/// Deliberate improvement over GG_PRO: matching there was exact and
/// case-sensitive, so "bloating" and "Bloating" landed in different buckets
/// and most real-world labels fell through to "other". This version matches
/// case-insensitively on substrings, so the labels people actually type get
/// categorized.
class SymptomCategorizer {
  static const Map<String, List<String>> _keywords = {
    'gastrointestinal': [
      'bloat',
      'abdominal',
      'stomach',
      'diarrhea',
      'constipation',
      'nausea',
      'vomit',
      'bowel',
      'gas',
      'cramp',
      'reflux',
      'heartburn',
    ],
    'pain': [
      'pain',
      'ache',
      'headache',
      'migraine',
      'joint',
      'muscle',
      'back',
      'neck',
    ],
    'energy': ['fatigue', 'tired', 'exhaust', 'lethargy', 'weakness'],
    'skin': ['rash', 'itch', 'hives', 'eczema', 'skin', 'swelling'],
    'neurological': ['brain fog', 'fog', 'dizz', 'memory', 'numb', 'tingl'],
    'mood': ['anxiety', 'anxious', 'depress', 'mood', 'irritab', 'stress'],
  };

  String categorize(String symptom) {
    final lower = symptom.toLowerCase();
    for (final entry in _keywords.entries) {
      if (entry.value.any(lower.contains)) return entry.key;
    }
    return 'other';
  }
}
