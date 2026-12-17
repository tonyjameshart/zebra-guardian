import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/log/quick_note_page.dart';
import 'package:zebra_guardian/features/today/today_page.dart';
import 'package:zebra_guardian/features/voice/speech_service.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// One-tap voice on Today (UI assessment, 2026-12-06): the feel
/// card's copy promises "Say it, tap it, or type it" — the mic
/// entry on the card routes straight to the voice log page,
/// bypassing the Log hub, exactly the way the shell wires it in
/// main.dart (`_openVoiceLog` pushes [QuickNotePage]).
///
/// The entry itself was already in the tree (feel-card button +
/// main.dart wiring); this test pins the behaviour it must keep:
/// tapping it opens the voice log page, not the check-in and not
/// the Log hub.
class _FakeSpeechService implements SpeechInputService {
  @override
  bool get isListening => false;

  @override
  Future<bool> initialize() async => true;

  @override
  Future<bool> start({
    required SpeechResultCallback onResult,
    required SpeechSessionEndCallback onSessionEnd,
  SpeechSessionEndReasonCallback? onSessionEndReason,
  bool continuous = false,
  }) async => false;

  @override
  Future<void> stop() async {}

  @override
  void setLocaleId(String? localeId) {}

  @override
  Future<bool> hasLocaleFor(String languageCode) async => false;
}

void main() {
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('feel-card voice entry opens the voice log page',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LogRepository(db);
    final navKey = GlobalKey<NavigatorState>();

    // Wide viewport: everything on Today is laid out at once.
    tester.view.physicalSize = const Size(1440, 9000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navKey,
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(
            body: TodayPage(
              repository: repo,
              // Same route the shell uses in main.dart.
              onVoiceLog: () => navKey.currentState!.push(
                MaterialPageRoute<void>(
                  builder: (_) => QuickNotePage(
                    repository: repo,
                    service: _FakeSpeechService(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The mic entry is on the feel card, labelled as the voice log.
    expect(find.text('Log everything — voice or text'), findsOneWidget);
    await tester.tap(find.text('Log everything — voice or text'));
    await tester.pumpAndSettle();

    // The voice log page is now on top.
    expect(find.byType(QuickNotePage), findsOneWidget);

    await unmount(tester);
  });
}
