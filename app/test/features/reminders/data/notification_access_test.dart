import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/reminders/data/notification_access.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';

import '../../../helpers/notifications.dart';

void main() {
  late FakeNotificationPermission permission;

  setUp(() => permission = FakeNotificationPermission(NotificationAccess.notAsked));

  Future<ProviderContainer> create() async {
    final container = ProviderContainer.test(
      overrides: [notificationPermissionProvider.overrideWithValue(permission)],
    );
    await container.read(notificationAccessProvider.future);
    return container;
  }

  NotificationAccess? access(ProviderContainer container) =>
      container.read(notificationAccessProvider).value;

  test('asks once, the first time there is something to remind about', () async {
    final container = await create();
    final notifier = container.read(notificationAccessProvider.notifier);

    await notifier.askIfNeverAsked();
    await notifier.askIfNeverAsked();

    expect(permission.requests, 1);
    expect(access(container), NotificationAccess.granted);
  });

  test('never asks again after a no', () async {
    permission.access = NotificationAccess.denied;
    final container = await create();

    await container.read(notificationAccessProvider.notifier).askIfNeverAsked();

    expect(permission.requests, 0);
  });

  test('turnOn asks the first time, and opens the system settings after a no', () async {
    permission.grantOnRequest = false;
    final container = await create();
    final notifier = container.read(notificationAccessProvider.notifier);

    await notifier.turnOn();
    expect(permission.requests, 1);
    expect(access(container), NotificationAccess.denied);

    await notifier.turnOn();
    expect(permission.requests, 1);
    expect(permission.settingsOpened, 1);
  });

  test('refresh picks up a change made in the system settings', () async {
    permission.access = NotificationAccess.denied;
    final container = await create();

    permission.access = NotificationAccess.granted;
    await container.read(notificationAccessProvider.notifier).refresh();

    expect(access(container), NotificationAccess.granted);
  });
}
