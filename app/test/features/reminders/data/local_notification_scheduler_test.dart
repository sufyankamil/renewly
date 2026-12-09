import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:renewly/features/reminders/data/local_notification_scheduler.dart';
import 'package:renewly/features/reminders/domain/reminder.dart';
import 'package:timezone/timezone.dart' as tz;

class _MockPlugin extends Mock implements FlutterLocalNotificationsPlugin;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockPlugin plugin;
  late LocalNotificationScheduler scheduler;
  late List<String> calls;
  late int asked;

  setUpAll(() {
    registerFallbackValue(const InitializationSettings());
    registerFallbackValue(const NotificationDetails());
    registerFallbackValue(AndroidScheduleMode.inexactAllowWhileIdle);
    registerFallbackValue(tz.TZDateTime.utc(2026));
  });

  setUp(() {
    calls = [];
    asked = 0;
    plugin = _MockPlugin();
    when(() => plugin.initialize(settings: any(named: 'settings'))).thenAnswer((_) async => true);
    when(plugin.cancelAllPendingNotifications).thenAnswer((_) async => calls.add('cancel'));
    when(
      () => plugin.zonedSchedule(
        id: any(named: 'id'),
        scheduledDate: any(named: 'scheduledDate'),
        notificationDetails: any(named: 'notificationDetails'),
        androidScheduleMode: any(named: 'androidScheduleMode'),
        title: any(named: 'title'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async => calls.add('schedule'));
    scheduler = LocalNotificationScheduler(
      askPermission: () async {
        asked++;
        calls.add('ask');
      },
      plugin: plugin,
    );
  });

  Reminder reminder(ReminderKind kind, int days, DateTime fireAt) => Reminder(
    kind: kind,
    sourceId: 'x',
    title: 'Netflix',
    dueOn: fireAt.add(Duration(days: days)),
    daysBefore: days,
    fireAt: fireAt,
  );

  test('cancels everything, then schedules each reminder with its text and time', () async {
    await scheduler.replaceAll([
      reminder(ReminderKind.renewal, 3, DateTime(2026, 12, 17, 9)),
      reminder(ReminderKind.trialEnd, 1, DateTime(2026, 12, 20, 9)),
      reminder(ReminderKind.expiry, 0, DateTime(2026, 12, 25, 9)),
    ]);

    expect(calls, ['cancel', 'ask', 'schedule', 'schedule', 'schedule']);
    final scheduled = verify(
      () => plugin.zonedSchedule(
        id: captureAny(named: 'id'),
        scheduledDate: captureAny(named: 'scheduledDate'),
        notificationDetails: any(named: 'notificationDetails'),
        androidScheduleMode: any(named: 'androidScheduleMode'),
        title: any(named: 'title'),
        body: captureAny(named: 'body'),
      ),
    ).captured;
    // captured = [id, date, body] per call.
    expect([scheduled[0], scheduled[3], scheduled[6]], [0, 1, 2]);
    expect(
      [scheduled[2], scheduled[5], scheduled[8]],
      ['Renews in 3 days', 'Free trial ends tomorrow', 'Expires today'],
    );
    final first = scheduled[1] as tz.TZDateTime;
    expect([first.year, first.month, first.day, first.hour, first.minute], [2026, 12, 17, 9, 0]);
  });

  test('nothing to remind: cancels and schedules nothing', () async {
    await scheduler.replaceAll([]);

    verify(plugin.cancelAllPendingNotifications).called(1);
    expect(asked, 0, reason: 'nothing to remind about, so no prompt');
    verifyNever(
      () => plugin.zonedSchedule(
        id: any(named: 'id'),
        scheduledDate: any(named: 'scheduledDate'),
        notificationDetails: any(named: 'notificationDetails'),
        androidScheduleMode: any(named: 'androidScheduleMode'),
        title: any(named: 'title'),
        body: any(named: 'body'),
      ),
    );
  });

  test('initialises the plugin once, without asking for permission up front', () async {
    await scheduler.replaceAll([]);
    await scheduler.replaceAll([]);

    final settings =
        verify(() => plugin.initialize(settings: captureAny(named: 'settings'))).captured.single
            as InitializationSettings;
    expect(settings.iOS?.requestAlertPermission, isFalse);
  });

  test('still schedules when asking for permission fails', () async {
    scheduler = LocalNotificationScheduler(
      askPermission: () async => throw Exception('platform'),
      plugin: plugin,
    );

    await scheduler.replaceAll([reminder(ReminderKind.renewal, 3, DateTime(2026, 12, 17, 9))]);

    expect(calls, ['cancel', 'schedule']);
  });
}
