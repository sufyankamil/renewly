// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscriptions_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the Subscriptions tab (`s-subs`). No Flutter UI imports allowed here
/// (AGENTS.md §4).

@ProviderFor(SubscriptionsViewModel)
final subscriptionsViewModelProvider = SubscriptionsViewModelProvider._();

/// ViewModel for the Subscriptions tab (`s-subs`). No Flutter UI imports allowed here
/// (AGENTS.md §4).
final class SubscriptionsViewModelProvider
    extends $StreamNotifierProvider<SubscriptionsViewModel, SubscriptionsState> {
  /// ViewModel for the Subscriptions tab (`s-subs`). No Flutter UI imports allowed here
  /// (AGENTS.md §4).
  SubscriptionsViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionsViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionsViewModelHash();

  @$internal
  @override
  SubscriptionsViewModel create() => SubscriptionsViewModel();
}

String _$subscriptionsViewModelHash() => r'bde3d7757260250b3d8d9a42dfa2dc3b2b7928f2';

/// ViewModel for the Subscriptions tab (`s-subs`). No Flutter UI imports allowed here
/// (AGENTS.md §4).

abstract class _$SubscriptionsViewModel extends $StreamNotifier<SubscriptionsState> {
  Stream<SubscriptionsState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<SubscriptionsState>, SubscriptionsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SubscriptionsState>, SubscriptionsState>,
              AsyncValue<SubscriptionsState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
