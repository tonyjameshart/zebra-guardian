import '../../core/models/allergy_profile.dart';
import '../../core/models/product.dart';

/// The three label-information verdicts. Deliberately NOT "safe /
/// unsafe": the engine reports what the label data says, and missing
/// data lands on caution, never on the clean verdict.
enum VerdictLevel { contains, caution, noListedFound }

/// One allergen that matched, and how.
class AllergenMatch {
  const AllergenMatch({
    required this.allergenLabel,
    required this.matchedTerms,
    required this.source,
  });

  /// Display name of the allergen, e.g. "Wheat" or the custom entry.
  final String allergenLabel;

  /// The ingredient words that matched (empty for tag-only matches).
  final List<String> matchedTerms;

  /// 'allergens list' or 'ingredients'.
  final String source;
}

class Verdict {
  const Verdict({
    required this.level,
    required this.matches,
    required this.cautions,
  });

  final VerdictLevel level;

  /// Allergens confirmed present by the label data.
  final List<AllergenMatch> matches;

  /// Human-readable reasons to double-check the physical label.
  final List<String> cautions;

  bool containsAny(Set<String> labels) =>
      matches.any((m) => labels.contains(m.allergenLabel));

  String get headline {
    switch (level) {
      case VerdictLevel.contains:
        final names = matches.map((m) => m.allergenLabel).join(', ');
        return 'Contains: $names';
      case VerdictLevel.caution:
        return 'Caution: check the label';
      case VerdictLevel.noListedFound:
        return 'No listed allergens found on the label data';
    }
  }
}

/// Compares label data against the user's allergy profile. Pure Dart,
/// deterministic, no I/O: fully unit-testable.
///
/// Rules:
/// - A structured allergen tag for a watched allergen, or one of its
///   ingredient keywords in the ingredient list, means "contains".
/// - Traces / may-contain data for a watched allergen means caution.
/// - Missing ingredient text, or no allergen declaration at all,
///   means caution. Absent data never produces the clean verdict.
class VerdictEngine {
  const VerdictEngine();

  static const String disclaimer =
      'This is label information only, from the data source shown. '
      'Label data can be incomplete or out of date, and recipes change. '
      'Always check the physical package before you eat.';

  Verdict evaluate(LabelData label, AllergyProfile profile) {
    final matches = <AllergenMatch>[];
    final cautions = <String>[];

    for (final def in profile.activeDefs) {
      if (label.allergenKeys.contains(def.key)) {
        matches.add(AllergenMatch(
          allergenLabel: def.label,
          matchedTerms: const [],
          source: 'allergens list',
        ));
        continue;
      }
      final terms = matchingKeywords(label.ingredientsText, def.keywords);
      if (terms.isNotEmpty) {
        matches.add(AllergenMatch(
          allergenLabel: def.label,
          matchedTerms: terms,
          source: 'ingredients',
        ));
        continue;
      }
      if (label.traceKeys.contains(def.key)) {
        cautions.add(
          'The label data lists possible traces of ${def.label.toLowerCase()}.',
        );
      }
    }

    for (final custom in profile.customAllergens) {
      final trimmed = custom.trim();
      if (trimmed.isEmpty) continue;
      final terms = matchingKeywords(label.ingredientsText, [trimmed.toLowerCase()]);
      if (terms.isNotEmpty) {
        matches.add(AllergenMatch(
          allergenLabel: trimmed,
          matchedTerms: terms,
          source: 'ingredients',
        ));
      }
    }

    if (label.ingredientsText.trim().isEmpty) {
      cautions.add('The data source lists no ingredients for this product.');
    }
    if (!label.hasAllergenData) {
      cautions.add('The data source gives no allergen declaration.');
    }

    final level = matches.isNotEmpty
        ? VerdictLevel.contains
        : cautions.isNotEmpty
            ? VerdictLevel.caution
            : VerdictLevel.noListedFound;
    return Verdict(level: level, matches: matches, cautions: cautions);
  }

  /// Ingredient words from the profile that appear in free text (used
  /// for the meal-log heads-up). Returns display labels.
  List<String> profileLabelsIn(String text, AllergyProfile profile) {
    final labels = <String>[];
    for (final def in profile.activeDefs) {
      if (matchingKeywords(text, def.keywords).isNotEmpty) {
        labels.add(def.label);
      }
    }
    for (final custom in profile.customAllergens) {
      final trimmed = custom.trim();
      if (trimmed.isNotEmpty &&
          matchingKeywords(text, [trimmed.toLowerCase()]).isNotEmpty) {
        labels.add(trimmed);
      }
    }
    return labels;
  }

  /// Every matched ingredient word for a verdict, for highlighting.
  List<String> matchedTerms(Verdict verdict) =>
      [for (final m in verdict.matches) ...m.matchedTerms];
}
