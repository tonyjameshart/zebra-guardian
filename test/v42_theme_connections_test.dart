import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/profile/theme_picker.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

void main() {
  test('v42 Cute Zara light/dark + mode storage parity', () {
    expect(AppThemeId.cuteSoft.displayName, 'Cute Zara');
    expect(AppThemeId.cuteSoft.displayNameEs, 'Zara tierna');
    expect(
      AppTheme.data(AppThemeId.cuteSoft, Brightness.light).brightness,
      Brightness.light,
    );
    expect(
      AppTheme.data(AppThemeId.cuteSoft, Brightness.dark).brightness,
      Brightness.dark,
    );
    expect(
      AppThemeModePreference.fromStorage('dark'),
      AppThemeModePreference.dark,
    );
    expect(
      AppThemeModePreference.fromStorage('bogus'),
      AppThemeModePreference.system,
    );
    expect(AppThemeModePreference.light.themeMode, ThemeMode.light);
  });
  for (final b in Brightness.values) {
    testWidgets('v42 golden Cute Zara picker ${b.name}', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.data(AppThemeId.cuteSoft, b),
          home: AppStringsScope(
            language: AppLanguage.english,
            child: Scaffold(
              body: SingleChildScrollView(
                child: ThemePicker(
                  selected: AppThemeId.cuteSoft,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Cute Zara'), findsOneWidget);
      expect(find.text('Light'), findsWidgets);
      expect(find.text('Dark'), findsWidgets);
      await expectLater(
        find.byType(ThemePicker),
        matchesGoldenFile('goldens/v42_cute_zara_${b.name}.png'),
      );
    });
  }
}
