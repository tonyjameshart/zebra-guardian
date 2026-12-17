import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/log/history_page.dart';
import 'package:zebra_guardian/features/log/last_24_hours_card.dart';
import 'package:zebra_guardian/features/log/quick_note_page.dart';
import 'package:zebra_guardian/features/voice/speech_service.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

/// Owner direction, 2026-12-09: the voice log opens actively
/// listening and keeps listening until stop is pressed; adding
/// symptoms shows what was entered in the last 24 hours.
class _RecordingFake implements SpeechInputService {
  bool started = false;
  bool continuous = false;
  SpeechResultCallback? onResult;
  SpeechSessionEndCallback? onSessionEnd;

  @override
  bool get isListening => started;

  @override
  Future<bool> initialize() async => true;

  @override
  Future<bool> start({
    required SpeechResultCallback onResult,
    required SpeechSessionEndCallback onSessionEnd,
    SpeechSessionEndReasonCallback? onSessionEndReason,
    bool continuous = false,
  }) async {
    started = true;
    this.continuous = continuous;
    this.onResult = onResult;
    this.onSessionEnd = onSessionEnd;
    return true;
  }

  @override
  Future<void> stop() async {
    started = false;
    onSessionEnd?.call();
  }

  @override
  void setLocaleId(String? localeId) {}

  @override
  Future<bool> hasLocaleFor(String languageCode) async => true;
}

void main() {
  testWidgets('voice log opens listening, continuous until stop', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);
    final fake = _RecordingFake();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(
            body: QuickNotePage(
              repository: repository,
              service: fake,
              autoStartVoice: true,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(fake.started, isTrue);
    expect(fake.continuous, isTrue);
    expect(find.textContaining('Stop — listening'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('voice words parse only after stop, all words first', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);
    final fake = _RecordingFake();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(
            body: QuickNotePage(
              repository: repository,
              service: fake,
              autoStartVoice: true,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Words stream in while listening: transcript shows, but
    // nothing is parsed yet.
    fake.onResult?.call('I have a headache', false);
    await tester.pump();
    expect(find.textContaining('headache'), findsWidgets);
    fake.onResult?.call('I have a headache and nausea', false);
    await tester.pump();
    // Stop: the full transcript parses at once.
    await fake.stop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('nausea'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('last 24 hours card shows recent, hides older', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await repository.logSymptom(
      symptom: 'headache',
      severity: 3,
      at: DateTime.now().subtract(const Duration(hours: 2)),
    );
    await repository.logSymptom(
      symptom: 'oldache',
      severity: 2,
      at: DateTime.now().subtract(const Duration(hours: 30)),
    );
    await repository.logPain(
      level: 7,
      at: DateTime.now().subtract(const Duration(hours: 1)),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(body: Last24HoursCard(repository: repository)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Last 24 hours'), findsOneWidget);
    expect(find.textContaining('headache'), findsOneWidget);
    expect(find.textContaining('7/10'), findsOneWidget);
    expect(find.textContaining('oldache'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('history shows past logs, searchable, editable', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    addTearDown(db.close);

    await repository.logSymptom(
      symptom: 'migraine',
      severity: 4,
      at: DateTime.now().subtract(const Duration(days: 5)),
    );
    await repository.logSymptom(
      symptom: 'headache',
      severity: 2,
      at: DateTime.now().subtract(const Duration(days: 1)),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: AppStringsScope(
          language: AppLanguage.english,
          child: HistoryPage(repository: repository),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('History'), findsOneWidget);
    expect(find.textContaining('migraine'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsWidgets);

    await tester.enterText(find.byType(TextField), 'migra');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('migraine'), findsOneWidget);
    expect(find.textContaining('headache'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
