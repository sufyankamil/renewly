import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:renewly/features/reminders/domain/reminder.dart';
import 'package:renewly/features/reminders/domain/reminder_scheduler.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Schedules reminders as local notifications on iOS and Android.
class LocalNotificationScheduler implements ReminderScheduler {
  new([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialized;
  bool _askedPermission = false;

  static const _channelId = 'reminders';

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    await (_initialized ??= _initialize());
    // The time zone can change while the app runs (travel); read it again each time.
    await _useDeviceTimeZone();

    await _plugin.cancelAllPendingNotifications();
    if (reminders.isEmpty) return;

    if (!_askedPermission) {
      _askedPermission = true;
      await _requestPermission();
    }

    final l10n = _localizations();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        l10n.reminderChannelName,
        channelDescription: l10n.reminderChannelDescription,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    for (final (index, reminder) in reminders.indexed) {
      final at = reminder.fireAt;
      await _plugin.zonedSchedule(
        // Every reminder is rescheduled from scratch, so ids only need to be unique per batch.
        id: index,
        scheduledDate: tz.TZDateTime(tz.local, at.year, at.month, at.day, at.hour, at.minute),
        notificationDetails: details,
        // Inexact is fine for a day-ahead reminder and needs no exact-alarm permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: reminder.title,
        body: _body(l10n, reminder),
      );
    }
  }

  Future<void> _initialize() async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is asked later, once there is something to remind about.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
  }

  Future<void> _useDeviceTimeZone() async {
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Object {
      // Unknown zone name: keep the previous location (UTC at first).
    }
  }

  Future<void> _requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true, badge: true);
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static AppLocalizations _localizations() {
    final device = PlatformDispatcher.instance.locale;
    final supported = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == device.languageCode,
    );
    return lookupAppLocalizations(supported ? Locale(device.languageCode) : const Locale('en'));
  }

  static String _body(AppLocalizations l10n, Reminder reminder) => switch (reminder.kind) {
    ReminderKind.renewal => l10n.reminderRenewalBody(reminder.daysBefore),
    ReminderKind.trialEnd => l10n.reminderTrialBody(reminder.daysBefore),
    ReminderKind.expiry => l10n.reminderExpiryBody(reminder.daysBefore),
  };
}
