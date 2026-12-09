/// Whether reminders can reach the user.
enum NotificationAccess {
  /// Never asked on this device. Asked once there is something to remind about.
  notAsked,

  /// Notifications are allowed.
  granted,

  /// Asked, and notifications are off. Only the system settings can turn them back on.
  denied,
}

/// The system's notification permission, behind an interface so tests can fake it.
abstract interface class NotificationPermission {
  /// Reads the current state. The user can change it in the system settings at any time.
  Future<NotificationAccess> check();

  /// Shows the system prompt and remembers that it was shown. Returns the state afterwards.
  Future<NotificationAccess> request();

  /// Opens this app's notification settings in the system settings.
  Future<void> openSystemSettings();
}
