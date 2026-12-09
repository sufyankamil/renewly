import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/presentation/view_models/home_state.dart';
import 'package:renewly/features/home/presentation/view_models/home_view_model.dart';
import 'package:renewly/features/home/presentation/widgets/add_sheet.dart';
import 'package:renewly/features/home/presentation/widgets/due_item_tile.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/empty_state.dart';

/// Home timeline (`s-home`). Renders [HomeState]; holds no logic of its own.
class HomeView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(homeViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: switch (state) {
        AsyncData(:final value) when value.isEmpty => EmptyState(
          icon: Icons.event_available_outlined,
          title: l10n.homeEmptyTitle,
          message: l10n.homeEmptyMessage,
        ),
        AsyncData(:final value) => _Timeline(state: value),
        AsyncError() => Center(child: Text(l10n.homeErrorMessage)),
        _ => const Center(child: CircularProgressIndicator()),
      },
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.homeAddItem,
        onPressed: () => AddSheet.show(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _Timeline extends ConsumerWidget {
  const new({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sections = [
      (l10n.homeSectionOverdue, state.overdue),
      (l10n.homeSectionThisWeek, state.thisWeek),
      (l10n.homeSectionThisMonth, state.thisMonth),
      (l10n.homeSectionLater, state.later),
    ].where((section) => section.$2.isNotEmpty);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        if (state.notificationsOff)
          _NotificationsOffCard(
            onTurnOn: () =>
                unawaited(ref.read(homeViewModelProvider.notifier).turnOnNotifications()),
          ),
        for (final (title, items) in sections) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(title, style: Theme.of(context).textTheme.labelLarge),
          ),
          for (final item in items)
            DueItemTile(
              item: item,
              onTap: () => unawaited(
                context.push(
                  item.kind == DueItemKind.subscription
                      ? AppRoutes.subscriptionDetail(item.id)
                      : AppRoutes.documentDetail(item.id),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// Shown when the user said no to notifications, so reminders can't reach them.
class _NotificationsOffCard extends StatelessWidget {
  const new({required this.onTurnOn});

  final VoidCallback onTurnOn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(top: 8),
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.notifications_off_outlined, color: theme.colorScheme.onErrorContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.notificationsOffTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 8),
              child: Text(
                l10n.notificationsOffMessage,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(onPressed: onTurnOn, child: Text(l10n.notificationsTurnOn)),
            ),
          ],
        ),
      ),
    );
  }
}
