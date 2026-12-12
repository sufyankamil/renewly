import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/subscriptions/domain/billing.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/domain/subscription_overview.dart';

Subscription sub(
  String name,
  int amountMinor, {
  String currency = 'AED',
  BillingCycle cycle = BillingCycle.monthly,
  int? cycleDays,
  DateTime? renews,
  bool trial = false,
  DateTime? trialEnds,
  SubscriptionStatus status = SubscriptionStatus.active,
}) => Subscription(
  id: name.toLowerCase(),
  name: name,
  amountMinor: amountMinor,
  currency: currency,
  billingCycle: cycle,
  cycleDays: cycleDays,
  nextRenewalOn: renews ?? DateTime(2026, 12, 20),
  isTrial: trial,
  trialEndsOn: trialEnds,
  status: status,
);

void main() {
  group('Billing.monthlyMinor', () {
    test('monthly is exact, other cycles are a twelfth of the yearly cost', () {
      expect(Billing.monthlyMinor(5600, BillingCycle.monthly), 5600);
      expect(Billing.monthlyMinor(12000, BillingCycle.yearly), 1000);
      expect(Billing.monthlyMinor(1000, BillingCycle.weekly), 4333); // 52 000 / 12
      expect(Billing.monthlyMinor(2800, BillingCycle.custom, cycleDays: 28), 3042);
    });
  });

  group('totals', () {
    test('the main currency first, then by how many, then A to Z', () {
      final all = [
        sub('Netflix', 5600),
        sub('Disney+', 10000, currency: 'INR'),
        sub('Google One', 15000, currency: 'INR'),
        sub('YouTube', 50000, currency: 'KWD'),
        sub('Spotify', 999, currency: 'EUR'),
      ];
      List<String> order({String? main}) => [
        for (final t in SubscriptionOverview.totals(all, main: main)) t.currency,
      ];

      expect(order(main: 'KWD'), ['KWD', 'INR', 'AED', 'EUR']);
      expect(order(), ['INR', 'AED', 'EUR', 'KWD']);
      // A main currency with nothing in it adds no line.
      expect(order(main: 'USD'), ['INR', 'AED', 'EUR', 'KWD']);
    });

    test('one line per currency, never mixing currencies', () {
      final totals = SubscriptionOverview.totals([
        sub('Netflix', 5600),
        sub('iCloud', 1200, cycle: BillingCycle.yearly),
        sub('Google One', 13000, currency: 'INR'),
      ]);

      expect(totals, [
        (currency: 'AED', monthlyMinor: 5700, yearlyMinor: 68400),
        (currency: 'INR', monthlyMinor: 13000, yearlyMinor: 156000),
      ]);
    });

    test('leaves out free trials and cancelled subscriptions', () {
      final totals = SubscriptionOverview.totals([
        sub('Netflix', 5600),
        sub('ChatGPT', 7300, trial: true, trialEnds: DateTime(2026, 12, 21)),
        sub('Old gym', 25000, status: SubscriptionStatus.cancelled),
      ]);

      expect(totals, [(currency: 'AED', monthlyMinor: 5600, yearlyMinor: 67200)]);
    });

    test('nothing to count gives no lines', () {
      expect(SubscriptionOverview.totals([]), isEmpty);
    });
  });

  group('sorted', () {
    final netflix = sub('Netflix', 5600, renews: DateTime(2026, 12, 9));
    final gym = sub('gym', 25000, renews: DateTime(2026, 12, 11));
    final icloud = sub('iCloud', 1200, cycle: BillingCycle.yearly, renews: DateTime(2027, 3));
    final trial = sub(
      'ChatGPT',
      7300,
      renews: DateTime(2027, 1, 21),
      trial: true,
      trialEnds: DateTime(2026, 12, 7),
    );
    final all = [icloud, gym, trial, netflix];

    List<String> names(SubscriptionSort sort) =>
        SubscriptionOverview.sorted(all, sort).map((s) => s.name).toList();

    test('next renewal: soonest first, using the trial end for a trial', () {
      expect(names(SubscriptionSort.nextRenewal), ['ChatGPT', 'Netflix', 'gym', 'iCloud']);
    });

    test('cost: highest monthly cost first', () {
      expect(names(SubscriptionSort.cost), ['gym', 'ChatGPT', 'Netflix', 'iCloud']);
    });

    test('name: A to Z, ignoring case', () {
      expect(names(SubscriptionSort.name), ['ChatGPT', 'gym', 'iCloud', 'Netflix']);
    });

    test('ties fall back to name', () {
      final a = sub('Alpha', 1000);
      final b = sub('Beta', 1000);
      expect(SubscriptionOverview.sorted([b, a], SubscriptionSort.cost), [a, b]);
    });
  });
}
