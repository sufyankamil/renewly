import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/features/settings/presentation/view_models/delete_account_view_model.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/icon_badge.dart';
import 'package:renewly/shared/widgets/section_header.dart';

/// What the user picked on the Delete account screen instead of deleting, for Settings to act on.
enum DeleteAccountChoice {
  /// Log out and keep the account. Settings runs its usual log out.
  logOut,
}

/// Delete account (`s-delete-account`, #105). Before anything is deleted it shows what the user
/// would lose and what they could do instead, with Keep my account as the main action. Deleting
/// stays one clear step away (Continue to delete, then the confirm dialog), as App Store
/// Guideline 5.1.1(v) expects: persuading is fine, getting in the way isn't.
class DeleteAccountView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final state = ref.watch(deleteAccountViewModelProvider).value ?? const DeleteAccountState();
    final family = state.family;

    final synced = state.documents == 0 && state.subscriptions == 0
        ? l10n.deleteAccountLoseSyncEmpty
        : l10n.deleteAccountLoseSync(
            l10n.deleteAccountDocuments(state.documents),
            l10n.deleteAccountSubscriptions(state.subscriptions),
          );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsDeleteAccount)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.page),
          children: [
            Center(
              child: IconBadge(
                icon: Icons.favorite_outline,
                size: 64,
                foreground: colors.primary,
                background: colors.primaryContainer,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Text(
              l10n.deleteAccountHeading,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              l10n.deleteAccountIntro,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpace.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                child: Column(
                  children: [
                    _Loss(icon: Icons.sync, text: synced),
                    _Loss(icon: Icons.cloud_upload_outlined, text: l10n.deleteAccountLoseBackup),
                    _Loss(
                      icon: Icons.family_restroom,
                      text: family == null
                          ? l10n.deleteAccountLoseFamilyNone
                          : l10n.deleteAccountLoseFamily(family.name),
                    ),
                    _Loss(icon: Icons.auto_awesome_outlined, text: l10n.deleteAccountLoseAi),
                  ],
                ),
              ),
            ),
            SectionHeader(
              l10n.deleteAccountInstead,
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xs,
                AppSpace.xl,
                AppSpace.xs,
                AppSpace.sm,
              ),
            ),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: Text(l10n.deleteAccountLogOut),
                    subtitle: Text(l10n.deleteAccountLogOutHint),
                    onTap: () => context.pop(DeleteAccountChoice.logOut),
                  ),
                  const Divider(indent: 56),
                  const _ExportRow(),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: () => context.pop(),
              child: Text(l10n.deleteAccountKeep),
            ),
            const SizedBox(height: AppSpace.sm),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: colors.error,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => unawaited(_delete(context, ref)),
              child: Text(l10n.deleteAccountContinue),
            ),
          ],
        ),
      ),
    );
  }

  /// The last step: confirm (with the choice to erase this phone), delete, and say how it went.
  static Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final erase = await _DeleteAccountDialog.show(context);
    if (erase == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    final router = GoRouter.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: AppSpace.lg),
              Expanded(child: Text(l10n.settingsDeletingAccount)),
            ],
          ),
        ),
      ),
    );
    final result = await ref
        .read(deleteAccountViewModelProvider.notifier)
        .deleteAccount(eraseThisPhone: erase);
    navigator.pop();
    if (result == AccountDeletion.deleted) router.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          AccountDeletion.deleted => l10n.settingsAccountDeleted,
          AccountDeletion.offline => l10n.settingsDeleteAccountOffline,
          AccountDeletion.failed => l10n.settingsDeleteAccountFailed,
        }),
      ),
    );
  }
}

/// One thing the user would lose.
class _Loss extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: colors.primary),
      title: Text(text),
    );
  }
}

/// Export your data first: the share sheet with the CSV zip, as in Settings (#74).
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
    final ok = await ref.read(deleteAccountViewModelProvider.notifier).exportData(origin: origin);
    if (!mounted) return;
    setState(() => _working = false);
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(l10n.settingsExportFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: const Icon(Icons.file_download_outlined),
      title: Text(l10n.deleteAccountExport),
      subtitle: Text(l10n.deleteAccountExportHint),
      trailing: _working
          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : null,
      onTap: _working ? null : () => unawaited(_export()),
    );
  }
}

/// Asks before deleting the account (#105), with a choice to erase this phone too. Returns
/// that choice, or null when cancelled.
class _DeleteAccountDialog extends StatefulWidget {
  const new();

  static Future<bool?> show(BuildContext context) =>
      showDialog<bool>(context: context, builder: (_) => const _DeleteAccountDialog());

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  bool _erase = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l10n.settingsDeleteAccountTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.settingsDeleteAccountBody),
            const SizedBox(height: AppSpace.md),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _erase,
              onChanged: (value) => setState(() => _erase = value ?? false),
              title: Text(l10n.settingsDeleteAccountErase),
              subtitle: Text(
                _erase ? l10n.settingsDeleteAccountEraseOn : l10n.settingsDeleteAccountKeep,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () => Navigator.pop(context, _erase),
          child: Text(l10n.settingsDeleteAccountConfirm),
        ),
      ],
    );
  }
}
