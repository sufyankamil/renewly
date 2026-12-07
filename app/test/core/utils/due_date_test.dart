import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/utils/due_date.dart';

void main() {
  final today = DateTime(2026, 12, 6);

  group('daysBetween', () {
    test('counts calendar days and ignores time of day', () {
      expect(daysBetween(DateTime(2026, 12, 6, 23, 59), DateTime(2026, 12, 7)), 1);
      expect(daysBetween(today, today), 0);
      expect(daysBetween(today, DateTime(2026, 12, 4)), -2);
    });

    test('is not affected by daylight-saving changes', () {
      expect(daysBetween(DateTime(2027, 3, 27), DateTime(2027, 3, 29)), 2);
      expect(daysBetween(DateTime(2027, 10, 30), DateTime(2027, 11)), 2);
    });
  });

  group('bucketFor', () {
    DueBucket bucket(int daysAhead) => bucketFor(
      dueOn: today.add(Duration(days: daysAhead)),
      today: today,
    );

    test('past dates are overdue', () => expect(bucket(-1), DueBucket.overdue));
    test('today up to 7 days is this week', () {
      expect(bucket(0), DueBucket.thisWeek);
      expect(bucket(7), DueBucket.thisWeek);
    });
    test('8 to 30 days is this month', () {
      expect(bucket(8), DueBucket.thisMonth);
      expect(bucket(30), DueBucket.thisMonth);
    });
    test('more than 30 days is later', () => expect(bucket(31), DueBucket.later));
  });
}
