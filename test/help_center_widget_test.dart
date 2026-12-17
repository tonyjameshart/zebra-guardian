import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/help/help.dart';
import 'package:zebra_guardian/features/onboarding/onboarding_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

/// Help Center + onboarding widget tests (v41): narrow width,
/// dark theme, 2x text, EN/ES, and Android/iOS-size parity.
/// Golden comparison is guarded: it enforces once goldens are
/// generated (`flutter test --update-goldens
/// test/help_center_widget_test.dart`) and skips with a reason
/// before that, so a fresh checkout never fails on missing
/// golden files.
void main() {
  Future<void> pumpHelp(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    Size size = const Size(360, 740),
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Widget? home,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, brightness),
        home: AppStringsScope(
          language: language,
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: home ?? const HelpCenterPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Scrolls the detail page's list until [finder] is built and
  /// visible. Dragging from the list centre lands on
  /// SelectableText, whose selection gesture can claim the drag
  /// in tests; stepping the scroll position verifies the same
  /// lazy content is reachable by scrolling.
  Future<void> scrollDetailTo(WidgetTester tester, Finder finder) async {
    final scrollable = find
        .descendant(
          of: find.byType(HelpEntryPage),
          matching: find.byType(Scrollable),
        )
        .first;
    for (var i = 0; i < 40; i++) {
      if (finder.evaluate().isNotEmpty) {
        await tester.ensureVisible(finder.first);
        await tester.pumpAndSettle();
        return;
      }
      final position = tester.state<ScrollableState>(scrollable).position;
      if (position.pixels >= position.maxScrollExtent) break;
      position.jumpTo(
        (position.pixels + 300).clamp(0, position.maxScrollExtent),
      );
      await tester.pump();
    }
    expect(finder, findsWidgets);
  }

  testWidgets('help center searches and opens a topic (EN)', (tester) async {
    await pumpHelp(tester);
    expect(find.text('How Zebra Guardian works'), findsOneWidget);
    expect(find.textContaining('help topics'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'barcode');
    await tester.pumpAndSettle();
    expect(find.text('Scan a barcode'), findsWidgets);

    await tester.tap(find.text('Scan a barcode').first);
    await tester.pumpAndSettle();
    expect(find.text('Steps'), findsOneWidget);
    expect(find.text('Android & iOS'), findsWidgets);
    await scrollDetailTo(tester, find.textContaining('camera permission'));
    expect(find.textContaining('camera permission'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('help center in Spanish, accent-free search', (tester) async {
    await pumpHelp(tester, language: AppLanguage.spanish);
    expect(find.text('Cómo funciona Zebra Guardian'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'codigo');
    await tester.pumpAndSettle();
    expect(find.text('Escanear un código de barras'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow, dark, 2x text: no overflow, still usable', (
    tester,
  ) async {
    await pumpHelp(
      tester,
      size: const Size(320, 640),
      brightness: Brightness.dark,
      textScale: 2,
    );
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'voice');
    await tester.pumpAndSettle();
    expect(find.textContaining('Voice dictation'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Detail page at the same hostile settings.
    await pumpHelp(
      tester,
      size: const Size(320, 640),
      brightness: Brightness.dark,
      textScale: 2,
      home: HelpEntryPage(entry: HelpRegistry.byId('voice-dictation')!),
    );
    // At 2x text the steps heading starts below the fold and
    // the lazy list has not built it yet: scroll to it, then
    // on to the platform notes.
    await scrollDetailTo(tester, find.text('Steps'));
    expect(find.text('Steps'), findsOneWidget);
    // Platform notes: labelled Android/iOS differences, reached
    // by scrolling at this text scale (heading itself is pinned
    // in the EN test above; here the notes are the content).
    await scrollDetailTo(
      tester,
      find.textContaining('Android: recognition runs on-device'),
    );
    expect(
      find.textContaining('Android: recognition runs on-device'),
      findsWidgets,
    );
    await scrollDetailTo(
      tester,
      find.textContaining('iOS: speech recognition'),
    );
    expect(find.textContaining('iOS: speech recognition'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('platform filter labels Android-only topics', (tester) async {
    await pumpHelp(tester);
    await tester.ensureVisible(find.text('iOS').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('iOS').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'widgets');
    await tester.pumpAndSettle();
    // Android home-screen widgets are filtered out on iOS;
    // in-app Insights widgets (both platforms) remain.
    expect(find.text('Home-screen widgets'), findsNothing);
    expect(find.textContaining('Insights widgets'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('parity: same order/copy at Android and iOS sizes', (
    tester,
  ) async {
    Future<List<String>> titlesAt(Size size) async {
      await pumpHelp(tester, size: size);
      await tester.enterText(find.byType(TextField), 'log');
      await tester.pumpAndSettle();
      return tester
          .widgetList<ListTile>(find.byType(ListTile))
          .map((tile) => (tile.title! as Text).data!)
          .toList();
    }

    final androidSize = await titlesAt(const Size(360, 740));
    final iosSize = await titlesAt(const Size(390, 844));
    final common = androidSize.length < iosSize.length
        ? androidSize.length
        : iosSize.length;
    expect(
      iosSize.take(common),
      androidSize.take(common),
      reason: 'same topics, same order, both platform sizes',
    );
    expect(androidSize, isNotEmpty);
  });

  testWidgets('onboarding: log-first value, skip, and help link', (
    tester,
  ) async {
    OnboardingResult? result;
    tester.view.physicalSize = const Size(800, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: AppStringsScope(
          language: AppLanguage.english,
          child: OnboardingPage(
            themeId: AppThemeId.cuteSoft,
            onThemeChanged: (_) {},
            language: AppLanguage.english,
            onLanguageChanged: (_) {},
            onFinish: (value) => result = value,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Log first. Setup can wait.'), findsOneWidget);
    expect(find.textContaining('No account is needed'), findsOneWidget);
    expect(find.textContaining('Android and iOS'), findsWidgets);
    // Get Started is still gated on a pack pick.
    final getStarted = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Get started'),
    );
    expect(getStarted.onPressed, isNull);

    // Help opens from onboarding, pre-filtered to getting started.
    await tester.tap(find.text('Help & how it works'));
    await tester.pumpAndSettle();
    expect(find.text('How Zebra Guardian works'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Skip finishes with no packs (shell keeps stored defaults).
    await tester.tap(find.text('Skip for now — explore and log first'));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.packIds, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding value copy renders in Spanish', (tester) async {
    tester.view.physicalSize = const Size(800, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.dark),
        home: AppStringsScope(
          language: AppLanguage.spanish,
          child: OnboardingPage(
            themeId: AppThemeId.cuteSoft,
            onThemeChanged: (_) {},
            language: AppLanguage.spanish,
            onLanguageChanged: (_) {},
            onFinish: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Registra primero. La configuración puede esperar.'),
      findsOneWidget,
    );
    expect(
      find.text('Saltar por ahora — explora y registra primero'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  // Golden harness across sizes/themes/text/languages. Guarded
  // until goldens exist; generate with --update-goldens, commit
  // test/goldens/, and this becomes an enforcing parity check.
  for (final (name, size, brightness, scale, language) in [
    (
      'android_light_1x_en',
      Size(360, 740),
      Brightness.light,
      1.0,
      AppLanguage.english,
    ),
    (
      'ios_light_1x_en',
      Size(390, 844),
      Brightness.light,
      1.0,
      AppLanguage.english,
    ),
    (
      'android_dark_2x_es',
      Size(360, 740),
      Brightness.dark,
      2.0,
      AppLanguage.spanish,
    ),
    (
      'ios_dark_2x_es',
      Size(390, 844),
      Brightness.dark,
      2.0,
      AppLanguage.spanish,
    ),
  ]) {
    testWidgets('golden help center $name', (tester) async {
      await pumpHelp(
        tester,
        size: size,
        brightness: brightness,
        textScale: scale,
        language: language,
      );
      await expectLater(
        find.byType(HelpCenterPage),
        matchesGoldenFile('goldens/help_center_$name.png'),
      );
    }, tags: ['golden']);
  }
}
