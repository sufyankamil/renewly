import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/presentation/view_models/home_state.dart';
import 'package:renewly/features/home/presentation/view_models/home_view_model.dart';
import 'package:renewly/features/home/presentation/widgets/add_sheet.dart';
import 'package:renewly/features/home/presentation/widgets/due_item_tile.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/countdown_pill.dart';
import 'package:renewly/shared/widgets/empty_state.dart';
import 'package:renewly/shared/widgets/isolated.dart';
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
              _Header(state: value),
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

/// Today's date and the greeting at the top of Home, with search beside them (#98).
class _Header extends StatelessWidget {
  const new({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final greeting = switch (state.dayPart) {
      DayPart.morning => l10n.homeGreetingMorning,
      DayPart.afternoon => l10n.homeGreetingAfternoon,
      DayPart.evening => l10n.homeGreetingEvening,
    };
    final name = state.name;
    final today = state.today;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.page,
        AppSpace.lg,
        AppSpace.sm,
        AppSpace.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (today != null)
                  Text(
                    DateFormat.MMMMEEEEd(Localizations.localeOf(context).toString()).format(today),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                Semantics(
                  header: true,
                  child: Text(
                    name == null ? greeting : l10n.homeGreetingNamed(greeting, name),
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.homeSearch,
            iconSize: 26,
            icon: const Icon(Icons.search),
            onPressed: () => unawaited(context.push(AppRoutes.search)),
          ),
        ],
      ),
    );
  }
}

/// Today and the next 6 days, with a dot on days something is due. Tapping a day shows only
/// what's due on it; tapping it again shows everything (#98).
class _WeekStrip extends StatelessWidget {
  const new({required this.week, required this.selected, required this.onSelected});

  final List<WeekDay> week;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final weekday = DateFormat.E(locale);
    final spoken = DateFormat.MMMMEEEEd(locale);
    return Row(
      children: [
        for (final (index, entry) in week.indexed)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Semantics(
                button: true,
                selected: entry.day == selected,
                label: l10n.homeWeekDayDue(spoken.format(entry.day), entry.count),
                excludeSemantics: true,
                child: _DayBubble(
                  weekday: weekday.format(entry.day),
                  day: '${entry.day.day}',
                  isToday: index == 0,
                  selected: entry.day == selected,
                  count: entry.count,
                  colors: colors,
                  onTap: () => onSelected(entry.day),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DayBubble extends StatelessWidget {
  const new({
    required this.weekday,
    required this.day,
    required this.isToday,
    required this.selected,
    required this.count,
    required this.colors,
    required this.onTap,
  });

  final String weekday;
  final String day;
  final bool isToday;
  final bool selected;
  final int count;
  final ColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final foreground = selected ? colors.onPrimary : colors.onSurface;
    return Material(
      color: selected
          ? colors.primary
          : isToday
          ? colors.primaryContainer.withValues(alpha: 0.5)
          : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: selected ? colors.primary : colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  weekday,
                  maxLines: 1,
                  style: textTheme.labelSmall?.copyWith(
                    color: foreground.withValues(alpha: selected ? 0.9 : 0.6),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  day,
                  style: textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                // One dot per thing due, up to three.
                SizedBox(
                  height: 6,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < count.clamp(0, 3); i++)
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected ? colors.onPrimary : colors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fades and slides a row in when it first appears, a little after the one before (#98). Still
/// when the phone asks for less motion.
class _EaseIn extends StatelessWidget {
  const new({required this.index, required this.child, super.key});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 260 + 45 * index.clamp(0, 8)),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 14 * (1 - t)), child: child),
      ),
      child: child,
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
    final day = state.selectedDay;
    final sections = day != null
        ? [
            (
              DateFormat.MMMMEEEEd(Localizations.localeOf(context).toString()).format(day),
              state.onDay,
            ),
          ]
        : [
            (l10n.homeSectionOverdue, state.overdue),
            (l10n.homeSectionThisWeek, state.thisWeek),
            (l10n.homeSectionThisMonth, state.thisMonth),
            (l10n.homeSectionLater, state.later),
          ].where((section) => section.$2.isNotEmpty);
    var row = 0;

    return ListView(
      padding: const EdgeInsets.only(bottom: 112),
      children: [
        _Header(state: state),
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
              _WeekStrip(week: state.week, selected: day, onSelected: viewModel.selectDay),
              const SizedBox(height: AppSpace.md),
              _FilterChips(selected: state.filter, onSelected: viewModel.selectFilter),
              if (day != null && state.onDay.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.xl),
                  child: Column(
                    children: [
                      Text(
                        l10n.homeDayEmpty,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                      TextButton(onPressed: viewModel.clearDay, child: Text(l10n.homeShowAll)),
                    ],
                  ),
                )
              else if (day == null && state.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.xxl),
                  child: Text(
                    l10n.homeFilterEmpty,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ),
              for (final (title, items) in sections)
                if (items.isNotEmpty) ...[
                  SectionHeader(
                    title,
                    trailing: day == null
                        ? _Count(items.length)
                        : TextButton(onPressed: viewModel.clearDay, child: Text(l10n.homeShowAll)),
                  ),
                  for (final item in items)
                    _EaseIn(
                      key: ValueKey(item.id),
                      index: row++,
                      child: Padding(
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

/// The gradient card at the top (#82): an icon beside what needs attention, the overdue and
/// tracked counts as plain text under it, and a "Next up" row that opens the next item.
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
    final counts = [
      if (state.overdue.isNotEmpty) l10n.homeSummaryOverdue(state.overdue.length),
      l10n.homeSummaryTracked(state.totalCount),
    ].join(' · ');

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
          PositionedDirectional(
            end: -36,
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
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                        child: Icon(
                          attention == 0
                              ? Icons.verified_outlined
                              : Icons.notifications_active_outlined,
                          color: onHero,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              attention == 0
                                  ? l10n.homeSummaryAllClear
                                  : l10n.homeSummaryAttention(attention),
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: onHero,
                                fontSize: 20,
                                height: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            counts,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: onHero.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (next != null) ...[const SizedBox(height: AppSpace.md), _NextUp(item: next)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The next upcoming item, inside the summary card. Tapping it opens the item.
class _NextUp extends ConsumerWidget {
  const new({required this.item});

  final DueItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const onHero = Colors.white;
    final days = daysBetween(ref.watch(todayProvider), item.dueOn);
    final isSubscription = item.kind == DueItemKind.subscription;

    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => unawaited(
          context.push(
            isSubscription
                ? AppRoutes.subscriptionDetail(item.id)
                : AppRoutes.documentDetail(item.id),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
            child: Row(
              children: [
                Icon(
                  isSubscription ? Icons.autorenew : Icons.description_outlined,
                  color: onHero,
                  size: 20,
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeSummaryNextUp,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: onHero.withValues(alpha: 0.8),
                        ),
                      ),
                      Text(
                        isolated(context, item.title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: onHero,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                CountdownPill(days: days),
                const Icon(Icons.chevron_right, color: onHero),
              ],
            ),
          ),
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
              padding: const EdgeInsetsDirectional.only(end: AppSpace.sm),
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
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpace.lg,
          AppSpace.md,
          AppSpace.sm,
          AppSpace.md,
        ),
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
