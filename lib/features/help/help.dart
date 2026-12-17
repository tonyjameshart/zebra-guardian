/// Onboarding/help feature (v41): searchable bilingual Help
/// Center, comprehensive registry, Zara-context mapping, and
/// labelled Android/iOS parity.
///
/// INTEGRATION (parent; this feature intentionally does not
/// edit main.dart, zara_bubble.dart, or app_language.dart):
///
/// 1. Shell AppBar help button, beside the Profile button in
///    HomeShell.build (lib/main.dart):
///
///    ```dart
///    import 'features/help/help.dart';
///    // in AppBar actions, before the profile IconButton:
///    IconButton(
///      icon: const Icon(Icons.help_outline),
///      tooltip: context.appLanguage == AppLanguage.spanish
///          ? 'Ayuda' : 'Help',
///      onPressed: () => openHelpCenter(context),
///    ),
///    ```
///
/// 2. Zara sheet "Help for this page" button (zara_bubble.dart,
///    ZaraSheet.build, under the suggested questions):
///
///    ```dart
///    import '../help/help.dart';
///    OutlinedButton.icon(
///      icon: const Icon(Icons.help_outline),
///      label: Text(es ? 'Ayuda para esta página'
///                     : 'Help for this page'),
///      onPressed: () => openHelpCenter(
///        context, zaraContext: pageContext.id.name),
///    )
///    ```
///    Optionally route zaraHelpAnswer misses to
///    `HelpRegistry.search(question, zaraContext: context.id.name)`
///    and show the top entry's body before the log answer.
///
/// 3. Profile link (profile_page.dart): a ListTile
///    "Help / Ayuda" -> `openHelpCenter(context)`.
///    Onboarding already links Help Center directly.
///
/// 4. Deep link from any card/button:
///    `openHelpCenter(context, entryId: 'pantry-scan-barcode')`
///    or push `HelpEntryPage(entry: HelpRegistry.byId(id)!)`.
///
/// Registry API: `HelpRegistry.entries`, `.byId(id)`,
/// `.byCategory(HelpCategory.today)`,
/// `.forZaraContext('pantryScan')`,
/// `.search(query, category:, platform:, zaraContext:)`,
/// `.parityMatrix`, and `kHelpPageInventory`
/// (page class -> entry id, completeness audit).
library;

export 'help_center_page.dart';
export 'help_entry.dart';
export 'help_registry.dart';
