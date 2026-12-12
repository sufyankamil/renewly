// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_lock_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// App lock (issue #76): asks for Face ID, Touch ID, fingerprint or the device passcode on
/// a cold start and when coming back after [AppLockPolicy.grace]. The switch is kept on this
/// device only and never syncs.

@ProviderFor(AppLockController)
final appLockControllerProvider = AppLockControllerProvider._();

/// App lock (issue #76): asks for Face ID, Touch ID, fingerprint or the device passcode on
/// a cold start and when coming back after [AppLockPolicy.grace]. The switch is kept on this
/// device only and never syncs.
final class AppLockControllerProvider extends $NotifierProvider<AppLockController, AppLockState> {
  /// App lock (issue #76): asks for Face ID, Touch ID, fingerprint or the device passcode on
  /// a cold start and when coming back after [AppLockPolicy.grace]. The switch is kept on this
  /// device only and never syncs.
  AppLockControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLockControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLockControllerHash();

  @$internal
  @override
  AppLockController create() => AppLockController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLockState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLockState>(value),
    );
  }
}

String _$appLockControllerHash() => r'd1e2572b6da4a22ab6e8ded6cc88edcc098569e8';

/// App lock (issue #76): asks for Face ID, Touch ID, fingerprint or the device passcode on
/// a cold start and when coming back after [AppLockPolicy.grace]. The switch is kept on this
/// device only and never syncs.

abstract class _$AppLockController extends $Notifier<AppLockState> {
  AppLockState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppLockState, AppLockState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppLockState, AppLockState>,
              AppLockState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether App lock is on. Changes only when the switch does, not on every lock or cover.

@ProviderFor(appLockEnabled)
final appLockEnabledProvider = AppLockEnabledProvider._();

/// Whether App lock is on. Changes only when the switch does, not on every lock or cover.

final class AppLockEnabledProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether App lock is on. Changes only when the switch does, not on every lock or cover.
  AppLockEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLockEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLockEnabledHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return appLockEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }
}

String _$appLockEnabledHash() => r'8c0283b7e80a536411f3fa3bea37b4bf51ad8657';
