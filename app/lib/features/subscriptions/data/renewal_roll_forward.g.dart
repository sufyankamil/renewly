// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'renewal_roll_forward.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Rolls every active subscription's dates forward once they pass (issue #29).
///
/// Runs on app start and whenever the app returns to the foreground. Each changed
/// subscription is saved through the repository like any other edit, so it syncs, and Home
/// and the reminders update from the drift stream.

@ProviderFor(RenewalRollForward)
final renewalRollForwardProvider = RenewalRollForwardProvider._();

/// Rolls every active subscription's dates forward once they pass (issue #29).
///
/// Runs on app start and whenever the app returns to the foreground. Each changed
/// subscription is saved through the repository like any other edit, so it syncs, and Home
/// and the reminders update from the drift stream.
final class RenewalRollForwardProvider extends $NotifierProvider<RenewalRollForward, void> {
  /// Rolls every active subscription's dates forward once they pass (issue #29).
  ///
  /// Runs on app start and whenever the app returns to the foreground. Each changed
  /// subscription is saved through the repository like any other edit, so it syncs, and Home
  /// and the reminders update from the drift stream.
  RenewalRollForwardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'renewalRollForwardProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$renewalRollForwardHash();

  @$internal
  @override
  RenewalRollForward create() => RenewalRollForward();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$renewalRollForwardHash() => r'1e82d45d482c386a374d19eaf7ac771984910008';

/// Rolls every active subscription's dates forward once they pass (issue #29).
///
/// Runs on app start and whenever the app returns to the foreground. Each changed
/// subscription is saved through the repository like any other edit, so it syncs, and Home
/// and the reminders update from the drift stream.

abstract class _$RenewalRollForward extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
