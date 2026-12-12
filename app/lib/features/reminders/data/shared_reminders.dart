import 'package:renewly/core/services/device_preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'shared_reminders.g.dart';

/// Settings → Reminders → Shared by family (ADR 0004): whether what other members share
/// gets reminders on this phone. On to start, and kept on this phone only.
@Riverpod(keepAlive: true)
class SharedReminders extends _$SharedReminders {
  static const prefKey = 'reminders.shared';

  @override
  bool build() => ref.read(devicePreferencesProvider).getBool(prefKey) ?? true;

  /// Turns them on or off; reminders are rescheduled straight away.
  Future<void> set({required bool on}) async {
    state = on;
    await ref.read(devicePreferencesProvider).setBool(prefKey, value: on);
  }
}
