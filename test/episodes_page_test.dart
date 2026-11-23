import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/episode_repository.dart';
import 'package:zebra_guardian/core/models/episode.dart';
import 'package:zebra_guardian/features/log/episodes_page.dart';

/// Episodes page tests (Q12.3, 2026-11-23): a cluster of logged
/// symptom days arrives as a suggestion; Confirm moves it to the
/// user's episodes; "Not an episode" dismisses it for good. Strings
/// fall back to English without a scope, as in the other page tests.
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

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: EpisodesPage(
          episodeRepository: repo,
          loadSymptomTimestamps: () async => [
            DateTime(2026, 1, 5, 9),
            DateTime(2026, 1, 6, 10),
            DateTime(2026, 1, 7, 8),
          ],
          loadAutoGroup: () async => false,
          idGenerator: () => 'test-episode-1',
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('a symptom cluster appears as a suggestion', (tester) async {
    await pumpPage(tester);
    expect(find.text('Suggested episodes'), findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);
    expect(find.text('Not an episode'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Confirm moves the episode to Your episodes', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    final stored = await repo.episodes();
    expect(stored, hasLength(1));
    expect(stored.single.status, FlareEpisode.kStatusConfirmed);
    expect(find.text('Your episodes'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Not an episode dismisses the suggestion', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Not an episode'));
    await tester.pumpAndSettle();
    expect(await repo.episodes(), isEmpty);
    final all = await repo.episodes(includeDismissed: true);
    expect(all.single.status, FlareEpisode.kStatusDismissed);
    await unmount(tester);
  });
}
