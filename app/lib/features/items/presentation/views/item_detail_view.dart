import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/features/items/presentation/view_models/item_detail_view_model.dart';
import 'package:renewly/features/items/presentation/widgets/item_category_ui.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// One document (`s-doc-detail`): when it expires, where the original is kept and its
/// reminders.
class ItemDetailView extends ConsumerWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(itemDetailViewModelProvider(id));

    return Scaffold(
      appBar: AppBar(
        title: Text(state.value?.item.title ?? ''),
        actions: [
          if (state.value != null)
            TextButton(
              onPressed: () => unawaited(context.push(AppRoutes.editDocument(id))),
              child: Text(l10n.docDetailEdit),
            ),
        ],
      ),
      body: switch (state) {
        AsyncData(value: final detail?) => _Details(detail: detail),
        AsyncData() => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.docDetailNotFound, textAlign: TextAlign.center),
          ),
        ),
        AsyncError() => Center(child: Text(l10n.docDetailError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
      bottomNavigationBar: switch (state) {
        AsyncData(value: final detail?) => _Actions(id: id, detail: detail),
        _ => null,
      },
    );
  }
}

class _Details extends StatelessWidget {
  const new({required this.detail});

  final ItemDetailState detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final item = detail.item;
    final expires = item.expiresOn;
    final days = detail.daysLeft;
    final expired = days != null && days < 0;
    final offsets = [...item.reminderOffsetsDays]..sort((a, b) => b - a);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: theme.colorScheme.secondaryContainer,
            child: Icon(
              item.category.icon,
              size: 40,
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          expires == null
              ? l10n.docDetailNoExpiry
              : expired
              ? l10n.docDetailExpired(date.format(expires))
              : l10n.docDetailExpires(date.format(expires)),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        if (days != null) ...[
          const SizedBox(height: 8),
          Center(
            child: Chip(
              label: Text(expired ? l10n.overdueByDays(-days) : l10n.dueInDays(days)),
              labelStyle: TextStyle(color: expired ? theme.colorScheme.onErrorContainer : null),
              backgroundColor: expired ? theme.colorScheme.errorContainer : null,
            ),
          ),
        ],
        const SizedBox(height: 16),
        _Row(label: l10n.docDetailCategory, value: item.category.label(l10n)),
        _Row(
          label: l10n.docFormIssued,
          value: item.issuedOn == null ? l10n.docFormNoDate : date.format(item.issuedOn!),
        ),
        _Row(label: l10n.docFormOriginal, value: item.originalLocation ?? l10n.docFormNoDate),
        _Row(
          label: l10n.docDetailReminders,
          value: expires == null || offsets.isEmpty
              ? l10n.docDetailNone
              : l10n.docDetailRemindersValue(offsets.join(', ')),
        ),
        if (item.notes case final notes?) ...[
          const SizedBox(height: 8),
          Text(l10n.docFormNotes, style: theme.textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(notes),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

class _Actions extends ConsumerWidget {
  const new({required this.id, required this.detail});

  final String id;
  final ItemDetailState detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final title = detail.item.title;
    final viewModel = ref.read(itemDetailViewModelProvider(id).notifier);

    Future<void> markRenewed() async {
      final now = ref.read(todayProvider);
      final current = detail.item.expiresOn;
      final suggested = current != null && current.isAfter(now)
          ? DateTime(current.year + 1, current.month, current.day)
          : DateTime(now.year + 1, now.month, now.day);
      final picked = await showDatePicker(
        context: context,
        helpText: l10n.docDetailNewExpiry,
        initialDate: suggested,
        firstDate: DateTime(now.year - 1),
        lastDate: DateTime(now.year + 50),
      );
      if (picked == null || !context.mounted) return;
      final saved = await viewModel.markRenewed(picked);
      if (!context.mounted) return;
      final when = DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(picked);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(saved ? l10n.docDetailRenewed(title, when) : l10n.docDetailRenewFailed),
        ),
      );
    }

    Future<void> delete() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.docDetailDeleteTitle(title)),
          content: Text(l10n.docDetailDeleteBody),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.docDetailDelete),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      final deleted = await viewModel.delete();
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      if (!deleted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.docDetailDeleteFailed)));
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.docDetailDeleted(title))));
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.vault);
      }
    }

    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: FilledButton(
              onPressed: () => unawaited(markRenewed()),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(l10n.docDetailMarkRenewed),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: () => unawaited(delete()),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.error,
              minimumSize: const Size(48, 48),
            ),
            child: Text(l10n.docDetailDelete),
          ),
        ],
      ),
    );
  }
}
