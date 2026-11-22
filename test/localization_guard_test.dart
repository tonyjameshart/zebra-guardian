import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guard for the accessibility pass (2026-11-09, audit item 4).
///
/// The Plus paywall and the Profile page shipped every user-facing
/// string as a hard-coded English literal, which locked Spanish
/// users out of the purchase decision entirely. They now read from
/// AppStrings, and this test fails the build if a hard-coded
/// Text('...') literal creeps back into the three surfaces the
/// audit named. Interpolations that only stitch strings together
/// (starting with a $) and the language names in the language
/// switcher (each language names itself) are the only allowances.
void main() {
  final literalPattern = RegExp(r"""Text\(\s*(?:const\s+)?'([^']*)'""");
  const allowed = {'English', 'Español'};

  for (final path in const [
    'lib/features/billing/plus_page.dart',
    'lib/features/profile/profile_page.dart',
    'lib/features/profile/theme_picker.dart',
  ]) {
    test('$path has no hard-coded Text literals', () {
      // Strip line comments so a quoted example inside a comment
      // cannot trip the guard.
      final source = File(path)
          .readAsLinesSync()
          .map((line) {
            final cut = line.indexOf('//');
            return cut == -1 ? line : line.substring(0, cut);
          })
          .join('\n');
      final offenders = <String>[];
      for (final match in literalPattern.allMatches(source)) {
        final literal = match.group(1)!;
        if (literal.startsWith('\$')) continue;
        if (allowed.contains(literal)) continue;
        offenders.add(literal);
      }
      expect(
        offenders,
        isEmpty,
        reason: 'Hard-coded user-facing strings found: $offenders',
      );
    });
  }
}
