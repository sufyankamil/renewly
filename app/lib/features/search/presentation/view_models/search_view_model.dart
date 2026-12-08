import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/search/domain/search.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'search_view_model.freezed.dart';
part 'search_view_model.g.dart';

/// What the search screen (`s-search`) shows.
@freezed
abstract class SearchState with _$SearchState {
  const factory({
    @Default('') String query,
    @Default(SearchFilter.all) SearchFilter filter,
    @Default(<SearchHit>[]) List<SearchHit> hits,
  }) = _SearchState;

  const new _();

  /// Nothing typed and no chip picked yet: the screen shows a prompt instead of results.
  bool get isIdle => query.trim().isEmpty && filter == SearchFilter.all;
}

/// Active documents, for search.
@riverpod
Stream<List<Item>> searchableItems(Ref ref) => ref.watch(itemRepositoryProvider).watchActive();

/// Every subscription, cancelled ones included, for search.
@riverpod
Stream<List<Subscription>> searchableSubscriptions(Ref ref) =>
    ref.watch(subscriptionRepositoryProvider).watchAll();

/// ViewModel for the search screen (`s-search`). Everything is searched on the device. No
/// Flutter UI imports allowed here (AGENTS.md §4).
@riverpod
class SearchViewModel extends _$SearchViewModel {
  String _query = '';
  SearchFilter _filter = SearchFilter.all;

  // Category names in the user's language, so "insurance" finds insurance documents. The View
  // passes them with each query, since only it knows the language.
  String Function(ItemCategory) _categoryLabel = _wireName;

  @override
  Future<SearchState> build() async {
    final items = await ref.watch(searchableItemsProvider.future);
    final subscriptions = await ref.watch(searchableSubscriptionsProvider.future);
    final today = ref.watch(todayProvider);
    return SearchState(
      query: _query,
      filter: _filter,
      hits: Search.run(
        query: _query,
        filter: _filter,
        items: items,
        subscriptions: subscriptions,
        today: today,
        categoryLabel: _categoryLabel,
      ),
    );
  }

  void search(String query, {required String Function(ItemCategory) categoryLabel}) {
    _query = query;
    _categoryLabel = categoryLabel;
    _refresh();
  }

  void setFilter(SearchFilter filter) {
    _filter = filter;
    _refresh();
  }

  void _refresh() {
    final items = ref.read(searchableItemsProvider).value;
    final subscriptions = ref.read(searchableSubscriptionsProvider).value;
    if (items == null || subscriptions == null) return;
    state = AsyncData(
      SearchState(
        query: _query,
        filter: _filter,
        hits: Search.run(
          query: _query,
          filter: _filter,
          items: items,
          subscriptions: subscriptions,
          today: ref.read(todayProvider),
          categoryLabel: _categoryLabel,
        ),
      ),
    );
  }

  static String _wireName(ItemCategory category) => category.wire;
}
