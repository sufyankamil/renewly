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

/// The day picked in the Home week strip, or null for every day.

@ProviderFor(HomeDaySelection)
final homeDaySelectionProvider = HomeDaySelectionProvider._();

/// The day picked in the Home week strip, or null for every day.
final class HomeDaySelectionProvider extends $NotifierProvider<HomeDaySelection, DateTime?> {
  /// The day picked in the Home week strip, or null for every day.
  HomeDaySelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeDaySelectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeDaySelectionHash();

  @$internal
  @override
  HomeDaySelection create() => HomeDaySelection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<DateTime?>(value));
  }
}

String _$homeDaySelectionHash() => r'005557c66304ad5e233fdbc9214f9df615774c9a';

/// The day picked in the Home week strip, or null for every day.

abstract class _$HomeDaySelection extends $Notifier<DateTime?> {
  DateTime? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime?, DateTime?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime?, DateTime?>,
              DateTime?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The user's display name in their family, for the Home greeting. Listeners hear only when
/// the name itself changes.

@ProviderFor(homeName)
final homeNameProvider = HomeNameProvider._();

/// The user's display name in their family, for the Home greeting. Listeners hear only when
/// the name itself changes.

final class HomeNameProvider extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The user's display name in their family, for the Home greeting. Listeners hear only when
  /// the name itself changes.
  HomeNameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeNameProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeNameHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return homeName(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<String?>(value));
  }
}

String _$homeNameHash() => r'94dcf248cfa193d7cf26a7ffb1c7acb8a1910952';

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

String _$homeViewModelHash() => r'2a66f255c90824aec76c66b0440edd8e02ced0aa';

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
