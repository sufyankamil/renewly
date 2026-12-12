import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/device_auth.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/app_lock/data/app_lock_controller.dart';
import 'package:renewly/features/app_lock/domain/app_lock_policy.dart';

import '../../../helpers/device_auth.dart';
import '../../../helpers/notifications.dart';

void main() {
  late FakeDeviceAuth auth;
  late InMemoryDevicePreferences preferences;
  late DateTime now;

  setUp(() {
    auth = FakeDeviceAuth();
    preferences = InMemoryDevicePreferences();
    now = DateTime.utc(2026, 12, 12, 9);
  });

  ProviderContainer create({bool enabled = false}) {
    if (enabled) preferences.values[AppLockController.prefKey] = true;
    return ProviderContainer.test(
      overrides: [
        deviceAuthProvider.overrideWithValue(auth),
        devicePreferencesProvider.overrideWithValue(preferences),
        clockProvider.overrideWithValue(() => now),
      ],
    );
  }

  AppLockState stateOf(ProviderContainer c) => c.read(appLockControllerProvider);
  AppLockController lockOf(ProviderContainer c) => c.read(appLockControllerProvider.notifier);

  test('off: never locks or covers', () {
    final c = create();

    lockOf(c)
      ..left()
      ..obscured();
    now = now.add(const Duration(hours: 1));
    lockOf(c).returned();

    expect(stateOf(c), const AppLockState());
  });

  test('on: a cold start is locked until the prompt passes', () async {
    final c = create(enabled: true);
    expect(stateOf(c).locked, isTrue);

    auth.passes = false;
    expect(await lockOf(c).unlock('Unlock Renewly'), isFalse);
    expect(stateOf(c).locked, isTrue);

    auth.passes = true;
    expect(await lockOf(c).unlock('Unlock Renewly'), isTrue);
    expect(stateOf(c).locked, isFalse);
    expect(auth.reasons, ['Unlock Renewly', 'Unlock Renewly']);
  });

  test('leaving covers the screen; a quick return unlocks the cover without asking', () async {
    final c = create(enabled: true);
    await lockOf(c).unlock('Unlock');

    lockOf(c).left();
    expect(stateOf(c).covered, isTrue);
    now = now.add(const Duration(seconds: 10));
    lockOf(c).returned();

    expect(stateOf(c), const AppLockState(enabled: true));
  });

  test('coming back after the grace period locks', () async {
    final c = create(enabled: true);
    await lockOf(c).unlock('Unlock');

    lockOf(c).left();
    now = now.add(AppLockPolicy.grace);
    lockOf(c).returned();

    expect(stateOf(c).locked, isTrue);
    expect(stateOf(c).covered, isFalse);
  });

  test('the system prompt hiding the app does not count as leaving', () async {
    final c = create(enabled: true);
    auth.whilePrompting = () {
      lockOf(c).left();
      now = now.add(const Duration(minutes: 5));
    };

    await lockOf(c).unlock('Unlock');
    lockOf(c).returned();

    expect(stateOf(c), const AppLockState(enabled: true));
  });

  test('turning on asks first and is kept on this device', () async {
    final c = create();

    expect(await lockOf(c).setEnabled(on: true, reason: 'Turn on'), AppLockChange.done);

    expect(stateOf(c), const AppLockState(enabled: true));
    expect(preferences.values[AppLockController.prefKey], isTrue);
    expect(auth.reasons, ['Turn on']);
    expect(c.read(appLockEnabledProvider), isTrue);
  });

  test('a cancelled prompt or a device without a lock leaves it off', () async {
    final c = create();

    auth.passes = false;
    expect(await lockOf(c).setEnabled(on: true, reason: 'x'), AppLockChange.cancelled);
    auth
      ..passes = true
      ..available = false;
    expect(await lockOf(c).setEnabled(on: true, reason: 'x'), AppLockChange.unavailable);

    expect(stateOf(c).enabled, isFalse);
    expect(preferences.values, isEmpty);
  });

  test('turning off asks too', () async {
    final c = create(enabled: true);
    await lockOf(c).unlock('Unlock');

    auth.passes = false;
    expect(await lockOf(c).setEnabled(on: false, reason: 'Turn off'), AppLockChange.cancelled);
    expect(stateOf(c).enabled, isTrue);

    auth.passes = true;
    expect(await lockOf(c).setEnabled(on: false, reason: 'Turn off'), AppLockChange.done);
    expect(stateOf(c), const AppLockState());
    expect(preferences.values[AppLockController.prefKey], isFalse);
  });

  test('LocalDeviceAuth is the real implementation', () {
    expect(ProviderContainer.test().read(deviceAuthProvider), isA<LocalDeviceAuth>());
  });
}
