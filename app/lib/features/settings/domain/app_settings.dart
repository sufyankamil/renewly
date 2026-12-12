import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';

/// The local time of day reminders fire at (`s-settings`). Pure Dart, so no `TimeOfDay`.
@freezed
abstract class ReminderTime with _$ReminderTime {
  @Assert('hour >= 0 && hour < 24', 'hour must be 0 to 23')
  @Assert('minute >= 0 && minute < 60', 'minute must be 0 to 59')
  const factory(int hour, int minute) = _ReminderTime;

  const new _();

  /// 9:00 local, the default in the wireframes.
  static const standard = ReminderTime(9, 0);

  /// Reads `HH:mm` (the stored format). Returns null for anything else.
  static ReminderTime? tryParse(String value) {
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(value);
    if (match == null) return null;
    final hour = int.parse(match[1]!);
    final minute = int.parse(match[2]!);
    if (hour > 23 || minute > 59) return null;
    return ReminderTime(hour, minute);
  }

  /// `HH:mm`, the format stored locally and in Supabase (`time`).
  String toHhMm() => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// This device's preferences (`s-settings`). Stored locally in `user_settings`.
@freezed
abstract class AppSettings with _$AppSettings {
  const factory({
    @Default(ReminderTime.standard) ReminderTime reminderTime,

    /// ISO 4217 currency new subscriptions start with. Null follows the device's region.
    String? currency,

    /// Whether documents get expiry reminders (#73).
    @Default(true) bool documentReminders,

    /// Whether subscriptions get renewal and trial reminders (#73).
    @Default(true) bool subscriptionReminders,
  }) = _AppSettings;
}
