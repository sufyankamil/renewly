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
import 'package:renewly/features/subscriptions/domain/cancel_guide.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_detail_view_model.dart';
import 'package:renewly/features/subscriptions/presentation/widgets/service_avatar.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/directional_icons.dart';
import 'package:renewly/shared/widgets/isolated.dart';

/// One subscription (`s-sub-detail`): when it renews, what it costs, where it was bought and
/// how to cancel it.
class SubscriptionDetailView extends ConsumerWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(subscriptionDetailViewModelProvider(id));
    final title = state.value?.subscription.name ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(isolated(context, title)),
        actions: [
          if (state.value case final detail? when !detail.isCancelled && !detail.isShared)
            TextButton(
              onPressed: () => unawaited(context.push(AppRoutes.editSubscription(id))),
              child: Text(l10n.subDetailEdit),
            ),
        ],
      ),
      body: switch (state) {
        AsyncData(value: final detail?) => _Details(id: id, detail: detail),
        AsyncData() => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.subDetailNotFound, textAlign: TextAlign.center),
          ),
        ),
        AsyncError() => Center(child: Text(l10n.subDetailError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
      bottomNavigationBar: switch (state) {
        AsyncData(value: final detail?) when !detail.isShared => _CancelBar(id: id, detail: detail),
        _ => null,
      },
    );
  }
}

class _Details extends ConsumerWidget {
  const new({required this.id, required this.detail});

  final String id;
  final SubscriptionDetailState detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat.yMMMd(locale);
    final sub = detail.subscription;
    String money(int minor) => formatMoney(minor, sub.currency);

    final price = money(sub.amountMinor);
    final perCycle = switch (sub.billingCycle) {
      BillingCycle.weekly => l10n.subDetailPerWeek(price),
      BillingCycle.monthly => l10n.subDetailPerMonth(price),
      BillingCycle.yearly => l10n.subDetailPerYear(price),
      BillingCycle.custom => l10n.subDetailPerDays(price, sub.cycleDays ?? 0),
    };
    final when = sub.isTrial && sub.trialEndsOn != null
        ? l10n.subDetailTrialEndsOn(date.format(detail.dueOn))
        : l10n.subDetailRenewsOn(date.format(detail.dueOn));
    final summary = [
      if (sub.billingCycle != BillingCycle.yearly) l10n.subDetailPerYear(money(detail.yearlyMinor)),
      when,
    ].join(' · ');

    final via = switch (sub.subscribedVia) {
      SubscribedVia.appStore => l10n.viaAppStore,
      SubscribedVia.playStore => l10n.viaPlayStore,
      SubscribedVia.website => l10n.viaWebsite,
      SubscribedVia.other => l10n.viaOther,
    };
    final started = sub.startedOn;

    final owner = switch (detail.sharedBy) {
      null => null,
      '' => l10n.sharedSomeone,
      final name => name,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.page, AppSpace.sm, AppSpace.page, AppSpace.xl),
      children: [
        if (owner != null) ...[SharedByBanner(name: owner), const SizedBox(height: AppSpace.md)],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              children: [
                _DaysRing(detail: detail),
                const SizedBox(height: AppSpace.lg),
                Text(perCycle, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpace.xs),
                Text(
                  summary,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.xs),
            child: Column(
              children: [
                _Row(icon: Icons.storefront_outlined, label: l10n.subFormSubscribedVia, value: via),
                const Divider(),
                _Row(
                  icon: Icons.credit_card_outlined,
                  label: l10n.subDetailPaidWith,
                  value: sub.paymentLabel ?? l10n.subDetailNotSet,
                ),
                const Divider(),
                _Row(
                  icon: Icons.event_outlined,
                  label: l10n.subDetailStarted,
                  value: started == null
                      ? l10n.subDetailNotSet
                      : DateFormat.yMMM(locale).format(started),
                ),
                const Divider(),
                _Row(
                  icon: Icons.notifications_outlined,
                  label: l10n.subDetailReminder,
                  value: l10n.daysBefore(sub.reminderOffsetDays),
                ),
              ],
            ),
          ),
        ),
        if (detail.inFamily && !detail.isShared && !detail.isCancelled) ...[
          const SizedBox(height: AppSpace.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
              child: ShareWithFamilyTile(
                value: sub.sharedWithFamily,
                hint: l10n.shareSubscriptionHint,
                onChanged: (on) async {
                  final saved = await ref
                      .read(subscriptionDetailViewModelProvider(id).notifier)
                      .setSharedWithFamily(on: on);
                  if (!saved && context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.shareSaveFailed)));
                  }
                },
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpace.md),
        _HowToCancel(id: id, detail: detail),
      ],
    );
  }
}

class _DaysRing extends StatelessWidget {
  const new({required this.detail});

  final SubscriptionDetailState detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final overdue = detail.daysLeft < 0;
    final days = overdue ? -detail.daysLeft : detail.daysLeft;
    final ringColor = switch (detail.daysLeft) {
      < 0 => tones.overdue,
      <= 7 => tones.soon,
      _ => theme.colorScheme.primary,
    };

    return Semantics(
      label: overdue ? l10n.overdueByDays(days) : l10n.subDetailRingSemantics(days),
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: 168,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: detail.cycleLeft,
                strokeWidth: 12,
                strokeCap: StrokeCap.round,
                backgroundColor: theme.colorScheme.surfaceContainer,
                color: ringColor,
              ),
              Align(
                alignment: const Alignment(0, -0.5),
                child: ServiceAvatar(name: detail.subscription.name, radius: 14),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 36),
                    Text(
                      '$days',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: overdue ? tones.overdue : null,
                      ),
                    ),
                    Text(
                      overdue ? l10n.subDetailOverdue : l10n.subDetailDaysLeft(days),
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const new({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpace.md),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowToCancel extends ConsumerWidget {
  const new({required this.id, required this.detail});

  final String id;
  final SubscriptionDetailState detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = detail.subscription.name;
    final cancel = detail.cancel;
    final steps = switch (cancel.route) {
      CancelRoute.appStore => l10n.subDetailCancelAppStore(name),
      CancelRoute.playStore => l10n.subDetailCancelPlayStore(name),
      CancelRoute.website => l10n.subDetailCancelWebsite(name),
      CancelRoute.other => l10n.subDetailCancelOther(name),
    };

    Future<void> open() async {
      final opened = await ref
          .read(subscriptionDetailViewModelProvider(id).notifier)
          .openCancelPage();
      if (opened || !context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.subDetailOpenFailed)));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg + 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(DirectionalIcons.exitToApp, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text(l10n.subDetailHowToCancel, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            Text(steps),
            if (cancel.notes != null) ...[const SizedBox(height: 8), Text(cancel.notes!)],
            if (cancel.url != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: () => unawaited(open()),
                icon: const Icon(Icons.open_in_new),
                label: Text(l10n.subDetailOpenCancelPage),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CancelBar extends ConsumerWidget {
  const new({required this.id, required this.detail});

  final String id;
  final SubscriptionDetailState detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = detail.subscription.name;

    Future<void> markCancelled() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.subDetailConfirmTitle(name)),
          content: Text(l10n.subDetailConfirmBody(name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.subDetailKeep),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.subDetailMarkCancelled),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      final saved = await ref
          .read(subscriptionDetailViewModelProvider(id).notifier)
          .markCancelled();
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      if (!saved) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.subDetailMarkFailed)));
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.subDetailMarkedCancelled(name))));
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.home);
      }
    }

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(AppSpace.page, AppSpace.sm, AppSpace.page, AppSpace.lg),
      child: detail.isCancelled
          ? Text(l10n.subDetailCancelled, textAlign: TextAlign.center)
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: BorderSide(color: AppColors.danger.withValues(alpha: 0.4)),
              ),
              onPressed: () => unawaited(markCancelled()),
              child: Text(l10n.subDetailMarkCancelled),
            ),
    );
  }
}
