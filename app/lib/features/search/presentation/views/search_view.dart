import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/features/items/presentation/widgets/item_category_ui.dart';
import 'package:renewly/features/search/domain/search.dart';
import 'package:renewly/features/search/presentation/view_models/search_view_model.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/icon_badge.dart';

/// Search (`s-search`): documents and subscriptions, searched on the device.
class SearchView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(searchViewModelProvider);
    final viewModel = ref.read(searchViewModelProvider.notifier);
    final current = state.value ?? const SearchState();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            prefixIcon: const Icon(Icons.search),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
          onChanged: (text) =>
              viewModel.search(text, categoryLabel: (category) => category.label(l10n)),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.page, vertical: AppSpace.sm),
            child: Row(
              children: [
                for (final (filter, label) in [
                  (SearchFilter.all, l10n.searchAll),
                  (SearchFilter.documents, l10n.searchDocuments),
                  (SearchFilter.subscriptions, l10n.searchSubscriptions),
                  (SearchFilter.expired, l10n.searchExpired),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: current.filter == filter,
                      showCheckmark: false,
                      onSelected: (_) => viewModel.setFilter(filter),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: switch (state) {
              AsyncData(:final value) when value.isIdle => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    l10n.searchPrompt,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              AsyncData(:final value) => ListView(
                padding: const EdgeInsets.fromLTRB(AppSpace.page, 0, AppSpace.page, AppSpace.xl),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l10n.searchResults(value.hits.length),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (final hit in value.hits) _HitRow(hit: hit),
                ],
              ),
              AsyncError() => Center(child: Text(l10n.searchError)),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}

class _HitRow extends StatelessWidget {
  const new({required this.hit});

  final SearchHit hit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final category = hit.category;
    final date = hit.dueOn;
    final format = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final isDocument = hit.kind == SearchHitKind.document;

    final tones = AppTones.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: 6),
          onTap: () => unawaited(
            context.push(
              isDocument ? AppRoutes.documentDetail(hit.id) : AppRoutes.subscriptionDetail(hit.id),
            ),
          ),
          leading: IconBadge(
            icon: category?.icon ?? Icons.autorenew,
            foreground: isDocument ? tones.document : tones.subscription,
            background: isDocument ? tones.documentSoft : tones.subscriptionSoft,
          ),
          title: Text(hit.title),
          subtitle: Text(category?.label(l10n) ?? l10n.searchSubscription),
          trailing: hit.expired
              ? Text(
                  l10n.searchExpired,
                  style: TextStyle(color: colors.error, fontWeight: FontWeight.w700),
                )
              : date == null
              ? null
              : Text(format.format(date)),
        ),
      ),
    );
  }
}
