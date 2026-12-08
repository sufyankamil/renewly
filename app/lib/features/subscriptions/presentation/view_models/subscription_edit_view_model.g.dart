// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_edit_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Loads the subscription that the edit screen (`s-sub-form` in edit mode) starts from.
///
/// It reads the saved values once, so a change from elsewhere (a renewal rolling forward,
/// sync) doesn't overwrite what the user is typing. The form itself is
/// `SubscriptionFormViewModel`. Null means the subscription doesn't exist.

@ProviderFor(SubscriptionEditViewModel)
final subscriptionEditViewModelProvider = SubscriptionEditViewModelFamily._();

/// Loads the subscription that the edit screen (`s-sub-form` in edit mode) starts from.
///
/// It reads the saved values once, so a change from elsewhere (a renewal rolling forward,
/// sync) doesn't overwrite what the user is typing. The form itself is
/// `SubscriptionFormViewModel`. Null means the subscription doesn't exist.
final class SubscriptionEditViewModelProvider
    extends $AsyncNotifierProvider<SubscriptionEditViewModel, Subscription?> {
  /// Loads the subscription that the edit screen (`s-sub-form` in edit mode) starts from.
  ///
  /// It reads the saved values once, so a change from elsewhere (a renewal rolling forward,
  /// sync) doesn't overwrite what the user is typing. The form itself is
  /// `SubscriptionFormViewModel`. Null means the subscription doesn't exist.
  SubscriptionEditViewModelProvider._({
    required SubscriptionEditViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'subscriptionEditViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$subscriptionEditViewModelHash();

  @override
  String toString() {
    return r'subscriptionEditViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SubscriptionEditViewModel create() => SubscriptionEditViewModel();

  @override
  bool operator ==(Object other) {
    return other is SubscriptionEditViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$subscriptionEditViewModelHash() => r'e170f447bbcd45c8570c17b57921ccbfa903be07';

/// Loads the subscription that the edit screen (`s-sub-form` in edit mode) starts from.
///
/// It reads the saved values once, so a change from elsewhere (a renewal rolling forward,
/// sync) doesn't overwrite what the user is typing. The form itself is
/// `SubscriptionFormViewModel`. Null means the subscription doesn't exist.

final class SubscriptionEditViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          SubscriptionEditViewModel,
          AsyncValue<Subscription?>,
          Subscription?,
          FutureOr<Subscription?>,
          String
        > {
  SubscriptionEditViewModelFamily._()
    : super(
        retry: null,
        name: r'subscriptionEditViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Loads the subscription that the edit screen (`s-sub-form` in edit mode) starts from.
  ///
  /// It reads the saved values once, so a change from elsewhere (a renewal rolling forward,
  /// sync) doesn't overwrite what the user is typing. The form itself is
  /// `SubscriptionFormViewModel`. Null means the subscription doesn't exist.

  SubscriptionEditViewModelProvider call(String id) =>
      SubscriptionEditViewModelProvider._(argument: id, from: this);

  @override
  String toString() => r'subscriptionEditViewModelProvider';
}

/// Loads the subscription that the edit screen (`s-sub-form` in edit mode) starts from.
///
/// It reads the saved values once, so a change from elsewhere (a renewal rolling forward,
/// sync) doesn't overwrite what the user is typing. The form itself is
/// `SubscriptionFormViewModel`. Null means the subscription doesn't exist.

abstract class _$SubscriptionEditViewModel extends $AsyncNotifier<Subscription?> {
  late final _$args = ref.$arg as String;
  String get id => _$args;

  FutureOr<Subscription?> build(String id);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Subscription?>, Subscription?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Subscription?>, Subscription?>,
              AsyncValue<Subscription?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
