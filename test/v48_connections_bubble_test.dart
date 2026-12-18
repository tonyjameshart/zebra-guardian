import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/companion/companion_page.dart';
import 'package:zebra_guardian/features/companion/zara_bubble.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

void main() {
  late AppDatabase db;
  late LogRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = LogRepository(db);
  });
  tearDown(() async => db.close());

  Widget companionApp() {
    return MaterialApp(
      navigatorObservers: [zaraRouteObserver],
      theme: AppTheme.data(AppThemeId.lightMeadow, Brightness.light),
      builder: (context, child) =>
          AppStringsScope(language: AppLanguage.english, child: child!),
      home: CompanionPage(repository: repository, focusConnections: true),
    );
  }

  testWidgets('v48 deep link: Eight Sleep first, expanded, visible no scroll '
      '(small screen golden)', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(companionApp());
    await tester.pumpAndSettle();

    final eight = find.text('Eight Sleep connection');
    expect(eight, findsOneWidget);
    // First thing on the page, fully above the bottom nav.
    expect(tester.getTopLeft(eight).dy, lessThan(160));
    expect(tester.getRect(eight).bottom, lessThan(640 - 34));
    // Expanded on arrival: status visible without any scroll.
    expect(find.text('Status: not connected yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(CompanionPage),
      matchesGoldenFile('goldens/v48_connections_small_360x640.png'),
    );
  });

  testWidgets('v48 connection rows are compact and collapsible', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(companionApp());
    await tester.pumpAndSettle();

    final connections = find.text('Connections');
    await tester.ensureVisible(connections);
    await tester.pumpAndSettle();
    await tester.tap(connections);
    await tester.pumpAndSettle();

    final withings = find.text('Withings');
    await tester.ensureVisible(withings);
    await tester.pumpAndSettle();
    // Compact collapsed row: name + one status line only.
    final row = find.ancestor(
      of: withings,
      matching: find.byType(ExpansionTile),
    );
    expect(tester.getSize(row.first).height, lessThanOrEqualTo(76));
    expect(find.textContaining('Sync Withings'), findsNothing);

    await tester.tap(withings);
    await tester.pumpAndSettle();
    expect(find.textContaining('Sync Withings'), findsOneWidget);
    // Connect lives inside the expanded row, left-aligned, so
    // the floating bubble cannot cover a trailing button.
    final connect = find.widgetWithText(FilledButton, 'Connect');
    expect(connect, findsWidgets);
    await tester.ensureVisible(connect.first);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(connect.first).dx, lessThan(120));
    expect(tester.takeException(), isNull);
  });

  testWidgets('v48 bubble hides on scroll, returns as edge tab', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [zaraRouteObserver],
        theme: AppTheme.data(AppThemeId.lightMeadow, Brightness.light),
        builder: (context, child) => AppStringsScope(
          language: AppLanguage.english,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
        home: ZaraBubbleHost(
          repository: repository,
          child: Scaffold(
            body: ListView(
              children: [
                for (var i = 0; i < 40; i++)
                  ListTile(
                    title: Text('Row $i'),
                    trailing: TextButton(
                      onPressed: () {},
                      child: const Text('Connect'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('zara-bubble')), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    // Minimized after scrolling: no full bubble over buttons.
    expect(find.byKey(const ValueKey('zara-bubble')), findsNothing);
    final tab = find.byKey(const ValueKey('zara-bubble-tab'));
    expect(tab, findsOneWidget);
    expect(tester.getSize(tab).width, 48);

    await tester.tap(tab);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('zara-bubble')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('v48 top Zara left of help AND floating bubble top', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [zaraRouteObserver],
        theme: AppTheme.data(AppThemeId.lightMeadow, Brightness.dark),
        builder: (context, child) => AppStringsScope(
          language: AppLanguage.english,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
        home: ZaraBubbleHost(
          repository: repository,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Zebra Guardian'),
              actions: [
                ZaraTopBarButton(repository: repository),
                IconButton(
                  icon: const Icon(Icons.help_outline),
                  tooltip: 'Help',
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.person_outline),
                  tooltip: 'Profile',
                  onPressed: () {},
                ),
              ],
            ),
            body: const Center(child: Text('page')),
            bottomNavigationBar: NavigationBar(
              selectedIndex: 3,
              destinations: const [
                NavigationDestination(icon: Icon(Icons.today), label: 'Today'),
                NavigationDestination(icon: Icon(Icons.edit), label: 'Log'),
                NavigationDestination(
                  icon: Icon(Icons.shopping_basket),
                  label: 'Pantry',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite),
                  label: 'Care',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final top = find.byKey(const ValueKey('zara-top-bar-button'));
    final help = find.byIcon(Icons.help_outline);
    expect(top, findsOneWidget);
    expect(tester.getSize(top).width, greaterThanOrEqualTo(48));
    expect(tester.getCenter(top).dx, lessThan(tester.getCenter(help).dx));
    // Floating bubble retained, default top below app bar,
    // nowhere near the bottom nav / Care destination.
    final bubble = find.byKey(const ValueKey('zara-bubble'));
    expect(bubble, findsOneWidget);
    expect(tester.getTopLeft(bubble).dy, lessThan(120));
    expect(
      tester.getRect(bubble).bottom,
      lessThan(tester.getRect(find.text('Care')).top - 100),
    );
    // Top Zara opens the same context sheet.
    await tester.tap(top);
    await tester.pumpAndSettle();
    expect(find.text('Ask Zara'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await tester.pump();
  });
}
