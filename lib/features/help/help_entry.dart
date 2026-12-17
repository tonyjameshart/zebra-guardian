/// Help content model (v41 onboarding/help).
///
/// Deliberately decoupled: a help entry names its Zara context by
/// the *string* value of `ZaraContextId.name` in
/// `features/companion/zara_bubble.dart`, never by importing that
/// file. The shell/Zara sheet can therefore import this registry
/// without an import cycle, and the registry stays usable from
/// onboarding (where the bubble is hidden), Profile, and tests.
/// [HelpZaraContext.all] is the contract; the registry test pins
/// it to the nine ids that exist in zara_bubble.dart today.
library;

/// Where a help topic lives in the app. The first five values are
/// the bottom-navigation tabs; the rest group the pushed pages.
enum HelpCategory {
  gettingStarted('Getting started', 'Primeros pasos'),
  today('Today', 'Hoy'),
  log('Log', 'Registrar'),
  pantry('Pantry', 'Despensa'),
  insights('Insights', 'Datos'),
  care('Care', 'Cuidado'),
  more('More in the app', 'Más en la app'),
  zara('Zara', 'Zara'),
  privacyAccess('Privacy & accessibility', 'Privacidad y accesibilidad');

  const HelpCategory(this.titleEn, this.titleEs);

  final String titleEn;
  final String titleEs;

  String title(bool spanish) => spanish ? titleEs : titleEn;
}

/// String ids matching `ZaraContextId.name` in zara_bubble.dart.
/// Parent integration: map with
/// `HelpRegistry.forZaraContext(context.id.name)`.
abstract final class HelpZaraContext {
  static const String todayTasks = 'todayTasks';
  static const String logSymptom = 'logSymptom';
  static const String medication = 'medication';
  static const String pantryScan = 'pantryScan';
  static const String insightsWidgets = 'insightsWidgets';
  static const String insightsAssessments = 'insightsAssessments';
  static const String careReport = 'careReport';
  static const String connections = 'connections';
  static const String general = 'general';

  static const Set<String> all = {
    todayTasks,
    logSymptom,
    medication,
    pantryScan,
    insightsWidgets,
    insightsAssessments,
    careReport,
    connections,
    general,
  };
}

/// Which platforms a topic applies to (Tony, 2026-12-17:
/// onboarding/help cover Android *and* iOS, with differences
/// labelled). Most topics are [all]; platform-sensitive ones
/// (permissions, Health Connect vs HealthKit, notifications,
/// backup, home-screen widgets, share/export, on-device voice)
/// carry the difference in [HelpEntry.platformNotesEn]/Es even
/// when the feature itself exists on both.
enum HelpPlatform {
  all('Android & iOS', 'Android e iOS'),
  android('Android', 'Android'),
  ios('iOS', 'iOS');

  const HelpPlatform(this.titleEn, this.titleEs);

  final String titleEn;
  final String titleEs;

  String title(bool spanish) => spanish ? titleEs : titleEn;

  /// Whether a user on [platform] should see this topic.
  bool appliesTo(HelpPlatform platform) =>
      this == HelpPlatform.all ||
      platform == HelpPlatform.all ||
      this == platform;
}

/// Android/iOS parity class (Tony, 2026-12-17: the app should
/// seem identical on both platforms — same layout, copy, flow,
/// and order). Anything that is not [identical] must say why in
/// the entry's platform notes; the parity test enforces that.
enum HelpParity {
  /// Same layout, copy, flow, and order on Android and iOS.
  identical('Same on Android & iOS', 'Igual en Android e iOS'),

  /// Same feature and flow; an unavoidable platform surface
  /// differs (permission prompt, share sheet, file picker,
  /// health-data source) and is labelled in the notes.
  labelledDifference(
    'Same flow, labelled platform difference',
    'Mismo flujo, diferencia de plataforma etiquetada',
  ),

  /// Exists on one platform only in this build (for example
  /// Android home-screen widgets); the notes say so plainly
  /// instead of pretending parity.
  platformOnly(
    'One platform only, labelled',
    'Solo una plataforma, etiquetado',
  );

  const HelpParity(this.titleEn, this.titleEs);

  final String titleEn;
  final String titleEs;

  String title(bool spanish) => spanish ? titleEs : titleEn;
}

/// One bilingual help topic.
///
/// Every field exists in both languages; the registry test fails
/// if any English or Spanish text is empty or a Spanish title/body
/// is just the English copied over. [source] is the code surface
/// the topic documents (page class / card / button), which is how
/// completeness against the page inventory is audited — it is
/// never shown to the user.
class HelpEntry {
  const HelpEntry({
    required this.id,
    required this.category,
    required this.zaraContext,
    required this.source,
    required this.titleEn,
    required this.titleEs,
    required this.bodyEn,
    required this.bodyEs,
    required this.stepsEn,
    required this.stepsEs,
    required this.tipsEn,
    required this.tipsEs,
    required this.keywordsEn,
    required this.keywordsEs,
    this.platform = HelpPlatform.all,
    this.parity = HelpParity.identical,
    required this.platformNotesEn,
    required this.platformNotesEs,
    this.relatedIds = const [],
  });

  /// Stable kebab-case id, e.g. `pantry-scan-barcode`. Deep links
  /// and Zara suggestions should use this, never the title.
  final String id;
  final HelpCategory category;

  /// One of [HelpZaraContext.all].
  final String zaraContext;

  /// Code surface documented, e.g. `ScanPage` or
  /// `TodayPage scan card`. Audit only, not user-facing.
  final String source;

  final String titleEn;
  final String titleEs;
  final String bodyEn;
  final String bodyEs;
  final List<String> stepsEn;
  final List<String> stepsEs;
  final List<String> tipsEn;
  final List<String> tipsEs;
  final List<String> keywordsEn;
  final List<String> keywordsEs;

  /// Platforms this topic applies to; see [HelpPlatform].
  final HelpPlatform platform;

  /// Android/iOS parity class; see [HelpParity].
  final HelpParity parity;

  /// Labelled Android/iOS differences for this topic, in both
  /// languages. Never empty: when there is no difference the note
  /// says so, so a reader never has to guess.
  final List<String> platformNotesEn;
  final List<String> platformNotesEs;

  /// Ids of neighbouring topics shown as "Related help".
  final List<String> relatedIds;

  String title(bool spanish) => spanish ? titleEs : titleEn;
  String body(bool spanish) => spanish ? bodyEs : bodyEn;
  List<String> steps(bool spanish) => spanish ? stepsEs : stepsEn;
  List<String> tips(bool spanish) => spanish ? tipsEs : tipsEn;
  List<String> keywords(bool spanish) => spanish ? keywordsEs : keywordsEn;
  List<String> platformNotes(bool spanish) =>
      spanish ? platformNotesEs : platformNotesEn;
}
