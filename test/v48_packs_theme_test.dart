import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/segmented_choice.dart';
import 'package:zebra_guardian/features/log/log_hub_page.dart';
import 'package:zebra_guardian/features/log/symptom_log_page.dart';
import 'package:zebra_guardian/features/packs/body_systems.dart';
import 'package:zebra_guardian/features/today/today_picks.dart';
import 'package:zebra_guardian/l10n/app_language.dart';
import 'package:zebra_guardian/theme.dart';

double _lum(Color c) {
  double f(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double ratio(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  group('v48 body systems + group migration', () {
    test('classifies pack symptoms, unknown lands in other', () {
      expect(bodySystemForSymptom('Abdominal pain'), 'gi');
      expect(bodySystemForSymptom('Joint pain'), 'pain');
      expect(bodySystemForSymptom('Brain fog'), 'neuro');
      expect(bodySystemForSymptom('Palpitations'), 'heart_lungs');
      expect(bodySystemForSymptom('Hives'), 'skin_allergy');
      expect(bodySystemForSymptom('Fatigue'), 'energy_sleep');
      expect(bodySystemForSymptom('Anxiety'), 'mood_mind');
      expect(bodySystemForSymptom('Fever'), 'immune');
      expect(bodySystemForSymptom('Pelvic pain'), 'pelvic_urinary');
      expect(bodySystemForSymptom('Something custom'), 'other');
      expect(
        filterByBodySystem(['Fatigue', 'Hives'], 'skin_allergy'),
        ['Hives'],
      );
    });

    test('migration is union-only, no pack loss', () {
      expect(
        migratedActivePackIds({'celiac'}, ['pots', 'tummy', 'heds']),
        {'celiac', 'pots', 'eds'},
      );
      expect(migratedActivePackIds({'yao'}, []), {'yao'});
    });
  });

  group('v48 actual widget contrast, all themes', () {
    for (final id in AppThemeId.values) {
      for (final brightness in Brightness.values) {
        test('${id.name}/${brightness.name} scheme text pairs AA', () {
          final scheme = AppTheme.data(id, brightness).colorScheme;
          final pairs = <String, (Color, Color)>{
            'onPrimary/primary': (scheme.onPrimary, scheme.primary),
            'onSecondary/secondary': (scheme.onSecondary, scheme.secondary),
            'onTertiary/tertiary': (scheme.onTertiary, scheme.tertiary),
            'onError/error': (scheme.onError, scheme.error),
            'onSurface/surface': (scheme.onSurface, scheme.surface),
            'onSurfaceVariant/surfaceContainerLow': (
              scheme.onSurfaceVariant,
              scheme.surfaceContainerLow,
            ),
            'onSecondaryContainer/secondaryContainer': (
              scheme.onSecondaryContainer,
              scheme.secondaryContainer,
            ),
            'onPrimaryContainer/primaryContainer': (
              scheme.onPrimaryContainer,
              scheme.primaryContainer,
            ),
            'onTertiaryContainer/tertiaryContainer': (
              scheme.onTertiaryContainer,
              scheme.tertiaryContainer,
            ),
            'onErrorContainer/errorContainer': (
              scheme.onErrorContainer,
              scheme.errorContainer,
            ),
            'onInverseSurface/inverseSurface': (
              scheme.onInverseSurface,
              scheme.inverseSurface,
            ),
          };
          pairs.forEach((name, pair) {
            expect(
              ratio(pair.$1, pair.$2),
              greaterThanOrEqualTo(4.5),
              reason: '${id.name}/${brightness.name} $name',
            );
          });
        });
      }
    }

    testWidgets('Text/Talk foregrounds are button pairs, dark meadow golden', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final theme = AppTheme.data(AppThemeId.lightMeadow, Brightness.dark);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          builder: (context, child) =>
              AppStringsScope(language: AppLanguage.english, child: child!),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  TextTalkButtons(onText: () {}, onTalk: () {}),
                  const SizedBox(height: 16),
                  SegmentedChoice<String>(
                    options: const [
                      SegmentedChoiceOption(value: 'a', label: 'Text'),
                      SegmentedChoiceOption(value: 'b', label: 'Talk'),
                    ],
                    selected: 'b',
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: 3,
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home), label: 'Today'),
                NavigationDestination(icon: Icon(Icons.edit), label: 'Log'),
                NavigationDestination(
                  icon: Icon(Icons.shopping_basket),
                  label: 'Pantry',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite),
                  label: 'Care',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final talk = tester.widget<Text>(find.text('Talk').first);
      expect(talk.style?.color, theme.colorScheme.onPrimary);
      final text = tester.widget<Text>(find.text('Text').first);
      expect(text.style?.color, theme.colorScheme.onSecondaryContainer);
      expect(
        ratio(theme.colorScheme.onPrimary, theme.colorScheme.primary),
        greaterThanOrEqualTo(4.5),
      );
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/v48_dark_meadow_text_talk_nav.png'),
      );
    });
  });

  group('v48 merged surface in picker', () {
    late AppDatabase db;
    late LogRepository repository;
  tearDown(() async => db.close());
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repository = LogRepository(db);
    });
    tearDown(() async => db.close());

    testWidgets('legacy groups migrate, pins/custom/hidden kept', (
      tester,
    ) async {
      await repository.setSetting(
        'v37_symptom_groups',
        jsonEncode({
          'added': ['pots', 'tummy'],
          'custom': [
            {
              'id': 'custom_1',
              'name': 'My set',
              'symptoms': ['Fatigue', 'Hives'],
            },
          ],
          'pins': ['Fatigue'],
          'hidden': ['Headache'],
          'renames': {'Fatigue': 'Wiped out'},
        }),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.data(AppThemeId.lightMeadow, Brightness.light),
          builder: (context, child) =>
              AppStringsScope(language: AppLanguage.english, child: child!),
          home: SymptomLogPage(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      // Migration switched the POTS Stripe pack on.
      final profile = await repository.profile();
      final active = await repository.getActivePackSet(profile.packId);
      expect(active.packIds, contains('pots'));

      final browse = find.text('Browse by body system');
      await tester.ensureVisible(browse);
      await tester.pumpAndSettle();
      await tester.tap(browse);
      await tester.pumpAndSettle();
      expect(find.text('Gut & digestion'), findsOneWidget);
      expect(find.text('My set'), findsOneWidget);
      // Pin + rename carried over; hidden stays hidden.
      expect(find.text('Wiped out'), findsWidgets);
      expect(find.text('Headache'), findsNothing);
      expect(find.textContaining('Show hidden'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 1));
    });

    testWidgets('Log hub has no separate symptom-groups surface', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.data(AppThemeId.lightMeadow, Brightness.light),
          builder: (context, child) =>
              AppStringsScope(language: AppLanguage.english, child: child!),
          home: Scaffold(body: LogHubPage(repository: repository)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Log symptoms by group'), findsNothing);
    });
  });
}
