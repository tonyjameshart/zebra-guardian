/// The user's allergy profile: which allergens the label checker and the
/// meal-log warnings should watch for.
///
/// The profile is label information tooling, not a medical record and
/// not medical advice. Verdicts elsewhere in the app are always phrased
/// as "the label says", never "this is safe for you".
library;

/// One allergen the app knows how to detect on a label.
class AllergenDef {
  const AllergenDef({
    required this.key,
    required this.label,
    required this.labelEs,
    required this.keywords,
  });

  /// Stable key stored in the profile and produced by label parsing
  /// (e.g. the Open Food Facts allergen tag mapping).
  final String key;

  /// Display name, e.g. "Tree nuts".
  final String label;

  /// Spanish display name, e.g. "Frutos secos". Display only: keys
  /// and stored data stay canonical English.
  final String labelEs;

  /// The display name in the requested language.
  String labelFor(bool spanish) => spanish ? labelEs : label;

  /// Ingredient words that indicate this allergen. Matched on word
  /// boundaries against lowercased ingredient text, so "egg" does not
  /// fire on "eggplant".
  final List<String> keywords;
}

/// The built-in allergen catalog. Open Food Facts reports most of these
/// as structured allergen tags; wheat has no tag of its own (it sits
/// under gluten), so wheat detection leans on ingredient keywords.
const List<AllergenDef> allergenCatalog = [
  AllergenDef(
    key: 'gluten',
    label: 'Gluten',
    labelEs: 'Gluten',
    keywords: ['gluten'],
  ),
  AllergenDef(
    key: 'wheat',
    label: 'Wheat',
    labelEs: 'Trigo',
    keywords: ['wheat'],
  ),
  AllergenDef(
    key: 'milk',
    label: 'Milk',
    labelEs: 'Leche',
    keywords: ['milk', 'lactose', 'whey', 'casein', 'caseinate'],
  ),
  AllergenDef(
    key: 'egg',
    label: 'Egg',
    labelEs: 'Huevo',
    keywords: ['egg', 'eggs', 'albumen', 'lysozyme', 'mayonnaise'],
  ),
  AllergenDef(
    key: 'peanut',
    label: 'Peanut',
    labelEs: 'Maní',
    keywords: ['peanut', 'peanuts', 'arachis'],
  ),
  AllergenDef(
    key: 'tree_nuts',
    label: 'Tree nuts',
    labelEs: 'Frutos secos',
    keywords: [
      'almond',
      'almonds',
      'cashew',
      'cashews',
      'hazelnut',
      'hazelnuts',
      'walnut',
      'walnuts',
      'pecan',
      'pecans',
      'pistachio',
      'pistachios',
      'macadamia',
      'brazil nut',
      'chestnut',
      'chestnuts',
      'pine nut',
      'pine nuts',
    ],
  ),
  AllergenDef(
    key: 'soy',
    label: 'Soy',
    labelEs: 'Soja',
    keywords: ['soy', 'soya', 'tofu', 'edamame', 'soybean', 'soybeans'],
  ),
  AllergenDef(
    key: 'fish',
    label: 'Fish',
    labelEs: 'Pescado',
    keywords: ['fish', 'anchovy', 'anchovies'],
  ),
  AllergenDef(
    key: 'shellfish',
    label: 'Shellfish',
    labelEs: 'Mariscos',
    keywords: [
      'shrimp',
      'crab',
      'lobster',
      'prawn',
      'prawns',
      'clam',
      'clams',
      'mussel',
      'mussels',
      'oyster',
      'oysters',
      'scallop',
      'scallops',
      'squid',
      'crustacean',
      'crustaceans',
      'mollusc',
      'molluscs',
    ],
  ),
  AllergenDef(
    key: 'sesame',
    label: 'Sesame',
    labelEs: 'Sésamo',
    keywords: ['sesame', 'tahini'],
  ),
];

AllergenDef? allergenByKey(String key) {
  for (final def in allergenCatalog) {
    if (def.key == key) return def;
  }
  return null;
}

/// Spanish display for an English allergen display label, shared
/// by the scanner (whose engine labels are canonical English
/// display data, including plural forms) and any other surface
/// that holds a label rather than a catalog key. Unknown labels
/// (custom allergens, in the patient's own words) pass through
/// unchanged.
String spanishAllergenLabel(String englishLabel) =>
    allergenLabelsEs[englishLabel] ?? englishLabel;

/// English display label to Spanish display label for the catalog
/// allergens, including the plural forms the verdict engine can
/// produce.
const Map<String, String> allergenLabelsEs = {
  'Gluten': 'Gluten',
  'Wheat': 'Trigo',
  'Milk': 'Leche',
  'Egg': 'Huevo',
  'Eggs': 'Huevo',
  'Peanut': 'Maní',
  'Peanuts': 'Maní',
  'Tree nuts': 'Frutos secos',
  'Soy': 'Soja',
  'Fish': 'Pescado',
  'Shellfish': 'Mariscos',
  'Sesame': 'Sésamo',
};

/// Finds which of [keywords] appear in [text] on word boundaries.
/// Returns the matched keyword strings, in catalog order.
List<String> matchingKeywords(String text, List<String> keywords) {
  final haystack = text.toLowerCase();
  final hits = <String>[];
  for (final keyword in keywords) {
    final pattern = RegExp(r'\b' + RegExp.escape(keyword) + r'\b');
    if (pattern.hasMatch(haystack)) hits.add(keyword);
  }
  return hits;
}

/// The user's stored profile: a condition pack plus the allergens to
/// watch. Stored locally in the encrypted store; never leaves the
/// device.
class AllergyProfile {
  const AllergyProfile({
    required this.packId,
    required this.allergenKeys,
    required this.customAllergens,
  });

  /// The celiac default: gluten and wheat watched from first run.
  factory AllergyProfile.defaults() => const AllergyProfile(
        packId: 'celiac',
        allergenKeys: {'gluten', 'wheat'},
        customAllergens: [],
      );

  final String packId;

  /// Keys into [allergenCatalog].
  final Set<String> allergenKeys;

  /// Free-text allergens the user added (matched as ingredient phrases).
  final List<String> customAllergens;

  /// The catalog defs currently switched on, in catalog order.
  List<AllergenDef> get activeDefs => [
        for (final def in allergenCatalog)
          if (allergenKeys.contains(def.key)) def,
      ];

  AllergyProfile copyWith({
    String? packId,
    Set<String>? allergenKeys,
    List<String>? customAllergens,
  }) =>
      AllergyProfile(
        packId: packId ?? this.packId,
        allergenKeys: allergenKeys ?? this.allergenKeys,
        customAllergens: customAllergens ?? this.customAllergens,
      );

  Map<String, dynamic> toJson() => {
        'packId': packId,
        'allergenKeys': allergenKeys.toList(),
        'customAllergens': customAllergens,
      };

  factory AllergyProfile.fromJson(Map<String, dynamic> json) =>
      AllergyProfile(
        packId: (json['packId'] as String?) ?? 'celiac',
        allergenKeys:
            ((json['allergenKeys'] as List?) ?? const []).cast<String>().toSet(),
        customAllergens:
            ((json['customAllergens'] as List?) ?? const []).cast<String>(),
      );
}
