import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/theme.dart';

double lum(Color c) {
  double f(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double ratio(Color a, Color b) {
  final x = lum(a), y = lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

// Machado-style simulation matrices (severity 1.0)
Color sim(Color c, List<double> m) => Color.fromRGBO(
  ((m[0] * c.r + m[1] * c.g + m[2] * c.b) * 255).round().clamp(0, 255),
  ((m[3] * c.r + m[4] * c.g + m[5] * c.b) * 255).round().clamp(0, 255),
  ((m[6] * c.r + m[7] * c.g + m[8] * c.b) * 255).round().clamp(0, 255),
  1,
);
const deuter = [
  0.367,
  0.861,
  -0.228,
  0.280,
  0.673,
  0.047,
  -0.012,
  0.043,
  0.969,
];
const protan = [
  0.152,
  1.053,
  -0.205,
  0.115,
  0.786,
  0.099,
  -0.004,
  -0.048,
  1.052,
];
const tritan = [
  1.256,
  -0.077,
  -0.179,
  -0.078,
  0.931,
  0.148,
  0.005,
  0.691,
  0.304,
];

void main() {
  test('WCAG AA + colorblind simulation all themes', () {
    final rows = <String>[];
    for (final id in AppThemeId.values) {
      for (final b in Brightness.values) {
        final t = AppTheme.tokensFor(id, b);
        final pairs = <String, (Color, Color)>{
          'ink/paper': (t.ink, t.paper),
          'onSage/sage': (t.onSage, t.sage),
          'onTerracotta/terracotta': (t.onTerracotta, t.terracotta),
          'accent/paper': (t.accentText, t.paper),
          'severity': (t.onSeveritySelected, t.severitySelected),
          'caution/paper': (t.caution, t.paper),
        };
        pairs.forEach((name, pair) {
          final r = ratio(pair.$1, pair.$2);
          rows.add('${id.name}/${b.name} $name ${r.toStringAsFixed(2)}');
          expect(r, greaterThanOrEqualTo(4.5), reason: rows.last);
          for (final m in [deuter, protan, tritan]) {
            final sr = ratio(sim(pair.$1, m), sim(pair.$2, m));
            expect(
              sr,
              greaterThanOrEqualTo(3.0),
              reason: '${rows.last} simulated ${sr.toStringAsFixed(2)}',
            );
          }
        });
        // Meaning is never color-only: severity/mood/pain carry
        // numbers+words, verdicts carry icons+labels (pinned by
        // widget tests); palette dots are decoration only.
        expect(t.paletteDots.length, greaterThanOrEqualTo(4));
        // Status/info hues must stay pairwise distinct under
        // colorblind simulation (luminance + hue distance), and
        // every status also carries icon+label/number in UI.
        final status = <String, Color>{
          'sage': t.sage,
          'terracotta': t.terracotta,
          'mustard': t.mustard,
          'caution': t.caution,
          'severity': t.severitySelected,
        };
        final names = status.keys.toList();
        for (var i = 0; i < names.length; i++) {
          for (var j = i + 1; j < names.length; j++) {
            for (final m in [deuter, protan, tritan]) {
              final a = sim(status[names[i]]!, m);
              final bb = sim(status[names[j]]!, m);
              final d = math.sqrt(
                math.pow(a.r - bb.r, 2) +
                    math.pow(a.g - bb.g, 2) +
                    math.pow(a.b - bb.b, 2),
              );
              expect(
                d,
                greaterThan(0.12),
                reason:
                    '${id.name}/${b.name} ${names[i]} vs ${names[j]} '
                    'simulated distance ${d.toStringAsFixed(2)}',
              );
            }
          }
        }
      }
    }
    // ignore: avoid_print
    print(rows.join('\n'));
  });
}
