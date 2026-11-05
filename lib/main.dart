import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/a11y.dart';
import 'core/database/app_database.dart';
import 'core/database/log_repository.dart';
import 'features/care/care_page.dart';
import 'features/demo/demo_config.dart';
import 'features/demo/demo_seeder.dart';
import 'features/insights/insights_page.dart';
import 'features/log/flare_log_page.dart';
import 'features/log/log_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/pantry/pantry_page.dart';
import 'features/profile/profile_page.dart';
import 'features/scan/scan_page.dart';
import 'features/today/today_page.dart';
import 'features/voice/speech_service.dart';
import 'l10n/app_language.dart';
import 'features/widget/zebra_home_widget.dart';
import 'features/widget/zebra_home_widget_suite.dart';
import 'features/widget/zebra_wear_bridge.dart';
import 'features/widget/zebra_widget_data.dart';
import 'theme.dart';
import 'theme/zebra_mascot.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await AppDatabase.openEncrypted();
  final repository = LogRepository(database);
  // Demo flavors only: seed the 90-day demo history before the
  // first frame, so settings (onboarding, entitlement) are already
  // in place when the app loads them. Production skips this: the
  // define is absent and no seed asset is bundled for it.
  if (DemoConfig.isDemo) {
    await DemoSeeder.seedIfNeeded(repository);
  }
  runApp(ZebraGuardianApp(repository: repository));
}

/// Zebra Guardian: one app for the chronic illness and rare-disease
/// ("zebra") community. Diagnosis journey, day-to-day management, and
/// the evidence a care team can act on.
///
/// Three layers (product plan, 2026-10-27):
/// 1. Core tracker: fast logging, on-device pattern detection.
/// 2. Condition packs: celiac first, then POTS, MCAS, and more.
/// 3. Evidence layer: Doctor Report and FHIR export for the care team.
///
/// The look is theme-driven (lib/theme.dart): the theme choice is a
/// setting stored in the encrypted store, changeable in Settings, and
/// every screen consumes the active theme's tokens only.
class ZebraGuardianApp extends StatefulWidget {
  const ZebraGuardianApp({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<ZebraGuardianApp> createState() => _ZebraGuardianAppState();
}

class _ZebraGuardianAppState extends State<ZebraGuardianApp> {
  AppThemeId _themeId = AppThemeId.cuteSoft;
  AppLanguage _language = AppLanguage.english;
  bool _loaded = false;
  bool _onboarded = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  bool _artworkPrecached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_artworkPrecached) return;
    _artworkPrecached = true;
    // Warm the bundled mascot artwork so the first welcome card and
    // later theme switches do not wait on an image decode.
    precacheImage(const AssetImage(ZebraMascot.softAsset), context);
    precacheImage(const AssetImage(ZebraMascot.knightAsset), context);
  }

  Future<void> _loadSettings() async {
    final themeKey = await widget.repository.getSetting('theme_id');
    final onboarded =
        await widget.repository.getSetting('onboarding_complete');
    final languageKey = await widget.repository.getSetting('app_language');
    if (!mounted) return;
    setState(() {
      _themeId = AppThemeId.fromStorage(themeKey);
      _onboarded = onboarded == 'true';
      // First run (no stored choice): follow the phone's language.
      _language = languageKey == null
          ? AppLanguage.fromPlatform(
              WidgetsBinding.instance.platformDispatcher.locale,
            )
          : AppLanguage.fromStorage(languageKey);
      _loaded = true;
    });
    sharedSpeechService.setLocaleId(_language.speechLocaleId);
  }

  Future<void> _setTheme(AppThemeId id) async {
    setState(() => _themeId = id);
    await widget.repository.setSetting('theme_id', id.storageKey);
  }

  Future<void> _setLanguage(AppLanguage language) async {
    setState(() => _language = language);
    sharedSpeechService.setLocaleId(language.speechLocaleId);
    await widget.repository.setSetting('app_language', language.storageKey);
  }

  Future<void> _finishOnboarding(bool guidedMode) async {
    await widget.repository.setSetting('onboarding_complete', 'true');
    await widget.repository.setSetting(
      'guided_mode',
      guidedMode ? 'true' : 'false',
    );
    if (!mounted) return;
    setState(() => _onboarded = true);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zebra Guardian',
      theme: AppTheme.data(_themeId, Brightness.light),
      darkTheme: AppTheme.data(_themeId, Brightness.dark),
      themeMode: ThemeMode.system,
      // Bilingual (Tony, 2026-11-04): the app language drives the
      // framework locale (dialogs, pickers) and, through
      // AppStringsScope, every localized surface in the app.
      locale: _language.locale,
      supportedLocales: const [Locale('en'), Locale('es')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) =>
          AppStringsScope(language: _language, child: child!),
      home: !_loaded
          ? const _SplashPage()
          : _onboarded
              ? HomeShell(
                  repository: widget.repository,
                  themeId: _themeId,
                  onThemeChanged: _setTheme,
                  language: _language,
                  onLanguageChanged: _setLanguage,
                )
              : OnboardingGate(
                  repository: widget.repository,
                  themeId: _themeId,
                  onThemeChanged: _setTheme,
                  language: _language,
                  onLanguageChanged: _setLanguage,
                  onFinish: _finishOnboarding,
                ),
    );
  }
}

class _SplashPage extends StatelessWidget {
  const _SplashPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZebraMascot(size: 120),
            SizedBox(height: AppSpacing.md),
            Text('Zebra Guardian'),
            SizedBox(height: AppSpacing.md),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

/// The first-run gate: shows the onboarding flow (welcome, theme
/// choice, get started) until the user finishes it. Defined here as a
/// thin wrapper; the flow itself lives in
/// features/onboarding/onboarding_page.dart.
class OnboardingGate extends StatelessWidget {
  const OnboardingGate({
    super.key,
    required this.repository,
    required this.themeId,
    required this.onThemeChanged,
    required this.language,
    required this.onLanguageChanged,
    required this.onFinish,
  });

  final LogRepository repository;
  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  /// Finishing reports the guided-mode choice made on the page.
  final ValueChanged<bool> onFinish;

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      repository: repository,
      themeId: themeId,
      onThemeChanged: onThemeChanged,
      language: language,
      onLanguageChanged: onLanguageChanged,
      onFinish: onFinish,
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.repository,
    required this.themeId,
    required this.onThemeChanged,
    required this.language,
    required this.onLanguageChanged,
  });

  final LogRepository repository;
  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;

  final List<StreamSubscription<dynamic>> _widgetSubs = [];
  Timer? _publishTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Widget taps (home screen and watch surfaces) route into the
    // same navigation the shell already uses.
    _widgetSubs.add(
      ZebraHomeWidget.taps.listen(_routeTile, onError: (_) {}),
    );
    // Republish the widget snapshot whenever the data behind it
    // changes: today's log/meds, or the pantry contents.
    _widgetSubs.add(
      widget.repository.watchTodayData().listen((_) => _schedulePublish()),
    );
    _widgetSubs.add(
      widget.repository.watchPantryItems().listen((_) => _schedulePublish()),
    );
    _initWidgetSurfaces();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _publishTimer?.cancel();
    for (final sub in _widgetSubs) {
      sub.cancel();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _publishWidgets();
      _drainWearQueue();
    }
  }

  /// Cold start: honor a widget tap that launched the app, apply any
  /// queued watch quick-logs, and publish a fresh snapshot.
  Future<void> _initWidgetSurfaces() async {
    try {
      final launchTile = await ZebraHomeWidget.launchTile();
      if (launchTile != null && mounted) _routeTile(launchTile);
    } on MissingPluginException {
      // No widget platform in this environment; nothing to route.
    } on PlatformException {
      // Same: widgets are a best-effort surface.
    }
    await _drainWearQueue();
    _publishWidgets();
  }

  void _routeTile(ZebraWidgetTile tile) {
    if (!mounted) return;
    switch (tile.id) {
      case 'scan':
        _openScan();
      case 'log':
        setState(() => _index = 1);
      case 'pantry':
        setState(() => _index = 2);
      case 'today':
        setState(() => _index = 0);
    }
  }

  /// Applies queued Wear OS quick-log actions through the
  /// repository; open_log / open_voice actions come back as a tile
  /// to navigate to the Log page.
  Future<void> _drainWearQueue() async {
    try {
      final tile = await ZebraWearBridge.drain(widget.repository);
      if (tile != null && mounted) _routeTile(tile);
    } on MissingPluginException {
      // No wear module in this build.
    } on PlatformException {
      // Watch channel unavailable; the queue drains next resume.
    }
  }

  void _schedulePublish() {
    _publishTimer?.cancel();
    _publishTimer = Timer(
      const Duration(milliseconds: 400),
      _publishWidgets,
    );
  }

  /// Widgets and the watch are glanceable, best-effort surfaces: a
  /// platform failure here must never disturb the app itself.
  Future<void> _publishWidgets() async {
    try {
      await ZebraWidgetSuite.publish(widget.repository);
    } on MissingPluginException {
      // No widget platform in this environment.
    } on PlatformException {
      // Widget storage unavailable right now; next change republishes.
    }
  }

  void _goToLog() => setState(() => _index = 1);
  void _goToInsights() => setState(() => _index = 3);

  Future<void> _openScan({String? initialBarcode}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScanPage(
          repository: widget.repository,
          initialBarcode: initialBarcode,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openProfile() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfilePage(
          repository: widget.repository,
          themeId: widget.themeId,
          onThemeChanged: widget.onThemeChanged,
          language: widget.language,
          onLanguageChanged: widget.onLanguageChanged,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openFlare() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FlareLogPage(repository: widget.repository),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      TodayPage(
        repository: widget.repository,
        onQuickLog: _goToLog,
        onScan: () => _openScan(),
        onShowInsights: _goToInsights,
        onOpenFavoriteProduct: (barcode) => _openScan(initialBarcode: barcode),
        onFeelCheckIn: _openFlare,
      ),
      LogPage(repository: widget.repository),
      PantryPage(repository: widget.repository),
      InsightsPage(repository: widget.repository),
      CarePage(repository: widget.repository),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zebra Guardian'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: context.strings.profileTooltip,
            onPressed: _openProfile,
          ),
        ],
      ),
      body: AnimatedSwitcher(
        // Reduce-motion: no page-switch animation when the system
        // asks for calm.
        duration: prefersReducedMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
        child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
      ),
      // No floating Scan button. Tony (2026-11-04): the floating
      // button only obscures content. Scan stays one tap away on the
      // Today page's "Scan a food" card, the Pantry scan action, and
      // the home-screen widgets, which all call _openScan.
      bottomNavigationBar: _pillNavBar(context),
    );
  }

  /// Bottom navigation as the FigCraft design's floating white pill:
  /// the active destination gets a terracotta dot, icon and label.
  /// The app keeps its five real destinations (Today, Log, Pantry,
  /// Insights, Care); the design's four tabs do not drop Log,
  /// Insights or Care, they just had no screens designed for them.
  Widget _pillNavBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final s = context.strings;
    final destinations = [
      (Icons.today, s.navToday),
      (Icons.edit_note, s.navLog),
      (Icons.kitchen_outlined, s.navPantry),
      (Icons.insights, s.navInsights),
      (Icons.favorite, s.navCare),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(32),
            border: tokens.borderWidth > 0
                ? Border.all(
                    color: tokens.outline,
                    width: tokens.borderWidth,
                  )
                : null,
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(32),
                    onTap: () => setState(() => _index = i),
                    child: Semantics(
                      button: true,
                      selected: i == _index,
                      label: destinations[i].$2,
                      child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == _index
                                  ? tokens.terracotta
                                  : Colors.transparent,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Icon(
                            destinations[i].$1,
                            size: 22,
                            color: i == _index
                                ? tokens.terracotta
                                : scheme.onSurfaceVariant,
                          ),
                          Text(
                            destinations[i].$2,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: i == _index
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == _index
                                  ? tokens.terracotta
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
