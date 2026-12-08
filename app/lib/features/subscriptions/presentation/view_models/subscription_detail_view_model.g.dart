// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_detail_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the subscription detail screen (`s-sub-detail`).
///
/// Emits null when the subscription doesn't exist, for example after it was deleted on another
/// device.

@ProviderFor(SubscriptionDetailViewModel)
final subscriptionDetailViewModelProvider = SubscriptionDetailViewModelFamily._();

/// ViewModel for the subscription detail screen (`s-sub-detail`).
///
/// Emits null when the subscription doesn't exist, for example after it was deleted on another
/// device.
final class SubscriptionDetailViewModelProvider
    extends $StreamNotifierProvider<SubscriptionDetailViewModel, SubscriptionDetailState?> {
  /// ViewModel for the subscription detail screen (`s-sub-detail`).
  ///
  /// Emits null when the subscription doesn't exist, for example after it was deleted on another
  /// device.
  SubscriptionDetailViewModelProvider._({
    required SubscriptionDetailViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'subscriptionDetailViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$subscriptionDetailViewModelHash();

  @override
  String toString() {
    return r'subscriptionDetailViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SubscriptionDetailViewModel create() => SubscriptionDetailViewModel();

  @override
  bool operator ==(Object other) {
    return other is SubscriptionDetailViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$subscriptionDetailViewModelHash() => r'bf93ab5ae0e404ffec586726914e1a0f92adb8ee';

/// ViewModel for the subscription detail screen (`s-sub-detail`).
///
/// Emits null when the subscription doesn't exist, for example after it was deleted on another
/// device.

final class SubscriptionDetailViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          SubscriptionDetailViewModel,
          AsyncValue<SubscriptionDetailState?>,
          SubscriptionDetailState?,
          Stream<SubscriptionDetailState?>,
          String
        > {
  SubscriptionDetailViewModelFamily._()
    : super(
        retry: null,
        name: r'subscriptionDetailViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// ViewModel for the subscription detail screen (`s-sub-detail`).
  ///
  /// Emits null when the subscription doesn't exist, for example after it was deleted on another
  /// device.

  SubscriptionDetailViewModelProvider call(String id) =>
      SubscriptionDetailViewModelProvider._(argument: id, from: this);

  @override
  String toString() => r'subscriptionDetailViewModelProvider';
}

/// ViewModel for the subscription detail screen (`s-sub-detail`).
///
/// Emits null when the subscription doesn't exist, for example after it was deleted on another
/// device.

abstract class _$SubscriptionDetailViewModel extends $StreamNotifier<SubscriptionDetailState?> {
  late final _$args = ref.$arg as String;
  String get id => _$args;

  Stream<SubscriptionDetailState?> build(String id);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<SubscriptionDetailState?>, SubscriptionDetailState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SubscriptionDetailState?>, SubscriptionDetailState?>,
              AsyncValue<SubscriptionDetailState?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
