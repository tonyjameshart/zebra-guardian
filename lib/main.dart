import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/a11y.dart';
import 'core/database/app_database.dart';
import 'core/database/log_repository.dart';
import 'features/billing/entitlement.dart';
import 'features/care/care_page.dart';
import 'features/companion/zara_bubble.dart';
import 'features/demo/demo_config.dart';
import 'features/demo/demo_seeder.dart';
import 'features/demo/pack_demo_data.dart';
import 'features/help/help.dart';
import 'features/insights/insights_page.dart';
import 'features/log/flare_log_page.dart';
import 'features/log/log_hub_page.dart';
import 'features/log/quick_note_page.dart';
import 'features/log/symptom_log_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/packs/condition_pack.dart';
import 'features/pantry/pantry_page.dart';
import 'features/profile/profile_page.dart';
import 'features/scan/scan_page.dart';
import 'features/today/today_page.dart';
import 'features/voice/speech_service.dart';
import 'features/widget/zebra_home_widget.dart';
import 'features/widget/zebra_home_widget_suite.dart';
import 'features/widget/zebra_wear_bridge.dart';
import 'features/widget/zebra_widget_data.dart';
import 'l10n/app_language.dart';
import 'theme.dart';
import 'theme/zebra_mascot.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Release-flag guard (fresh-look audit, 2026-12-04): tester
  // builds ship with the entitlement override flags ON on
  // purpose; name them in the log at every startup so no build
  // ever carries them silently. See releaseFlagWarnings() and
  // the release checklist in DEVELOPMENT.md.
  for (final warning in releaseFlagWarnings()) {
    debugPrint('Zebra Guardian: $warning');
  }
  final database = await AppDatabase.openEncrypted();
  final repository = LogRepository(database);
  // Pack demo mode's sandboxed store: a separate encrypted
  // database with its own repository. It is only read or
  // written while demo mode is on; the real store above is
  // never touched by a demo session.
  // Foxysteve H2: demo DB opens lazily only if demo mode is entered,
  // avoiding a second SQLCipher derivation before first frame.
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
  const ZebraGuardianApp({
    super.key,
    required this.repository,
    this.demoRepository,
  });

  final LogRepository repository;

  /// The sandboxed demo-data store (pack demo mode). While
  /// demo mode is on in the real store's settings, the shell
  /// runs on this repository; settings, entitlement, and
  /// billing always stay on [repository]. Null in tests that
  /// do not exercise demo mode.
  final LogRepository? demoRepository;

  @override
  State<ZebraGuardianApp> createState() => _ZebraGuardianAppState();
}

class _ZebraGuardianAppState extends State<ZebraGuardianApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  AppThemeId _themeId = AppThemeId.lightMeadow;
  AppThemeModePreference _themeMode = AppThemeModePreference.light;
  AppLanguage _language = AppLanguage.english;
  bool _loaded = false;
  bool _onboarded = false;
  StreamSubscription<String?>? _demoModeSub;
  bool _demoDataOn = false;

  /// The repository the shell runs on: the demo-data store
  /// while demo mode is on, the real store otherwise.
  LogRepository? _lazyDemoRepository;
  LogRepository get _activeRepository =>
      _demoDataOn && (widget.demoRepository ?? _lazyDemoRepository) != null
      ? (widget.demoRepository ?? _lazyDemoRepository)!
      : widget.repository;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _watchDemoMode();
  }

  @override
  void dispose() {
    _demoModeSub?.cancel();
    super.dispose();
  }

  /// Follows the demo-mode switch in the real store's
  /// settings: turning it on seeds the demo store on first
  /// use and swaps the shell onto it; turning it off swaps
  /// straight back to the real store, exactly as it was.
  void _watchDemoMode() {
    _demoModeSub = widget.repository.watchSetting(kDemoModeEnabledKey).listen((
      v,
    ) {
      if (v == 'true') {
        _enterDemoData();
      } else if (_demoDataOn && mounted) {
        setState(() => _demoDataOn = false);
      }
    });
  }

  Future<void> _enterDemoData() async {
    var demo = widget.demoRepository ?? _lazyDemoRepository;
    if (demo == null) {
      demo = LogRepository(await AppDatabase.openEncryptedDemo());
      _lazyDemoRepository = demo;
    }
    await PackDemoData.seedIfNeeded(demo);
    // The log pages read the guided-mode preference from the
    // data store they run on; mirror the real store's current
    // choice into the demo store so guided users keep their
    // guided flow in demo (2026-11-10). A display preference,
    // not data: nothing else crosses the sandbox wall.
    final guided = await widget.repository.getSetting('guided_mode');
    await demo.setSetting('guided_mode', guided ?? 'false');
    if (!mounted) return;
    if (!_demoDataOn) setState(() => _demoDataOn = true);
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
    final themeModeKey = await widget.repository.getSetting('theme_mode');
    final onboarded = await widget.repository.getSetting('onboarding_complete');
    final languageKey = await widget.repository.getSetting('app_language');
    if (!mounted) return;
    setState(() {
      _themeId = AppThemeId.fromStorage(themeKey);
      // Fresh installs start Light Meadow in light mode; an
      // existing user with no stored mode keeps system, and any
      // stored theme/mode choice is preserved exactly.
      _themeMode = themeModeKey == null
          ? (onboarded == 'true'
                ? AppThemeModePreference.system
                : AppThemeModePreference.light)
          : AppThemeModePreference.fromStorage(themeModeKey);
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

  Future<void> _setThemeMode(AppThemeModePreference mode) async {
    setState(() => _themeMode = mode);
    await widget.repository.setSetting('theme_mode', mode.storageKey);
  }

  Future<void> _setLanguage(AppLanguage language) async {
    setState(() => _language = language);
    sharedSpeechService.setLocaleId(language.speechLocaleId);
    await widget.repository.setSetting('app_language', language.storageKey);
  }

  Future<void> _finishOnboarding(OnboardingResult result) async {
    // The packs picked at first open (UI assessment, 2026-12-06):
    // the first pick in display order becomes the primary pack,
    // the same rule Profile uses when packs change. Nothing is
    // pre-selected on the page, so a first run can no longer
    // start life as a celiac user by default. An empty set (the
    // button forbids it) would keep the stored defaults.
    if (result.packIds.isNotEmpty) {
      final packs = packsForIds(result.packIds);
      final profile = await widget.repository.profile();
      final primary = packs.isEmpty ? profile.packId : packs.first.id;
      await widget.repository.setActivePackSet(
        ActivePackSet(packIds: result.packIds),
      );
      if (primary != profile.packId) {
        await widget.repository.saveProfile(profile.copyWith(packId: primary));
      }
    }
    await widget.repository.setSetting('onboarding_complete', 'true');
    await widget.repository.setSetting(
      'guided_mode',
      result.guidedMode ? 'true' : 'false',
    );
    if (!mounted) return;
    setState(() => _onboarded = true);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      // Lets the Zara bubble hide (pointer + semantics) while a
      // dialog/sheet/menu route is open, on Android and iOS alike.
      navigatorObservers: [zaraRouteObserver],
      title: 'Zebra Guardian',
      theme: AppTheme.data(_themeId, Brightness.light),
      darkTheme: AppTheme.data(_themeId, Brightness.dark),
      themeMode: _themeMode.themeMode,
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
      builder: (context, child) => AppStringsScope(
        language: _language,
        // Floating Zara bubble overlays every main page (tabs and
        // pushed routes); hidden during splash/onboarding.
        child: ZaraBubbleHost(
          repository: _activeRepository,
          navigatorKey: _navigatorKey,
          visible: _loaded && _onboarded,
          child: child!,
        ),
      ),
      // Widget deep links are routed by the home_widget stream in
      // HomeShell. The engine would ALSO push a route for the
      // intent data on every warm widget tap (pushRouteInformation
      // with the zebraguardian:// URI), stacking a second shell
      // over the app; flutter_deeplinking_enabled=false in the
      // Android manifest turns that off. Do not remove it.
      home: !_loaded
          ? const _SplashPage()
          : _onboarded
          ? HomeShell(
              key: ValueKey(_demoDataOn),
              repository: _activeRepository,
              settingsRepository: widget.repository,
              demoDataActive: _demoDataOn && widget.demoRepository != null,
              themeId: _themeId,
              onThemeChanged: _setTheme,
              themeMode: _themeMode,
              onThemeModeChanged: _setThemeMode,
              language: _language,
              onLanguageChanged: _setLanguage,
            )
          : OnboardingGate(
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
    required this.themeId,
    required this.onThemeChanged,
    required this.language,
    required this.onLanguageChanged,
    required this.onFinish,
  });

  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  /// Finishing reports the guided-mode choice and the packs
  /// picked on the page.
  final ValueChanged<OnboardingResult> onFinish;

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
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
    this.settingsRepository,
    this.demoDataActive = false,
    required this.themeId,
    required this.onThemeChanged,
    this.themeMode = AppThemeModePreference.system,
    this.onThemeModeChanged,
    required this.language,
    required this.onLanguageChanged,
  });

  final LogRepository repository;

  /// The real store, when [repository] is the demo-data
  /// store: Profile and Care settings, entitlement, and
  /// billing always come from the real store. Null when
  /// one store serves both roles.
  final LogRepository? settingsRepository;

  /// True while the shell is showing the sandboxed demo
  /// dataset; drives the slim demo-data banner.
  final bool demoDataActive;
  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;
  final AppThemeModePreference themeMode;
  final ValueChanged<AppThemeModePreference>? onThemeModeChanged;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;

  // Tab positions in [_pages]: Today, Log, Pantry, Insights, Care.
  static const _todayTab = 0;
  static const _logTab = 1;
  static const _pantryTab = 2;
  static const _insightsTab = 3;

  /// Widget snapshots publish the ACTIVE store's data
  /// (2026-11-10): while demo mode is on, the home-screen
  /// widgets show the demo dataset the user is looking at,
  /// and switching demo off republishes the real numbers, so
  /// a glanceable surface never contradicts the app and demo
  /// numbers never linger after demo ends. The snapshot's
  /// language still comes from the real store (settings live
  /// there), via the suite's settingsRepository parameter.
  LogRepository get _publishRepository => widget.repository;

  final List<StreamSubscription<dynamic>> _widgetSubs = [];
  Timer? _publishTimer;

  // Stable page list: built once in initState so that build() does not
  // re-instantiate five page widgets on every data-driven setState call.
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Build the page list once. Navigation callbacks reference `this`
    // and remain valid for the lifetime of the state.
    _pages = [
      ZaraContextReporter(
        id: ZaraContextId.todayTasks,
        child: TodayPage(
          repository: widget.repository,
          onQuickLog: _goToLog,
          onScan: () => _openScan(),
          onShowInsights: _goToInsights,
          onOpenFavoriteProduct: (barcode) =>
              _openScan(initialBarcode: barcode),
          onFeelCheckIn: _openFlare,
          onVoiceLog: _openVoiceLog,
        ),
      ),
      ZaraContextReporter(
        id: ZaraContextId.logSymptom,
        child: LogHubPage(repository: widget.repository),
      ),
      ZaraContextReporter(
        id: ZaraContextId.pantryScan,
        child: PantryPage(repository: widget.repository),
      ),
      ZaraContextReporter(
        id: ZaraContextId.insightsWidgets,
        child: InsightsPage(repository: widget.repository),
      ),
      ZaraContextReporter(
        id: ZaraContextId.careReport,
        child: CarePage(
          repository: widget.repository,
          settingsRepository: widget.settingsRepository,
          demoDataActive: widget.demoDataActive,
        ),
      ),
    ];
    // Widget taps (home screen and watch surfaces) route into the
    // same navigation the shell already uses.
    _widgetSubs.add(ZebraHomeWidget.taps.listen(_routeTile, onError: (_) {}));
    // Republish the widget snapshot whenever the data behind it
    // changes: today's log/meds, or the pantry contents.
    _widgetSubs.add(
      _publishRepository.watchTodayData().listen((_) => _schedulePublish()),
    );
    _widgetSubs.add(
      _publishRepository.watchPantryItems().listen((_) => _schedulePublish()),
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
    unawaited(_publishWidgets());
  }

  void _routeTile(ZebraWidgetTile tile) {
    if (!mounted) return;
    switch (tile.id) {
      case 'scan':
        _openScan();
      case 'symptom':
        _openSymptomLog();
      case 'log':
        setState(() => _index = _logTab);
      case 'pantry':
        setState(() => _index = _pantryTab);
      case 'today':
        setState(() => _index = _todayTab);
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
    _publishTimer = Timer(const Duration(milliseconds: 400), _publishWidgets);
  }

  /// Widgets and the watch are glanceable, best-effort surfaces: a
  /// platform failure here must never disturb the app itself.
  Future<void> _publishWidgets() async {
    try {
      await ZebraWidgetSuite.publish(
        _publishRepository,
        settingsRepository: widget.settingsRepository,
      );
    } on MissingPluginException {
      // No widget platform in this environment.
    } on PlatformException {
      // Widget storage unavailable right now; next change republishes.
    }
  }

  void _goToLog() => setState(() => _index = _logTab);
  void _goToInsights() => setState(() => _index = _insightsTab);

  /// Pushes [page] and refreshes the shell when it pops: the page may
  /// have logged, scanned, or changed a setting the shell displays.
  Future<void> _pushPage(Widget page, {ZaraContextId? zaraContext}) async {
    final wrapped = zaraContext == null
        ? page
        : ZaraContextReporter(id: zaraContext, child: page);
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => wrapped));
    if (mounted) setState(() {});
  }

  Future<void> _openScan({String? initialBarcode}) async => _pushPage(
    ScanPage(repository: widget.repository, initialBarcode: initialBarcode),
    zaraContext: ZaraContextId.pantryScan,
  );

  Future<void> _openProfile() async => _pushPage(
    ProfilePage(
      repository: widget.repository,
      settingsRepository: widget.settingsRepository,
      demoDataActive: widget.demoDataActive,
      themeId: widget.themeId,
      onThemeChanged: widget.onThemeChanged,
      themeMode: widget.themeMode,
      onThemeModeChanged: widget.onThemeModeChanged,
      language: widget.language,
      onLanguageChanged: widget.onLanguageChanged,
    ),
  );

  Future<void> _openFlare() async => _pushPage(
    FlareLogPage(repository: widget.repository),
    zaraContext: ZaraContextId.logSymptom,
  );

  /// Today's direct voice entry (product/UX audit, 2026-12-04):
  /// straight to the voice log page, bypassing the Log hub.
  Future<void> _openVoiceLog() async => _pushPage(
    QuickNotePage(repository: widget.repository, autoStartVoice: true),
    zaraContext: ZaraContextId.logSymptom,
  );

  /// The widget one-tap symptom entry (Novellia borrow,
  /// 2026-12-08): straight to the symptom log page, bypassing the
  /// Log hub. The Log tab is selected underneath, so backing out
  /// of the symptom page lands on the hub for the next log.
  Future<void> _openSymptomLog() async {
    setState(() => _index = _logTab);
    await _pushPage(
      SymptomLogPage(repository: widget.repository),
      zaraContext: ZaraContextId.logSymptom,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zebra Guardian'),
        actions: [
          // v48: Zara left of help (?); floating bubble retained.
          ZaraTopBarButton(repository: widget.repository),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: context.appLanguage == AppLanguage.spanish
                ? 'Ayuda'
                : 'Help',
            onPressed: () => openHelpCenter(context),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: context.strings.profileTooltip,
            onPressed: _openProfile,
          ),
        ],
      ),
      body: Column(
        children: [
          if (widget.demoDataActive)
            Container(
              width: double.infinity,
              color: context.tokens.terracotta,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Text(
                context.strings.demoDataBannerLabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.tokens.onTerracotta,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Expanded(
            child: AnimatedSwitcher(
              // Reduce-motion: no page-switch animation when the system
              // asks for calm.
              duration: prefersReducedMotion(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
            ),
          ),
        ],
      ),
      // No floating Scan button. Tony (2026-11-04): the floating
      // button only obscures content. Scan stays one tap away on the
      // Today page's "Scan a food" card, the Pantry scan action, and
      // the home-screen widgets, which all call _openScan.
      bottomNavigationBar: _HomeNavBar(
        index: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

/// The floating-pill bottom navigation bar, extracted as a StatelessWidget
/// so it only rebuilds when _index changes — not on every data-driven
/// setState call in _HomeShellState.
class _HomeNavBar extends StatelessWidget {
  const _HomeNavBar({required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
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
                ? Border.all(color: tokens.outline, width: tokens.borderWidth)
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
                    onTap: () => onTap(i),
                    child: Semantics(
                      button: true,
                      selected: i == index,
                      label: destinations[i].$2,
                      // Gaila adaptation (2026-12-09): the
                      // selected destination sits in a filled
                      // pill, her selected-state treatment.
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: i == index
                              ? scheme.secondaryContainer
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              destinations[i].$1,
                              size: 22,
                              color: i == index
                                  ? scheme.onSecondaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              destinations[i].$2,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: i == index
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: i == index
                                    ? scheme.onSecondaryContainer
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
