// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(backupFolders)
final backupFoldersProvider = BackupFoldersProvider._();

final class BackupFoldersProvider
    extends $FunctionalProvider<BackupFolders, BackupFolders, BackupFolders>
    with $Provider<BackupFolders> {
  BackupFoldersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupFoldersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupFoldersHash();

  @$internal
  @override
  $ProviderElement<BackupFolders> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackupFolders create(Ref ref) {
    return backupFolders(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupFolders value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupFolders>(value),
    );
  }
}

String _$backupFoldersHash() => r'3894da892e8e8b89f794025a2f3caf3e639a9b09';

/// Backs up to and restores from the user's own cloud (issue #65): on request from Settings,
/// and about once a day by itself when the user turned that on. Backup needs an account
/// (AGENTS.md §1), so it is available only while someone is signed in.
///
/// Every action throws [BackupException]; Settings says what went wrong. Nothing is logged.

@ProviderFor(BackupController)
final backupControllerProvider = BackupControllerProvider._();

/// Backs up to and restores from the user's own cloud (issue #65): on request from Settings,
/// and about once a day by itself when the user turned that on. Backup needs an account
/// (AGENTS.md §1), so it is available only while someone is signed in.
///
/// Every action throws [BackupException]; Settings says what went wrong. Nothing is logged.
final class BackupControllerProvider extends $NotifierProvider<BackupController, BackupStatus> {
  /// Backs up to and restores from the user's own cloud (issue #65): on request from Settings,
  /// and about once a day by itself when the user turned that on. Backup needs an account
  /// (AGENTS.md §1), so it is available only while someone is signed in.
  ///
  /// Every action throws [BackupException]; Settings says what went wrong. Nothing is logged.
  BackupControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupControllerHash();

  @$internal
  @override
  BackupController create() => BackupController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupStatus>(value),
    );
  }
}

String _$backupControllerHash() => r'1741a871156fd2ea2d521394cb90f5eb1714d3b0';

/// Backs up to and restores from the user's own cloud (issue #65): on request from Settings,
/// and about once a day by itself when the user turned that on. Backup needs an account
/// (AGENTS.md §1), so it is available only while someone is signed in.
///
/// Every action throws [BackupException]; Settings says what went wrong. Nothing is logged.

abstract class _$BackupController extends $Notifier<BackupStatus> {
  BackupStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BackupStatus, BackupStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BackupStatus, BackupStatus>,
              BackupStatus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
