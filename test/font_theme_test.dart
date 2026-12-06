import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/theme.dart';

/// Bundled fonts (2026-12-06, Tony's pick: Baloo 2 display +
/// Nunito body, the books' storybook look). Pins the wiring:
/// display/headline/titleLarge render in Baloo 2, body/label in
/// Nunito, in all three themes and both brightnesses — plus a
/// 200%-text smoke check that the wider display face lays out
/// without overflow on a narrow phone.
void main() {
  test('display styles use Baloo 2, body/label use Nunito (all themes)',
      () {
    for (final id in AppThemeId.values) {
      for (final brightness in Brightness.values) {
        final theme = AppTheme.data(id, brightness);
        final text = theme.textTheme;
        // ThemeData has no fontFamily getter (the parameter is
        // consumed into the default text theme at construction),
        // so the default family is proven by the body/label slots.
        for (final style in [
          text.bodyLarge,
          text.bodyMedium,
          text.bodySmall,
          text.labelLarge,
          text.labelMedium,
          text.labelSmall,
          text.titleMedium,
          text.titleSmall,
        ]) {
          expect(style?.fontFamily, 'Nunito',
              reason: '$id $brightness body/label family');
        }
        for (final style in [
          text.displayLarge,
          text.displayMedium,
          text.displaySmall,
          text.headlineLarge,
          text.headlineMedium,
          text.headlineSmall,
          text.titleLarge,
        ]) {
          expect(style?.fontFamily, 'Baloo2',
              reason: '$id $brightness display/headline family');
        }
        expect(theme.appBarTheme.titleTextStyle?.fontFamily, 'Baloo2',
            reason: '$id $brightness app bar title family');
      }
    }
  });

  testWidgets('themed text lays out at 200 percent on a narrow phone',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.data(AppThemeId.cuteSoft, Brightness.light),
        home: MediaQuery(
          data: MediaQueryData.fromView(tester.view).copyWith(
            textScaler: const TextScaler.linear(2.0),
          ),
          child: Scaffold(
            body: Builder(
              builder: (context) {
                final text = Theme.of(context).textTheme;
                return ListView(
                  children: [
                    Text('Zebra Guardian', style: text.displayLarge),
                    Text('How do you feel?',
                        style: text.headlineMedium),
                    Text('Log a symptom', style: text.titleLarge),
                    Text(
                      'Log a symptom and the app keeps your exact words.',
                      style: text.bodyMedium,
                    ),
                    Text('Moderate · severity 3 of 5',
                        style: text.labelLarge),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.takeException(),
      isNull,
      reason: 'No layout exception at 200 percent text',
    );
  });
}
