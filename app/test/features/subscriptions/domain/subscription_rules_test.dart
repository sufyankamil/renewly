import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

void main() {
  final valid = Subscription(
    id: 'sub-1',
    name: 'Netflix',
    amountMinor: 5600,
    currency: 'AED',
    nextRenewalOn: DateTime(2026, 12, 9),
    paymentLabel: 'Visa ending 4821',
  );

  test('a normal subscription has no problems', () {
    expect(SubscriptionRules.validate(valid), isEmpty);
  });

  group('payment label never holds a card number', () {
    test('accepts short digit runs', () {
      expect(SubscriptionRules.isSafePaymentLabel('Visa ending 4821'), isTrue);
      expect(SubscriptionRules.isSafePaymentLabel(null), isTrue);
    });

    test('rejects five or more digits in a row', () {
      expect(SubscriptionRules.isSafePaymentLabel('4111111111111111'), isFalse);
      expect(SubscriptionRules.isSafePaymentLabel('card 41111'), isFalse);
    });

    test('rejects card numbers split by spaces, dashes or dots', () {
      expect(SubscriptionRules.isSafePaymentLabel('4111 1111 1111 1111'), isFalse);
      expect(SubscriptionRules.isSafePaymentLabel('4111-1111-1111-1111'), isFalse);
      expect(SubscriptionRules.isSafePaymentLabel('4111.1111'), isFalse);
      expect(SubscriptionRules.isSafePaymentLabel('Mastercard 5555 4444'), isFalse);
    });

    test('still accepts a label with a short number', () {
      expect(SubscriptionRules.isSafePaymentLabel('Visa ending 4821'), isTrue);
      expect(SubscriptionRules.isSafePaymentLabel('Amex ••• 1005'), isTrue);
      expect(SubscriptionRules.validate(valid.copyWith(paymentLabel: '4111 111111111111')), [
        SubscriptionProblem.unsafePaymentLabel,
      ]);
    });
  });

  test('currency must be an upper-case ISO code', () {
    expect(SubscriptionRules.validate(valid.copyWith(currency: 'aed')), [
      SubscriptionProblem.invalidCurrency,
    ]);
  });

  test('custom cycle requires days, and only custom has days', () {
    expect(SubscriptionRules.validate(valid.copyWith(billingCycle: BillingCycle.custom)), [
      SubscriptionProblem.customCycleNeedsDays,
    ]);
    expect(SubscriptionRules.validate(valid.copyWith(cycleDays: 30)), [
      SubscriptionProblem.customCycleNeedsDays,
    ]);
    expect(
      SubscriptionRules.validate(valid.copyWith(billingCycle: BillingCycle.custom, cycleDays: 90)),
      isEmpty,
    );
  });

  test('a billing day is 1 to 31, and only for monthly and yearly cycles', () {
    expect(SubscriptionRules.validate(valid.copyWith(billingDay: 31)), isEmpty);
    expect(
      SubscriptionRules.validate(valid.copyWith(billingCycle: BillingCycle.yearly, billingDay: 1)),
      isEmpty,
    );
    for (final day in [0, 32]) {
      expect(SubscriptionRules.validate(valid.copyWith(billingDay: day)), [
        SubscriptionProblem.invalidBillingDay,
      ]);
    }
    expect(
      SubscriptionRules.validate(valid.copyWith(billingCycle: BillingCycle.weekly, billingDay: 9)),
      [SubscriptionProblem.invalidBillingDay],
    );
  });

  test('cancel links must be https', () {
    expect(SubscriptionRules.validate(valid.copyWith(cancelUrl: 'http://example.com')), [
      SubscriptionProblem.insecureCancelUrl,
    ]);
  });
}
