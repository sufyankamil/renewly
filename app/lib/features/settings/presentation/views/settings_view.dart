import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/settings/presentation/view_models/settings_view_model.dart';
import 'package:renewly/features/sync/domain/sync_status.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/icon_badge.dart';
import 'package:renewly/shared/widgets/section_header.dart';

/// Settings tab (`s-settings`).
///
/// Only what works offline is built: reminder time, notifications, default currency and
/// About. The other rows of the wireframe are shown disabled until their issues land.
class SettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(settingsViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: switch (state) {
        AsyncData(:final value) => _Settings(state: value),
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

    Future<void> pickCurrency() async {
      final picked = await _CurrencySheet.show(context, state);
      if (picked == null) return;
      showSaveFailed(await viewModel.setCurrency(picked.currency));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.page, 0, AppSpace.page, AppSpace.xxl),
      children: [
        const SizedBox(height: AppSpace.sm),
        _Group(
          children: [
            if (state.account case final account?) ...[
              ListTile(
                leading: const _Badge(Icons.verified_user_outlined),
                title: Text(account.email ?? l10n.settingsAccountNoEmail),
                subtitle: Text(_syncText(context, state.sync)),
                trailing: state.sync.phase == SyncPhase.syncing
                    ? const SizedBox.square(
                        dimension: 48,
                        child: Center(
                          child: SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.sync),
                        tooltip: l10n.settingsSyncNow,
                        onPressed: () => unawaited(viewModel.syncNow()),
                      ),
              ),
              ListTile(
                leading: const _Badge(Icons.logout),
                title: Text(l10n.settingsLogOut),
                onTap: () => unawaited(logOut()),
              ),
            ] else
              ListTile(
                leading: const _Badge(Icons.person_outline),
                title: Text(l10n.settingsAccount),
                subtitle: Text(l10n.settingsAccountHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => unawaited(context.push(AppRoutes.signUp)),
              ),
          ],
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
            ListTile(
              leading: const _Badge(Icons.description_outlined, enabled: false),
              title: Text(l10n.settingsDocumentReminders),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
            ),
            ListTile(
              leading: const _Badge(Icons.autorenew, enabled: false),
              title: Text(l10n.settingsSubscriptionReminders),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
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
              trailing: Text(state.effectiveCurrency),
              onTap: () => unawaited(pickCurrency()),
            ),
          ],
        ),
        _Section(l10n.settingsSectionBackup),
        _Group(
          children: [
            ListTile(
              leading: const _Badge(Icons.cloud_upload_outlined, enabled: false),
              title: Text(
                Theme.of(context).platform == TargetPlatform.iOS
                    ? l10n.settingsBackupICloud
                    : l10n.settingsBackupGoogleDrive,
              ),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
            ),
            ListTile(
              leading: const _Badge(Icons.file_download_outlined, enabled: false),
              title: Text(l10n.settingsExport),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
            ),
          ],
        ),
        _Section(l10n.settingsSectionPrivacyPlan),
        _Group(
          children: [
            ListTile(
              leading: const _Badge(Icons.lock_outline, enabled: false),
              title: Text(l10n.settingsAppLock),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
            ),
            ListTile(
              leading: const _Badge(Icons.family_restroom, enabled: false),
              title: Text(l10n.settingsFamily),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
            ),
            ListTile(
              leading: const _Badge(Icons.workspace_premium_outlined, enabled: false),
              title: Text(l10n.settingsPlan),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
            ),
          ],
        ),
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
  const new(this.icon, {this.enabled = true});

  final IconData icon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconBadge(
      icon: icon,
      size: 36,
      foreground: enabled ? colors.primary : colors.outline,
      background: enabled ? colors.primaryContainer : colors.surfaceContainer,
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
              subtitle: Text(state.deviceCurrency),
              trailing: check(state.currency == null),
              onTap: () => Navigator.of(context).pop<_CurrencyChoice>((currency: null)),
            ),
            for (final code in codes)
              ListTile(
                title: Text(code),
                trailing: check(state.currency == code),
                onTap: () => Navigator.of(context).pop<_CurrencyChoice>((currency: code)),
              ),
          ],
        ),
      ),
    );
  }
}

/// The account row's subtitle: when sync last finished, or why it is waiting.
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
      final last = sync.lastSyncedAt?.toLocal();
      if (last == null) return l10n.settingsSyncNever;
      final now = DateTime.now();
      final today = last.year == now.year && last.month == now.month && last.day == now.day;
      final material = MaterialLocalizations.of(context);
      return l10n.settingsSyncedAt(
        today
            ? l10n.settingsSyncedTimeToday(material.formatTimeOfDay(TimeOfDay.fromDateTime(last)))
            : l10n.settingsSyncedDate(material.formatShortMonthDay(last)),
      );
  }
}
