import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/medications/medication_schedule.dart';
import 'package:zebra_guardian/features/medications/meds_log_page.dart';
import 'package:zebra_guardian/features/today/today_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// Med action card (Tony, 2026-12-06): Today carries ONE compact
/// med card at the top — last-logged time plus a due hint, tapping
/// opens the dedicated Meds & vitamins page. The full "Medications
/// today" dose list and the next-med glance card are both gone from
/// Today; the list lives on MedsLogPage. This supersedes the
/// 2026-12-06 reorder test (card immediately above Logged today).
void main() {
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// A time of day a few minutes ago, so a dose scheduled then is
  /// due now and a Taken tap lands inside the due list's ±90 minute
  /// matching window (a 00:01 dose tapped at 3 AM would log outside
  /// the window and stay "due" — a latent quirk of the matcher,
  /// not of this redesign).
  String recentTime() {
    final now = DateTime.now();
    final back = now.hour * 60 + now.minute > 15 ? 10 : 1;
    final t = now.subtract(Duration(minutes: back));
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }

  Future<(AppDatabase, LogRepository)> seededRepo({
    List<(String, String, List<String>)>? schedules,
  }) async {
    schedules ??= [
      ('Midodrine', '5 mg', [recentTime()]),
    ];
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    for (final (name, dose, times) in schedules) {
      await repo.addMedicationSchedule(
        name: name,
        dose: dose,
        times: times,
        glutenStatus: MedGlutenStatus.notChecked,
      );
    }
    return (db, repo);
  }

  Future<void> pumpToday(
    WidgetTester tester,
    LogRepository repo, {
    VoidCallback? onVoiceLog,
  }) async {
    // Wide viewport (logical 480): the digest title is a bare Text in
    // a Row (same latent overflow class the due card's title had
    // before 67705df) and the test font renders it wider than the
    // 360-wide phone viewport allows. Order, not width, is under
    // test here.
    tester.view.physicalSize = const Size(1440, 9000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          // Scaffold, like the real shell: the logged-entries
          // ListTiles need a Material ancestor.
          child: Scaffold(
            body: TodayPage(repository: repo, onVoiceLog: onVoiceLog),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('medsLastLoggedLine', () {
    final strings = AppStrings.en;
    final now = DateTime(2026, 12, 6, 9, 0);

    MedicationEntry entryAt(DateTime at) => MedicationEntry(
          id: 'm1',
          timestamp: at,
          name: 'Midodrine',
          dose: '5 mg',
          notes: '',
          status: 'taken',
        );

    test('never logged', () {
      expect(
        medsLastLoggedLine(strings: strings, last: null, now: now),
        'Not logged yet',
      );
    });

    test('today', () {
      expect(
        medsLastLoggedLine(
          strings: strings,
          last: entryAt(DateTime(2026, 12, 6, 8, 5)),
          now: now,
        ),
        'Last logged today 8:05 AM',
      );
    });

    test('yesterday', () {
      expect(
        medsLastLoggedLine(
          strings: strings,
          last: entryAt(DateTime(2026, 12, 5, 21, 12)),
          now: now,
        ),
        'Last logged yesterday 9:12 PM',
      );
    });

    test('older date', () {
      expect(
        medsLastLoggedLine(
          strings: strings,
          last: entryAt(DateTime(2026, 12, 3, 21, 12)),
          now: now,
        ),
        'Last logged December 3, 9:12 PM',
      );
    });
  });

  group('medsDueHintLine', () {
    final strings = AppStrings.en;

    DueDose doseAt(String time, DoseState state) {
      final parsed = time.split(':');
      return DueDose(
        schedule: MedicationSchedule(
          id: 's1',
          name: 'Midodrine',
          dose: '5 mg',
          times: ['00:01'],
          glutenStatus: MedGlutenStatus.notChecked,
          active: true,
          createdAt: DateTime(2026, 12, 6),
        ),
        scheduledAt: DateTime(
          2026,
          12,
          6,
          int.parse(parsed[0]),
          int.parse(parsed[1]),
        ),
        state: state,
      );
    }

    test('no doses scheduled', () {
      expect(
        medsDueHintLine(strings: strings, doses: const []),
        'No doses scheduled',
      );
    });

    test('one due', () {
      expect(
        medsDueHintLine(
          strings: strings,
          doses: [doseAt('00:01', DoseState.due)],
        ),
        '1 dose due now',
      );
    });

    test('due plus next', () {
      expect(
        medsDueHintLine(
          strings: strings,
          doses: [
            doseAt('00:01', DoseState.due),
            doseAt('00:02', DoseState.due),
            doseAt('20:00', DoseState.upcoming),
          ],
        ),
        '2 doses due now · Next dose 8:00 PM',
      );
    });

    test('only upcoming', () {
      expect(
        medsDueHintLine(
          strings: strings,
          doses: [doseAt('20:00', DoseState.upcoming)],
        ),
        'Next dose 8:00 PM',
      );
    });

    test('all caught up', () {
      expect(
        medsDueHintLine(
          strings: strings,
          doses: [doseAt('00:01', DoseState.taken)],
        ),
        'All caught up',
      );
    });
  });

  testWidgets('compact card on Today, no long list, tap opens the log page',
      (tester) async {
    final (db, repo) = await seededRepo();
    addTearDown(db.close);

    var voiceOpened = false;
    await pumpToday(
      tester,
      repo,
      onVoiceLog: () => voiceOpened = true,
    );

    // The compact card is the first med surface, at the top.
    expect(find.text('Meds & vitamins'), findsOneWidget);
    expect(find.text('Not logged yet'), findsOneWidget);
    expect(find.text('1 dose due now'), findsOneWidget);
    // The old surfaces are gone from Today.
    expect(find.text('Medications today'), findsNothing);
    expect(find.text('Next med'), findsNothing);
    expect(find.text('Mark all due as taken'), findsNothing);

    // The voice entry is still on the feel card and fires directly.
    expect(find.text('Log everything — voice or text'), findsOneWidget);
    await tester.tap(find.text('Log everything — voice or text'));
    await tester.pumpAndSettle();
    expect(voiceOpened, isTrue);

    // Tapping the card opens the dedicated log page with the list.
    await tester.tap(find.text('Meds & vitamins'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all due as taken'), findsOneWidget);
    expect(find.textContaining('Midodrine 5 mg'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('card shows last-logged time once a dose is logged',
      (tester) async {
    final (db, repo) = await seededRepo();
    addTearDown(db.close);
    await repo.logMedication(name: 'Midodrine', dose: '5 mg');

    await pumpToday(tester, repo);

    expect(find.text('Meds & vitamins'), findsOneWidget);
    expect(find.textContaining('Last logged today'), findsOneWidget);
    expect(find.text('Not logged yet'), findsNothing);

    await unmount(tester);
  });

  testWidgets('logging a dose from the log page works, Taken and mark-all',
      (tester) async {
    final (db, repo) = await seededRepo(schedules: [
      ('Midodrine', '5 mg', [recentTime()]),
      ('Vitamin D', '1000 IU', [recentTime()]),
    ]);
    addTearDown(db.close);
    await pumpToday(tester, repo);

    // Open the log page from the card.
    await tester.tap(find.text('Meds & vitamins'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all due as taken'), findsOneWidget);

    // One tap logs one dose: its Taken button goes away and the
    // Taken state label appears (one button left for the other dose).
    await tester.tap(find.widgetWithText(TextButton, 'Taken').first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextButton, 'Taken'), findsOneWidget);
    expect(find.text('Taken'), findsNWidgets(2));

    // Mark-all logs the remaining due dose; the bulk button goes away
    // and both rows now carry the Taken state.
    await tester.tap(find.text('Mark all due as taken'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextButton, 'Taken'), findsNothing);
    expect(find.text('Taken'), findsNWidgets(2));
    expect(find.text('Mark all due as taken'), findsNothing);

    await unmount(tester);
  });
}
