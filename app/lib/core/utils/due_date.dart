/// Pure date helpers for expiry and renewal dates. No Flutter imports.
library;

/// Which Home timeline section an item falls into (`s-home`).
enum DueBucket {
  /// The date has passed.
  overdue,

  /// Today up to 7 days ahead.
  thisWeek,

  /// 8 to 30 days ahead.
  thisMonth,

  /// More than 30 days ahead.
  later,
}

/// Strips the time, keeping the calendar date.
DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

/// Whole calendar days from [from] to [to] (negative when [to] is earlier).
///
/// Uses UTC calendar dates so daylight-saving changes never produce off-by-one results.
int daysBetween(DateTime from, DateTime to) {
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays;
}

DueBucket bucketFor({required DateTime dueOn, required DateTime today}) {
  final days = daysBetween(today, dueOn);
  if (days < 0) return DueBucket.overdue;
  if (days <= 7) return DueBucket.thisWeek;
  if (days <= 30) return DueBucket.thisMonth;
  return DueBucket.later;
}
