import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/subscriptions/domain/cancel_guide.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_detail_view_model.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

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
        title: Text(title),
        actions: [
          if (state.value case final detail? when !detail.isCancelled)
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
        AsyncData(value: final detail?) => _CancelBar(id: id, detail: detail),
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
    String money(int minor) => '${sub.currency} ${formatAmountMinor(minor, sub.currency)}';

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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Center(child: _DaysRing(detail: detail)),
        const SizedBox(height: 16),
        Text(perCycle, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          summary,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        _Row(label: l10n.subFormSubscribedVia, value: via),
        _Row(label: l10n.subDetailPaidWith, value: sub.paymentLabel ?? l10n.subDetailNotSet),
        _Row(
          label: l10n.subDetailStarted,
          value: started == null ? l10n.subDetailNotSet : DateFormat.yMMM(locale).format(started),
        ),
        _Row(label: l10n.subDetailReminder, value: l10n.daysBefore(sub.reminderOffsetDays)),
        const SizedBox(height: 16),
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
    final overdue = detail.daysLeft < 0;
    final days = overdue ? -detail.daysLeft : detail.daysLeft;

    return Semantics(
      label: overdue ? l10n.overdueByDays(days) : l10n.subDetailRingSemantics(days),
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: 148,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: detail.cycleLeft,
                strokeWidth: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: overdue ? theme.colorScheme.error : null,
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$days', style: theme.textTheme.displaySmall),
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
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.subDetailHowToCancel, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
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
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: detail.isCancelled
          ? Text(l10n.subDetailCancelled, textAlign: TextAlign.center)
          : OutlinedButton(
              onPressed: () => unawaited(markCancelled()),
              child: Text(l10n.subDetailMarkCancelled),
            ),
    );
  }
}
