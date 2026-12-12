import 'package:renewly/features/settings/domain/app_settings.dart';

/// Reads and changes the user's settings. Implemented with drift; tests use a mock.
abstract interface class SettingsRepository {
  /// The current settings, then every change. Defaults until the user changes something.
  Stream<AppSettings> watch();

  Future<void> setReminderTime(ReminderTime time);

  /// Sets the currency for new subscriptions, or null to follow the device's region.
  /// Throws an [ArgumentError] unless [currency] is an upper-case ISO 4217 code.
  Future<void> setCurrency(String? currency);

  /// Turns document expiry reminders on or off (#73).
  Future<void> setDocumentReminders({required bool on});

  /// Turns subscription renewal and trial reminders on or off (#73).
  Future<void> setSubscriptionReminders({required bool on});
}
