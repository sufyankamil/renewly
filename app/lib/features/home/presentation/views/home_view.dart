import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/presentation/view_models/home_state.dart';
import 'package:renewly/features/home/presentation/view_models/home_view_model.dart';
import 'package:renewly/features/home/presentation/widgets/add_sheet.dart';
import 'package:renewly/features/home/presentation/widgets/due_item_tile.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/empty_state.dart';
import 'package:renewly/shared/widgets/section_header.dart';

/// Home timeline (`s-home`). Renders [HomeState]; holds no logic of its own.
class HomeView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(homeViewModelProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (state) {
          AsyncData(:final value) when value.hasNothing => Column(
            children: [
              _Header(dayPart: value.dayPart),
              Expanded(
                child: EmptyState(
                  icon: Icons.event_available_outlined,
                  title: l10n.homeEmptyTitle,
                  message: l10n.homeEmptyMessage,
                ),
              ),
            ],
          ),
          AsyncData(:final value) => _Timeline(state: value),
          AsyncError() => Center(child: Text(l10n.homeErrorMessage)),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.homeAddItem,
        onPressed: () => AddSheet.show(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Greeting and app name at the top of Home.
class _Header extends StatelessWidget {
  const new({required this.dayPart});

  final DayPart dayPart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final greeting = switch (dayPart) {
      DayPart.morning => l10n.homeGreetingMorning,
      DayPart.afternoon => l10n.homeGreetingAfternoon,
      DayPart.evening => l10n.homeGreetingEvening,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.page, AppSpace.lg, AppSpace.page, AppSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          Semantics(
            header: true,
            child: Text(l10n.appTitle, style: theme.textTheme.headlineMedium),
          ),
        ],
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
    final viewModel = ref.read(homeViewModelProvider.notifier);
    final sections = [
      (l10n.homeSectionOverdue, state.overdue),
      (l10n.homeSectionThisWeek, state.thisWeek),
      (l10n.homeSectionThisMonth, state.thisMonth),
      (l10n.homeSectionLater, state.later),
    ].where((section) => section.$2.isNotEmpty);

    return ListView(
      padding: const EdgeInsets.only(bottom: 112),
      children: [
        _Header(dayPart: state.dayPart),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpace.sm),
              _SummaryCard(state: state),
              if (state.notificationsOff) ...[
                const SizedBox(height: AppSpace.md),
                _NotificationsOffCard(onTurnOn: () => unawaited(viewModel.turnOnNotifications())),
              ],
              const SizedBox(height: AppSpace.lg),
              _FilterChips(selected: state.filter, onSelected: viewModel.selectFilter),
              if (state.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.xxl),
                  child: Text(
                    l10n.homeFilterEmpty,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ),
              for (final (title, items) in sections) ...[
                SectionHeader(title, trailing: _Count(items.length)),
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.sm),
                    child: DueItemTile(
                      item: item,
                      onTap: () => unawaited(
                        context.push(
                          item.kind == DueItemKind.subscription
                              ? AppRoutes.subscriptionDetail(item.id)
                              : AppRoutes.documentDetail(item.id),
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Number of rows in a section, beside its heading.
class _Count extends StatelessWidget {
  const new(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExcludeSemantics(
      child: Text(
        '$count',
        style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

/// The gradient card at the top: what needs attention, overdue and tracked counts, and what's
/// next.
class _SummaryCard extends StatelessWidget {
  const new({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final attention = state.needsAttention;
    final next = state.next;
    const onHero = Colors.white;

    return Container(
      decoration: BoxDecoration(
        gradient: tones.heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // A soft circle for depth; purely decorative.
          Positioned(
            right: -36,
            top: -48,
            child: ExcludeSemantics(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.xl - 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  attention == 0 ? Icons.verified_outlined : Icons.notifications_active_outlined,
                  color: onHero,
                ),
                const SizedBox(height: AppSpace.md),
                Text(
                  attention == 0 ? l10n.homeSummaryAllClear : l10n.homeSummaryAttention(attention),
                  style: theme.textTheme.titleLarge?.copyWith(color: onHero, fontSize: 22),
                ),
                if (next != null) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    l10n.homeSummaryNext(next.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: onHero.withValues(alpha: 0.85),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpace.lg),
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.sm,
                  children: [
                    if (state.overdue.isNotEmpty)
                      _HeroChip(
                        icon: Icons.error_outline,
                        label: l10n.homeSummaryOverdue(state.overdue.length),
                      ),
                    _HeroChip(
                      icon: Icons.inventory_2_outlined,
                      label: l10n.homeSummaryTracked(state.totalCount),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const new({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const new({required this.selected, required this.onSelected});

  final HomeFilter selected;
  final ValueChanged<HomeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (filter, label) in [
            (HomeFilter.all, l10n.homeFilterAll),
            (HomeFilter.documents, l10n.homeFilterDocuments),
            (HomeFilter.subscriptions, l10n.homeFilterSubscriptions),
          ])
            Padding(
              padding: const EdgeInsets.only(right: AppSpace.sm),
              child: ChoiceChip(
                label: Text(label),
                selected: filter == selected,
                showCheckmark: false,
                onSelected: (_) => onSelected(filter),
              ),
            ),
        ],
      ),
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
    final tones = AppTones.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tones.overdueSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: tones.overdue.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.md, AppSpace.sm, AppSpace.md),
        child: Row(
          children: [
            Icon(Icons.notifications_off_outlined, color: tones.overdue),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.notificationsOffTitle, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.notificationsOffMessage,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onTurnOn,
              style: TextButton.styleFrom(foregroundColor: tones.overdue),
              child: Text(l10n.notificationsTurnOn),
            ),
          ],
        ),
      ),
    );
  }
}
