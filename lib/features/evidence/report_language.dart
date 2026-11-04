/// Doctor Report language (v16): the report can be generated in
/// English, Spanish, or both. The choice is per report, made in the
/// Care tab's report flow, and defaults to the app language.
///
/// Only the report's own words change with the language. The data in
/// the report stays exactly as stored: symptom names, foods, and
/// notes are the patient's canonical entries and are never
/// translated. Fixed vocabulary (meal types, gluten-free / ate-out
/// tags) is display vocabulary, so it follows the report language,
/// mirroring the UI's canonical-storage rule.
library;

/// The per-report language choice.
enum ReportLanguage {
  english,
  spanish,
  both;

  /// The single-language instances this choice renders, in order.
  /// [both] renders English first, then Spanish.
  List<ReportLanguage> get parts => switch (this) {
        ReportLanguage.english => const [ReportLanguage.english],
        ReportLanguage.spanish => const [ReportLanguage.spanish],
        ReportLanguage.both => const [
            ReportLanguage.english,
            ReportLanguage.spanish,
          ],
      };

  bool get isSpanishOnly => this == ReportLanguage.spanish;
}

/// The report's fixed words in one language. Section titles are a
/// single word per language; in a both-language report they are
/// joined with " / " (see [ReportStrings.forLanguage]).
class ReportStrings {
  const ReportStrings({
    required this.isSpanish,
    required this.title,
    required this.patientLabel,
    required this.generatedLabel,
    required this.coversLabel,
    required this.overviewTitle,
    required this.patternsTitle,
    required this.symptomsTitle,
    required this.mealsTitle,
    required this.whenHeader,
    required this.symptomHeader,
    required this.severityHeader,
    required this.noPatterns,
    required this.footer,
    required this.footerShort,
    required this.noEntries,
    required this.glutenFreeTag,
    required this.ateOutTag,
    required this.mealTypes,
  });

  final bool isSpanish;
  final String title;
  final String patientLabel;
  final String generatedLabel;
  final String coversLabel;
  final String overviewTitle;
  final String patternsTitle;
  final String symptomsTitle;
  final String mealsTitle;
  final String whenHeader;
  final String symptomHeader;
  final String severityHeader;
  final String noPatterns;

  /// Long footer for the printable PDF.
  final String footer;

  /// Short closing line for the markdown report.
  final String footerShort;
  final String noEntries;

  /// Meal-line tags (display vocabulary).
  final String glutenFreeTag;
  final String ateOutTag;

  /// Display names for the four canonical meal types, in stored
  /// order (Breakfast, Lunch, Dinner, Snack).
  final List<String> mealTypes;

  String symptomsLogged(int count) => isSpanish
      ? 'Síntomas registrados: $count'
      : 'Symptoms logged: $count';

  String episodesLine(int count) => isSpanish
      ? 'Episodios importantes (gravedad 3+): $count'
      : 'Significant episodes (severity 3+): $count';

  String mealsLogged(int count) =>
      isSpanish ? 'Comidas registradas: $count' : 'Meals logged: $count';

  String severityOf5(int severity) =>
      isSpanish ? '$severity de 5' : '$severity of 5';

  /// Display name for a stored canonical meal type.
  String mealTypeDisplay(String canonical) {
    const canonicalTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
    final i = canonicalTypes.indexOf(canonical);
    return i >= 0 ? mealTypes[i] : canonical;
  }

  static const ReportStrings en = ReportStrings(
    isSpanish: false,
    title: 'Doctor Report',
    patientLabel: 'Patient',
    generatedLabel: 'Generated',
    coversLabel: 'Covers',
    overviewTitle: 'Overview',
    patternsTitle: 'Candidate patterns',
    symptomsTitle: 'Recent symptoms',
    mealsTitle: 'Recent meals',
    whenHeader: 'When',
    symptomHeader: 'Symptom',
    severityHeader: 'Severity',
    noPatterns: 'No candidate patterns detected yet.',
    footer: 'Patterns are candidates for discussion, not a diagnosis. '
        'Generated on-device by Zebra Guardian from the patient log.',
    footerShort: 'Patterns are candidates for discussion, not a diagnosis.',
    noEntries: 'No entries logged yet',
    glutenFreeTag: 'gluten-free',
    ateOutTag: 'ate out',
    mealTypes: ['Breakfast', 'Lunch', 'Dinner', 'Snack'],
  );

  static const ReportStrings es = ReportStrings(
    isSpanish: true,
    title: 'Informe para el médico',
    patientLabel: 'Paciente',
    generatedLabel: 'Generado',
    coversLabel: 'Cubre',
    overviewTitle: 'Resumen',
    patternsTitle: 'Patrones posibles',
    symptomsTitle: 'Síntomas recientes',
    mealsTitle: 'Comidas recientes',
    whenHeader: 'Cuándo',
    symptomHeader: 'Síntoma',
    severityHeader: 'Gravedad',
    noPatterns: 'Aún no se detectaron patrones posibles.',
    footer: 'Los patrones son temas para hablar, no un diagnóstico. '
        'Generado en el dispositivo por Zebra Guardian desde el '
        'registro del paciente.',
    footerShort: 'Los patrones son temas para hablar, no un diagnóstico.',
    noEntries: 'Aún no hay registros',
    glutenFreeTag: 'sin gluten',
    ateOutTag: 'comió fuera',
    mealTypes: ['Desayuno', 'Almuerzo', 'Cena', 'Merienda'],
  );

  /// The strings for one part of a report. For
  /// [ReportLanguage.both] the builders render each part with its
  /// own strings and bilingual headings, so there is no combined
  /// instance; asking for one returns English.
  static ReportStrings of(ReportLanguage language) =>
      language == ReportLanguage.spanish ? es : en;
}
