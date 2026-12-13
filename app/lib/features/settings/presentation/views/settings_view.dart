import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/backup_service.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/app_lock/domain/app_lock_policy.dart';
import 'package:renewly/features/backup/domain/backup_status.dart';
import 'package:renewly/features/items/domain/document_type.dart';
import 'package:renewly/features/items/presentation/widgets/document_type_ui.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/settings/presentation/view_models/settings_view_model.dart';
import 'package:renewly/features/settings/presentation/views/delete_account_view.dart';
import 'package:renewly/features/sync/domain/sync_status.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/directional_icons.dart';
import 'package:renewly/shared/widgets/icon_badge.dart';
import 'package:renewly/shared/widgets/section_header.dart';

/// Settings tab (`s-settings`).
///
/// Built: account and sync, reminder time, notifications, default currency, backup to the
/// user's own cloud (#65) and About. The other rows of the wireframe are shown disabled
/// until their issues land.
class SettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(settingsViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      // Keeps the last settings on screen while the ViewModel rebuilds (a backup or sync
      // starting or ending), so the list keeps its scroll position.
      body: switch (state) {
        AsyncValue(:final value?) => _Settings(state: value),
        AsyncError() => Center(child: Text(l10n.settingsError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Settings extends ConsumerWidget {
  const new({required this.state});

  final SettingsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final viewModel = ref.read(settingsViewModelProvider.notifier);
    final time = TimeOfDay(hour: state.reminderTime.hour, minute: state.reminderTime.minute);

    void showSaveFailed(bool saved) {
      if (saved || !context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.settingsSaveFailed)));
    }

    Future<void> pickTime() async {
      final picked = await showTimePicker(context: context, initialTime: time);
      if (picked == null) return;
      showSaveFailed(await viewModel.setReminderTime(ReminderTime(picked.hour, picked.minute)));
    }

    Future<void> logOut() async {
      final unsynced = await viewModel.prepareLogOut();
      if (!context.mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.settingsLogOutTitle),
          content: Text(unsynced ? l10n.settingsLogOutUnsynced : l10n.settingsLogOutBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.settingsLogOut),
            ),
          ],
        ),
      );
      if (confirmed != true || await viewModel.logOut() || !context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.settingsLogOutFailed)));
    }

    // Delete account opens a screen that shows what would be lost and what to do instead
    // (#105). Its "Log out instead" comes back here, to the usual log out.
    Future<void> openDeleteAccount() async {
      final choice = await context.push<DeleteAccountChoice>(AppRoutes.deleteAccount);
      if (choice == DeleteAccountChoice.logOut && context.mounted) await logOut();
    }

    Future<void> pickHomeCountry() async {
      final picked = await _HomeCountrySheet.show(context, state.homeCountry);
      if (picked != null) await viewModel.setHomeCountry(picked);
    }

    Future<void> pickCurrency() async {
      final picked = await _CurrencySheet.show(context, state);
      if (picked == null) return;
      showSaveFailed(await viewModel.setCurrency(picked.currency));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.page, 0, AppSpace.page, AppSpace.xxl),
      children: [
        const SizedBox(height: AppSpace.sm),
        _AccountCard(
          state: state,
          onSyncNow: () => unawaited(viewModel.syncNow()),
          onLogOut: () => unawaited(logOut()),
          onSignUp: () => unawaited(context.push(AppRoutes.signUp)),
        ),
        _Section(l10n.settingsSectionReminders),
        _Group(
          children: [
            ListTile(
              leading: const _Badge(Icons.schedule),
              title: Text(l10n.settingsReminderTime),
              subtitle: Text(l10n.settingsReminderTimeHint),
              trailing: Text(MaterialLocalizations.of(context).formatTimeOfDay(time)),
              onTap: () => unawaited(pickTime()),
            ),
            if (state.notifications case final access?)
              ListTile(
                leading: _Badge(
                  access == NotificationAccess.denied
                      ? Icons.notifications_off_outlined
                      : Icons.notifications_outlined,
                ),
                title: Text(l10n.settingsNotifications),
                subtitle: Text(switch (access) {
                  NotificationAccess.granted => l10n.settingsNotificationsOnHint,
                  NotificationAccess.denied => l10n.settingsNotificationsOffHint,
                  NotificationAccess.notAsked => l10n.settingsNotificationsNotAskedHint,
                }),
                trailing: Text(
                  access == NotificationAccess.granted
                      ? l10n.settingsNotificationsOn
                      : l10n.settingsNotificationsOff,
                ),
                // Once allowed, only the system settings can turn them off; nothing to do here.
                onTap: access == NotificationAccess.granted
                    ? null
                    : () => unawaited(viewModel.turnOnNotifications()),
              ),
            SwitchListTile(
              secondary: const _Badge(Icons.description_outlined),
              title: Text(l10n.settingsDocumentReminders),
              subtitle: Text(l10n.settingsDocumentRemindersHint),
              value: state.documentReminders,
              onChanged: (on) async => showSaveFailed(await viewModel.setDocumentReminders(on: on)),
            ),
            SwitchListTile(
              secondary: const _Badge(Icons.autorenew),
              title: Text(l10n.settingsSubscriptionReminders),
              subtitle: Text(l10n.settingsSubscriptionRemindersHint),
              value: state.subscriptionReminders,
              onChanged: (on) async =>
                  showSaveFailed(await viewModel.setSubscriptionReminders(on: on)),
            ),
            ListTile(
              leading: const _Badge(Icons.public),
              title: Text(l10n.settingsHomeCountry),
              subtitle: Text(l10n.settingsHomeCountryHint),
              trailing: Text(state.homeCountry.label(l10n)),
              onTap: () => unawaited(pickHomeCountry()),
            ),
            if (state.family != null)
              SwitchListTile(
                secondary: const _Badge(Icons.family_restroom),
                title: Text(l10n.settingsSharedReminders),
                subtitle: Text(l10n.settingsSharedRemindersHint),
                value: state.sharedReminders,
                onChanged: (on) => viewModel.setSharedReminders(on: on),
              ),
          ],
        ),
        _Section(l10n.settingsSectionSubscriptions),
        _Group(
          children: [
            ListTile(
              leading: const _Badge(Icons.payments_outlined),
              title: Text(l10n.settingsCurrency),
              subtitle: Text(
                state.currency == null
                    ? l10n.settingsCurrencyDevice(state.deviceCurrency)
                    : l10n.settingsCurrencyHint,
              ),
              trailing: Text(currencyLabel(state.effectiveCurrency)),
              onTap: () => unawaited(pickCurrency()),
            ),
          ],
        ),
        _Section(l10n.settingsSectionBackup),
        _Group(children: [..._BackupRows.build(context, state, viewModel), const _ExportRow()]),
        _Section(l10n.settingsSectionPrivacyPlan),
        _Group(
          children: [
            SwitchListTile(
              secondary: const _Badge(Icons.lock_outline),
              title: Text(l10n.settingsAppLock),
              subtitle: Text(l10n.settingsAppLockHint),
              value: state.appLock,
              onChanged: (on) async {
                final messenger = ScaffoldMessenger.of(context);
                final change = await viewModel.setAppLock(
                  on: on,
                  reason: on ? l10n.appLockTurnOnReason : l10n.appLockTurnOffReason,
                );
                if (change == AppLockChange.unavailable) {
                  messenger.showSnackBar(SnackBar(content: Text(l10n.settingsAppLockUnavailable)));
                }
              },
            ),
            ListTile(
              leading: const _Badge(Icons.family_restroom),
              title: Text(l10n.settingsFamily),
              subtitle: Text(switch (state) {
                SettingsState(account: null) => l10n.settingsFamilySignedOut,
                SettingsState(:final family?) => l10n.settingsFamilySummary(
                  family.name,
                  family.members.length,
                ),
                _ => l10n.settingsFamilyHint,
              }),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.family),
            ),
            ListTile(
              leading: const _Badge(Icons.workspace_premium_outlined, enabled: false),
              title: Text(l10n.settingsPlan),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
            ),
          ],
        ),
        if (state.account != null) ...[
          _Section(l10n.settingsSectionAccount),
          _Group(
            children: [
              ListTile(
                leading: const _Badge.danger(Icons.person_remove_outlined),
                title: Text(
                  l10n.settingsDeleteAccount,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                subtitle: Text(l10n.settingsDeleteAccountHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => unawaited(openDeleteAccount()),
              ),
            ],
          ),
        ],
        _Section(l10n.settingsSectionAbout),
        _Group(
          children: [
            ListTile(
              leading: const _Badge(Icons.info_outline),
              title: Text(l10n.settingsVersion),
              trailing: Text(state.appVersion ?? '…'),
            ),
            ListTile(
              leading: const _Badge(Icons.shield_outlined),
              title: Text(l10n.settingsPrivacy),
              subtitle: Text(l10n.settingsPrivacyBody),
            ),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const new(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => SectionHeader(
    title,
    padding: const EdgeInsets.fromLTRB(AppSpace.xs, AppSpace.xl, AppSpace.xs, AppSpace.sm),
  );
}

/// Rows of one section on a white rounded card, with thin lines between them.
class _Group extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: 68),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A row's icon on a tinted square: teal when the row works, grey while it's coming soon.
class _Badge extends StatelessWidget {
  const new(this.icon, {this.enabled = true}) : danger = false;

  /// Red, for a row that deletes something.
  const new danger(this.icon) : enabled = true, danger = true;

  final IconData icon;
  final bool enabled;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconBadge(
      icon: icon,
      size: 36,
      foreground: danger ? colors.error : (enabled ? colors.primary : colors.outline),
      background: danger
          ? colors.errorContainer
          : (enabled ? colors.primaryContainer : colors.surfaceContainer),
    );
  }
}

/// Bottom sheet for Where you live (ADR 0005).
class _HomeCountrySheet extends StatelessWidget {
  const new({required this.selected});

  final HomeCountry selected;

  static Future<HomeCountry?> show(BuildContext context, HomeCountry selected) =>
      showModalBottomSheet<HomeCountry>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        builder: (_) => _HomeCountrySheet(selected: selected),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(l10n.settingsHomeCountry, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final country in HomeCountry.values)
            ListTile(
              title: Text(country.label(l10n)),
              trailing: country == selected ? const Icon(Icons.check) : null,
              onTap: () => Navigator.of(context).pop(country),
            ),
        ],
      ),
    );
  }
}

/// The user's pick in [_CurrencySheet]: a currency, or null to follow the device.
typedef _CurrencyChoice = ({String? currency});

/// Bottom sheet listing the device's currency first, then the common ones.
class _CurrencySheet extends StatelessWidget {
  const new({required this.state});

  final SettingsState state;

  static Future<_CurrencyChoice?> show(BuildContext context, SettingsState state) =>
      showModalBottomSheet<_CurrencyChoice>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => _CurrencySheet(state: state),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final codes = {?state.currency, ...commonCurrencies}.toList();
    Widget? check(bool selected) => selected ? const Icon(Icons.check) : null;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l10n.settingsCurrency, style: Theme.of(context).textTheme.titleMedium),
            ),
            ListTile(
              title: Text(l10n.settingsCurrencyFollowDevice),
              subtitle: Text(currencyLabel(state.deviceCurrency)),
              trailing: check(state.currency == null),
              onTap: () => Navigator.of(context).pop<_CurrencyChoice>((currency: null)),
            ),
            for (final code in codes)
              ListTile(
                title: Text(currencyLabel(code)),
                trailing: check(state.currency == code),
                onTap: () => Navigator.of(context).pop<_CurrencyChoice>((currency: code)),
              ),
          ],
        ),
      ),
    );
  }
}

/// The profile card at the top (#90), on the app's teal gradient like the Home summary.
/// Signed in: an avatar with the email's first letter, the email, the sync status with Sync now,
/// and Log out. Signed out: what an account adds, and Sign up.
class _AccountCard extends StatelessWidget {
  const new({
    required this.state,
    required this.onSyncNow,
    required this.onLogOut,
    required this.onSignUp,
  });

  final SettingsState state;
  final VoidCallback onSyncNow;
  final VoidCallback onLogOut;
  final VoidCallback onSignUp;

  static const Color _onHero = Colors.white;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final account = state.account;
    final muted = _onHero.withValues(alpha: 0.85);

    final Widget content;
    if (account == null) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _Avatar(),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  l10n.settingsAccount,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: _onHero,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(l10n.settingsAccountHint, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
          const SizedBox(height: AppSpace.md),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _onHero,
              foregroundColor: AppColors.tealDeep,
              minimumSize: const Size(0, 48),
            ),
            onPressed: onSignUp,
            child: Text(l10n.settingsSignUp),
          ),
        ],
      );
    } else {
      final email = account.email;
      final syncing = state.sync.phase == SyncPhase.syncing;
      final problem = switch (state.sync.phase) {
        SyncPhase.offline || SyncPhase.failed => true,
        _ => false,
      };
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(letter: email == null || email.isEmpty ? null : email[0].toUpperCase()),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.settingsAccountSignedIn,
                      style: theme.textTheme.labelMedium?.copyWith(color: muted),
                    ),
                    Text(
                      email ?? l10n.settingsAccountNoEmail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: _onHero,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (syncing)
                const SizedBox.square(
                  dimension: 48,
                  child: Center(
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: _onHero),
                    ),
                  ),
                )
              else
                IconButton(
                  icon: const Icon(Icons.sync, color: _onHero),
                  tooltip: l10n.settingsSyncNow,
                  onPressed: onSyncNow,
                ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _onHero.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        problem ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
                        size: 18,
                        color: _onHero,
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Flexible(
                        child: Text(
                          _syncText(context, state.sync),
                          style: theme.textTheme.bodyMedium?.copyWith(color: _onHero),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: _onHero,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: onLogOut,
                icon: const Icon(DirectionalIcons.logout, size: 18),
                label: Text(l10n.settingsLogOut),
              ),
            ],
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        gradient: AppTones.of(context).heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: content,
    );
  }
}

/// A round avatar: the email's first letter, or a person icon.
class _Avatar extends StatelessWidget {
  const new({this.letter});

  final String? letter;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.2),
          border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
        ),
        child: letter == null
            ? const Icon(Icons.person_outline, color: Colors.white, size: 26)
            : Text(
                letter!,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}

/// The account row's subtitle: when sync last finished, or why it is waiting.
/// "at 08:12" today, "on 9 Dec" before.
String _when(BuildContext context, DateTime utc) {
  final l10n = AppLocalizations.of(context);
  final material = MaterialLocalizations.of(context);
  final local = utc.toLocal();
  final now = DateTime.now();
  final today = local.year == now.year && local.month == now.month && local.day == now.day;
  return today
      ? l10n.settingsSyncedTimeToday(material.formatTimeOfDay(TimeOfDay.fromDateTime(local)))
      : l10n.settingsSyncedDate(material.formatShortMonthDay(local));
}

String _syncText(BuildContext context, SyncStatus sync) {
  final l10n = AppLocalizations.of(context);
  switch (sync.phase) {
    case SyncPhase.syncing:
      return l10n.settingsSyncing;
    case SyncPhase.offline:
      return l10n.settingsSyncOffline;
    case SyncPhase.failed:
      return l10n.settingsSyncFailed;
    case SyncPhase.signedOut || SyncPhase.upToDate:
      final last = sync.lastSyncedAt;
      if (last == null) return l10n.settingsSyncNever;
      return l10n.settingsSyncedAt(_when(context, last));
  }
}

/// The Backup section's rows (#65): the daily backup switch, Back up now and Restore.
abstract final class _BackupRows {
  static List<Widget> build(
    BuildContext context,
    SettingsState state,
    SettingsViewModel viewModel,
  ) {
    final l10n = AppLocalizations.of(context);
    final backup = state.backup;
    final iOS = Theme.of(context).platform == TargetPlatform.iOS;
    final usable = backup.available && !backup.busy;
    final last = backup.lastBackupAt;
    final subtitle = switch (backup) {
      BackupStatus(phase: BackupPhase.backingUp) => l10n.settingsBackingUp,
      BackupStatus(phase: BackupPhase.restoring) => l10n.settingsRestoring,
      _ when state.account == null => l10n.settingsBackupSignIn,
      BackupStatus(available: false) => l10n.settingsBackupUnsupported,
      _ when last != null => l10n.settingsBackupLast(_when(context, last)),
      _ => l10n.settingsBackupNever,
    };

    void tell(String message) {
      if (!context.mounted) return;
      // The newest result replaces the last one instead of queueing behind it.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    Future<void> backUpNow() async {
      final outcome = await viewModel.backUpNow();
      final manifest = outcome.manifest;
      tell(
        manifest != null
            ? l10n.settingsBackupDone('${manifest.items}', '${manifest.subscriptions}')
            : _problemText(l10n, outcome.problem, iOS: iOS),
      );
    }

    Future<void> restore() async {
      final found = await viewModel.findBackup();
      final remote = found.backup;
      if (remote == null) {
        tell(
          found.problem == null ? l10n.backupNoBackup : _problemText(l10n, found.problem, iOS: iOS),
        );
        return;
      }
      if (!context.mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.settingsRestoreTitle),
          content: Text(
            l10n.settingsRestoreBody(
              MaterialLocalizations.of(context).formatMediumDate(remote.modifiedAt.toLocal()),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.settingsRestoreAction),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      final outcome = await viewModel.restore();
      final manifest = outcome.manifest;
      tell(
        manifest != null
            ? l10n.settingsRestoreDone('${manifest.items}', '${manifest.subscriptions}')
            : _problemText(l10n, outcome.problem, iOS: iOS),
      );
    }

    Widget? progress() => backup.busy
        ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
        : null;

    return [
      SwitchListTile(
        secondary: _Badge(Icons.cloud_upload_outlined, enabled: backup.available),
        title: Text(iOS ? l10n.settingsBackupICloud : l10n.settingsBackupGoogleDrive),
        subtitle: Text(subtitle),
        value: backup.autoBackup && backup.available,
        onChanged: usable ? (on) => unawaited(viewModel.setAutoBackup(on: on)) : null,
      ),
      ListTile(
        leading: _Badge(Icons.backup_outlined, enabled: backup.available),
        title: Text(l10n.settingsBackupNow),
        trailing: backup.phase == BackupPhase.backingUp ? progress() : null,
        enabled: usable,
        onTap: () => unawaited(backUpNow()),
      ),
      ListTile(
        leading: _Badge(Icons.settings_backup_restore, enabled: backup.available),
        title: Text(l10n.settingsRestore),
        trailing: backup.phase == BackupPhase.restoring ? progress() : null,
        enabled: usable,
        onTap: () => unawaited(restore()),
      ),
    ];
  }

  static String _problemText(AppLocalizations l10n, BackupProblem? problem, {required bool iOS}) =>
      switch (problem) {
        BackupProblem.notSignedIn => l10n.backupNotSignedIn,
        BackupProblem.cloudUnavailable =>
          iOS ? l10n.backupICloudUnavailable : l10n.backupDriveUnavailable,
        BackupProblem.notAuthorized => l10n.backupNotAuthorized,
        BackupProblem.offline => l10n.backupOffline,
        BackupProblem.noBackup => l10n.backupNoBackup,
        BackupProblem.unreadable => l10n.backupUnreadable,
        BackupProblem.tooNew => l10n.backupTooNew,
        BackupProblem.failed || null => l10n.backupFailed,
      };
}

/// Export (issue #74): a zip of CSV files through the share sheet.
class _ExportRow extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_ExportRow> createState() => _ExportRowState();
}

class _ExportRowState extends ConsumerState<_ExportRow> {
  bool _working = false;

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _working = true);
    final ok = await ref.read(settingsViewModelProvider.notifier).exportData(origin: origin);
    if (!mounted) return;
    setState(() => _working = false);
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(l10n.settingsExportFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: const _Badge(Icons.file_download_outlined),
      title: Text(l10n.settingsExport),
      subtitle: Text(l10n.settingsExportHint),
      trailing: _working
          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.ios_share),
      onTap: _working ? null : () => unawaited(_export()),
    );
  }
}
