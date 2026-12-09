import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/log/log_result_card.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

/// Owner report, 2026-12-09, on the result card: "Says 4 of 5
/// factors. Not all are listed." Severity must read as a slash
/// score on its own line, and every factor must be listed.
void main() {
  testWidgets('result card lists every factor, severity as 4/5', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LogRepository(db);
    final entry = SymptomEntry(
      id: 'x1',
      symptom: 'Fatigue',
      severity: 4,
      timestamp: DateTime(2026, 12, 9, 17, 21),
      notes:
          'Factors: Mental exertion, Physical exertion, Poor sleep, '
          'Stood for a long time, Stress',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(
            body: LogResultCard(repository: repo, symptoms: [entry]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('severity 4/5'), findsOneWidget);
    expect(find.textContaining('4 of 5'), findsNothing);
    for (final factor in [
      'Mental exertion',
      'Physical exertion',
      'Poor sleep',
      'Stood for a long time',
      'Stress',
    ]) {
      expect(find.textContaining(factor), findsOneWidget, reason: factor);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });
}
