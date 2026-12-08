import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/domain/subscription_renewals.dart';

void main() {
  final today = DateTime(2027, 1, 8);

  Subscription netflix({
    required DateTime renewsOn,
    BillingCycle cycle = BillingCycle.monthly,
    int? cycleDays,
    int? billingDay,
    bool isTrial = false,
    DateTime? trialEndsOn,
    SubscriptionStatus status = SubscriptionStatus.active,
  }) => Subscription(
    id: 'n',
    name: 'Netflix',
    amountMinor: 5600,
    currency: 'AED',
    nextRenewalOn: renewsOn,
    billingCycle: cycle,
    cycleDays: cycleDays,
    billingDay: billingDay,
    isTrial: isTrial,
    trialEndsOn: trialEndsOn,
    status: status,
  );

  test('a current subscription is left alone', () {
    expect(SubscriptionRenewals.rollForward(netflix(renewsOn: today), today), isNull);
    expect(SubscriptionRenewals.rollForward(netflix(renewsOn: DateTime(2027, 2)), today), isNull);
  });

  test('a passed renewal moves to the next one and keeps everything else', () {
    final before = netflix(renewsOn: DateTime(2027, 1, 7));

    expect(
      SubscriptionRenewals.rollForward(before, today),
      before.copyWith(nextRenewalOn: DateTime(2027, 2, 7)),
    );
  });

  test('a 31st billing day comes back after a short month (#30)', () {
    final february = netflix(renewsOn: DateTime(2027, 2, 28), billingDay: 31);

    final rolled = SubscriptionRenewals.rollForward(february, DateTime(2027, 3));

    expect(rolled, february.copyWith(nextRenewalOn: DateTime(2027, 3, 31)));
  });

  test('several missed cycles are skipped in one go', () {
    final rolled = SubscriptionRenewals.rollForward(
      netflix(renewsOn: DateTime(2026, 11), cycle: BillingCycle.weekly),
      today,
    );

    expect(rolled?.nextRenewalOn, DateTime(2027, 1, 10));
  });

  test('custom cycles use their days', () {
    final rolled = SubscriptionRenewals.rollForward(
      netflix(renewsOn: DateTime(2026, 12), cycle: BillingCycle.custom, cycleDays: 28),
      today,
    );

    expect(rolled?.nextRenewalOn, DateTime(2027, 1, 26));
  });

  test('a trial that ended is no longer a trial', () {
    final rolled = SubscriptionRenewals.rollForward(
      netflix(renewsOn: DateTime(2027, 1, 21), isTrial: true, trialEndsOn: DateTime(2027, 1, 7)),
      today,
    );

    expect(rolled?.isTrial, isFalse);
    expect(rolled?.trialEndsOn, isNull);
    expect(rolled?.nextRenewalOn, DateTime(2027, 1, 21));
    expect(SubscriptionRules.validate(rolled!), isEmpty);
  });

  test('a trial ending today is still a trial', () {
    expect(
      SubscriptionRenewals.rollForward(
        netflix(renewsOn: DateTime(2027, 1, 21), isTrial: true, trialEndsOn: today),
        today,
      ),
      isNull,
    );
  });

  test('a trial that ended and a passed renewal both roll', () {
    final rolled = SubscriptionRenewals.rollForward(
      netflix(renewsOn: DateTime(2027, 1, 7), isTrial: true, trialEndsOn: DateTime(2027, 1, 7)),
      today,
    );

    expect(rolled?.isTrial, isFalse);
    expect(rolled?.nextRenewalOn, DateTime(2027, 2, 7));
  });

  test('cancelled subscriptions are never touched', () {
    expect(
      SubscriptionRenewals.rollForward(
        netflix(renewsOn: DateTime(2026, 6), status: SubscriptionStatus.cancelled),
        today,
      ),
      isNull,
    );
  });
}
