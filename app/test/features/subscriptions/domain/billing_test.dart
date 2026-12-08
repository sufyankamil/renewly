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

  test('a billing day wins over the day of a clamped date (#30)', () {
    expect(
      Billing.next(DateTime(2027, 2, 28), BillingCycle.monthly, billingDay: 31),
      DateTime(2027, 3, 31),
    );
    expect(
      Billing.next(DateTime(2027, 2, 28), BillingCycle.monthly, billingDay: 30),
      DateTime(2027, 3, 30),
    );
    expect(
      Billing.next(DateTime(2027, 3, 31), BillingCycle.monthly, billingDay: 31),
      DateTime(2027, 4, 30),
    );
    expect(
      Billing.next(DateTime(2027, 2, 28), BillingCycle.yearly, billingDay: 29),
      DateTime(2028, 2, 29),
    );
    // Weekly and custom cycles ignore it.
    expect(
      Billing.next(DateTime(2027, 2, 28), BillingCycle.weekly, billingDay: 31),
      DateTime(2027, 3, 7),
    );
  });

  test('billingDayFor keeps the day only for monthly and yearly cycles', () {
    expect(Billing.billingDayFor(DateTime(2027, 1, 31), BillingCycle.monthly), 31);
    expect(Billing.billingDayFor(DateTime(2028, 2, 29), BillingCycle.yearly), 29);
    expect(Billing.billingDayFor(DateTime(2027, 1, 31), BillingCycle.weekly), isNull);
    expect(Billing.billingDayFor(DateTime(2027, 1, 31), BillingCycle.custom), isNull);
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

    test('keeps the billing day across separate roll-forwards (#30)', () {
      // 31 Jan rolled to 28 Feb on one run; the next run starts from 28 Feb.
      expect(
        Billing.firstOnOrAfter(
          DateTime(2027, 2, 28),
          DateTime(2027, 3, 2),
          BillingCycle.monthly,
          billingDay: 31,
        ),
        DateTime(2027, 3, 31),
      );
      expect(
        Billing.firstOnOrAfter(
          DateTime(2027, 4, 30),
          DateTime(2027, 5, 15),
          BillingCycle.monthly,
          billingDay: 31,
        ),
        DateTime(2027, 5, 31),
      );
    });

    test('is not shifted by a daylight-saving change', () {
      expect(
        first(DateTime(2027, 3), DateTime(2027, 4), BillingCycle.weekly),
        DateTime(2027, 4, 5),
      );
    });
  });

  test('yearly cost per cycle, in minor units', () {
    expect(Billing.yearlyMinor(5600, BillingCycle.monthly), 67200);
    expect(Billing.yearlyMinor(1000, BillingCycle.weekly), 52000);
    expect(Billing.yearlyMinor(99900, BillingCycle.yearly), 99900);
    // 1000 every 30 days = 12166.67 a year, rounded to the nearest minor unit.
    expect(Billing.yearlyMinor(1000, BillingCycle.custom, cycleDays: 30), 12167);
  });

  test('cycle length follows the calendar', () {
    expect(Billing.cycleLengthDays(DateTime(2027, 2), BillingCycle.monthly), 28);
    expect(Billing.cycleLengthDays(DateTime(2028), BillingCycle.yearly), 366);
    expect(Billing.cycleLengthDays(DateTime(2027), BillingCycle.weekly), 7);
  });

  test('custom without days is a programming error', () {
    expect(() => Billing.next(DateTime(2026), BillingCycle.custom), throwsArgumentError);
  });
}
