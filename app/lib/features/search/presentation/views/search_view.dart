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
import 'package:renewly/shared/widgets/empty_state.dart';
import 'package:renewly/shared/widgets/icon_badge.dart';
import 'package:renewly/shared/widgets/isolated.dart';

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
    String filterLabel(SearchFilter filter) => switch (filter) {
      SearchFilter.all => l10n.searchAll,
      SearchFilter.documents => l10n.searchDocuments,
      SearchFilter.subscriptions => l10n.searchSubscriptions,
      SearchFilter.expired => l10n.searchExpired,
    };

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
                for (final filter in SearchFilter.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(filterLabel(filter)),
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
              AsyncData(:final value) when value.isIdle => EmptyState(
                icon: Icons.manage_search,
                title: l10n.searchPromptTitle,
                message: l10n.searchPrompt,
                compact: true,
              ),
              AsyncData(:final value) when value.hits.isEmpty => _NoResults(
                state: value,
                filterLabel: filterLabel(value.filter),
                onSearchEverything: () => viewModel.setFilter(SearchFilter.all),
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

/// Nothing matched: says what was searched and what to try next.
class _NoResults extends StatelessWidget {
  const new({required this.state, required this.filterLabel, required this.onSearchEverything});

  final SearchState state;
  final String filterLabel;
  final VoidCallback onSearchEverything;

  /// Longer queries are cut short in the title.
  static const _maxQuery = 40;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = state.query.trim();
    if (query.isEmpty) {
      // A chip on its own, with nothing typed: nothing of that kind exists.
      final (icon, title, message) = switch (state.filter) {
        SearchFilter.expired => (
          Icons.verified_outlined,
          l10n.searchNothingExpired,
          l10n.searchNothingExpiredHint,
        ),
        SearchFilter.subscriptions => (
          Icons.autorenew,
          l10n.searchNoSubscriptions,
          l10n.searchNoSubscriptionsHint,
        ),
        _ => (Icons.folder_open_outlined, l10n.searchNoDocuments, l10n.searchNoDocumentsHint),
      };
      return EmptyState(icon: icon, title: title, message: message, compact: true);
    }

    final shown = query.length > _maxQuery ? '${query.substring(0, _maxQuery)}…' : query;
    final narrowed = state.filter != SearchFilter.all;
    return EmptyState(
      icon: Icons.search_off,
      title: l10n.searchNoMatch(shown),
      message: narrowed ? l10n.searchNoMatchInFilter(filterLabel) : l10n.searchNoMatchHint,
      compact: true,
      action: narrowed
          ? OutlinedButton(onPressed: onSearchEverything, child: Text(l10n.searchEverything))
          : null,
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
    final textTheme = Theme.of(context).textTheme;
    final subtitle = Text(
      hit.onScan && category != null
          ? l10n.searchFoundOnScan(category.label(l10n))
          : category?.label(l10n) ?? l10n.searchSubscription,
    );
    final excerpt = hit.excerpt;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Card(
        clipBehavior: Clip.antiAlias,
        // The best match gets a tinted border, so it stands out from the rest (#98).
        shape: hit.best
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                side: BorderSide(color: colors.primary, width: 1.5),
              )
            : null,
        color: hit.best ? colors.primaryContainer.withValues(alpha: 0.25) : null,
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
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hit.best)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    l10n.searchBestMatch,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              _Highlighted(hit.title, hit.titleMatches),
            ],
          ),
          subtitle: excerpt == null
              ? subtitle
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    subtitle,
                    const SizedBox(height: 2),
                    _Highlighted(
                      excerpt,
                      hit.excerptMatches,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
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

/// [text] with the matched [ranges] in bold.
class _Highlighted extends StatelessWidget {
  const new(this.text, this.ranges, {this.style, this.maxLines});

  final String text;
  final List<SearchRange> ranges;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final bold = (style ?? const TextStyle()).copyWith(
      fontWeight: FontWeight.w800,
      color: Theme.of(context).colorScheme.primary,
    );
    var at = 0;
    final spans = <TextSpan>[];
    for (final range in ranges) {
      if (range.start > at) spans.add(TextSpan(text: text.substring(at, range.start)));
      spans.add(TextSpan(text: text.substring(range.start, range.end), style: bold));
      at = range.end;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    // Keeps a name such as "Disney+" in its own direction in Arabic (#77).
    final rtl = isRtl(context);
    return Text.rich(
      TextSpan(
        children: [
          if (rtl) const TextSpan(text: '\u2068'),
          ...spans,
          if (rtl) const TextSpan(text: '\u2069'),
        ],
      ),
      style: style,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}
