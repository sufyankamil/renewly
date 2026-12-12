// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where backups go on this platform, or null where there is none (desktop, web).

@ProviderFor(backupService)
final backupServiceProvider = BackupServiceProvider._();

/// Where backups go on this platform, or null where there is none (desktop, web).

final class BackupServiceProvider
    extends $FunctionalProvider<BackupService?, BackupService?, BackupService?>
    with $Provider<BackupService?> {
  /// Where backups go on this platform, or null where there is none (desktop, web).
  BackupServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupServiceHash();

  @$internal
  @override
  $ProviderElement<BackupService?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackupService? create(Ref ref) {
    return backupService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupService? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupService?>(value),
    );
  }
}

String _$backupServiceHash() => r'1a6f2bf6c39b3f89b7a87c0181d116ecc8984f58';
