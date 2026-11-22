import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/import/document_import.dart';
import 'package:zebra_guardian/features/import/mychart_care_team.dart';
import 'package:zebra_guardian/features/import/mychart_medications.dart';
import 'package:zebra_guardian/features/import/universal_import_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// The v17 universal review: one screen for every source, source
/// badges on every row, weak parses first with a "check this one"
/// chip, and one Save that lands accepted rows (including the
/// bottle's pharmacy as a care-team member). Synthetic fixtures.
void main() {
  testWidgets('bottle review: badges, weak first, save lands rows',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    // One strong bottle medication and one weak one (no sig), plus
    // the bottle's pharmacy and prescriber as team rows.
    const strong = ParsedMedication(
      name: 'Lisinopril',
      heading: 'Lisinopril 10 MG TAB',
      dose: '10 MG TAB',
      sig: 'Take 1 tablet by mouth once daily.',
      times: ['08:00'],
      asNeeded: false,
      prescriber: 'Pat Sample',
    );
    const weak = ParsedMedication(
      name: 'Mystery Cream',
      heading: 'Mystery Cream',
      dose: '',
      sig: '',
      times: [],
      asNeeded: false,
    );
    final pharmacy = pharmacyContactFromLines([
      'Sample Pharmacy',
      '(401) 555-0143',
    ])!;

    UniversalImportResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: UniversalReviewView(
            repository: repository,
            medications: const [
              ImportMedication(
                med: strong,
                source: ImportSource.pillBottle,
                weak: false,
              ),
              ImportMedication(
                med: weak,
                source: ImportSource.pillBottle,
                weak: true,
              ),
            ],
            careTeam: [
              ImportTeamMember(
                member: pharmacy,
                source: ImportSource.pillBottle,
              ),
              const ImportTeamMember(
                member: ParsedCareTeamMember(
                  name: 'Pat Sample',
                  role: prescriberRole,
                  contact: '',
                ),
                source: ImportSource.pillBottle,
              ),
            ],
            onDone: (r) => result = r,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Every row carries its source badge; the weak row is flagged.
    expect(find.text(AppStrings.en.badgeBottle), findsWidgets);
    expect(find.text(AppStrings.en.chipCheckThis), findsOneWidget);
    // Both medications and both people start included.
    expect(find.text('Save 4 items'), findsOneWidget);

    await tester.tap(find.text('Save 4 items'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.medications, 2);
    expect(result!.careTeam, 2);
    final schedules = await repository.medicationSchedules();
    expect(schedules.map((s) => s.name), contains('Lisinopril'));
    final team = await repository.careTeamMembers();
    expect(team.map((m) => m.name), contains('Sample Pharmacy'));
    expect(team.map((m) => m.role), contains(pharmacyRole));
    expect(team.map((m) => m.name), contains('Pat Sample'));
  });
}
