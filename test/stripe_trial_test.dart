import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/billing/entitlement.dart';

/// Stripe trials (board decision 2026-11-23): 14 days standard,
/// 30 for Yao, free Stripes never trial. Dormant in v25 — these
/// tests pin the model the gate will consult when it goes live.
void main() {
  const free = Entitlement();
  const plus = Entitlement(tier: EntitlementTier.plus);
  final start = DateTime(2026, 1, 1, 9);

  group('stripe trial lengths', () {
    test('14 days standard, 30 for Yao', () {
      expect(stripeTrialDays('pots'), 14);
      expect(stripeTrialDays('mcas'), 14);
      expect(stripeTrialDays('yao'), 30);
    });

    test('the start key sits beside the active pack set', () {
      expect(stripeTrialStartKey('yao'), 'stripe_trial_start_yao');
    });

    test('endsAt adds the pack length', () {
      expect(stripeTrialEndsAt('pots', start), DateTime(2026, 1, 15, 9));
      expect(stripeTrialEndsAt('yao', start), DateTime(2026, 1, 31, 9));
    });
  });

  group('stripe trial status', () {
    test('free Stripes never trial', () {
      for (final id in ['celiac', 'long_covid']) {
        expect(
          stripeTrialStatus(
            packId: id,
            entitlement: free,
            trialStart: null,
            now: start,
          ),
          StripeTrialStatus.notApplicable,
          reason: id,
        );
      }
    });

    test('owners have no trial concept', () {
      expect(
        stripeTrialStatus(
          packId: 'yao',
          entitlement: plus,
          trialStart: null,
          now: start,
        ),
        StripeTrialStatus.notApplicable,
      );
    });

    test('no recorded start is notStarted', () {
      expect(
        stripeTrialStatus(
          packId: 'pots',
          entitlement: free,
          trialStart: null,
          now: start,
        ),
        StripeTrialStatus.notStarted,
      );
    });

    test('inside the window is trialing; the end moment is expired', () {
      expect(
        stripeTrialStatus(
          packId: 'pots',
          entitlement: free,
          trialStart: start,
          now: start.add(const Duration(days: 13, hours: 23)),
        ),
        StripeTrialStatus.trialing,
      );
      expect(
        stripeTrialStatus(
          packId: 'pots',
          entitlement: free,
          trialStart: start,
          now: start.add(const Duration(days: 14)),
        ),
        StripeTrialStatus.expired,
      );
    });

    test('Yao gets its 30 days', () {
      expect(
        stripeTrialStatus(
          packId: 'yao',
          entitlement: free,
          trialStart: start,
          now: start.add(const Duration(days: 29)),
        ),
        StripeTrialStatus.trialing,
      );
      expect(
        stripeTrialStatus(
          packId: 'yao',
          entitlement: free,
          trialStart: start,
          now: start.add(const Duration(days: 30)),
        ),
        StripeTrialStatus.expired,
      );
    });
  });
}
