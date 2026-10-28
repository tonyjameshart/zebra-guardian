import 'package:flutter/material.dart';

import 'core/database/app_database.dart';
import 'core/database/log_repository.dart';
import 'features/care/care_page.dart';
import 'features/insights/insights_page.dart';
import 'features/log/log_page.dart';
import 'features/today/today_page.dart';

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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7A8B5A)),
        useMaterial3: true,
      ),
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

  @override
  Widget build(BuildContext context) {
    final pages = [
      TodayPage(repository: widget.repository),
      LogPage(repository: widget.repository),
      InsightsPage(repository: widget.repository),
      CarePage(repository: widget.repository),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Zebra Guardian')),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today), label: 'Today'),
          NavigationDestination(icon: Icon(Icons.edit_note), label: 'Log'),
          NavigationDestination(
              icon: Icon(Icons.insights), label: 'Insights'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'Care'),
        ],
      ),
    );
  }
}
