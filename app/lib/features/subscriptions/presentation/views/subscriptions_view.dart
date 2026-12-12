import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/family/presentation/widgets/family_widgets.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/domain/subscription_overview.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscriptions_view_model.dart';
import 'package:renewly/features/subscriptions/presentation/widgets/service_avatar.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/countdown_pill.dart';
import 'package:renewly/shared/widgets/empty_state.dart';
import 'package:renewly/shared/widgets/section_header.dart';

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
      padding: const EdgeInsets.fromLTRB(AppSpace.page, AppSpace.sm, AppSpace.page, AppSpace.xl),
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
          const SizedBox(height: AppSpace.md),
          for (final item in state.active) _Row(item: item),
        ],
        if (state.archived.isNotEmpty) ...[
          SectionHeader(l10n.subsArchived),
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

  /// Other currencies shown as chips before "+N more".
  static const _chips = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final main = totals.firstOrNull ?? (currency: '', monthlyMinor: 0, yearlyMinor: 0);
    final others = totals.skip(1).toList();

    const onHero = Colors.white;
    final card = Container(
      decoration: BoxDecoration(
        gradient: AppTones.of(context).heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpace.xl - 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined, color: onHero, size: 20),
              const SizedBox(width: AppSpace.sm),
              Text(
                l10n.subsYouSpend,
                style: textTheme.labelLarge?.copyWith(color: onHero.withValues(alpha: 0.9)),
              ),
            ],
          ),
          if (totals.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            Text(
              l10n.subDetailPerMonth(formatMoney(main.monthlyMinor, main.currency)),
              style: textTheme.headlineSmall?.copyWith(color: onHero, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              l10n.subDetailPerYear(formatMoney(main.yearlyMinor, main.currency)),
              style: textTheme.bodyMedium?.copyWith(color: onHero.withValues(alpha: 0.85)),
            ),
          ],
          if (others.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            // One row however many currencies there are: what doesn't fit is in the sheet.
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final total in others.take(_chips))
                  _SpendChip(
                    l10n.subsPerMonthShort(formatMoney(total.monthlyMinor, total.currency)),
                  ),
                if (others.length > _chips)
                  _SpendChip(l10n.subsMoreCurrencies(others.length - _chips)),
              ],
            ),
          ],
          if (hasTrials)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.md),
              child: Text(
                l10n.subsTrialsNotCounted,
                style: textTheme.bodySmall?.copyWith(color: onHero.withValues(alpha: 0.85)),
              ),
            ),
        ],
      ),
    );
    if (others.isEmpty) return card;
    return Semantics(
      button: true,
      hint: l10n.subsSpendShowAll,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _SpendSheet.show(context, totals),
        child: card,
      ),
    );
  }
}

/// A compact total on the You spend card, for currencies after the main one.
class _SpendChip extends StatelessWidget {
  const new(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.xs + 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white),
      ),
    );
  }
}

/// Every currency's monthly and yearly total, opened from the You spend card.
class _SpendSheet extends StatelessWidget {
  const new(this.totals);

  final List<CurrencyTotal> totals;

  static Future<void> show(BuildContext context, List<CurrencyTotal> totals) =>
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) => _SpendSheet(totals),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(AppSpace.page, 0, AppSpace.page, AppSpace.xl),
          children: [
            Text(l10n.subsSpendByCurrency, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpace.md),
            for (final total in totals)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.subDetailPerMonth(formatMoney(total.monthlyMinor, total.currency)),
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  l10n.subDetailPerYear(formatMoney(total.yearlyMinor, total.currency)),
                ),
                trailing: Text(
                  total.currency,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: AppSpace.sm),
            Text(
              l10n.subsNotConverted,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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
    final Widget when;
    if (cancelled) {
      when = Text(
        l10n.subsCancelled,
        style: textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
      );
    } else if (sub.isTrial && sub.trialEndsOn != null) {
      when = Text(
        l10n.subsTrialEnds(DateFormat.MMMd(locale).format(item.dueOn)),
        style: textTheme.labelMedium?.copyWith(
          color: AppTones.of(context).soon,
          fontWeight: FontWeight.w700,
        ),
      );
    } else {
      when = CountdownPill(days: days);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: () => unawaited(context.push(AppRoutes.subscriptionDetail(sub.id))),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: 6),
          leading: ServiceAvatar(name: sub.name, radius: 22),
          title: SharedTitle(sub.name, shared: sub.ownerId != null),
          subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMoney(sub.amountMinor, sub.currency),
                style: textTheme.titleMedium?.copyWith(
                  color: cancelled ? colors.outline : null,
                  decoration: cancelled ? TextDecoration.lineThrough : null,
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              when,
            ],
          ),
        ),
      ),
    );
  }
}
