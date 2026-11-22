import 'package:flutter/widgets.dart';

import '../../core/models/allergy_profile.dart';
import '../../core/models/product.dart';
import '../../l10n/app_language.dart';
import 'verdict_engine.dart';

/// Why-this-verdict (v17 change set 4): the structured facts behind
/// a verdict, computed deterministically from the same inputs the
/// engine used. The verdict card keeps its short form; this is the
/// shown work behind it, one plain fact per line:
///
/// - which allergens matched, and from which part of the label data
///   (the declared allergen list, or the ingredients text);
/// - which allergens only appear as possible traces;
/// - what could NOT be checked because the data was missing (no
///   ingredients list, no allergen declaration);
/// - on a clean verdict, what was checked and not found;
/// - how old the label data is, and that the source carries no
///   gluten-free certification information.
///
/// Nothing here is generated or inferred: every fact is a direct
/// restatement of an engine input or output. Rendering goes through
/// the string table, so the facts speak the app language while the
/// underlying data stays canonical.
enum ProvenanceFactKind {
  matchedAllergenList,
  matchedIngredients,
  traceCaution,
  noIngredients,
  noDeclaration,
  checkedNotFound,
  dataAge,
  certificationUnknown,
}

class ProvenanceFact {
  const ProvenanceFact(this.kind, {this.allergenLabel = '', this.age});

  final ProvenanceFactKind kind;

  /// Canonical English allergen label for the allergen facts.
  final String allergenLabel;

  /// Age of the label data for the dataAge fact.
  final Duration? age;
}

/// Builds the fact list for [verdict] from the exact inputs it was
/// computed from. Order is reading order: matches first, then
/// traces, then the gaps, then the checks that came back clean, then
/// the data's age and certification state.
List<ProvenanceFact> buildProvenanceFacts({
  required Verdict verdict,
  required LabelData label,
  required AllergyProfile profile,
  required DateTime fetchedAt,
  DateTime? now,
}) {
  final facts = <ProvenanceFact>[];
  final matchedLabels = <String>{};
  for (final match in verdict.matches) {
    matchedLabels.add(match.allergenLabel);
    facts.add(
      ProvenanceFact(
        match.source == 'allergens list'
            ? ProvenanceFactKind.matchedAllergenList
            : ProvenanceFactKind.matchedIngredients,
        allergenLabel: match.allergenLabel,
      ),
    );
  }
  final tracedLabels = <String>{};
  for (final def in profile.activeDefs) {
    if (matchedLabels.contains(def.label)) continue;
    if (label.traceKeys.contains(def.key)) {
      tracedLabels.add(def.label);
      facts.add(
        ProvenanceFact(
          ProvenanceFactKind.traceCaution,
          allergenLabel: def.label,
        ),
      );
    }
  }
  if (label.ingredientsText.trim().isEmpty) {
    facts.add(const ProvenanceFact(ProvenanceFactKind.noIngredients));
  }
  if (!label.hasAllergenData) {
    facts.add(const ProvenanceFact(ProvenanceFactKind.noDeclaration));
  }
  if (verdict.level != VerdictLevel.contains) {
    for (final def in profile.activeDefs) {
      if (matchedLabels.contains(def.label) ||
          tracedLabels.contains(def.label)) {
        continue;
      }
      facts.add(
        ProvenanceFact(
          ProvenanceFactKind.checkedNotFound,
          allergenLabel: def.label,
        ),
      );
    }
  }
  facts.add(
    ProvenanceFact(
      ProvenanceFactKind.dataAge,
      age: (now ?? DateTime.now()).difference(fetchedAt),
    ),
  );
  facts.add(const ProvenanceFact(ProvenanceFactKind.certificationUnknown));
  return facts;
}

/// Renders one fact in the app language. [allergenDisplay] maps a
/// canonical allergen label to its display form (the scan page's
/// Spanish catalog map); it defaults to the label itself.
String provenanceFactText(
  AppStrings s,
  ProvenanceFact fact, {
  String Function(String label)? allergenDisplay,
}) {
  String display(String label) => allergenDisplay?.call(label) ?? label;
  switch (fact.kind) {
    case ProvenanceFactKind.matchedAllergenList:
      return s.provMatchedList(display(fact.allergenLabel));
    case ProvenanceFactKind.matchedIngredients:
      return s.provMatchedIngredients(display(fact.allergenLabel));
    case ProvenanceFactKind.traceCaution:
      return s.provTrace(display(fact.allergenLabel));
    case ProvenanceFactKind.noIngredients:
      return s.provNoIngredients;
    case ProvenanceFactKind.noDeclaration:
      return s.provNoDeclaration;
    case ProvenanceFactKind.checkedNotFound:
      return s.provCheckedNotFound(display(fact.allergenLabel));
    case ProvenanceFactKind.dataAge:
      return dataAgeText(s, fact.age ?? Duration.zero);
    case ProvenanceFactKind.certificationUnknown:
      return s.provCertificationUnknown;
  }
}

/// The data-age line, shared by the provenance facts and the scan
/// result's age display: "Data from just now / 5 minutes ago / 3
/// hours ago / 2 days ago".
String dataAgeText(AppStrings s, Duration age) {
  if (age.inMinutes < 1) return s.dataAgeNow();
  if (age.inMinutes < 60) return s.dataAgeMinutes(age.inMinutes);
  if (age.inHours < 24) return s.dataAgeHours(age.inHours);
  return s.dataAgeDays(age.inDays);
}

/// The verdict headline in the app language. The engine's own headline
/// stays canonical English and is what gets written into stored meal
/// notes; the screen and the screen reader speak the patient's
/// language. Level and wording rules are the engine's: missing data is
/// Caution here too, never the clean verdict.
String localizedVerdictHeadline(AppStrings s, Verdict verdict) =>
    switch (verdict.level) {
      VerdictLevel.contains => s.verdictContains(
        verdict.matches.map((m) => m.allergenLabel).join(', '),
      ),
      VerdictLevel.caution => s.verdictCaution,
      VerdictLevel.noListedFound => s.verdictNoneFound,
    };

/// The "why this verdict" fact rows shared by the scanner and the
/// pantry: one bullet per fact, in the same order as
/// [buildProvenanceFacts] builds them. [allergenDisplay] maps a
/// canonical allergen label to its display form (the scan page's
/// Spanish catalog map); it defaults to the label itself. Callers
/// spread the result into their own ExpansionTile children, so each
/// tile keeps its own title, padding, and wrapping.
List<Widget> provenanceFactRows(
  AppStrings strings, {
  required Verdict verdict,
  required LabelData label,
  required AllergyProfile profile,
  required DateTime fetchedAt,
  required EdgeInsets rowPadding,
  String Function(String label)? allergenDisplay,
}) {
  return [
    for (final fact in buildProvenanceFacts(
      verdict: verdict,
      label: label,
      profile: profile,
      fetchedAt: fetchedAt,
    ))
      Padding(
        padding: rowPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('• '),
            Expanded(
              child: Text(
                provenanceFactText(
                  strings,
                  fact,
                  allergenDisplay: allergenDisplay,
                ),
              ),
            ),
          ],
        ),
      ),
  ];
}
