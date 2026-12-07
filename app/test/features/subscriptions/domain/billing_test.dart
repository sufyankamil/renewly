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

  test('several cycles are counted from the start date in one step', () {
    expect(
      Billing.next(DateTime(2027, 1, 31), BillingCycle.monthly, cycles: 2),
      DateTime(2027, 3, 31),
    );
    expect(
      Billing.next(DateTime(2026, 12, 6), BillingCycle.weekly, cycles: 3),
      DateTime(2026, 12, 27),
    );
    expect(
      Billing.next(DateTime(2026, 12, 6), BillingCycle.custom, cycleDays: 10, cycles: 4),
      DateTime(2027, 1, 15),
    );
    expect(
      Billing.next(DateTime(2028, 2, 29), BillingCycle.yearly, cycles: 4),
      DateTime(2032, 2, 29),
    );
    expect(
      Billing.next(DateTime(2026, 12, 6), BillingCycle.monthly, cycles: 0),
      DateTime(2026, 12, 6),
    );
    expect(
      () => Billing.next(DateTime(2026), BillingCycle.monthly, cycles: -1),
      throwsArgumentError,
    );
  });

  group('firstOnOrAfter', () {
    DateTime first(DateTime from, DateTime today, BillingCycle cycle, {int? days}) =>
        Billing.firstOnOrAfter(from, today, cycle, cycleDays: days);

    test('a date today or later is returned as it is', () {
      final today = DateTime(2027, 1, 7);
      expect(first(today, today, BillingCycle.monthly), today);
      expect(first(DateTime(2027, 2), today, BillingCycle.weekly), DateTime(2027, 2));
    });

    test('moves to the first renewal on or after today, however many cycles passed', () {
      expect(
        first(DateTime(2027, 1, 7), DateTime(2027, 1, 8), BillingCycle.monthly),
        DateTime(2027, 2, 7),
      );
      expect(
        first(DateTime(2026, 3, 7), DateTime(2027, 1, 7), BillingCycle.monthly),
        DateTime(2027, 1, 7),
      );
      expect(
        first(DateTime(2026, 3, 7), DateTime(2027, 1, 8), BillingCycle.monthly),
        DateTime(2027, 2, 7),
      );
      expect(
        first(DateTime(2026, 12), DateTime(2027, 1, 8), BillingCycle.weekly),
        DateTime(2027, 1, 12),
      );
      expect(
        first(DateTime(2026, 12), DateTime(2027, 1, 8), BillingCycle.custom, days: 30),
        DateTime(2027, 1, 30),
      );
      expect(
        first(DateTime(2020, 6), DateTime(2027, 1, 8), BillingCycle.yearly),
        DateTime(2027, 6),
      );
    });

    test('keeps a month-end day when several months pass at once', () {
      expect(
        first(DateTime(2027, 1, 31), DateTime(2027, 3), BillingCycle.monthly),
        DateTime(2027, 3, 31),
      );
      expect(
        first(DateTime(2027, 1, 31), DateTime(2027, 2, 20), BillingCycle.monthly),
        DateTime(2027, 2, 28),
      );
    });

    test('is not shifted by a daylight-saving change', () {
      expect(
        first(DateTime(2027, 3), DateTime(2027, 4), BillingCycle.weekly),
        DateTime(2027, 4, 5),
      );
    });
  });

  test('custom without days is a programming error', () {
    expect(() => Billing.next(DateTime(2026), BillingCycle.custom), throwsArgumentError);
  });
}
