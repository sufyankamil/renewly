// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Home filter chip that is on. Kept apart from the ViewModel so a new list of items
/// doesn't reset it.

@ProviderFor(HomeFilterSelection)
final homeFilterSelectionProvider = HomeFilterSelectionProvider._();

/// The Home filter chip that is on. Kept apart from the ViewModel so a new list of items
/// doesn't reset it.
final class HomeFilterSelectionProvider extends $NotifierProvider<HomeFilterSelection, HomeFilter> {
  /// The Home filter chip that is on. Kept apart from the ViewModel so a new list of items
  /// doesn't reset it.
  HomeFilterSelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeFilterSelectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeFilterSelectionHash();

  @$internal
  @override
  HomeFilterSelection create() => HomeFilterSelection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeFilter value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<HomeFilter>(value));
  }
}

String _$homeFilterSelectionHash() => r'95b403167ff2dc09ff1873e53de6741d89d8f99a';

/// The Home filter chip that is on. Kept apart from the ViewModel so a new list of items
/// doesn't reset it.

abstract class _$HomeFilterSelection extends $Notifier<HomeFilter> {
  HomeFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HomeFilter, HomeFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HomeFilter, HomeFilter>,
              HomeFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// ViewModel for the Home timeline (`s-home`).
///
/// Watches the repository, applies the filter chip, and groups items into Overdue / This week
/// / This month / Later, each sorted by date. Also says when reminders can't reach the user.
/// No Flutter UI imports allowed here (AGENTS.md §4).

@ProviderFor(HomeViewModel)
final homeViewModelProvider = HomeViewModelProvider._();

/// ViewModel for the Home timeline (`s-home`).
///
/// Watches the repository, applies the filter chip, and groups items into Overdue / This week
/// / This month / Later, each sorted by date. Also says when reminders can't reach the user.
/// No Flutter UI imports allowed here (AGENTS.md §4).
final class HomeViewModelProvider extends $StreamNotifierProvider<HomeViewModel, HomeState> {
  /// ViewModel for the Home timeline (`s-home`).
  ///
  /// Watches the repository, applies the filter chip, and groups items into Overdue / This week
  /// / This month / Later, each sorted by date. Also says when reminders can't reach the user.
  /// No Flutter UI imports allowed here (AGENTS.md §4).
  HomeViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeViewModelHash();

  @$internal
  @override
  HomeViewModel create() => HomeViewModel();
}

String _$homeViewModelHash() => r'2db31db905645ba5f7561bae70125ff434044666';

/// ViewModel for the Home timeline (`s-home`).
///
/// Watches the repository, applies the filter chip, and groups items into Overdue / This week
/// / This month / Later, each sorted by date. Also says when reminders can't reach the user.
/// No Flutter UI imports allowed here (AGENTS.md §4).

abstract class _$HomeViewModel extends $StreamNotifier<HomeState> {
  Stream<HomeState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<HomeState>, HomeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<HomeState>, HomeState>,
              AsyncValue<HomeState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
