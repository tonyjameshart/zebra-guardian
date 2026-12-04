import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/billing/entitlement.dart';

/// Release-flag guard (fresh-look audit, 2026-12-04).
///
/// kForceLifetimeEntitlement and kPacksFreeForNow are ON on
/// purpose for tester builds. The danger the audit named is a
/// public build silently shipping with them on, guarded by
/// nothing but comments. This test pins the current intentional
/// values: if you flip either flag, this test fails, and the
/// failure is the reminder to (1) update this pin, and (2) work
/// the release checklist in DEVELOPMENT.md in the same commit.
/// A flag flip should never be a one-line drive-by.
void main() {
  test('release flags are at their pinned tester-build values', () {
    expect(
      kForceLifetimeEntitlement,
      isTrue,
      reason: 'Pinned ON for tester builds. If you flipped this '
          'for a public release, update this pin and the '
          'DEVELOPMENT.md release checklist in the same commit.',
    );
    expect(
      kPacksFreeForNow,
      isTrue,
      reason: 'Pinned ON for tester builds. If you flipped this '
          'for a public release, update this pin and the '
          'DEVELOPMENT.md release checklist in the same commit.',
    );
  });

  test('releaseFlagWarnings names every flag that is on', () {
    final warnings = releaseFlagWarnings();
    expect(warnings, hasLength(2));
    expect(warnings.join('\n'), contains('kForceLifetimeEntitlement'));
    expect(warnings.join('\n'), contains('kPacksFreeForNow'));
  });
}
