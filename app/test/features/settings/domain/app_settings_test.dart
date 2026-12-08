import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';

void main() {
  test('reminder time reads and writes HH:mm', () {
    expect(ReminderTime.tryParse('07:05'), const ReminderTime(7, 5));
    expect(ReminderTime.tryParse('23:59'), const ReminderTime(23, 59));
    expect(const ReminderTime(7, 5).toHhMm(), '07:05');
    expect(ReminderTime.standard.toHhMm(), '09:00');
  });

  test('anything else is not a reminder time', () {
    for (final value in ['', '9:00', '24:00', '12:60', '12:00:00', 'ab:cd']) {
      expect(ReminderTime.tryParse(value), isNull, reason: value);
    }
  });

  test('defaults: 9:00 and the device currency', () {
    expect(const AppSettings().reminderTime.toHhMm(), '09:00');
    expect(const AppSettings().currency, isNull);
  });
}
