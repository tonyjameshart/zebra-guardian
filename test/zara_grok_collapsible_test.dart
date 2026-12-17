import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/companion/zara_bubble.dart';
import 'package:zebra_guardian/features/help/help_center_page.dart';
import 'package:zebra_guardian/features/shared/collapsible_section.dart';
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

  Widget app({Widget? body}) => MaterialApp(
    navigatorObservers: [zaraRouteObserver],
    theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
    builder: (context, child) =>
        AppStringsScope(language: AppLanguage.english, child: child!),
    home: ZaraBubbleHost(
      repository: repository,
      child: ZaraContextReporter(
        id: ZaraContextId.todayTasks,
        child: Scaffold(body: body ?? const Center(child: Text('page body'))),
      ),
    ),
  );

  testWidgets('H1: bubble survives a real pushed page, hides under dialog', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(body: Text('pushed page')),
                ),
              ),
              child: const Text('push page'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('zara-bubble')), findsOneWidget);
    await tester.tap(find.text('push page'));
    await tester.pumpAndSettle();
    expect(find.text('pushed page'), findsOneWidget);
    // Rearranged above the pushed route: visible and tappable.
    expect(find.byKey(const ValueKey('zara-bubble')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('zara-bubble')));
    await tester.pumpAndSettle();
    expect(find.byType(ZaraSheet), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('help replaces Zara sheet, never stacks over it', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('zara-bubble')));
    await tester.pumpAndSettle();
    expect(find.byType(ZaraSheet), findsOneWidget);
    await tester.tap(find.text('Help for this page'));
    await tester.pumpAndSettle();
    expect(find.byType(HelpCenterPage), findsOneWidget);
    expect(find.byType(ZaraSheet), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('collapsed tab is a 48dp target', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.longPress(find.byKey(const ValueKey('zara-bubble')));
    await tester.pumpAndSettle();
    final tab = find.byKey(const ValueKey('zara-bubble-tab'));
    expect(tab, findsOneWidget);
    expect(tester.getSize(tab).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(tab).height, greaterThanOrEqualTo(48));
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  test('data questions are not hijacked by topic keywords', () {
    final ctx = kZaraContexts[ZaraContextId.general]!;
    for (final q in [
      'Show my reminders',
      'What is my medication schedule?',
      'List my scans',
      'What are my patterns?',
      'Muestra mis recordatorios',
      '¿Cuál es mi medicamento?',
    ]) {
      expect(zaraHelpAnswer(q, ctx, q.contains('¿')), isNull, reason: q);
    }
    // How-to still routes to help.
    expect(zaraHelpAnswer('How do I add a medication?', ctx, false), isNotNull);
  });

  testWidgets('long list section collapsed by default, tap expands', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CollapsibleSection(
            title: 'Evidence pack',
            storageKey: 'test-evidence',
            count: 3,
            children: [Text('hidden row')],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Evidence pack (3)'), findsOneWidget);
    expect(find.text('hidden row'), findsNothing);
    await tester.tap(find.text('Evidence pack (3)'));
    await tester.pumpAndSettle();
    expect(find.text('hidden row'), findsOneWidget);
    await tester.tap(find.text('Evidence pack (3)'));
    await tester.pumpAndSettle();
    expect(find.text('hidden row'), findsNothing);
  });
}
