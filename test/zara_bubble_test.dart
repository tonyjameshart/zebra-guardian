import 'package:drift/native.dart';
import 'package:flutter/material.dart';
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
  }) {
    return MaterialApp(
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
          child: const Scaffold(body: Center(child: Text('page body'))),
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
}
