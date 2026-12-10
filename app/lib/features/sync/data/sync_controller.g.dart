// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The server side of sync, or null when this build has no Supabase project.

@ProviderFor(syncRemote)
final syncRemoteProvider = SyncRemoteProvider._();

/// The server side of sync, or null when this build has no Supabase project.

final class SyncRemoteProvider extends $FunctionalProvider<SyncRemote?, SyncRemote?, SyncRemote?>
    with $Provider<SyncRemote?> {
  /// The server side of sync, or null when this build has no Supabase project.
  SyncRemoteProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncRemoteProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncRemoteHash();

  @$internal
  @override
  $ProviderElement<SyncRemote?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncRemote? create(Ref ref) {
    return syncRemote(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncRemote? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncRemote?>(value),
    );
  }
}

String _$syncRemoteHash() => r'aa08cf87576c5ebfcb24fba73f7347cb1daf2477';

/// Runs [SyncEngine] while someone is signed in: right after sign-in and app start, shortly
/// after local changes, and when the app comes back to the foreground (`RenewlyApp` calls
/// [syncNow]). Signed out or offline, the app keeps working on the device alone.

@ProviderFor(SyncController)
final syncControllerProvider = SyncControllerProvider._();

/// Runs [SyncEngine] while someone is signed in: right after sign-in and app start, shortly
/// after local changes, and when the app comes back to the foreground (`RenewlyApp` calls
/// [syncNow]). Signed out or offline, the app keeps working on the device alone.
final class SyncControllerProvider extends $NotifierProvider<SyncController, SyncStatus> {
  /// Runs [SyncEngine] while someone is signed in: right after sign-in and app start, shortly
  /// after local changes, and when the app comes back to the foreground (`RenewlyApp` calls
  /// [syncNow]). Signed out or offline, the app keeps working on the device alone.
  SyncControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncControllerHash();

  @$internal
  @override
  SyncController create() => SyncController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncStatus value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<SyncStatus>(value));
  }
}

String _$syncControllerHash() => r'a7f7bbd7c7cbda44359e159503721a949f070c5d';

/// Runs [SyncEngine] while someone is signed in: right after sign-in and app start, shortly
/// after local changes, and when the app comes back to the foreground (`RenewlyApp` calls
/// [syncNow]). Signed out or offline, the app keeps working on the device alone.

abstract class _$SyncController extends $Notifier<SyncStatus> {
  SyncStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SyncStatus, SyncStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SyncStatus, SyncStatus>,
              SyncStatus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
