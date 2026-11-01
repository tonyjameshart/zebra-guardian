import 'package:flutter/material.dart';

import 'core/database/app_database.dart';
import 'core/database/log_repository.dart';
import 'features/care/care_page.dart';
import 'features/insights/insights_page.dart';
import 'features/log/log_page.dart';
import 'features/pantry/pantry_page.dart';
import 'features/profile/profile_page.dart';
import 'features/scan/scan_page.dart';
import 'features/today/today_page.dart';
import 'theme.dart';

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
class ZebraGuardianApp extends StatelessWidget {
  const ZebraGuardianApp({super.key, required this.repository});

  final LogRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zebra Guardian',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(repository: repository),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.repository});

  final LogRepository repository;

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
        builder: (_) => ProfilePage(repository: widget.repository),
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
            tooltip: 'Allergy profile',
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
