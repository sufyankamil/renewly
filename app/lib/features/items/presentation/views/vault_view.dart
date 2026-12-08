import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/presentation/view_models/vault_view_model.dart';
import 'package:renewly/features/items/presentation/widgets/item_category_ui.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/empty_state.dart';

/// Vault tab (`s-vault`): every document, grouped by category.
class VaultView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(vaultViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.vaultTitle),
        actions: [
          IconButton(
            tooltip: l10n.vaultSearch,
            icon: const Icon(Icons.search),
            onPressed: () => unawaited(context.push(AppRoutes.search)),
          ),
        ],
      ),
      body: switch (state) {
        AsyncData(:final value) when value.isEmpty => EmptyState(
          icon: Icons.folder_open_outlined,
          title: l10n.vaultEmptyTitle,
          message: l10n.vaultEmptyMessage,
        ),
        AsyncData(:final value) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            for (final group in value.groups) ...[
              _GroupHeader(group: group),
              for (final item in group.items) _ItemRow(item: item),
            ],
          ],
        ),
        AsyncError() => Center(child: Text(l10n.vaultError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
      floatingActionButton: FloatingActionButton(
        // Home has a + too, and both tabs stay alive: no hero, so their animations don't clash.
        heroTag: null,
        tooltip: l10n.vaultAdd,
        onPressed: () => unawaited(context.push(AppRoutes.newDocument)),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const new({required this.group});

  final VaultGroup group;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        children: [
          Icon(group.category.icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(group.category.label(l10n), style: theme.textTheme.titleSmall)),
          Text(
            l10n.vaultCount(group.items.length),
            style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends ConsumerWidget {
  const new({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final expires = item.expiresOn;
    final days = expires == null ? null : daysBetween(ref.watch(todayProvider), expires);
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toString());

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => unawaited(context.push(AppRoutes.documentDetail(item.id))),
        title: Text(item.title),
        subtitle: Text(
          [
            if (expires == null)
              l10n.vaultNoExpiry
            else
              l10n.docDetailExpires(date.format(expires)),
            ?item.originalLocation,
          ].join(' · '),
        ),
        trailing: days == null
            ? null
            : Text(
                days < 0 ? l10n.searchExpired : l10n.dueInDays(days),
                style: TextStyle(color: days < 0 ? colors.error : null),
              ),
      ),
    );
  }
}
