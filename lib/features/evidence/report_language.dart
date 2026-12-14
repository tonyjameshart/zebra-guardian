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

import '../../core/models/correction_format.dart';
import '../../core/models/episode.dart';
import '../../core/models/log_entries.dart';
import '../../core/patterns/pattern_detector.dart';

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
}

/// The report's fixed words in one language. Section titles are a
/// single word per language; in a both-language report they are
/// joined with " / " (see [ReportStrings.of]).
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
    required this.digestTitle,
    required this.digestNone,
    required this.confidenceStrong,
    required this.confidenceModerate,
    required this.confidenceEarly,
    required this.demoDataBanner,
    required this.yaoSectionTitle,
    required this.yaoTrialsTitle,
    required this.yaoOngoing,
    required this.yaoOutsideEpisodes,
    required this.yaoFactorNonGf,
    required this.yaoFactorRestaurant,
    required this.yaoVerdictHelped,
    required this.yaoVerdictNoEffect,
    required this.yaoVerdictWorse,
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

  /// Weekly digest section (v17): title, and the line when no
  /// pattern stood out.
  final String digestTitle;
  final String digestNone;

  /// Shown-work confidence labels (v17), parallel to the UI's.
  final String confidenceStrong;
  final String confidenceModerate;
  final String confidenceEarly;

  /// Banner stamped on reports generated from the demo dataset
  /// (2026-11-10): the output is modeled data, not a real log.
  final String demoDataBanner;

  /// Yao Stripe sections (v25): the episode list and the medication
  /// trial history. "Trial" here is the person's own trial of a
  /// medication (Q12.4), never a Stripe trial period.
  final String yaoSectionTitle;
  final String yaoTrialsTitle;
  final String yaoOngoing;
  final String yaoOutsideEpisodes;

  /// The two pre-episode meal signals, as display vocabulary.
  final String yaoFactorNonGf;
  final String yaoFactorRestaurant;

  /// Verdict words for a medication trial, display vocabulary; the
  /// stored verdict itself is never translated.
  final String yaoVerdictHelped;
  final String yaoVerdictNoEffect;
  final String yaoVerdictWorse;

  /// The digest's counts line: last-7-days symptoms, significant
  /// episodes among them, and meals.
  String digestLine(int symptoms, int episodes, int meals) => isSpanish
      ? 'Últimos 7 días: $symptoms síntomas registrados, $episodes '
            'episodios importantes, $meals comidas registradas.'
      : 'Last 7 days: $symptoms symptoms logged, $episodes '
            'significant episodes, $meals meals logged.';

  String digestTopLine(String summary) =>
      isSpanish ? 'Patrón principal: $summary' : 'Top pattern: $summary';

  /// The evidence line under a finding (v17 shown work): the counts
  /// and the confidence band, in the report's language. The finding
  /// summary itself stays canonical, like all stored data.
  String findingEvidenceLine(PatternFinding finding) {
    final percent = (finding.share * 100).round();
    final band = switch (finding.confidence) {
      FindingConfidence.strong => confidenceStrong,
      FindingConfidence.moderate => confidenceModerate,
      FindingConfidence.early => confidenceEarly,
    };
    return isSpanish
        ? 'Evidencia: apareció antes de ${finding.hits} de '
              '${finding.episodes} episodios importantes ($percent%). '
              '$band.'
        : 'Evidence: appeared before ${finding.hits} of '
              '${finding.episodes} significant episodes ($percent%). '
              '$band.';
  }

  String symptomsLogged(int count) =>
      isSpanish ? 'Síntomas registrados: $count' : 'Symptoms logged: $count';

  String episodesLine(int count) => isSpanish
      ? 'Episodios importantes (gravedad 3+): $count'
      : 'Significant episodes (severity 3+): $count';

  String mealsLogged(int count) =>
      isSpanish ? 'Comidas registradas: $count' : 'Meals logged: $count';

  String severityOf5(int severity) =>
      isSpanish ? '$severity de 5' : '$severity of 5';

  /// Correction audit suffix for a report line (2026-12-13):
  /// the corrected values are what the line itself shows; this
  /// appends what changed, in the report's language. '' when
  /// the entry was never corrected.
  String correctionSuffix(List<LogCorrection> corrections) {
    final lines = formatCorrections(corrections, spanish: isSpanish);
    if (lines.isEmpty) return '';
    return ' [${lines.replaceAll('\n', '; ')}]';
  }

  // Daily log report (2026-12-04): one day's entries as a
  // presentable patient report, rendered through the same model
  // and PDF as the Doctor Report. Methods rather than fields, so
  // the two const instances above do not change.

  String dailyTitle(String date) =>
      isSpanish ? 'Informe diario: $date' : 'Daily log report: $date';

  String dailyMedsTitle() => isSpanish ? 'Medicamentos' : 'Medications';

  String dailyMedsLine(int taken, int skipped) => isSpanish
      ? 'Medicamentos: $taken tomados, $skipped omitidos'
      : 'Medications: $taken taken, $skipped skipped';

  String dailyMedLine(String when, String name, String dose, bool taken) {
    final status = isSpanish
        ? (taken ? 'tomado' : 'omitido')
        : (taken ? 'taken' : 'skipped');
    final dosePart = dose.isEmpty ? '' : ' ($dose)';
    return '$when: $name$dosePart — $status';
  }

  String dailyWellLine(bool logged) => isSpanish
      ? 'Registro de bienestar: ${logged ? 'sí' : 'no'}'
      : 'Feeling-well check-in: ${logged ? 'yes' : 'no'}';

  String dailyVitalLine(String when, String reading, String position) =>
      isSpanish
      ? 'Signos vitales $when: $reading, $position'
      : 'Vitals $when: $reading, $position';

  // Pain and Bristol sections (scenario test, 2026-12-06: the
  // printed report dropped both). Methods, like the daily
  // strings above, so the const instances do not change.

  String painTitle() => isSpanish ? 'Dolor (escala 1-10)' : 'Pain (1-10 scale)';

  String painLine(String when, int level) =>
      isSpanish ? '$when: nivel $level de 10' : '$when: level $level of 10';

  String bristolTitle() =>
      isSpanish ? 'Heces (escala de Bristol)' : 'Bristol stool';

  String bristolLine(String when, int type, String? color) {
    final colorPart = color == null ? '' : ', $color';
    return isSpanish
        ? '$when: tipo $type de 7$colorPart'
        : '$when: type $type of 7$colorPart';
  }

  String dailyPatternsNote() => isSpanish
      ? 'Los patrones se calculan con el tiempo en el informe '
            'completo para el médico; este informe enumera solo los '
            'registros del día.'
      : 'Patterns are computed over time in the full Doctor '
            'Report; this daily report lists the day\'s entries only.';

  // Visit summary (2026-12-07, borrowed from Novellia's
  // appointment-prep flow): a one-page summary for the next
  // visit — what changed in the last 14 days plus the patient's
  // own questions. Same methods-over-fields shape as the daily
  // report above, so the two const instances do not change.

  String visitTitle(String range) =>
      isSpanish ? 'Resumen para la visita: $range' : 'Visit summary: $range';

  String visitWhatChangedTitle() => isSpanish ? 'Qué cambió' : 'What changed';

  String visitQuestionsTitle() =>
      isSpanish ? 'Preguntas para hacer' : 'Questions to ask';

  String visitNewSymptomLine(String name, String when) => isSpanish
      ? 'Nuevo: $name (primera vez el $when)'
      : 'New: $name (first logged $when)';

  String visitTopSymptomLine(String name, int count, int worst) => isSpanish
      ? '$name ×$count · peor ${severityOf5(worst)}'
      : '$name ×$count · worst ${severityOf5(worst)}';

  String visitNoNewSymptoms() => isSpanish
      ? 'Sin síntomas nuevos en este período.'
      : 'No new symptoms in this window.';

  String visitNoPatterns() => isSpanish
      ? 'No se encontró un patrón en este período.'
      : 'No pattern found in this window.';

  // Per-symptom stats (2026-12-07, Flair borrow): the table a
  // clinician skims — count, average, peak, lowest per symptom.
  // The middle dot and multiplication sign are WinAnsi-safe for
  // the PDF's built-in Helvetica; the en dash is not (see the
  // visit summary's range label).

  String statsTitle() =>
      isSpanish ? 'Estadísticas de síntomas' : 'Symptom stats';

  String statLine(String name, int count, String avg, int peak, int lowest) =>
      isSpanish
      ? '$name: $count registros · promedio $avg de 5 · máx. $peak · mín. $lowest'
      : '$name: $count logs · avg $avg of 5 · peak $peak · lowest $lowest';

  // Severity trend chart (2026-12-07, Flair borrow): the title
  // carries the window, so a 14-day visit summary and a 30-day
  // report do not share one label.

  String trendTitle(int days) => isSpanish
      ? 'Tendencia de gravedad (últimos $days días)'
      : 'Severity trend (last $days days)';

  /// Display label for a stored medication-trial verdict.
  String yaoVerdictLabel(String verdict) => switch (verdict) {
    EpisodeMedResponse.kVerdictHelped => yaoVerdictHelped,
    EpisodeMedResponse.kVerdictNoEffect => yaoVerdictNoEffect,
    EpisodeMedResponse.kVerdictWorse => yaoVerdictWorse,
    _ => verdict,
  };

  String yaoDaysLabel(int days) => isSpanish
      ? (days == 1 ? '1 día' : '$days días')
      : (days == 1 ? '1 day' : '$days days');

  String yaoEpisodeCountLine(int count, int open) => isSpanish
      ? 'Episodios confirmados: $count${open > 0 ? ' ($open en curso)' : ''}'
      : 'Confirmed episodes: $count${open > 0 ? ' ($open ongoing)' : ''}';

  /// [days] arrives pre-formatted so number formatting stays in one
  /// place (the builders).
  String yaoMeanDurationLine(String days) => isSpanish
      ? 'Duración promedio: $days días'
      : 'Average length: $days days';

  /// "Preceded" is deliberate: the episode layer reports what was
  /// logged before an episode, never what caused it (Q12.6).
  String yaoPrecededLine(String factor, int hits, int of) => isSpanish
      ? '$factor precedieron a $hits de $of episodios (en las 48 horas previas)'
      : '$factor came before $hits of $of episodes (in the prior 48 hours)';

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
    footer:
        'Patterns are candidates for discussion, not a diagnosis. '
        'Generated on-device by Zebra Guardian from the patient log.',
    footerShort: 'Patterns are candidates for discussion, not a diagnosis.',
    noEntries: 'No entries logged yet',
    glutenFreeTag: 'gluten-free',
    ateOutTag: 'ate out',
    mealTypes: ['Breakfast', 'Lunch', 'Dinner', 'Snack'],
    digestTitle: 'The week in brief',
    digestNone: 'No candidate pattern stood out this week.',
    confidenceStrong: 'Strong pattern so far',
    confidenceModerate: 'Moderate pattern so far',
    confidenceEarly: 'Early signal',
    demoDataBanner:
        'Demo data: generated from the modeled demo dataset, not from a real patient log.',
    yaoSectionTitle: 'Yao syndrome: episodes',
    yaoTrialsTitle: 'Medication trial history',
    yaoOngoing: 'ongoing',
    yaoOutsideEpisodes: 'outside episodes',
    yaoFactorNonGf: 'Non-gluten-free meals',
    yaoFactorRestaurant: 'Restaurant meals',
    yaoVerdictHelped: 'helped',
    yaoVerdictNoEffect: 'no effect',
    yaoVerdictWorse: 'made it worse',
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
    footer:
        'Los patrones son temas para hablar, no un diagnóstico. '
        'Generado en el dispositivo por Zebra Guardian desde el '
        'registro del paciente.',
    footerShort: 'Los patrones son temas para hablar, no un diagnóstico.',
    noEntries: 'Aún no hay registros',
    glutenFreeTag: 'sin gluten',
    ateOutTag: 'comió fuera',
    mealTypes: ['Desayuno', 'Almuerzo', 'Cena', 'Merienda'],
    digestTitle: 'La semana en breve',
    digestNone: 'Ningún patrón posible destacó esta semana.',
    confidenceStrong: 'Patrón fuerte hasta ahora',
    confidenceModerate: 'Patrón moderado hasta ahora',
    confidenceEarly: 'Señal temprana',
    demoDataBanner:
        'Datos de demostración: generados desde el conjunto de datos de demostración modelado, no desde el registro de un paciente real.',
    yaoSectionTitle: 'Síndrome de Yao: episodios',
    yaoTrialsTitle: 'Historial de pruebas de medicación',
    yaoOngoing: 'en curso',
    yaoOutsideEpisodes: 'fuera de los episodios',
    yaoFactorNonGf: 'Comidas con gluten',
    yaoFactorRestaurant: 'Comidas en restaurantes',
    yaoVerdictHelped: 'ayudó',
    yaoVerdictNoEffect: 'sin efecto',
    yaoVerdictWorse: 'lo empeoró',
  );

  /// The strings for one part of a report. For
  /// [ReportLanguage.both] the builders render each part with its
  /// own strings and bilingual headings, so there is no combined
  /// instance; asking for one returns English.
  static ReportStrings of(ReportLanguage language) =>
      language == ReportLanguage.spanish ? es : en;
}
