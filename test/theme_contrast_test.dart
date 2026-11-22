import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/theme.dart';

/// Contrast gate for the accessibility pass (2026-11-09).
///
/// The audit found the app's safety verdict and several primary
/// surfaces under the WCAG AA floor of 4.5:1 for normal text in
/// specific theme and brightness combinations (white on sage as
/// low as 1.75, the Cute and Soft dark verdict card under 3:1).
/// The fix paired every colored surface with a token foreground
/// chosen for it, and darkened the dark mustard, dark sage and
/// Cute terracotta tokens. This test recomputes the ratios from
/// the same tokens the screens read, for all six theme and
/// brightness combinations, so the pairings cannot silently
/// regress the next time a token is touched.
double _luminance(Color color) {
  double channel(double c) =>
      c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double contrastRatio(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('WCAG AA text contrast, all themes and brightnesses', () {
    for (final id in AppThemeId.values) {
      for (final brightness in Brightness.values) {
        final label = '${id.name}/${brightness.name}';
        final tokens = AppTheme.tokensFor(id, brightness);
        final scheme = AppTheme.data(id, brightness).colorScheme;

        test('$label verdict and status pairings clear 4.5:1', () {
          // Contains verdict, Today scan card, Plus cards, selected
          // states: white (onTerracotta) on terracotta.
          expect(
            contrastRatio(tokens.onTerracotta, tokens.terracotta),
            greaterThanOrEqualTo(4.5),
            reason: 'onTerracotta on terracotta',
          );
          // Caution verdict, Low and Due pills, running-low card:
          // ink on mustard.
          expect(
            contrastRatio(tokens.ink, tokens.mustard),
            greaterThanOrEqualTo(4.5),
            reason: 'ink on mustard',
          );
          // No-listed verdict, Add to pantry, feel check-in card,
          // streak and On Track pills, Active pack chip.
          expect(
            contrastRatio(tokens.onSage, tokens.sage),
            greaterThanOrEqualTo(4.5),
            reason: 'onSage on sage',
          );
        });

        test('$label caution text and accent text clear 4.5:1', () {
          // Pantry verdict headline and the backup age warning.
          expect(
            contrastRatio(tokens.caution, scheme.surfaceContainerLow),
            greaterThanOrEqualTo(4.5),
            reason: 'caution on card surface',
          );
          expect(
            contrastRatio(tokens.caution, tokens.paper),
            greaterThanOrEqualTo(4.5),
            reason: 'caution on paper',
          );
          // Bottom nav selected label, Profile price pills.
          expect(
            contrastRatio(tokens.accentText, scheme.surfaceContainerLowest),
            greaterThanOrEqualTo(4.5),
            reason: 'accentText on surfaceContainerLowest',
          );
        });

        test('$label body text still clears 4.5:1', () {
          expect(
            contrastRatio(tokens.ink, tokens.paper),
            greaterThanOrEqualTo(4.5),
            reason: 'ink on paper',
          );
          expect(
            contrastRatio(tokens.ink, scheme.surfaceContainerLow),
            greaterThanOrEqualTo(4.5),
            reason: 'ink on card surface',
          );
        });
      }
    }
  });
}
