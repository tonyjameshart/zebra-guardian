import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/medications/medication_schedule.dart';
import 'package:zebra_guardian/features/today/today_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// Today ordering (product/UX audit, 2026-12-04): while a dose is
/// due, the actionable medications card (Taken / Skip / Mark all
/// due) sits in the first screenful, promoted above the Scan
/// card's usual slot under the feel card — before this change it
/// rendered ninth, below the quick-log row, and the only due
/// signal up top was a passive pill. The feel card also carries
/// a direct voice-log entry that bypasses the Log hub.
void main() {
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('due meds card is in the first screenful, voice entry fires',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 4800);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LogRepository(db);
    // A 00:01 dose is due at any time of day the suite runs.
    await repo.addMedicationSchedule(
      name: 'Midodrine',
      dose: '5 mg',
      times: const ['00:01'],
      glutenStatus: MedGlutenStatus.notChecked,
    );

    var voiceOpened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: TodayPage(
            repository: repo,
            onVoiceLog: () => voiceOpened = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // No scrolling: the actionable card and its bulk action are
    // already built in the first screenful, directly in the
    // feel-card / scan-card zone (the lazy list builds the first
    // viewport plus cache; the old ninth position never made
    // this cut, as the audit's screenshot showed it cut off).
    expect(find.text('Medications today'), findsOneWidget);
    expect(find.text('Mark all due as taken'), findsOneWidget);
    final medsY = tester.getTopLeft(find.text('Medications today')).dy;
    final feelY = tester.getTopLeft(find.text('How do you feel?')).dy;
    expect(medsY, greaterThan(feelY));

    // The voice entry is on the feel card and fires directly.
    expect(find.text('Voice log'), findsOneWidget);
    await tester.tap(find.text('Voice log'));
    await tester.pumpAndSettle();
    expect(voiceOpened, isTrue);

    await unmount(tester);
  });
}
