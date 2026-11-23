import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/episode.dart';
import 'package:zebra_guardian/features/insights/insights_page.dart';

/// The episode layer's card in Insights (v25, Q12.6): it appears
/// when Yao is active and a confirmed episode exists, and stays
/// hidden otherwise.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<LogRepository> seededRepo({required bool yao}) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    if (yao) {
      final profile = await repo.profile();
      await repo.saveProfile(profile.copyWith(packId: 'yao'));
      await repo.episodeRepository.upsertEpisode(
        FlareEpisode(
          id: 'ep-1',
          packId: 'yao',
          startedAt: DateTime(2026, 1, 3),
          endedAt: DateTime(2026, 1, 5, 23, 59),
          status: FlareEpisode.kStatusConfirmed,
          origin: FlareEpisode.kOriginUser,
          notes: '',
          createdAt: DateTime(2026, 1, 3),
          updatedAt: DateTime(2026, 1, 3),
        ),
      );
    }
    return repo;
  }

  Future<void> pumpPage(WidgetTester tester, LogRepository repo) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: InsightsPage(repository: repo))),
    );
    // Let the insights stream, the episode watches, and the profile
    // future all land.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('the episodes card shows for a Yao user with an episode',
      (tester) async {
    final repo = await seededRepo(yao: true);
    await pumpPage(tester, repo);
    expect(find.text('Your Yao episodes'), findsOneWidget);
    expect(find.textContaining('1 confirmed episodes'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('no episodes card for the default profile', (tester) async {
    final repo = await seededRepo(yao: false);
    await pumpPage(tester, repo);
    expect(find.text('Your Yao episodes'), findsNothing);
    await unmount(tester);
  });
}
