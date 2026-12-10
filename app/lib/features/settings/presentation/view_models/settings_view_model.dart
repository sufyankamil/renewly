import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/services/app_info.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/reminders/data/notification_access.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/sync/data/sync_controller.dart';
import 'package:renewly/features/sync/domain/sync_status.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_view_model.freezed.dart';
part 'settings_view_model.g.dart';

/// What the Settings tab (`s-settings`) shows.
@freezed
abstract class SettingsState with _$SettingsState {
  const factory({
    required ReminderTime reminderTime,

    /// The currency picked for new subscriptions, or null to follow the device.
    required String? currency,

    /// The currency for the device's region, used while [currency] is null.
    required String deviceCurrency,

    /// The installed version, or null while it loads (or if the platform can't tell).
    String? appVersion,

    /// Whether reminders can reach the user, or null while it loads (or if the platform
    /// can't tell).
    NotificationAccess? notifications,

    /// The signed-in account, or null when signed out.
    AuthUser? account,

    /// Where sync stands for [account].
    @Default(SyncStatus(SyncPhase.signedOut)) SyncStatus sync,
  }) = _SettingsState;

  const new _();

  /// The currency new subscriptions start with.
  // `this.` because the top-level `deviceCurrency` provider function would win otherwise.
  String get effectiveCurrency => currency ?? this.deviceCurrency;
}

/// ViewModel for the Settings tab (`s-settings`). No Flutter UI imports allowed here
/// (AGENTS.md §4).
///
/// Changes are saved straight away. Reminders follow a new time by themselves: `ReminderSync`
/// watches the same settings.
@riverpod
class SettingsViewModel extends _$SettingsViewModel {
  @override
  Stream<SettingsState> build() {
    final deviceCurrency = ref.watch(deviceCurrencyProvider);
    final appVersion = ref.watch(appVersionProvider).value;
    final notifications = ref.watch(notificationAccessProvider).value;
    final account = ref.watch(currentUserProvider).value;
    final sync = ref.watch(syncControllerProvider);
    return ref
        .watch(settingsRepositoryProvider)
        .watch()
        .map(
          (settings) => SettingsState(
            reminderTime: settings.reminderTime,
            currency: settings.currency,
            deviceCurrency: deviceCurrency,
            appVersion: appVersion,
            notifications: notifications,
            account: account,
            sync: sync,
          ),
        );
  }

  /// Saves the reminder time. Returns false if it couldn't be saved.
  Future<bool> setReminderTime(ReminderTime time) =>
      _guard(() => ref.read(settingsRepositoryProvider).setReminderTime(time));

  /// Saves the currency for new subscriptions; null follows the device. Returns false if it
  /// couldn't be saved.
  Future<bool> setCurrency(String? currency) =>
      _guard(() => ref.read(settingsRepositoryProvider).setCurrency(currency));

  /// Asks for notifications the first time, or opens the system settings after that.
  Future<void> turnOnNotifications() => ref.read(notificationAccessProvider.notifier).turnOn();

  /// Syncs now instead of waiting for the next change.
  Future<void> syncNow() => ref.read(syncControllerProvider.notifier).syncNow();

  /// Before logging out: syncs once more, then says whether some changes are still only on
  /// this device (offline). They would be lost if another account signed in here.
  Future<bool> prepareLogOut() async {
    final sync = ref.read(syncControllerProvider.notifier);
    await sync.syncNow();
    return await sync.hasUnsyncedChanges();
  }

  /// Signs out. Items stay on the device. Returns false if it failed.
  Future<bool> logOut() => _guard(() => ref.read(authRepositoryProvider).logOut());

  static Future<bool> _guard(Future<void> Function() write) async {
    try {
      await write();
      return true;
    } on Object {
      return false;
    }
  }
}
