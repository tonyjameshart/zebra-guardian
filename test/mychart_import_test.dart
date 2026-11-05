import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/import/universal_import_page.dart';
import 'package:zebra_guardian/features/import/mychart_care_team.dart';
import 'package:zebra_guardian/features/import/mychart_medications.dart';

/// Easier MyChart import (v16 change set 3, now the portal-PDF
/// source of the v17 universal import): medications and care
/// team parsed from one MyChart printout, deduped against existing
/// app data, and committed by a single Save from one review screen.
///
/// ALL fixtures are synthetic: invented medications and invented
/// providers in the print format's shape, never real records.
void main() {
  // A fabricated printout in the Chromium print-to-PDF shape: a
  // header line carrying the PCP, a Care Team section (as the
  // summary prints carry), then the medications list whose detail
  // lines carry an "Approved by" prescriber.
  const lines = [
    'Name: Test Person | DOB: 1/1/1970 | MRN: 123 | PCP: Pat Sample, MD | Legal Name: Test Person',
    'Care Team',
    'Robin Demo, NP',
    'Cardiology',
    '401-555-0199',
    'Current Medications',
    'Please review your medications and verify that the list is up '
        'to date. Call 911 if you have an emergency.',
    'TestMed Alpha 10 MG tablet',
    'Take 1 (one) tablet (10 mg total) by mouth once daily.',
    'Approved by Jamie Example, MD',
    'Quantity 30 tablets',
    'Day supply 30',
    'Samplezole 5 MG capsule',
    'Take 1 (one) capsule (5 mg total) by mouth 2 (two) times a day.',
    'Approved by Jamie Example, MD',
    'Quantity 60 capsules',
    'Day supply 30',
    'Personal Notes About My Medications',
    'Notes entered here will not be viewable by your doctor.',
  ];

  test('parses medications with prescribers from the print shape', () {
    final meds = parseMyChartMedications(lines);
    expect(meds, hasLength(2));
    expect(meds[0].name, 'TestMed Alpha');
    expect(meds[0].times, ['08:00']);
    expect(meds[0].prescriber, 'Jamie Example, MD');
    expect(meds[1].name, 'Samplezole');
    expect(meds[1].times, ['08:00', '20:00']);
    expect(meds[1].prescriber, 'Jamie Example, MD');
  });

  test('parses care team from header PCP, section, and prescribers', () {
    final team = parseMyChartCareTeam(lines);
    expect(team, hasLength(3));

    final pcp = team.firstWhere((m) => m.role == pcpRole);
    expect(pcp.name, 'Pat Sample, MD');

    final section = team.firstWhere((m) => m.name == 'Robin Demo, NP');
    expect(section.role, 'Cardiology');
    expect(section.contact, '401-555-0199');

    // The prescriber of both medications appears once.
    final prescribers =
        team.where((m) => m.role == prescriberRole).toList();
    expect(prescribers, hasLength(1));
    expect(prescribers.single.name, 'Jamie Example, MD');
  });

  test('a medications-only print still yields its care team', () {
    // No Care Team section: header PCP + prescribers only.
    final medsOnly = [
      'Name: Test Person | DOB: 1/1/1970 | MRN: 123 | PCP: Pat Sample, MD | Legal Name: Test Person',
      'Current Medications',
      'TestMed Alpha 10 MG tablet',
      'Take 1 (one) tablet (10 mg total) by mouth once daily.',
      'Approved by Jamie Example, MD',
    ];
    final team = parseMyChartCareTeam(medsOnly);
    expect(team.map((m) => m.name), ['Pat Sample, MD', 'Jamie Example, MD']);
    expect(team.map((m) => m.role), [pcpRole, prescriberRole]);
  });

  testWidgets('review screen: dedupe defaults, edit + uncheck, one save',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    // Existing app data the import must dedupe against.
    await repository.addMedicationSchedule(
      name: 'TestMed Alpha',
      dose: 'existing',
      times: const ['08:00'],
    );
    await repository.addCareTeamMember(
      name: 'Pat Sample, MD',
      role: pcpRole,
    );

    UniversalImportResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: UniversalReviewView(
            repository: repository,
            medications: [
              for (final m in parseMyChartMedications(lines))
                ImportMedication(med: m, source: ImportSource.mychartPdf),
            ],
            careTeam: [
              for (final t in parseMyChartCareTeam(lines))
                ImportTeamMember(member: t, source: ImportSource.mychartPdf),
            ],
            onDone: (r) => result = r,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Duplicates start unchecked: 2 of 5 rows are included
    // (Samplezole, Robin Demo, Jamie Example = 3 rows).
    expect(find.text('Save 3 items'), findsOneWidget);

    // Edit the new medication's name before saving.
    await tester.scrollUntilVisible(
      find.text('Samplezole'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.text('Samplezole'), 'Samplezole XR');
    await tester.pumpAndSettle();

    // Uncheck the prescriber's care team row (the last card in the
    // lazy list: scroll it into existence first).
    await tester.scrollUntilVisible(
      find.text('Jamie Example, MD'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final prescriberCard = find.ancestor(
      of: find.text('Jamie Example, MD'),
      matching: find.byType(Card),
    );
    final prescriberBox = find.descendant(
      of: prescriberCard,
      matching: find.byType(Checkbox),
    );
    // The card exists now; reveal its header row before tapping.
    await tester.ensureVisible(prescriberBox);
    await tester.pumpAndSettle();
    await tester.tap(prescriberBox);
    await tester.pumpAndSettle();
    expect(find.text('Save 2 items'), findsOneWidget);

    await tester.tap(find.text('Save 2 items'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.medications, 1);
    expect(result!.careTeam, 1);

    // Exactly the accepted rows landed: the edited medication (the
    // duplicate was skipped) and Robin Demo (the pre-existing PCP
    // was not duplicated, the unchecked prescriber was skipped).
    final schedules = await repository.medicationSchedules();
    expect(schedules.map((s) => s.name), ['Samplezole XR', 'TestMed Alpha']);
    final team = await repository.careTeamMembers();
    expect(team.map((m) => m.name), ['Pat Sample, MD', 'Robin Demo, NP']);
    final robin = team.firstWhere((m) => m.name == 'Robin Demo, NP');
    expect(robin.role, 'Cardiology');
    expect(robin.contact, '401-555-0199');

    // Unmount inside the test (drift stream cleanup timers).
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
