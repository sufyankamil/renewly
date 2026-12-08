import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/domain/subscription_overview.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscriptions_view_model.dart';
import 'package:renewly/features/subscriptions/presentation/widgets/service_avatar.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/empty_state.dart';

/// Subscriptions tab (`s-subs`): what every subscription costs and when it renews.
class SubscriptionsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(subscriptionsViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.subsTitle),
        actions: [
          IconButton(
            tooltip: l10n.subsAdd,
            icon: const Icon(Icons.add),
            onPressed: () => unawaited(context.push(AppRoutes.newSubscription)),
          ),
        ],
      ),
      body: switch (state) {
        AsyncData(:final value) when value.isEmpty => EmptyState(
          icon: Icons.autorenew,
          title: l10n.subsEmptyTitle,
          message: l10n.subsEmptyMessage,
        ),
        AsyncData(:final value) => _List(state: value),
        AsyncError() => Center(child: Text(l10n.subsError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _List extends ConsumerWidget {
  const new({required this.state});

  final SubscriptionsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (state.totals.isNotEmpty || state.hasTrials)
          _SpendCard(totals: state.totals, hasTrials: state.hasTrials),
        if (state.active.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.subsNoActive, style: textTheme.bodyMedium),
          )
        else ...[
          const SizedBox(height: 16),
          SegmentedButton<SubscriptionSort>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: SubscriptionSort.nextRenewal,
                label: Text(l10n.subsSortNextRenewal),
              ),
              ButtonSegment(value: SubscriptionSort.cost, label: Text(l10n.subsSortCost)),
              ButtonSegment(value: SubscriptionSort.name, label: Text(l10n.subsSortName)),
            ],
            selected: {state.sort},
            onSelectionChanged: (selection) =>
                ref.read(subscriptionsViewModelProvider.notifier).setSort(selection.single),
          ),
          const SizedBox(height: 12),
          for (final item in state.active) _Row(item: item),
        ],
        if (state.archived.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(l10n.subsArchived, style: textTheme.labelLarge),
          ),
          for (final item in state.archived) _Row(item: item),
        ],
      ],
    );
  }
}

/// "You spend": monthly and yearly totals, one line per currency.
class _SpendCard extends StatelessWidget {
  const new({required this.totals, required this.hasTrials});

  final List<CurrencyTotal> totals;
  final bool hasTrials;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.subsYouSpend, style: textTheme.labelLarge?.copyWith(color: muted)),
            for (final total in totals)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 12,
                  children: [
                    Text(
                      l10n.subDetailPerMonth(formatMoney(total.monthlyMinor, total.currency)),
                      style: textTheme.titleLarge,
                    ),
                    Text(
                      l10n.subDetailPerYear(formatMoney(total.yearlyMinor, total.currency)),
                      style: textTheme.bodyMedium?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            if (hasTrials)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.subsTrialsNotCounted,
                  style: textTheme.bodySmall?.copyWith(color: muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const new({required this.item});

  final SubscriptionListItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final sub = item.subscription;
    final cancelled = sub.status == SubscriptionStatus.cancelled;
    final locale = Localizations.localeOf(context).toString();

    final via = switch (sub.subscribedVia) {
      SubscribedVia.appStore => l10n.viaAppStore,
      SubscribedVia.playStore => l10n.viaPlayStore,
      SubscribedVia.website => l10n.viaWebsite,
      SubscribedVia.other => l10n.viaOther,
    };
    final subtitle = [
      via,
      ?sub.paymentLabel,
      if (sub.isTrial && !cancelled) l10n.subsTrial,
    ].join(' · ');

    final days = item.daysLeft;
    final String when;
    if (cancelled) {
      when = l10n.subsCancelled;
    } else if (sub.isTrial && sub.trialEndsOn != null) {
      when = l10n.subsTrialEnds(DateFormat.MMMd(locale).format(item.dueOn));
    } else {
      when = days < 0 ? l10n.overdueByDays(-days) : l10n.dueInDays(days);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => unawaited(context.push(AppRoutes.subscriptionDetail(sub.id))),
        leading: ServiceAvatar(name: sub.name, radius: 20),
        title: Text(sub.name),
        subtitle: Text(subtitle),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatMoney(sub.amountMinor, sub.currency),
              style: textTheme.bodyLarge?.copyWith(color: cancelled ? colors.outline : null),
            ),
            Text(
              when,
              style: textTheme.bodySmall?.copyWith(
                color: !cancelled && days < 0 ? colors.error : colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
