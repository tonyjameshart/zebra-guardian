import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/log/flare_log_page.dart';
import 'package:zebra_guardian/features/log/medication_log_page.dart';
import 'package:zebra_guardian/features/medications/medication_schedule.dart';
import 'package:zebra_guardian/theme/zara_alive.dart';
import 'package:zebra_guardian/theme/zara_mirror.dart';
import 'package:zebra_guardian/theme/zebra_mascot.dart';

/// The living Zara (2026-11-10 life layer): the symptom mirror's
/// mapping and priority rules, the medication timing derivation,
/// and the widget's motion, fallback and state-hook behavior.
void main() {
  group('symptom mirror mapping', () {
    test('empty selection is the plain idle look', () {
      final look = resolveZaraLook(symptoms: const {}, severity: 3);
      expect(look.lids, ZaraLids.none);
      expect(look.mouth, ZaraMouth.none);
      expect(look.tint, ZaraTint.none);
      expect(look.props, isEmpty);
    });

    test('fatigue: droopy at 3, lowered head and ears down at 5', () {
      final mid = resolveZaraLook(symptoms: const {'Fatigue'}, severity: 3);
      expect(mid.lids, ZaraLids.droopy);
      expect(mid.headLowered, isFalse);
      final full = resolveZaraLook(symptoms: const {'Fatigue'}, severity: 5);
      expect(full.lids, ZaraLids.droopy);
      expect(full.headLowered, isTrue);
      expect(full.earsDown, isTrue);
    });

    test('mild severity is subtle: props faded, no face change', () {
      final look = resolveZaraLook(symptoms: const {'Headache'}, severity: 2);
      expect(look.props, {ZaraProp.icePack});
      expect(look.propsOpacity, 0.7);
      expect(look.lids, ZaraLids.none);
      expect(look.earsFlattened, isFalse);
    });

    test('headache: squint and ice pack, ears flat when strong', () {
      final look = resolveZaraLook(symptoms: const {'Headache'}, severity: 5);
      expect(look.lids, ZaraLids.squint);
      expect(look.props, {ZaraProp.icePack});
      expect(look.earsFlattened, isTrue);
    });

    test('nausea: wavy mouth and green tint', () {
      final look = resolveZaraLook(symptoms: const {'Nausea'}, severity: 3);
      expect(look.mouth, ZaraMouth.wavy);
      expect(look.tint, ZaraTint.green);
    });

    test('abdominal pain: wavy mouth and hot water bottle', () {
      final look =
          resolveZaraLook(symptoms: const {'Abdominal pain'}, severity: 3);
      expect(look.mouth, ZaraMouth.wavy);
      expect(look.props, {ZaraProp.hotWaterBottle});
    });

    test('fever: flush tint and thermometer', () {
      final look =
          resolveZaraLook(symptoms: const {'Unexplained fever'}, severity: 3);
      expect(look.tint, ZaraTint.flush);
      expect(look.props, {ZaraProp.thermometer});
    });

    test('priority: headache lids win, nausea still owns mouth and tint',
        () {
      final look = resolveZaraLook(
        symptoms: const {'Headache', 'Nausea'},
        severity: 4,
      );
      expect(look.lids, ZaraLids.squint);
      expect(look.mouth, ZaraMouth.wavy);
      expect(look.tint, ZaraTint.green);
      expect(look.props, {ZaraProp.icePack});
    });

    test('blanket covers the flank: rash spots hide under it', () {
      final look = resolveZaraLook(
        symptoms: const {'Chills', 'Skin rash'},
        severity: 4,
      );
      expect(look.props, contains(ZaraProp.blanket));
      expect(look.props, isNot(contains(ZaraProp.rashSpots)));
    });

    test('rash alone: spots and an uncomfortable squint', () {
      final look = resolveZaraLook(symptoms: const {'Itching'}, severity: 3);
      expect(look.props, {ZaraProp.rashSpots});
      expect(look.lids, ZaraLids.squint);
    });

    test('joint pain: bandage; brain fog: puff and droopy', () {
      final joint =
          resolveZaraLook(symptoms: const {'Joint pain'}, severity: 3);
      expect(joint.props, {ZaraProp.bandage});
      final fog = resolveZaraLook(symptoms: const {'Brain fog'}, severity: 3);
      expect(fog.props, {ZaraProp.fogPuff});
      expect(fog.lids, ZaraLids.droopy);
    });

    test('dizziness sways when strong', () {
      final look =
          resolveZaraLook(symptoms: const {'Dizziness'}, severity: 5);
      expect(look.headSway, isTrue);
      expect(look.lids, ZaraLids.droopy);
    });

    test('unmapped symptoms get the gentle generic unwell look', () {
      final look =
          resolveZaraLook(symptoms: const {'Diarrhea'}, severity: 5);
      expect(look.lids, ZaraLids.droopy);
      expect(look.mouth, ZaraMouth.sad);
      expect(look.props, isEmpty);
    });

    test('rest preempts the mirror entirely', () {
      final look = resolveZaraLook(
        symptoms: const {'Headache'},
        severity: 5,
        mood: ZaraMood.rest,
      );
      expect(look.lids, ZaraLids.closed);
      expect(look.headLowered, isTrue);
      expect(look.props, isEmpty);
    });
  });

  group('medication timing derivation', () {
    final scheduled = DateTime(2026, 11, 10, 8, 0);

    test('inside the app window is on time, edges included', () {
      expect(
        zaraMedTimingFor(
          scheduledAt: scheduled,
          takenAt: scheduled.add(const Duration(minutes: 90)),
          now: scheduled,
        ),
        ZaraMedTiming.onTime,
      );
      expect(
        zaraMedTimingFor(
          scheduledAt: scheduled,
          takenAt: scheduled.subtract(const Duration(minutes: 90)),
          now: scheduled,
        ),
        ZaraMedTiming.onTime,
      );
    });

    test('past the window is late but taken', () {
      expect(
        zaraMedTimingFor(
          scheduledAt: scheduled,
          takenAt: scheduled.add(const Duration(minutes: 91)),
          now: scheduled,
        ),
        ZaraMedTiming.lateTaken,
      );
    });

    test('early is never punished', () {
      expect(
        zaraMedTimingFor(
          scheduledAt: scheduled,
          takenAt: scheduled.subtract(const Duration(hours: 3)),
          now: scheduled,
        ),
        ZaraMedTiming.onTime,
      );
    });

    test('due and unlogged is missed; upcoming is none', () {
      expect(
        zaraMedTimingFor(
          scheduledAt: scheduled,
          takenAt: null,
          now: scheduled.add(const Duration(minutes: 5)),
        ),
        ZaraMedTiming.missed,
      );
      expect(
        zaraMedTimingFor(
          scheduledAt: scheduled,
          takenAt: null,
          now: scheduled.subtract(const Duration(minutes: 5)),
        ),
        ZaraMedTiming.none,
      );
    });

    MedicationSchedule schedule(List<String> times) => MedicationSchedule(
          id: 's1',
          name: 'Vitamin D',
          dose: '1000 IU',
          times: times,
          glutenStatus: MedGlutenStatus.notChecked,
          active: true,
          createdAt: DateTime(2026, 1, 1),
        );

    DueDose dose(DoseState state, DateTime at) =>
        DueDose(schedule: schedule(['08:00']), scheduledAt: at, state: state);

    MedicationEntry takenAt(DateTime at) => MedicationEntry(
          id: 'e1',
          timestamp: at,
          name: 'Vitamin D',
          dose: '1000 IU',
          status: 'taken',
        );

    test('today aggregate: due with no log is missed', () {
      final now = DateTime(2026, 11, 10, 12, 0);
      expect(
        zaraTodayMedTiming(
          doses: [dose(DoseState.due, scheduled)],
          medicationLogs: const [],
          now: now,
        ),
        ZaraMedTiming.missed,
      );
    });

    test('today aggregate: due but logged late believes the user', () {
      final now = DateTime(2026, 11, 10, 12, 0);
      expect(
        zaraTodayMedTiming(
          doses: [dose(DoseState.due, scheduled)],
          medicationLogs: [takenAt(DateTime(2026, 11, 10, 11, 30))],
          now: now,
        ),
        ZaraMedTiming.lateTaken,
      );
    });

    test('today aggregate: taken is on time, skipped stays neutral', () {
      final now = DateTime(2026, 11, 10, 12, 0);
      expect(
        zaraTodayMedTiming(
          doses: [dose(DoseState.taken, scheduled)],
          medicationLogs: const [],
          now: now,
        ),
        ZaraMedTiming.onTime,
      );
      expect(
        zaraTodayMedTiming(
          doses: [dose(DoseState.skipped, scheduled)],
          medicationLogs: const [],
          now: now,
        ),
        ZaraMedTiming.none,
      );
    });

    test('log page timing matches by name against the schedule', () {
      expect(
        zaraMedTimingForLog(
          schedules: [schedule(['08:00'])],
          name: 'vitamin d',
          takenAt: DateTime(2026, 11, 10, 8, 30),
        ),
        ZaraMedTiming.onTime,
      );
      expect(
        zaraMedTimingForLog(
          schedules: [schedule(['08:00'])],
          name: 'Vitamin D',
          takenAt: DateTime(2026, 11, 10, 11, 0),
        ),
        ZaraMedTiming.lateTaken,
      );
      expect(
        zaraMedTimingForLog(
          schedules: const [],
          name: 'Anything',
          takenAt: DateTime(2026, 11, 10, 11, 0),
        ),
        ZaraMedTiming.onTime,
      );
    });
  });

  group('ZaraAlive widget', () {
    Widget host(Widget child) => MaterialApp(
          home: Scaffold(body: Center(child: child)),
        );

    testWidgets('reduced motion renders fully static, mirror and all',
        (tester) async {
      await tester.pumpWidget(host(const ZaraAlive(
        size: 100,
        symptoms: {'Fatigue'},
        severity: 5,
        reducedMotion: true,
      )));
      await tester.pump();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('zara-alive')),
          matching: find.byType(AnimatedBuilder),
        ),
        findsNothing,
        reason: 'no animation machinery may exist under reduced motion',
      );
      expect(find.byKey(const ValueKey('zara-layer-body')), findsOneWidget);
      expect(find.byKey(const ValueKey('zara-ov-lids-droopy')), findsOneWidget);
      // Time passing changes nothing.
      final before = tester
          .widget<Transform>(find.byKey(const ValueKey('zara-head-group')))
          .transform
          .storage
          .toList();
      await tester.pump(const Duration(seconds: 10));
      final after = tester
          .widget<Transform>(find.byKey(const ValueKey('zara-head-group')))
          .transform
          .storage
          .toList();
      expect(after, before);
    });

    testWidgets('idle Zara blinks on the ambient timeline', (tester) async {
      await tester.pumpWidget(host(const ZaraAlive(size: 100)));
      await tester.pump(const Duration(milliseconds: 3600));
      expect(find.byKey(const ValueKey('zara-ov-blink')), findsNothing);
      await tester.pump(const Duration(milliseconds: 200));
      final blink = find.byKey(const ValueKey('zara-ov-blink'));
      expect(blink, findsOneWidget);
      final opacity = tester.widget<Opacity>(
        find
            .ancestor(of: blink, matching: find.byType(Opacity))
            .first,
      );
      expect(opacity.opacity, greaterThan(0.5));
    });

    testWidgets('missing layer assets fall back to the static mascot',
        (tester) async {
      await tester.pumpWidget(host(const ZaraAlive(
        size: 100,
        assetPrefix: 'assets/mascot/zara_missing/',
      )));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(ZebraMascot), findsOneWidget);
      expect(find.byKey(const ValueKey('zara-alive')), findsNothing);
    });

    testWidgets('celebrate hops, then settles', (tester) async {
      await tester.pumpWidget(host(const ZaraAlive(
        size: 100,
        mood: ZaraMood.celebrate,
      )));
      await tester.pump(); // post-frame callback starts the reaction
      await tester.pump(const Duration(milliseconds: 375));
      final hop = tester.widget<Transform>(
        find.byKey(const ValueKey('zara-hop')),
      );
      expect(hop.transform.getTranslation().y, lessThan(0));
      await tester.pump(const Duration(milliseconds: 1300));
      final settled = tester.widget<Transform>(
        find.byKey(const ValueKey('zara-hop')),
      );
      expect(settled.transform.getTranslation().y, 0);
    });

    testWidgets('caution tilts the head', (tester) async {
      await tester.pumpWidget(host(const ZaraAlive(
        size: 100,
        mood: ZaraMood.caution,
      )));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      final head = tester.widget<Transform>(
        find.byKey(const ValueKey('zara-head-group')),
      );
      // storage[0] is cos(angle): a tilt makes it drop below 1.
      expect(head.transform.storage[0], lessThan(0.9999));
    });

    testWidgets('rest closes the eyes and lowers the head', (tester) async {
      await tester.pumpWidget(host(const ZaraAlive(
        size: 100,
        mood: ZaraMood.rest,
        reducedMotion: true,
      )));
      await tester.pump();
      expect(find.byKey(const ValueKey('zara-ov-lids-closed')), findsOneWidget);
      final head = tester.widget<Transform>(
        find.byKey(const ValueKey('zara-head-group')),
      );
      expect(head.transform.getTranslation().y, greaterThan(0));
      expect(
        find.bySemanticsLabel('Zara is resting with you'),
        findsOneWidget,
      );
    });

    testWidgets('mirror state carries a companion semantics label',
        (tester) async {
      await tester.pumpWidget(host(const ZaraAlive(
        size: 100,
        symptoms: {'Fatigue'},
        severity: 3,
        reducedMotion: true,
      )));
      await tester.pump();
      expect(
        find.bySemanticsLabel('Zara feels it with you: Fatigue'),
        findsOneWidget,
      );
    });

    testWidgets('missed dose presence is gentle: droopy, sad, organizer out',
        (tester) async {
      await tester.pumpWidget(host(const ZaraAlive(
        size: 100,
        medTiming: ZaraMedTiming.missed,
        reducedMotion: true,
      )));
      await tester.pump();
      expect(find.byKey(const ValueKey('zara-ov-lids-droopy')), findsOneWidget);
      expect(find.byKey(const ValueKey('zara-ov-mouth-sad')), findsOneWidget);
      expect(find.byKey(const ValueKey('zara-ov-pills')), findsOneWidget);
      expect(
        find.bySemanticsLabel(
            'Zara missed her medicine too. You are not alone'),
        findsOneWidget,
      );
    });

    testWidgets('a taken log fires the pill beat', (tester) async {
      await tester.pumpWidget(host(const ZaraAlive(size: 100)));
      await tester.pump();
      expect(find.byKey(const ValueKey('zara-ov-pills')), findsNothing);
      await tester.pumpWidget(host(const ZaraAlive(
        size: 100,
        medEvent: ZaraMedEvent(timing: ZaraMedTiming.onTime, stamp: 1),
      )));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const ValueKey('zara-ov-pills')), findsOneWidget);
    });
  });

  group('log page wiring', () {
    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('tapping a symptom in the flare check-in mirrors onto Zara',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      addTearDown(db.close);
      await tester.pumpWidget(
        MaterialApp(home: FlareLogPage(repository: repository)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('zara-ov-lids-droopy')), findsNothing);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Fatigue'));
      await tester.pump();
      expect(find.byKey(const ValueKey('zara-ov-lids-droopy')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('logging a taken medication fires Zara pill beat',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      addTearDown(db.close);
      await tester.pumpWidget(
        MaterialApp(home: MedicationLogPage(repository: repository)),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Medication name'),
        'Vitamin D',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Log medication'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const ValueKey('zara-ov-pills')), findsOneWidget);
      await unmount(tester);
    });
  });
}
