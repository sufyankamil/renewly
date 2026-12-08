// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Active documents, for search.

@ProviderFor(searchableItems)
final searchableItemsProvider = SearchableItemsProvider._();

/// Active documents, for search.

final class SearchableItemsProvider
    extends $FunctionalProvider<AsyncValue<List<Item>>, List<Item>, Stream<List<Item>>>
    with $FutureModifier<List<Item>>, $StreamProvider<List<Item>> {
  /// Active documents, for search.
  SearchableItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchableItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchableItemsHash();

  @$internal
  @override
  $StreamProviderElement<List<Item>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Item>> create(Ref ref) {
    return searchableItems(ref);
  }
}

String _$searchableItemsHash() => r'e4f9fcaa899032b2ac42ad9a0e8402c1b0b5b457';

/// Every subscription, cancelled ones included, for search.

@ProviderFor(searchableSubscriptions)
final searchableSubscriptionsProvider = SearchableSubscriptionsProvider._();

/// Every subscription, cancelled ones included, for search.

final class SearchableSubscriptionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Subscription>>,
          List<Subscription>,
          Stream<List<Subscription>>
        >
    with $FutureModifier<List<Subscription>>, $StreamProvider<List<Subscription>> {
  /// Every subscription, cancelled ones included, for search.
  SearchableSubscriptionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchableSubscriptionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchableSubscriptionsHash();

  @$internal
  @override
  $StreamProviderElement<List<Subscription>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Subscription>> create(Ref ref) {
    return searchableSubscriptions(ref);
  }
}

String _$searchableSubscriptionsHash() => r'6cf439251b05fd32cfed941f791635d3cea710d7';

/// ViewModel for the search screen (`s-search`). Everything is searched on the device. No
/// Flutter UI imports allowed here (AGENTS.md §4).

@ProviderFor(SearchViewModel)
final searchViewModelProvider = SearchViewModelProvider._();

/// ViewModel for the search screen (`s-search`). Everything is searched on the device. No
/// Flutter UI imports allowed here (AGENTS.md §4).
final class SearchViewModelProvider extends $AsyncNotifierProvider<SearchViewModel, SearchState> {
  /// ViewModel for the search screen (`s-search`). Everything is searched on the device. No
  /// Flutter UI imports allowed here (AGENTS.md §4).
  SearchViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchViewModelHash();

  @$internal
  @override
  SearchViewModel create() => SearchViewModel();
}

String _$searchViewModelHash() => r'e8d9730a90b4784a7def26b0775023e1335fb177';

/// ViewModel for the search screen (`s-search`). Everything is searched on the device. No
/// Flutter UI imports allowed here (AGENTS.md §4).

abstract class _$SearchViewModel extends $AsyncNotifier<SearchState> {
  FutureOr<SearchState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<SearchState>, SearchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SearchState>, SearchState>,
              AsyncValue<SearchState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
