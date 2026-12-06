import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/log/daily_report_page.dart';
import 'package:zebra_guardian/features/log/log_hub_page.dart';
import 'package:zebra_guardian/features/log/log_result_card.dart';
import 'package:zebra_guardian/features/log/scale_log_sheet.dart';
import 'package:zebra_guardian/features/today/today_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// Pain and Bristol scale cards (owner request, 2026-12-06):
/// two buttons on the Log hub, each opening a card whose rows
/// are themselves the buttons — one tap logs the value and lands
/// on the standard log result card.
void main() {
  Future<void> unmount(WidgetTester tester) async {
    // Unmount inside the test: the log pages' dispose cancels
    // their drift stream subscriptions, and drift schedules a
    // zero-length cleanup timer at cancel time. Unmounting here
    // lets that timer fire inside the test instead of tripping
    // the binding's pending-timer check after it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<LogRepository> newRepo() async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    // The tearDown closes the database; the repository holds no
    // other closeable state.
    addTearDown(db.close);
    return repo;
  }

  Future<void> pumpHub(
    WidgetTester tester,
    LogRepository repository, {
    AppLanguage language = AppLanguage.english,
  }) async {
    await tester.pumpWidget(
      AppStringsScope(
        language: language,
        child: MaterialApp(
          home: Scaffold(body: LogHubPage(repository: repository)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Dismisses the log result card's Done button.
  Future<void> dismissResultCard(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
  }

  group('scale strings', () {
    test('both languages carry complete scale lists', () {
      for (final s in [AppStrings.en, AppStrings.es]) {
        expect(s.painLevelLabels, hasLength(10));
        expect(s.painLevelDescriptions, hasLength(10));
        expect(s.bristolTypeLabels, hasLength(7));
        expect(s.bristolTypeDescriptions, hasLength(7));
        expect(s.stoolColorNames, hasLength(9));
        expect(s.painCardTitle, isNotEmpty);
        expect(s.bristolCardTitle, isNotEmpty);
        expect(s.bristolFlagNote, isNotEmpty);
      }
    });

    test('Spanish is a real translation, not a copy of English', () {
      expect(AppStrings.es.painLevelLabel(1), 'Sin dolor');
      expect(AppStrings.es.painLevelLabel(7), 'Inmanejable');
      expect(AppStrings.es.bristolTypeLabel(4), 'Tipo 4');
      expect(AppStrings.es.stoolColorName('classic_brown'), 'Marrón clásico');
      expect(AppStrings.es.stoolColorName('black'), 'Negro');
      expect(
        AppStrings.es.painLevelLine(7),
        'Dolor 7 · Inmanejable',
      );
      expect(
        AppStrings.es.bristolTypeLine(4, 'classic_brown'),
        'Bristol Tipo 4 · Marrón clásico',
      );
      expect(
        AppStrings.es.bristolFlagNote,
        contains('consulta con tu médico'),
      );
    });

    test('display lines compose the level, label, and color', () {
      expect(AppStrings.en.painLevelLine(7), 'Pain 7 · Unmanageable');
      expect(AppStrings.en.painLevelLine(1), 'Pain 1 · No pain');
      expect(
        AppStrings.en.painLevelDescription(10),
        contains('go to the ER'),
      );
      expect(
        AppStrings.en.bristolTypeLine(4, 'classic_brown'),
        'Bristol Type 4 · Classic brown',
      );
      expect(AppStrings.en.bristolTypeLine(7, null), 'Bristol Type 7');
      expect(
        AppStrings.en.bristolTypeDescription(1),
        contains('hard to pass'),
      );
      // An unknown stored color key shows as stored rather than
      // crashing the row.
      expect(AppStrings.en.stoolColorName('mystery'), 'mystery');
    });
  });

  group('scale storage', () {
    test('pain entries round-trip newest first', () async {
      final repo = await newRepo();
      final first = await repo.logPain(
        level: 3,
        at: DateTime(2026, 12, 6, 9, 0),
      );
      final second = await repo.logPain(
        level: 7,
        at: DateTime(2026, 12, 6, 10, 30),
      );
      final stored = await repo.pains();
      expect(stored, hasLength(2));
      expect(stored.first.level, 7);
      expect(stored.last.id, first.id);

      await repo.updatePainEntry(
        PainEntry(
          id: second.id,
          timestamp: second.timestamp,
          level: 8,
        ),
      );
      expect((await repo.pains()).first.level, 8);

      await repo.deletePain(first.id);
      expect(await repo.pains(), hasLength(1));
    });

    test('Bristol entries round-trip with and without a color', () async {
      final repo = await newRepo();
      final withColor = await repo.logBristol(
        type: 4,
        color: 'classic_brown',
        at: DateTime(2026, 12, 6, 9, 0),
      );
      final withoutColor = await repo.logBristol(
        type: 7,
        at: DateTime(2026, 12, 6, 10, 30),
      );
      final stored = await repo.bristols();
      expect(stored, hasLength(2));
      expect(stored.first.type, 7);
      expect(stored.first.color, isNull);
      expect(stored.last.id, withColor.id);
      expect(stored.last.color, 'classic_brown');

      await repo.updateBristolEntry(
        BristolEntry(
          id: withoutColor.id,
          timestamp: withoutColor.timestamp,
          type: 6,
          color: 'red',
        ),
      );
      final updated = (await repo.bristols()).first;
      expect(updated.type, 6);
      expect(updated.color, 'red');

      await repo.deleteBristol(withColor.id);
      expect(await repo.bristols(), hasLength(1));
    });

    test('watchTodayData carries today\'s pain and Bristol entries',
        () async {
      final repo = await newRepo();
      final now = DateTime.now();
      await repo.logPain(level: 5, at: now);
      await repo.logBristol(type: 3, color: 'light_brown', at: now);
      await repo.logPain(
        level: 2,
        at: now.subtract(const Duration(days: 2)),
      );

      final data = await repo.watchTodayData().first;
      expect(data.todayPains, hasLength(1));
      expect(data.todayPains.single.level, 5);
      expect(data.todayBristols, hasLength(1));
      expect(data.todayBristols.single.type, 3);
      expect(data.todayBristols.single.color, 'light_brown');
      expect(data.hasHistory, isTrue);
    });

    test('backup dump and restore carry pain and Bristol entries',
        () async {
      final repo = await newRepo();
      await repo.logPain(level: 6, at: DateTime(2026, 12, 6, 8, 0));
      await repo.logBristol(
        type: 2,
        color: 'khaki',
        at: DateTime(2026, 12, 6, 8, 5),
      );
      final dump = await repo.dumpAllData();
      expect((dump['pains'] as List), hasLength(1));
      expect((dump['bristols'] as List), hasLength(1));

      final db2 = AppDatabase(NativeDatabase.memory());
      final repo2 = LogRepository(db2);
      addTearDown(db2.close);
      await repo2.restoreAllData(dump);
      final pains = await repo2.pains();
      final bristols = await repo2.bristols();
      expect(pains, hasLength(1));
      expect(pains.single.level, 6);
      expect(bristols, hasLength(1));
      expect(bristols.single.type, 2);
      expect(bristols.single.color, 'khaki');
    });
  });

  group('Log hub scale cards', () {
    testWidgets('the hub offers Pain and Bristol buttons',
        (tester) async {
      final repo = await newRepo();
      await pumpHub(tester, repo);

      expect(find.text('Pain'), findsOneWidget);
      expect(find.text('Bristol'), findsOneWidget);

      await unmount(tester);
    });

    testWidgets('a pain row tap logs the level and shows the result card',
        (tester) async {
      final repo = await newRepo();
      await pumpHub(tester, repo);

      await tester.tap(find.text('Pain'));
      await tester.pumpAndSettle();
      expect(find.byType(PainScaleSheet), findsOneWidget);
      expect(
        find.text('Where are you on the chronic pain scale?'),
        findsOneWidget,
      );
      expect(find.text('No pain'), findsOneWidget);
      // The last rows sit below the sheet's first window.
      await tester.scrollUntilVisible(
        find.text('Unable to move'),
        200,
        scrollable: find.descendant(
          of: find.byType(PainScaleSheet),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('Unable to move'), findsOneWidget);

      await tester.tap(find.text('Unmanageable'));
      await tester.pumpAndSettle();
      // The sheet is gone; the standard result card shows what
      // was just recorded.
      expect(find.byType(PainScaleSheet), findsNothing);
      expect(find.text('Log result'), findsOneWidget);
      expect(find.text('Pain 7 · Unmanageable'), findsOneWidget);
      expect(
        find.textContaining(
          'Painful all the time and unable to do most daily activities',
        ),
        findsOneWidget,
      );

      final stored = await repo.pains();
      expect(stored, hasLength(1));
      expect(stored.single.level, 7);

      await dismissResultCard(tester);
      await unmount(tester);
    });

    testWidgets('a Bristol type tap logs the type with the picked color',
        (tester) async {
      final repo = await newRepo();
      await pumpHub(tester, repo);

      await tester.tap(find.text('Bristol'));
      await tester.pumpAndSettle();
      expect(find.byType(BristolScaleSheet), findsOneWidget);
      expect(find.text('Stool color'), findsOneWidget);
      expect(find.text('Classic brown'), findsOneWidget);
      // The flag-color guidance is on the card.
      expect(find.textContaining('talk with your doctor'), findsOneWidget);
      expect(find.textContaining('get checked promptly'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Classic brown'));
      await tester.pump();
      await tester.scrollUntilVisible(
        find.text('Type 4'),
        200,
        scrollable: find.descendant(
          of: find.byType(BristolScaleSheet),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.text('Type 4'));
      await tester.pumpAndSettle();

      expect(find.byType(BristolScaleSheet), findsNothing);
      expect(find.text('Log result'), findsOneWidget);
      expect(
        find.text('Bristol Type 4 · Classic brown'),
        findsOneWidget,
      );

      final stored = await repo.bristols();
      expect(stored, hasLength(1));
      expect(stored.single.type, 4);
      expect(stored.single.color, 'classic_brown');

      await dismissResultCard(tester);
      await unmount(tester);
    });

    testWidgets('a Bristol type tap without a color still logs the type',
        (tester) async {
      final repo = await newRepo();
      await pumpHub(tester, repo);

      await tester.tap(find.text('Bristol'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Type 7'),
        200,
        scrollable: find.descendant(
          of: find.byType(BristolScaleSheet),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.text('Type 7'));
      await tester.pumpAndSettle();

      expect(find.text('Log result'), findsOneWidget);
      expect(find.text('Bristol Type 7'), findsOneWidget);

      final stored = await repo.bristols();
      expect(stored, hasLength(1));
      expect(stored.single.type, 7);
      expect(stored.single.color, isNull);

      await dismissResultCard(tester);
      await unmount(tester);
    });

    testWidgets('Spanish hub logs in Spanish and stores the level',
        (tester) async {
      final repo = await newRepo();
      await pumpHub(tester, repo, language: AppLanguage.spanish);

      expect(find.text('Dolor'), findsOneWidget);
      expect(find.text('Bristol'), findsOneWidget);

      await tester.tap(find.text('Dolor'));
      await tester.pumpAndSettle();
      expect(
        find.text('¿Dónde estás en la escala del dolor crónico?'),
        findsOneWidget,
      );
      expect(find.text('Sin dolor'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Inmanejable'),
        200,
        scrollable: find.descendant(
          of: find.byType(PainScaleSheet),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.text('Inmanejable'));
      await tester.pumpAndSettle();
      expect(find.text('Resultado del registro'), findsOneWidget);
      expect(find.text('Dolor 7 · Inmanejable'), findsOneWidget);

      final stored = await repo.pains();
      expect(stored, hasLength(1));
      expect(stored.single.level, 7);

      await tester.tap(find.widgetWithText(FilledButton, 'Listo'));
      await tester.pumpAndSettle();
      await unmount(tester);
    });
  });

  group('log result card scale rows', () {
    testWidgets('pain and Bristol rows edit and remove in place',
        (tester) async {
      final repo = await newRepo();
      final pain = await repo.logPain(
        level: 3,
        at: DateTime(2026, 12, 6, 9, 0),
      );
      final bristol = await repo.logBristol(
        type: 2,
        at: DateTime(2026, 12, 6, 9, 5),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: AppStringsScope(
            language: AppLanguage.english,
            child: Scaffold(
              body: LogResultCard(
                repository: repo,
                pains: [pain],
                bristols: [bristol],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pain 3 · Uncomfortable'), findsOneWidget);
      expect(find.text('Bristol Type 2'), findsOneWidget);

      // Edit the pain level to 8.
      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();
      expect(find.text('Edit entry'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, '8 · Intense'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Pain 8 · Intense'), findsOneWidget);
      expect((await repo.pains()).single.level, 8);

      // Edit the Bristol type to 4 with a color.
      await tester.tap(find.byIcon(Icons.edit_outlined).last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Type 4'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Red'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('Bristol Type 4 · Red'),
        findsOneWidget,
      );
      final updated = (await repo.bristols()).single;
      expect(updated.type, 4);
      expect(updated.color, 'red');

      // Remove the Bristol entry (confirm the dialog).
      await tester.tap(find.byIcon(Icons.delete_outline).last);
      await tester.pumpAndSettle();
      expect(find.text('Remove this entry?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(await repo.bristols(), isEmpty);
      expect(find.text('Bristol Type 4 · Red'), findsNothing);

      await unmount(tester);
    });
  });

  group('scale entries surface in Today and the Daily Report', () {
    testWidgets('Today lists today\'s pain and Bristol entries',
        (tester) async {
      final repo = await newRepo();
      final now = DateTime.now();
      await repo.logPain(level: 6, at: now);
      await repo.logBristol(type: 5, color: 'olive', at: now);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: TodayPage(repository: repo)),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Pain 6 · Distressing'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Pain 6 · Distressing'), findsOneWidget);
      expect(
        find.text('Bristol Type 5 · Olive / brown-green'),
        findsOneWidget,
      );

      await unmount(tester);
    });

    testWidgets('the Daily Report shows pain and Bristol sections',
        (tester) async {
      final repo = await newRepo();
      final now = DateTime.now();
      await repo.logPain(level: 7, at: now);
      await repo.logBristol(type: 4, color: 'classic_brown', at: now);

      await tester.pumpWidget(
        MaterialApp(
          home: DailyReportPage(repository: repo, day: now),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pain: 1'), findsOneWidget);
      expect(find.text('Bristol stool: 1'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Pain 7 · Unmanageable'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Pain 7 · Unmanageable'), findsOneWidget);
      expect(
        find.text('Bristol Type 4 · Classic brown'),
        findsOneWidget,
      );

      await unmount(tester);
    });
  });
}
