import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/theme.dart';

void main() {
  group('theme definitions', () {
    test('four themes ship, light meadow is the fresh default', () {
      expect(AppThemeId.values, hasLength(4));
      expect(AppThemeId.fromStorage(null), AppThemeId.lightMeadow);
      expect(AppThemeId.fromStorage('nonsense'), AppThemeId.lightMeadow);
      expect(AppThemeId.fromStorage('cute_soft'), AppThemeId.cuteSoft);
      expect(AppThemeId.fromStorage('retro_fantasy'), AppThemeId.retroFantasy);
      expect(
        AppThemeId.fromStorage('clinical_clean'),
        AppThemeId.clinicalClean,
      );
    });

    test('each theme has its own tokens and mascot style', () {
      final cute = AppTheme.tokensFor(AppThemeId.cuteSoft, Brightness.light);
      final retro = AppTheme.tokensFor(
        AppThemeId.retroFantasy,
        Brightness.dark,
      );
      final clinical = AppTheme.tokensFor(
        AppThemeId.clinicalClean,
        Brightness.light,
      );

      expect(
        cute.paper,
        const Color(0xFFF3EFFF),
      ); // Gaila adaptation (2026-12-09): lavender paper, white cards
      expect(cute.mascotStyle, MascotStyle.soft);
      expect(cute.cardRadius, greaterThan(clinical.cardRadius));

      expect(retro.mascotStyle, MascotStyle.pixel);
      expect(retro.borderWidth, greaterThan(cute.borderWidth));

      expect(clinical.mascotStyle, MascotStyle.line);
      expect(clinical.paper, const Color(0xFFFFFFFF));
      expect(clinical.borderWidth, 0);
    });

    test('every theme builds a ThemeData with its tokens attached', () {
      for (final id in AppThemeId.values) {
        for (final brightness in Brightness.values) {
          final data = AppTheme.data(id, brightness);
          expect(
            data.extension<AppThemeTokens>()!.mascotStyle,
            AppTheme.tokensFor(id, brightness).mascotStyle,
          );
          expect(
            data.scaffoldBackgroundColor,
            AppTheme.tokensFor(id, brightness).paper,
          );
        }
      }
    });
  });

  group('theme persistence', () {
    test('theme choice and onboarding state round-trip in the store', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = LogRepository(db);

      expect(await repo.getSetting('theme_id'), isNull);
      await repo.setSetting('theme_id', AppThemeId.retroFantasy.storageKey);
      expect(
        AppThemeId.fromStorage(await repo.getSetting('theme_id')),
        AppThemeId.retroFantasy,
      );

      await repo.setSetting('theme_id', AppThemeId.clinicalClean.storageKey);
      expect(
        AppThemeId.fromStorage(await repo.getSetting('theme_id')),
        AppThemeId.clinicalClean,
      );

      expect(await repo.getSetting('onboarding_complete'), isNull);
      await repo.setSetting('onboarding_complete', 'true');
      expect(await repo.getSetting('onboarding_complete'), 'true');

      await db.close();
    });
  });
}
