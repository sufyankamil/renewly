import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:renewly/features/reminders/data/local_notification_permission.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';

import '../../../helpers/notifications.dart';

class _MockPlugin extends Mock implements FlutterLocalNotificationsPlugin;

class _MockIos extends Mock implements IOSFlutterLocalNotificationsPlugin;

NotificationsEnabledOptions _options({required bool enabled}) => NotificationsEnabledOptions(
  isEnabled: enabled,
  isSoundEnabled: enabled,
  isAlertEnabled: enabled,
  isBadgeEnabled: enabled,
  isProvisionalEnabled: false,
  isCriticalEnabled: false,
  isProvidesAppNotificationSettingsEnabled: false,
);

void main() {
  late _MockPlugin plugin;
  late _MockIos ios;
  late InMemoryDevicePreferences prefs;
  late LocalNotificationPermission permission;
  var enabled = false;

  setUp(() {
    enabled = false;
    plugin = _MockPlugin();
    ios = _MockIos();
    prefs = InMemoryDevicePreferences();
    when(() => plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>())
        .thenReturn(ios);
    when(
      () => plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>(),
    ).thenReturn(null);
    when(ios.checkPermissions).thenAnswer((_) async => _options(enabled: enabled));
    permission = LocalNotificationPermission(prefs, plugin);
  });

  test('not asked on a new device, denied once asked without being allowed', () async {
    expect(await permission.check(), NotificationAccess.notAsked);

    when(
      () => ios.requestPermissions(
        alert: any(named: 'alert'),
        sound: any(named: 'sound'),
        badge: any(named: 'badge'),
      ),
    ).thenAnswer((_) async => false);

    expect(await permission.request(), NotificationAccess.denied);
    expect(prefs.values[LocalNotificationPermission.askedKey], isTrue);
    expect(await permission.check(), NotificationAccess.denied);
  });

  test('granted whenever the system says notifications are on', () async {
    enabled = true;

    expect(await permission.check(), NotificationAccess.granted);
  });
}
