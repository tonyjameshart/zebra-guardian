import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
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

  Widget app({
    AppLanguage language = AppLanguage.english,
    Brightness brightness = Brightness.light,
    bool reducedMotion = false,
    double textScale = 1,
    ZaraContextId contextId = ZaraContextId.todayTasks,
    Widget? body,
  }) {
    return MaterialApp(
      // Same wiring as main.dart: bubble hides under popups.
      navigatorObservers: [zaraRouteObserver],
      theme: AppTheme.data(AppThemeId.cuteSoft, brightness),
      builder: (context, child) => AppStringsScope(
        language: language,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reducedMotion,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
      ),
      home: ZaraBubbleHost(
        repository: repository,
        child: ZaraContextReporter(
          id: contextId,
          child: Scaffold(body: body ?? const Center(child: Text('page body'))),
        ),
      ),
    );
  }

  Future<void> cleanup(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await tester.pump();
  }

  testWidgets('bubble overlays page and opens context sheet', (tester) async {
    await tester.pumpWidget(app());
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('zara-bubble')), findsOneWidget);
    expect(find.byType(ZaraFace), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('zara-bubble')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ask Zara'), findsOneWidget);
    expect(find.text('Today · tasks'), findsOneWidget);
    expect(find.text('How do I add a task?'), findsOneWidget);
    expect(find.textContaining('On this phone only'), findsOneWidget);

    await tester.tap(find.text('How do I add a task?'));
    await tester.pump();
    expect(find.textContaining('Add task'), findsWidgets);
    expect(find.textContaining('Not medical advice'), findsOneWidget);
    // Privacy: the answer is plain text, never SelectableText
    // (a copy would ride Universal Clipboard to other devices).
    expect(find.byType(SelectableText), findsNothing);
    await cleanup(tester);
  });

  testWidgets('context switching: pushed context wins, pop restores', (
    tester,
  ) async {
    await tester.pumpWidget(app(contextId: ZaraContextId.careReport));
    await tester.pump();
    await tester.pump();
    expect(zaraCurrentContext.value.id, ZaraContextId.careReport);

    final token = registerZaraContext(ZaraContextId.medication);
    await tester.pump();
    await tester.pump();
    expect(zaraCurrentContext.value.id, ZaraContextId.medication);

    unregisterZaraContext(token);
    await tester.pump();
    await tester.pump();
    expect(zaraCurrentContext.value.id, ZaraContextId.careReport);
    await cleanup(tester);
  });

  testWidgets('reduced motion: bubble settles, still tappable', (tester) async {
    await tester.pumpWidget(app(reducedMotion: true));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('zara-bubble')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('zara-bubble')));
    await tester.pumpAndSettle();
    expect(find.text('Ask Zara'), findsOneWidget);
    await cleanup(tester);
  });

  testWidgets('spanish sheet with spanish context and suggestions', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        language: AppLanguage.spanish,
        contextId: ZaraContextId.pantryScan,
        reducedMotion: true,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('zara-bubble')));
    await tester.pumpAndSettle();
    expect(find.text('Pregunta a Zara'), findsOneWidget);
    expect(find.text('Despensa · escaneo'), findsOneWidget);
    expect(find.text('¿Cómo funciona el escaneo de códigos?'), findsOneWidget);
    await cleanup(tester);
  });

  testWidgets('narrow 320dp, 2x text, dark: bubble and sheet fit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        brightness: Brightness.dark,
        reducedMotion: true,
        textScale: 2,
        contextId: ZaraContextId.insightsAssessments,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('zara-bubble')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('zara-bubble')));
    await tester.pumpAndSettle();
    expect(find.text('Ask Zara'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await cleanup(tester);
  });

  testWidgets('dragging snaps bubble to nearest edge', (tester) async {
    await tester.pumpWidget(app(reducedMotion: true));
    await tester.pumpAndSettle();
    final bubble = find.byKey(const ValueKey('zara-bubble'));
    final before = tester.getTopLeft(bubble);
    expect(before.dx, greaterThan(400)); // default right edge
    await tester.drag(bubble, const Offset(-500, -100));
    await tester.pumpAndSettle();
    final after = tester.getTopLeft(bubble);
    expect(after.dx, 16); // snapped to left margin
    await cleanup(tester);
  });

  test('help answers are deterministic and refuse diagnosis/dosing', () {
    final ctx = kZaraContexts[ZaraContextId.medication]!;
    expect(
      zaraHelpAnswer('How do reminders work?', ctx, false),
      contains('never suggest doses'),
    );
    expect(
      zaraHelpAnswer('What dose should I take?', ctx, false),
      contains('do not diagnose or suggest doses'),
    );
    expect(
      zaraHelpAnswer('¿Mis datos son privados?', ctx, true),
      contains('teléfono'),
    );
    // Logged-data questions route to ZaraAssistant (null here).
    expect(zaraHelpAnswer('What changed?', ctx, false), isNull);
    expect(zaraHelpAnswer('Prepare my visit', ctx, false), isNull);
  });
  // ---- v41 Grok fixes -------------------------------------------

  testWidgets('H1: dialog renders above bubble; bubble cannot stack a sheet', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        reducedMotion: true,
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const AlertDialog(title: Text('A dialog')),
              ),
              child: const Text('open dialog'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bubble = find.byKey(const ValueKey('zara-bubble'));
    expect(bubble, findsOneWidget);
    final bubbleCenter = tester.getCenter(bubble);

    await tester.tap(find.text('open dialog'));
    await tester.pumpAndSettle();
    expect(find.text('A dialog'), findsOneWidget);
    // Modal barrier excludes the bubble from semantics.
    expect(find.bySemanticsLabel('Ask Zara about Today · tasks'), findsNothing);

    // Tapping where the bubble sits hits the barrier (dismisses
    // the dialog), never the bubble: no Zara sheet stacks.
    await tester.tapAt(bubbleCenter);
    await tester.pumpAndSettle();
    expect(find.text('A dialog'), findsNothing);
    expect(find.byType(ZaraSheet), findsNothing);
    expect(find.text('Ask Zara'), findsNothing);
    semantics.dispose();
    await cleanup(tester);
  });

  testWidgets('H1: one sheet at a time; guard resets after close', (
    tester,
  ) async {
    await tester.pumpWidget(app(reducedMotion: true));
    await tester.pumpAndSettle();
    final bubble = find.byKey(const ValueKey('zara-bubble'));
    await tester.tap(bubble);
    await tester.pumpAndSettle();
    expect(find.byType(ZaraSheet), findsOneWidget);
    // Close via the sheet's own close button, then reopen: the
    // sheet-open guard must have reset.
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(ZaraSheet), findsNothing);
    await tester.tap(bubble);
    await tester.pumpAndSettle();
    expect(find.byType(ZaraSheet), findsOneWidget);
    await cleanup(tester);
  });

  testWidgets('M1: safe-area bounds in landscape notch, kept on rotate', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(
      left: 47,
      right: 47,
      bottom: 21,
    );
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(reducedMotion: true));
    await tester.pumpAndSettle();
    final bubble = find.byKey(const ValueKey('zara-bubble'));
    // Right edge inside the notch inset; bottom above the nav
    // reserve (96) rather than the home indicator alone.
    expect(
      tester.getTopLeft(bubble),
      const Offset(800 - 47 - 16 - 56, 360 - 56 - 96),
    );

    // Rotate to portrait: same edge, same relative height.
    tester.view.physicalSize = const Size(360, 800);
    tester.view.padding = const FakeViewPadding(bottom: 34);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(bubble),
      const Offset(360 - 16 - 56, 800 - 56 - 96),
    );
    await cleanup(tester);
  });

  testWidgets('hide via long-press, restore via edge tab; SR actions exist', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(reducedMotion: true));
    await tester.pumpAndSettle();
    final bubble = find.byKey(const ValueKey('zara-bubble'));
    final node = tester.getSemantics(bubble);
    expect(
      node.getSemanticsData().customSemanticsActionIds?.length ?? 0,
      greaterThanOrEqualTo(4),
      reason: 'hide + move side/up/down screen-reader actions',
    );

    await tester.longPress(bubble);
    await tester.pumpAndSettle();
    expect(bubble, findsNothing);
    final tab = find.byKey(const ValueKey('zara-bubble-tab'));
    expect(tab, findsOneWidget);
    expect(find.bySemanticsLabel('Show Zara bubble'), findsOneWidget);

    await tester.tap(tab);
    await tester.pumpAndSettle();
    expect(bubble, findsOneWidget);
    semantics.dispose();
    await cleanup(tester);
  });

  testWidgets('M5: app-switcher cover on inactive, gone on resumed', (
    tester,
  ) async {
    await tester.pumpWidget(app(reducedMotion: true));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('zara-privacy-cover')), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.byKey(const ValueKey('zara-privacy-cover')), findsOneWidget);
    expect(find.byKey(const ValueKey('zara-bubble')), findsNothing);
    expect(find.text('page body'), findsOneWidget); // covered, not removed

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('zara-privacy-cover')), findsNothing);
    expect(find.byKey(const ValueKey('zara-bubble')), findsOneWidget);
    await cleanup(tester);
  });

  testWidgets('M4: answer is announced to the screen reader', (tester) async {
    final announcements = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/accessibility', (message) async {
          final decoded = const StandardMessageCodec().decodeMessage(message);
          if (decoded is Map<dynamic, dynamic> &&
              decoded['type'] == 'announce') {
            final data = decoded['data'] as Map<dynamic, dynamic>;
            announcements.add('${data['message']}');
          }
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMessageHandler('flutter/accessibility', null);
    });
    await tester.pumpWidget(app(reducedMotion: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('zara-bubble')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How do I add a task?'));
    await tester.pumpAndSettle();
    expect(announcements.join('\n'), contains('Add task'));
    await cleanup(tester);
  });

  test('M2/M3: Spanish chips route; data questions are not hijacked', () {
    final ctx = kZaraContexts[ZaraContextId.connections]!;
    // M2: the Spanish conexiones chip reaches help.
    expect(
      zaraHelpAnswer('¿Cómo funcionan las conexiones?', ctx, true),
      contains('Conexiones muestra'),
    );
    // M3: data intent wins over topic keywords.
    for (final q in [
      'What should I tell my doctor at my doctor visit?',
      'Prepare my doctor visit summary',
      'What helped my pain?',
      'What was helpful last week?',
      'What did my import show?',
      'Show my imported sleep data',
      'Did I take my medication yesterday?',
      'How often did I log pain last week?',
      '¿Qué me ayudó con el dolor?',
      'Prepara mi visita al médico',
      '¿Qué muestran mis datos importados?',
      '¿Tomé mi medicamento ayer?',
    ]) {
      expect(zaraHelpAnswer(q, ctx, q.contains('¿')), isNull, reason: q);
    }
    // Explicit feature how-tos still reach help.
    expect(zaraHelpAnswer('How do I import my data?', ctx, false), isNotNull);
    expect(zaraHelpAnswer('¿Cómo importo mis datos?', ctx, true), isNotNull);
    expect(
      zaraHelpAnswer('How do I make a doctor report?', ctx, false),
      contains('doctor report'),
    );
    expect(zaraHelpAnswer('How do I export my data?', ctx, false), isNotNull);
  });

  test('every suggested chip routes to help or data, EN and ES', () {
    const dataMarkers = [
      'changed',
      'cambió',
      'patterns',
      'patrón',
      'Prepare my visit',
      'Prepara mi visita',
    ];
    for (final context in kZaraContexts.values) {
      for (final es in [false, true]) {
        final suggestions = context.suggested(es);
        expect(suggestions.length, context.suggestedEn.length);
        for (final suggestion in suggestions) {
          final isData = dataMarkers.any(suggestion.contains);
          final answer = zaraHelpAnswer(suggestion, context, es);
          if (isData) {
            expect(answer, isNull, reason: suggestion);
          } else {
            expect(answer, isNotNull, reason: suggestion);
          }
        }
      }
      expect(context.titleEn, isNotEmpty);
      expect(context.titleEs, isNotEmpty);
      expect(context.summaryEn, isNotEmpty);
      expect(context.summaryEs, isNotEmpty);
      expect(context.summaryEs, isNot(context.summaryEn));
    }
  });

  test('platform-aware help: differences labelled, never cross-claimed', () {
    final ctx = kZaraContexts[ZaraContextId.connections]!;
    String? ask(String q, ZaraPlatform p, [bool es = false]) =>
        zaraHelpAnswer(q, ctx, es, platform: p);

    final android = ask('How do connections work?', ZaraPlatform.android)!;
    expect(android, contains('Android:'));
    expect(android, contains('Health Connect'));
    expect(android, isNot(contains('iOS:')));

    final ios = ask('How do connections work?', ZaraPlatform.ios)!;
    expect(ios, contains('iOS:'));
    expect(ios, contains('HealthKit'));
    expect(ios, contains('not connected'));
    expect(ios, isNot(contains('Android:')));

    final both = ask('How do connections work?', ZaraPlatform.other)!;
    expect(both, contains('Android:'));
    expect(both, contains('iOS:'));

    // Spanish labels too.
    final iosEs = ask(
      '¿Cómo funcionan las conexiones?',
      ZaraPlatform.ios,
      true,
    )!;
    expect(iosEs, contains('iOS:'));
    expect(iosEs, contains('HealthKit'));

    expect(
      ask('How do reminders work?', ZaraPlatform.ios),
      contains('no notification permission'),
    );
    expect(
      ask('How do reminders work?', ZaraPlatform.android),
      contains('Android 13'),
    );
    expect(ask('How do I back up?', ZaraPlatform.ios), contains('iCloud'));
    expect(
      ask('How do I back up?', ZaraPlatform.android),
      contains('auto-backup is off'),
    );
    expect(
      ask('Home screen widget?', ZaraPlatform.ios),
      contains('no iOS home-screen widget'),
    );
    expect(
      ask('Home screen widget?', ZaraPlatform.android),
      contains('launcher'),
    );
    expect(
      ask('How does voice logging work?', ZaraPlatform.ios),
      contains('speech-recognition permissions'),
    );
    expect(
      ask('How do I share my report?', ZaraPlatform.ios),
      contains('AirDrop'),
    );
    expect(
      ask('Where do I change permissions?', ZaraPlatform.ios),
      contains('Settings → Zebra Guardian'),
    );
    expect(
      ask('Where do I change permissions?', ZaraPlatform.android),
      contains('Settings → Apps'),
    );
    expect(
      ask('Is my data private?', ZaraPlatform.ios),
      contains('excluded from iCloud'),
    );
  });

  test('bubble strings EN/ES parity', () {
    final en = ZaraBubbleStrings.en.all;
    final es = ZaraBubbleStrings.es.all;
    expect(es.length, en.length);
    for (var i = 0; i < en.length; i++) {
      expect(en[i], isNotEmpty);
      expect(es[i], isNotEmpty);
      expect(es[i], isNot(en[i]), reason: 'string $i not translated');
    }
  });

  // Parity: identical sheet layout/order on Android and iOS
  // across sizes, themes, text scales and languages. Only the
  // platform chip label differs. (Golden files need a Flutter
  // SDK to generate; these geometry/order assertions run
  // everywhere and pin the same contract.)
  testWidgets('sheet parity Android/iOS: same order, same geometry', (
    tester,
  ) async {
    Future<Map<String, Offset>> pumpSheet({
      required ZaraPlatform platform,
      required AppLanguage language,
      required Size size,
      required double textScale,
      required Brightness brightness,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final es = language == AppLanguage.spanish;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.data(AppThemeId.cuteSoft, brightness),
          builder: (context, child) => AppStringsScope(
            language: language,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: TextScaler.linear(textScale),
              ),
              child: child!,
            ),
          ),
          home: Scaffold(
            body: ZaraSheet(
              repository: repository,
              pageContext: kZaraContexts[ZaraContextId.general]!,
              platform: platform,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final strings = ZaraBubbleStrings.of(es);
      final context = kZaraContexts[ZaraContextId.general]!;
      Offset at(String text) => tester.getTopLeft(find.text(text).first);
      final positions = <String, Offset>{
        'title': at(strings.askZara),
        'contextChip': at(context.title(es)),
        'platformChip': at(platform.label(es)),
        'summary': at(context.summary(es)),
        'suggestion': at(context.suggested(es).first),
        'question': at(strings.yourQuestion),
      };
      expect(tester.takeException(), isNull);
      await cleanup(tester);
      return positions;
    }

    for (final config in [
      (size: const Size(800, 600), scale: 1.0),
      (size: const Size(320, 640), scale: 2.0),
      (size: const Size(800, 360), scale: 1.0),
    ]) {
      for (final language in AppLanguage.values) {
        for (final brightness in Brightness.values) {
          final android = await pumpSheet(
            platform: ZaraPlatform.android,
            language: language,
            size: config.size,
            textScale: config.scale,
            brightness: brightness,
          );
          final ios = await pumpSheet(
            platform: ZaraPlatform.ios,
            language: language,
            size: config.size,
            textScale: config.scale,
            brightness: brightness,
          );
          // Same reading order on both platforms, every config.
          for (final positions in [android, ios]) {
            expect(
              positions['title']!.dy,
              lessThan(positions['contextChip']!.dy),
            );
            expect(
              positions['contextChip']!.dy,
              lessThanOrEqualTo(positions['platformChip']!.dy),
            );
            expect(
              positions['platformChip']!.dy,
              lessThan(positions['summary']!.dy),
            );
            expect(
              positions['summary']!.dy,
              lessThan(positions['suggestion']!.dy),
            );
            expect(
              positions['suggestion']!.dy,
              lessThan(positions['question']!.dy),
            );
          }
          // Exact geometry parity at the normal config; at
          // extreme text scale the longer "Android" chip label
          // may wrap the chip row, which is a label-length
          // difference, not a layout difference.
          if (config.scale == 1 && config.size.width >= 800) {
            for (final key in android.keys) {
              expect(ios[key]!.dx, closeTo(android[key]!.dx, 1), reason: key);
              expect(ios[key]!.dy, closeTo(android[key]!.dy, 1), reason: key);
            }
          }
        }
      }
    }
  });
}
