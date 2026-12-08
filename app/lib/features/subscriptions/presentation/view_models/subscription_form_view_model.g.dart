// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the subscription form (`s-sub-form`), for a new subscription or an edit.
///
/// [serviceKey] names a catalogue service to pre-fill a new subscription from; null starts a
/// custom one. [original] is a saved subscription to edit instead, and wins over
/// [serviceKey]. No Flutter UI imports allowed here (AGENTS.md §4).

@ProviderFor(SubscriptionFormViewModel)
final subscriptionFormViewModelProvider = SubscriptionFormViewModelFamily._();

/// ViewModel for the subscription form (`s-sub-form`), for a new subscription or an edit.
///
/// [serviceKey] names a catalogue service to pre-fill a new subscription from; null starts a
/// custom one. [original] is a saved subscription to edit instead, and wins over
/// [serviceKey]. No Flutter UI imports allowed here (AGENTS.md §4).
final class SubscriptionFormViewModelProvider
    extends $NotifierProvider<SubscriptionFormViewModel, SubscriptionFormState> {
  /// ViewModel for the subscription form (`s-sub-form`), for a new subscription or an edit.
  ///
  /// [serviceKey] names a catalogue service to pre-fill a new subscription from; null starts a
  /// custom one. [original] is a saved subscription to edit instead, and wins over
  /// [serviceKey]. No Flutter UI imports allowed here (AGENTS.md §4).
  SubscriptionFormViewModelProvider._({
    required SubscriptionFormViewModelFamily super.from,
    required (String?, {Subscription? original}) super.argument,
  }) : super(
         retry: null,
         name: r'subscriptionFormViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$subscriptionFormViewModelHash();

  @override
  String toString() {
    return r'subscriptionFormViewModelProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  SubscriptionFormViewModel create() => SubscriptionFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionFormState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SubscriptionFormViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$subscriptionFormViewModelHash() => r'a502ab452aa46929e318c3f015c4906b8c3c205a';

/// ViewModel for the subscription form (`s-sub-form`), for a new subscription or an edit.
///
/// [serviceKey] names a catalogue service to pre-fill a new subscription from; null starts a
/// custom one. [original] is a saved subscription to edit instead, and wins over
/// [serviceKey]. No Flutter UI imports allowed here (AGENTS.md §4).

final class SubscriptionFormViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          SubscriptionFormViewModel,
          SubscriptionFormState,
          SubscriptionFormState,
          SubscriptionFormState,
          (String?, {Subscription? original})
        > {
  SubscriptionFormViewModelFamily._()
    : super(
        retry: null,
        name: r'subscriptionFormViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// ViewModel for the subscription form (`s-sub-form`), for a new subscription or an edit.
  ///
  /// [serviceKey] names a catalogue service to pre-fill a new subscription from; null starts a
  /// custom one. [original] is a saved subscription to edit instead, and wins over
  /// [serviceKey]. No Flutter UI imports allowed here (AGENTS.md §4).

  SubscriptionFormViewModelProvider call(String? serviceKey, {Subscription? original}) =>
      SubscriptionFormViewModelProvider._(argument: (serviceKey, original: original), from: this);

  @override
  String toString() => r'subscriptionFormViewModelProvider';
}

/// ViewModel for the subscription form (`s-sub-form`), for a new subscription or an edit.
///
/// [serviceKey] names a catalogue service to pre-fill a new subscription from; null starts a
/// custom one. [original] is a saved subscription to edit instead, and wins over
/// [serviceKey]. No Flutter UI imports allowed here (AGENTS.md §4).

abstract class _$SubscriptionFormViewModel extends $Notifier<SubscriptionFormState> {
  late final _$args = ref.$arg as (String?, {Subscription? original});
  String? get serviceKey => _$args.$1;
  Subscription? get original => _$args.original;

  SubscriptionFormState build(String? serviceKey, {Subscription? original});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SubscriptionFormState, SubscriptionFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SubscriptionFormState, SubscriptionFormState>,
              SubscriptionFormState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, original: _$args.original));
  }
}
