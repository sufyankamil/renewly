import 'package:renewly/features/subscriptions/domain/subscription.dart';

/// Renewal date maths. Pure Dart.
abstract final class Billing {
  /// The date one billing [cycle] after [from].
  ///
  /// Monthly and yearly cycles keep the day of the month, clamped to the month's last day:
  /// 31 Jan + 1 month is 28 Feb (29 in a leap year), and 29 Feb + 1 year is 28 Feb.
  /// [cycleDays] is required for [BillingCycle.custom].
  static DateTime next(DateTime from, BillingCycle cycle, {int? cycleDays}) => switch (cycle) {
    BillingCycle.weekly => _addDays(from, 7),
    BillingCycle.monthly => _addMonths(from, 1),
    BillingCycle.yearly => _addMonths(from, 12),
    BillingCycle.custom => _addDays(from, _requireDays(cycleDays)),
  };

  static int _requireDays(int? days) {
    if (days == null || days < 1) {
      throw ArgumentError.value(days, 'cycleDays', 'A custom cycle needs at least 1 day');
    }
    return days;
  }

  // Calendar arithmetic on the date fields, so daylight-saving changes can't shift the day.
  static DateTime _addDays(DateTime from, int days) =>
      DateTime(from.year, from.month, from.day + days);

  static DateTime _addMonths(DateTime from, int months) {
    final firstOfTarget = DateTime(from.year, from.month + months);
    final lastDay = DateTime(firstOfTarget.year, firstOfTarget.month + 1, 0).day;
    return DateTime(firstOfTarget.year, firstOfTarget.month, from.day.clamp(1, lastDay));
  }
}
