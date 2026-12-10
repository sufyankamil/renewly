import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';

/// [DevicePreferences] kept in memory.
class InMemoryDevicePreferences implements DevicePreferences {
  new([Map<String, Object>? values]) : values = values ?? {};

  final Map<String, Object> values;

  @override
  bool? getBool(String key) => values[key] as bool?;

  @override
  Future<void> setBool(String key, {required bool value}) async => values[key] = value;

  @override
  String? getString(String key) => values[key] as String?;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;
}

/// A [NotificationPermission] whose answers the test sets. [request] grants unless
/// [grantOnRequest] is false.
class FakeNotificationPermission implements NotificationPermission {
  new([this.access = NotificationAccess.granted]);

  NotificationAccess access;
  bool grantOnRequest = true;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<NotificationAccess> check() async => access;

  @override
  Future<NotificationAccess> request() async {
    requests++;
    return access = grantOnRequest ? NotificationAccess.granted : NotificationAccess.denied;
  }

  @override
  Future<void> openSystemSettings() async => settingsOpened++;
}
