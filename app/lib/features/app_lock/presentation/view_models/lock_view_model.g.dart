// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lock_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the lock screen and the app switcher cover (`s-lock`, issue #76). No
/// Flutter UI imports allowed here (AGENTS.md §4).

@ProviderFor(LockViewModel)
final lockViewModelProvider = LockViewModelProvider._();

/// ViewModel for the lock screen and the app switcher cover (`s-lock`, issue #76). No
/// Flutter UI imports allowed here (AGENTS.md §4).
final class LockViewModelProvider extends $NotifierProvider<LockViewModel, AppLockState> {
  /// ViewModel for the lock screen and the app switcher cover (`s-lock`, issue #76). No
  /// Flutter UI imports allowed here (AGENTS.md §4).
  LockViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lockViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lockViewModelHash();

  @$internal
  @override
  LockViewModel create() => LockViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLockState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLockState>(value),
    );
  }
}

String _$lockViewModelHash() => r'9e09a882322c418a30bb642e23780346d5627753';

/// ViewModel for the lock screen and the app switcher cover (`s-lock`, issue #76). No
/// Flutter UI imports allowed here (AGENTS.md §4).

abstract class _$LockViewModel extends $Notifier<AppLockState> {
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

/// Face, fingerprint or passcode, so the lock screen names the one this phone uses.

@ProviderFor(unlockMethod)
final unlockMethodProvider = UnlockMethodProvider._();

/// Face, fingerprint or passcode, so the lock screen names the one this phone uses.

final class UnlockMethodProvider
    extends $FunctionalProvider<AsyncValue<UnlockMethod>, UnlockMethod, FutureOr<UnlockMethod>>
    with $FutureModifier<UnlockMethod>, $FutureProvider<UnlockMethod> {
  /// Face, fingerprint or passcode, so the lock screen names the one this phone uses.
  UnlockMethodProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unlockMethodProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unlockMethodHash();

  @$internal
  @override
  $FutureProviderElement<UnlockMethod> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<UnlockMethod> create(Ref ref) {
    return unlockMethod(ref);
  }
}

String _$unlockMethodHash() => r'51f1e0c197229959535c1ac8dba3af5da2511ed6';
