// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the Home timeline (`s-home`).
///
/// Watches the repository and groups items into Overdue / This week / This month / Later,
/// each sorted by date, and says when reminders can't reach the user. No Flutter UI imports
/// allowed here (AGENTS.md §4).

@ProviderFor(HomeViewModel)
final homeViewModelProvider = HomeViewModelProvider._();

/// ViewModel for the Home timeline (`s-home`).
///
/// Watches the repository and groups items into Overdue / This week / This month / Later,
/// each sorted by date, and says when reminders can't reach the user. No Flutter UI imports
/// allowed here (AGENTS.md §4).
final class HomeViewModelProvider extends $StreamNotifierProvider<HomeViewModel, HomeState> {
  /// ViewModel for the Home timeline (`s-home`).
  ///
  /// Watches the repository and groups items into Overdue / This week / This month / Later,
  /// each sorted by date, and says when reminders can't reach the user. No Flutter UI imports
  /// allowed here (AGENTS.md §4).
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

String _$homeViewModelHash() => r'715571a09fe1d2444b833b9f5c571631e6aca259';

/// ViewModel for the Home timeline (`s-home`).
///
/// Watches the repository and groups items into Overdue / This week / This month / Later,
/// each sorted by date, and says when reminders can't reach the user. No Flutter UI imports
/// allowed here (AGENTS.md §4).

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
