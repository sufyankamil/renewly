import 'package:renewly/features/subscriptions/domain/subscription.dart';

/// Renewal date maths. Pure Dart.
abstract final class Billing {
  /// The date [cycles] billing [cycle]s after [from] (one by default).
  ///
  /// Monthly and yearly cycles land on [billingDay] (the day of [from] when null), clamped to
  /// the month's last day: 31 Jan + 1 month is 28 Feb (29 in a leap year), and 29 Feb + 1 year
  /// is 28 Feb. Passing the original [billingDay] brings a clamped date back: 28 Feb + 1 month
  /// with billing day 31 is 31 Mar (issue #30). Several cycles are counted from [from] in one
  /// step, so 31 Jan + 2 months is 31 Mar. [cycleDays] is required for [BillingCycle.custom].
  static DateTime next(
    DateTime from,
    BillingCycle cycle, {
    int? cycleDays,
    int? billingDay,
    int cycles = 1,
  }) {
    if (cycles < 0) throw ArgumentError.value(cycles, 'cycles', 'Must not be negative');
    return switch (cycle) {
      BillingCycle.weekly => _addDays(from, 7 * cycles),
      BillingCycle.monthly => _addMonths(from, cycles, billingDay),
      BillingCycle.yearly => _addMonths(from, 12 * cycles, billingDay),
      BillingCycle.custom => _addDays(from, _requireDays(cycleDays) * cycles),
    };
  }

  /// The billing day to keep for a subscription that renews on [renewsOn]: its day of the
  /// month for monthly and yearly cycles, null for weekly and custom ones (they count days).
  static int? billingDayFor(DateTime renewsOn, BillingCycle cycle) => switch (cycle) {
    BillingCycle.monthly || BillingCycle.yearly => renewsOn.day,
    BillingCycle.weekly || BillingCycle.custom => null,
  };

  /// The first renewal on or after [today], stepping whole cycles forward from [renewsOn] and
  /// keeping [billingDay] (see [next]). Returns [renewsOn] itself when it isn't before [today].
  static DateTime firstOnOrAfter(
    DateTime renewsOn,
    DateTime today,
    BillingCycle cycle, {
    int? cycleDays,
    int? billingDay,
  }) {
    if (!renewsOn.isBefore(today)) return renewsOn;
    // Estimate the number of cycles from the calendar, then correct for clamping and
    // shorter months. The loops run at most a couple of times.
    var cycles = switch (cycle) {
      BillingCycle.weekly => _daysBetween(renewsOn, today) ~/ 7,
      BillingCycle.custom => _daysBetween(renewsOn, today) ~/ _requireDays(cycleDays),
      BillingCycle.monthly => _monthsBetween(renewsOn, today),
      BillingCycle.yearly => _monthsBetween(renewsOn, today) ~/ 12,
    };
    DateTime at(int n) =>
        next(renewsOn, cycle, cycleDays: cycleDays, billingDay: billingDay, cycles: n);
    while (cycles > 0 && !at(cycles - 1).isBefore(today)) {
      cycles--;
    }
    while (at(cycles).isBefore(today)) {
      cycles++;
    }
    return at(cycles);
  }

  /// What [amountMinor] per [cycle] costs over a year, in the same minor units. Weeks count
  /// as 52 a year and custom cycles as 365 days, rounded to the nearest minor unit.
  static int yearlyMinor(int amountMinor, BillingCycle cycle, {int? cycleDays}) => switch (cycle) {
    BillingCycle.weekly => amountMinor * 52,
    BillingCycle.monthly => amountMinor * 12,
    BillingCycle.yearly => amountMinor,
    BillingCycle.custom => () {
      final days = _requireDays(cycleDays);
      return (amountMinor * 365 + days ~/ 2) ~/ days;
    }(),
  };

  /// What [amountMinor] per [cycle] costs a month on average, in the same minor units: a
  /// twelfth of [yearlyMinor], rounded to the nearest minor unit. Monthly is exact.
  static int monthlyMinor(int amountMinor, BillingCycle cycle, {int? cycleDays}) =>
      cycle == BillingCycle.monthly
      ? amountMinor
      : (yearlyMinor(amountMinor, cycle, cycleDays: cycleDays) + 6) ~/ 12;

  /// Length of one [cycle] in days, starting at [from] (months and years vary).
  static int cycleLengthDays(DateTime from, BillingCycle cycle, {int? cycleDays}) =>
      _daysBetween(from, next(from, cycle, cycleDays: cycleDays));

  // Whole calendar days, independent of daylight-saving changes.
  static int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  static int _monthsBetween(DateTime from, DateTime to) =>
      (to.year - from.year) * 12 + to.month - from.month;

  static int _requireDays(int? days) {
    if (days == null || days < 1) {
      throw ArgumentError.value(days, 'cycleDays', 'A custom cycle needs at least 1 day');
    }
    return days;
  }

  // Calendar arithmetic on the date fields, so daylight-saving changes can't shift the day.
  static DateTime _addDays(DateTime from, int days) =>
      DateTime(from.year, from.month, from.day + days);

  static DateTime _addMonths(DateTime from, int months, int? billingDay) {
    final firstOfTarget = DateTime(from.year, from.month + months);
    final lastDay = DateTime(firstOfTarget.year, firstOfTarget.month + 1, 0).day;
    final day = billingDay ?? from.day;
    return DateTime(firstOfTarget.year, firstOfTarget.month, day.clamp(1, lastDay));
  }
}
