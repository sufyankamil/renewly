import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/subscriptions/domain/billing.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

void main() {
  test('weekly and custom add days, across month and year ends', () {
    expect(Billing.next(DateTime(2026, 12, 28), BillingCycle.weekly), DateTime(2027, 1, 4));
    expect(
      Billing.next(DateTime(2026, 12, 6), BillingCycle.custom, cycleDays: 90),
      DateTime(2027, 3, 6),
    );
  });

  test('monthly keeps the day, clamped to the end of shorter months', () {
    expect(Billing.next(DateTime(2026, 12, 6), BillingCycle.monthly), DateTime(2027, 1, 6));
    expect(Billing.next(DateTime(2027, 1, 31), BillingCycle.monthly), DateTime(2027, 2, 28));
    expect(Billing.next(DateTime(2028, 1, 31), BillingCycle.monthly), DateTime(2028, 2, 29));
    expect(Billing.next(DateTime(2026, 8, 31), BillingCycle.monthly), DateTime(2026, 9, 30));
  });

  test('yearly handles 29 February', () {
    expect(Billing.next(DateTime(2026, 12, 6), BillingCycle.yearly), DateTime(2027, 12, 6));
    expect(Billing.next(DateTime(2028, 2, 29), BillingCycle.yearly), DateTime(2029, 2, 28));
  });

  test('custom without days is a programming error', () {
    expect(() => Billing.next(DateTime(2026), BillingCycle.custom), throwsArgumentError);
  });
}
