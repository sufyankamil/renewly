// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_pick_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the service picker (`s-sub-pick`): filters the bundled catalogue.

@ProviderFor(SubscriptionPickViewModel)
final subscriptionPickViewModelProvider = SubscriptionPickViewModelProvider._();

/// ViewModel for the service picker (`s-sub-pick`): filters the bundled catalogue.
final class SubscriptionPickViewModelProvider
    extends $NotifierProvider<SubscriptionPickViewModel, SubscriptionPickState> {
  /// ViewModel for the service picker (`s-sub-pick`): filters the bundled catalogue.
  SubscriptionPickViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionPickViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionPickViewModelHash();

  @$internal
  @override
  SubscriptionPickViewModel create() => SubscriptionPickViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionPickState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionPickState>(value),
    );
  }
}

String _$subscriptionPickViewModelHash() => r'b3d99aeba78e4b3aaf2c201ef474a56f4962a0eb';

/// ViewModel for the service picker (`s-sub-pick`): filters the bundled catalogue.

abstract class _$SubscriptionPickViewModel extends $Notifier<SubscriptionPickState> {
  SubscriptionPickState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SubscriptionPickState, SubscriptionPickState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SubscriptionPickState, SubscriptionPickState>,
              SubscriptionPickState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
