import 'package:app_settings/app_settings.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';

/// [NotificationPermission] through flutter_local_notifications. Whether the prompt was
/// shown is kept in [DevicePreferences], since neither platform reports "never asked".
class LocalNotificationPermission implements NotificationPermission {
  new(this._prefs, [FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final DevicePreferences _prefs;
  final FlutterLocalNotificationsPlugin _plugin;

  static const askedKey = 'notifications_asked';

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<NotificationAccess> check() async {
    if (await _isEnabled()) return NotificationAccess.granted;
    return (_prefs.getBool(askedKey) ?? false)
        ? NotificationAccess.denied
        : NotificationAccess.notAsked;
  }

  Future<bool> _isEnabled() async {
    if (_ios case final ios?) return (await ios.checkPermissions())?.isEnabled ?? false;
    if (_android case final android?) return await android.areNotificationsEnabled() ?? false;
    return false;
  }

  @override
  Future<NotificationAccess> request() async {
    await _ios?.requestPermissions(alert: true, sound: true, badge: true);
    await _android?.requestNotificationsPermission();
    await _prefs.setBool(askedKey, value: true);
    return await check();
  }

  @override
  Future<void> openSystemSettings() =>
      AppSettings.openAppSettings(type: AppSettingsType.notification);
}
