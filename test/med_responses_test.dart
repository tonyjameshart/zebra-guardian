import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/episode_repository.dart';
import 'package:zebra_guardian/core/models/episode.dart';
import 'package:zebra_guardian/features/log/med_responses_section.dart';
import 'package:zebra_guardian/features/log/med_trial_page.dart';

/// Medication trial UI tests (Q12.4, 2026-11-23): a saved trial shows
/// in its episode's section; the form saves a linked trial with the
/// chosen verdict; the standalone page saves trials with no episode.
/// Strings fall back to English without a scope, as in the other
/// page tests.
void main() {
  late AppDatabase db;
  late EpisodeRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = EpisodeRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('the section shows a saved episode trial', (tester) async {
    await repo.addMedResponse(
      EpisodeMedResponse(
        id: 't-1',
        episodeId: 'ep-1',
        medicationName: 'Colchicine',
        dose: '0.6 mg',
        verdict: EpisodeMedResponse.kVerdictNoEffect,
        recordedAt: DateTime(2026, 1, 6, 12),
        createdAt: DateTime(2026, 1, 6, 12),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MedResponsesSection(
            episodeRepository: repo,
            episodeId: 'ep-1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Colchicine'), findsOneWidget);
    expect(find.textContaining('No effect'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the form saves a trial linked to the episode',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MedResponsesSection(
            episodeRepository: repo,
            episodeId: 'ep-1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a trial'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Febuxostat');
    await tester.tap(find.text('Helped'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save trial'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save trial'));
    await tester.pumpAndSettle();
    final saved = await repo.medResponses(episodeId: 'ep-1');
    expect(saved, hasLength(1));
    expect(saved.single.medicationName, 'Febuxostat');
    expect(saved.single.verdict, EpisodeMedResponse.kVerdictHelped);
    await unmount(tester);
  });

  testWidgets('the standalone page saves trials with no episode',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: MedTrialPage(episodeRepository: repo)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a trial'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Prednisone');
    await tester.tap(find.text('Made it worse'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save trial'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save trial'));
    await tester.pumpAndSettle();
    final saved = await repo.medResponses(standaloneOnly: true);
    expect(saved, hasLength(1));
    expect(saved.single.episodeId, isNull);
    expect(saved.single.verdict, EpisodeMedResponse.kVerdictWorse);
    await unmount(tester);
  });
}
