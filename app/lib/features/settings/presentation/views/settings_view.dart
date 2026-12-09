import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/settings/presentation/view_models/settings_view_model.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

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

    Future<void> pickCurrency() async {
      final picked = await _CurrencySheet.show(context, state);
      if (picked == null) return;
      showSaveFailed(await viewModel.setCurrency(picked.currency));
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(l10n.settingsAccount),
          subtitle: Text('${l10n.settingsAccountHint}\n${l10n.comingSoon}'),
          isThreeLine: true,
          enabled: false,
        ),
        _Section(l10n.settingsSectionReminders),
        ListTile(
          leading: const Icon(Icons.schedule),
          title: Text(l10n.settingsReminderTime),
          subtitle: Text(l10n.settingsReminderTimeHint),
          trailing: Text(MaterialLocalizations.of(context).formatTimeOfDay(time)),
          onTap: () => unawaited(pickTime()),
        ),
        if (state.notifications case final access?)
          ListTile(
            leading: Icon(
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
          leading: const Icon(Icons.description_outlined),
          title: Text(l10n.settingsDocumentReminders),
          subtitle: Text(l10n.comingSoon),
          enabled: false,
        ),
        ListTile(
          leading: const Icon(Icons.autorenew),
          title: Text(l10n.settingsSubscriptionReminders),
          subtitle: Text(l10n.comingSoon),
          enabled: false,
        ),
        _Section(l10n.settingsSectionSubscriptions),
        ListTile(
          leading: const Icon(Icons.payments_outlined),
          title: Text(l10n.settingsCurrency),
          subtitle: Text(
            state.currency == null
                ? l10n.settingsCurrencyDevice(state.deviceCurrency)
                : l10n.settingsCurrencyHint,
          ),
          trailing: Text(state.effectiveCurrency),
          onTap: () => unawaited(pickCurrency()),
        ),
        _Section(l10n.settingsSectionBackup),
        ListTile(
          leading: const Icon(Icons.cloud_upload_outlined),
          title: Text(
            Theme.of(context).platform == TargetPlatform.iOS
                ? l10n.settingsBackupICloud
                : l10n.settingsBackupGoogleDrive,
          ),
          subtitle: Text(l10n.comingSoon),
          enabled: false,
        ),
        ListTile(
          leading: const Icon(Icons.file_download_outlined),
          title: Text(l10n.settingsExport),
          subtitle: Text(l10n.comingSoon),
          enabled: false,
        ),
        _Section(l10n.settingsSectionPrivacyPlan),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: Text(l10n.settingsAppLock),
          subtitle: Text(l10n.comingSoon),
          enabled: false,
        ),
        ListTile(
          leading: const Icon(Icons.family_restroom),
          title: Text(l10n.settingsFamily),
          subtitle: Text(l10n.comingSoon),
          enabled: false,
        ),
        ListTile(
          leading: const Icon(Icons.workspace_premium_outlined),
          title: Text(l10n.settingsPlan),
          subtitle: Text(l10n.comingSoon),
          enabled: false,
        ),
        _Section(l10n.settingsSectionAbout),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(l10n.settingsVersion),
          trailing: Text(state.appVersion ?? '…'),
        ),
        ListTile(
          leading: const Icon(Icons.shield_outlined),
          title: Text(l10n.settingsPrivacy),
          subtitle: Text(l10n.settingsPrivacyBody),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const new(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
        ),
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
