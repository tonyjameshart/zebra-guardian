import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/onboarding/onboarding_page.dart';
import 'package:zebra_guardian/features/packs/condition_pack.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

/// Onboarding asks what the user tracks (UI assessment,
/// 2026-12-06, suggestion 9): ten pack chips, none pre-selected,
/// Get Started off until at least one is picked, and the first
/// pick in display order becomes the primary pack.
void main() {
  Future<void> pumpPage(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
  }) async {
    // A tall viewport: the whole onboarding list builds at once,
    // so the pack chips and Get Started are tappable without
    // scrolling (scrollUntilVisible stops the moment a chip peeks
    // in at the list edge, and a tap on a half-visible chip lands
    // on the list edge instead).
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: AppStringsScope(
          language: language,
          child: Scaffold(
            body: OnboardingPage(
              themeId: AppThemeId.cuteSoft,
              onThemeChanged: (_) {},
              language: language,
              onLanguageChanged: (_) {},
              onFinish: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Get Started stays off until a pack is picked', (
    tester,
  ) async {
    await pumpPage(tester);

    // The question is asked, and nothing is pre-selected.
    expect(find.text('What do you track?'), findsOneWidget);
    expect(find.text('Pick at least one to continue.'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Get started'),
    );
    expect(button.onPressed, isNull);

    // One pick enables it and clears the hint.
    await tester.tap(find.text('Celiac and Gluten'));
    await tester.pumpAndSettle();
    expect(find.text('Pick at least one to continue.'), findsNothing);
    final enabled = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Get started'),
    );
    expect(enabled.onPressed, isNotNull);

    // Un-picking the only pick turns it off again.
    await tester.tap(find.text('Celiac and Gluten'));
    await tester.pumpAndSettle();
    final offAgain = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Get started'),
    );
    expect(offAgain.onPressed, isNull);
  });

  testWidgets('finishing reports the picks, first in display order',
      (tester) async {
    OnboardingResult? result;
    // A tall viewport: the whole onboarding list builds at once
    // (see pumpPage above).
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: AppStringsScope(
          language: AppLanguage.english,
          child: Scaffold(
            body: OnboardingPage(
              themeId: AppThemeId.cuteSoft,
              onThemeChanged: (_) {},
              language: AppLanguage.english,
              onLanguageChanged: (_) {},
              onFinish: (value) => result = value,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Picked Yao first, then Celiac: the report carries display
    // order, so the primary (first) is Celiac, not the first tap.
    await tester.tap(find.text('Yao syndrome'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Celiac and Gluten'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Get started'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.guidedMode, isTrue);
    expect(result!.packIds, {'celiac', 'yao'});
    expect(packsForIds(result!.packIds).first.id, 'celiac');
  });

  testWidgets('the pack question renders in Spanish', (tester) async {
    await pumpPage(tester, language: AppLanguage.spanish);
    expect(find.text('¿Qué sigues?'), findsOneWidget);
    expect(find.text('Elige al menos una para continuar.'), findsOneWidget);
  });

  test('the new strings have real Spanish translations', () {
    const en = AppStrings.en;
    const es = AppStrings.es;
    for (final pair in [
      (en.onboardingPickPacks, es.onboardingPickPacks),
      (en.onboardingPickPacksBody, es.onboardingPickPacksBody),
      (en.onboardingPickAtLeastOne, es.onboardingPickAtLeastOne),
      (en.quickNoteSaveHint, es.quickNoteSaveHint),
      (en.logHubFooterBody, es.logHubFooterBody),
      (en.logHubSeeReportAction, es.logHubSeeReportAction),
    ]) {
      expect(pair.$1, isNotEmpty);
      expect(pair.$2, isNotEmpty);
      expect(pair.$2, isNot(pair.$1));
    }
  });

  test('one name per job: check-in is Check-in / Registro', () {
    // Job A, the quick feel-first flow: "Check-in" in English,
    // "Registro" in Spanish — the same family as "Registros"
    // (check-ins count) and "Guardar registro" (save).
    expect(AppStrings.en.flareTitle, 'Check-in');
    expect(AppStrings.es.flareTitle, 'Registro');
    expect(AppStrings.en.flareSave, 'Save check-in');
    expect(AppStrings.es.flareSave, 'Guardar registro');
    expect(AppStrings.en.checkIns, 'Check-ins');
    expect(AppStrings.es.checkIns, 'Registros');
    // Job B, the detailed form, is unchanged in both languages.
    expect(AppStrings.en.logASymptom, 'Log a symptom');
    expect(AppStrings.es.logASymptom, 'Registrar un síntoma');
    expect(AppStrings.en.logSymptomAction, 'Log symptom');
    expect(AppStrings.es.logSymptomAction, 'Registrar síntoma');
    // The other two "Registro rápido" strings are different jobs
    // (the home-screen widget's quick-log tile and its label) and
    // must NOT have been swept up in the rename.
    expect(AppStrings.es.quickLog, 'Registro rápido');
    expect(AppStrings.es.widgetLogLabel, 'Registro rápido');
  });
}
