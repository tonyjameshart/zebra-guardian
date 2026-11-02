import 'package:flutter/material.dart';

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

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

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
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today), label: 'Today'),
          NavigationDestination(icon: Icon(Icons.edit_note), label: 'Log'),
          NavigationDestination(
              icon: Icon(Icons.kitchen_outlined), label: 'Pantry'),
          NavigationDestination(
              icon: Icon(Icons.insights), label: 'Insights'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'Care'),
        ],
      ),
    );
  }
}
