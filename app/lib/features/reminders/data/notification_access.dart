import 'dart:async';

import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/reminders/data/local_notification_permission.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_access.g.dart';

/// The notification permission. Override in tests.
@Riverpod(keepAlive: true)
NotificationPermission notificationPermission(Ref ref) =>
    LocalNotificationPermission(ref.watch(devicePreferencesProvider));

/// Whether reminders can reach the user, shared by Home and Settings.
///
/// Read again by [refresh] when the app returns to the foreground, since the user may have
/// changed it in the system settings.
@Riverpod(keepAlive: true)
class NotificationAccessNotifier extends _$NotificationAccessNotifier {
  @override
  Future<NotificationAccess> build() => ref.watch(notificationPermissionProvider).check();

  Future<void> refresh() async {
    final access = await AsyncValue.guard(ref.read(notificationPermissionProvider).check);
    // Keep the last known state if the platform fails to answer this time.
    if (ref.mounted && access.hasValue) state = access;
  }

  /// Shows the system prompt the first time; after that only the system settings can turn
  /// notifications back on, so they are opened instead.
  Future<void> turnOn() async {
    final permission = ref.read(notificationPermissionProvider);
    try {
      if (state.value == NotificationAccess.notAsked) {
        final access = await permission.request();
        if (ref.mounted) state = AsyncData(access);
      } else {
        await permission.openSystemSettings();
      }
    } on Object {
      // A platform failure must never break the app; nothing changes.
    }
  }

  /// Asks once, the first time there is something to remind about (called by the scheduler).
  Future<void> askIfNeverAsked() async {
    final permission = ref.read(notificationPermissionProvider);
    final access = state.value ?? await permission.check();
    if (access != NotificationAccess.notAsked) return;
    final after = await permission.request();
    if (ref.mounted) state = AsyncData(after);
  }
}
