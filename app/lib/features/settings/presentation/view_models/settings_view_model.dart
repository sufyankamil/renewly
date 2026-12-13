import 'dart:ui' show Rect;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/services/app_info.dart';
import 'package:renewly/core/services/backup_service.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/file_sharer.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/features/app_lock/data/app_lock_controller.dart';
import 'package:renewly/features/app_lock/domain/app_lock_policy.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/backup/data/backup_controller.dart';
import 'package:renewly/features/backup/domain/backup_manifest.dart';
import 'package:renewly/features/backup/domain/backup_status.dart';
import 'package:renewly/features/export/data/data_exporter.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/items/domain/document_type.dart';
import 'package:renewly/features/reminders/data/notification_access.dart';
import 'package:renewly/features/reminders/data/shared_reminders.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:renewly/features/settings/data/home_country.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/sync/data/sync_controller.dart';
import 'package:renewly/features/sync/domain/sync_status.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_view_model.freezed.dart';
part 'settings_view_model.g.dart';

/// What a backup or restore did: its manifest, or the problem that stopped it.
typedef BackupOutcome = ({BackupManifest? manifest, BackupProblem? problem});

/// What the Settings tab (`s-settings`) shows.
@freezed
abstract class SettingsState with _$SettingsState {
  const factory({
    required ReminderTime reminderTime,

    /// The currency picked for new subscriptions, or null to follow the device.
    required String? currency,

    /// The currency for the device's region, used while [currency] is null.
    required String deviceCurrency,

    /// Whether documents and subscriptions get reminders (#73).
    @Default(true) bool documentReminders,
    @Default(true) bool subscriptionReminders,

    /// The installed version, or null while it loads (or if the platform can't tell).
    String? appVersion,

    /// Whether reminders can reach the user, or null while it loads (or if the platform
    /// can't tell).
    NotificationAccess? notifications,

    /// The signed-in account, or null when signed out.
    AuthUser? account,

    /// Where sync stands for [account].
    @Default(SyncStatus(SyncPhase.signedOut)) SyncStatus sync,

    /// Backup to the user's own cloud (#65).
    @Default(BackupStatus()) BackupStatus backup,

    /// Whether App lock is on (#76). Kept on this device only.
    @Default(false) bool appLock,

    /// The user's family, for the Family sharing row (#93); null when not in one.
    Family? family,

    /// Reminders for what the family shares (#94). Kept on this device only.
    @Default(true) bool sharedReminders,

    /// Where the user lives, for the document type picker (ADR 0005). Kept on this device only.
    @Default(HomeCountry.other) HomeCountry homeCountry,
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
    final backup = ref.watch(backupControllerProvider);
    final appLock = ref.watch(appLockEnabledProvider);
    final family = ref.watch(currentFamilyProvider).value;
    final sharedReminders = ref.watch(sharedRemindersProvider);
    final homeCountry = ref.watch(homeCountryPreferenceProvider);
    return ref
        .watch(settingsRepositoryProvider)
        .watch()
        .map(
          (settings) => SettingsState(
            reminderTime: settings.reminderTime,
            documentReminders: settings.documentReminders,
            subscriptionReminders: settings.subscriptionReminders,
            currency: settings.currency,
            deviceCurrency: deviceCurrency,
            appVersion: appVersion,
            notifications: notifications,
            account: account,
            sync: sync,
            backup: backup,
            appLock: appLock,
            family: family,
            sharedReminders: sharedReminders,
            homeCountry: homeCountry,
          ),
        );
  }

  /// Saves the reminder time. Returns false if it couldn't be saved.
  Future<bool> setReminderTime(ReminderTime time) =>
      _guard(() => ref.read(settingsRepositoryProvider).setReminderTime(time));

  /// Turns document expiry reminders on or off. Returns false if it couldn't be saved.
  Future<bool> setDocumentReminders({required bool on}) =>
      _guard(() => ref.read(settingsRepositoryProvider).setDocumentReminders(on: on));

  /// Turns subscription reminders on or off. Returns false if it couldn't be saved.
  Future<bool> setSubscriptionReminders({required bool on}) =>
      _guard(() => ref.read(settingsRepositoryProvider).setSubscriptionReminders(on: on));

  /// Turns reminders for what the family shares on or off, on this phone.
  Future<void> setSharedReminders({required bool on}) =>
      ref.read(sharedRemindersProvider.notifier).set(on: on);

  /// Saves where the user lives, on this phone (ADR 0005).
  Future<void> setHomeCountry(HomeCountry country) =>
      ref.read(homeCountryPreferenceProvider.notifier).set(country);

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

  /// Backs up now. Returns what was backed up, or why it wasn't.
  Future<BackupOutcome> backUpNow() =>
      _backup(() => ref.read(backupControllerProvider.notifier).backUpNow());

  /// The backup in the cloud, to confirm before restoring. Null [RemoteBackup] with no
  /// problem: there is no backup.
  Future<({RemoteBackup? backup, BackupProblem? problem})> findBackup() async {
    try {
      return (backup: await ref.read(backupControllerProvider.notifier).latest(), problem: null);
    } on BackupException catch (error) {
      return (backup: null, problem: error.problem);
    } on Object {
      return (backup: null, problem: BackupProblem.failed);
    }
  }

  /// Replaces this phone's data with the backup. Returns what was restored, or why not.
  Future<BackupOutcome> restore() =>
      _backup(() => ref.read(backupControllerProvider.notifier).restore());

  /// Turns the daily backup on or off.
  Future<void> setAutoBackup({required bool on}) =>
      ref.read(backupControllerProvider.notifier).setAutoBackup(on: on);

  /// Writes documents and subscriptions to a zip of CSV files and opens the share sheet
  /// (issue #74). [origin] is where the sheet points from on iPad. Returns false if it failed.
  Future<bool> exportData({Rect? origin}) => _guard(() async {
    final file = await ref.read(dataExporterProvider).export(today: ref.read(todayProvider));
    await ref.read(fileSharerProvider).share(file, mimeType: 'application/zip', origin: origin);
  });

  /// Turns App lock on or off after the system prompt passes (#76). [reason] is the prompt's
  /// text.
  Future<AppLockChange> setAppLock({required bool on, required String reason}) =>
      ref.read(appLockControllerProvider.notifier).setEnabled(on: on, reason: reason);

  static Future<BackupOutcome> _backup(Future<BackupManifest> Function() action) async {
    try {
      return (manifest: await action(), problem: null);
    } on BackupException catch (error) {
      return (manifest: null, problem: error.problem);
    } on Object {
      return (manifest: null, problem: BackupProblem.failed);
    }
  }

  static Future<bool> _guard(Future<void> Function() write) async {
    try {
      await write();
      return true;
    } on Object {
      return false;
    }
  }
}
