import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/database/app_database.dart';
import 'core/database/log_repository.dart';
import 'features/care/care_page.dart';
import 'features/insights/insights_page.dart';
import 'features/log/log_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/pantry/pantry_page.dart';
import 'features/profile/profile_page.dart';
import 'features/scan/scan_page.dart';
import 'features/today/today_page.dart';
import 'features/widget/zebra_home_widget.dart';
import 'features/widget/zebra_home_widget_suite.dart';
import 'features/widget/zebra_wear_bridge.dart';
import 'features/widget/zebra_widget_data.dart';
import 'theme.dart';
import 'theme/zebra_mascot.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await AppDatabase.openEncrypted();
  runApp(ZebraGuardianApp(repository: LogRepository(database)));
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
    if (!mounted) return;
    setState(() {
      _themeId = AppThemeId.fromStorage(themeKey);
      _onboarded = onboarded == 'true';
      _loaded = true;
    });
  }

  Future<void> _setTheme(AppThemeId id) async {
    setState(() => _themeId = id);
    await widget.repository.setSetting('theme_id', id.storageKey);
  }

  Future<void> _finishOnboarding() async {
    await widget.repository.setSetting('onboarding_complete', 'true');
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
      home: !_loaded
          ? const _SplashPage()
          : _onboarded
              ? HomeShell(
                  repository: widget.repository,
                  themeId: _themeId,
                  onThemeChanged: _setTheme,
                )
              : OnboardingGate(
                  repository: widget.repository,
                  themeId: _themeId,
                  onThemeChanged: _setTheme,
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
    required this.onFinish,
  });

  final LogRepository repository;
  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      repository: repository,
      themeId: themeId,
      onThemeChanged: onThemeChanged,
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
  });

  final LogRepository repository;
  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;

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
        ),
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
            tooltip: 'Profile and settings',
            onPressed: _openProfile,
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openScan(),
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scan'),
        backgroundColor: context.tokens.terracotta,
        foregroundColor: Colors.white,
      ),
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
    const destinations = [
      (Icons.today, 'Today'),
      (Icons.edit_note, 'Log'),
      (Icons.kitchen_outlined, 'Pantry'),
      (Icons.insights, 'Insights'),
      (Icons.favorite, 'Care'),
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
            ],
          ),
        ),
      ),
    );
  }
}
