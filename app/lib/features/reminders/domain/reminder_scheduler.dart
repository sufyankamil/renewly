import 'package:renewly/features/reminders/domain/reminder.dart';

/// Shows reminders as system notifications. Implemented with flutter_local_notifications;
/// tests use a fake.
abstract interface class ReminderScheduler {
  /// Cancels every pending reminder and schedules exactly [reminders].
  ///
  /// Asks for notification permission the first time there is something to schedule.
  Future<void> replaceAll(List<Reminder> reminders);
}
