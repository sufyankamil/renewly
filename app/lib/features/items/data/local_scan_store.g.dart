// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_scan_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where scans live on this device. Override in tests.

@ProviderFor(scanStore)
final scanStoreProvider = ScanStoreProvider._();

/// Where scans live on this device. Override in tests.

final class ScanStoreProvider extends $FunctionalProvider<ScanStore, ScanStore, ScanStore>
    with $Provider<ScanStore> {
  /// Where scans live on this device. Override in tests.
  ScanStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scanStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scanStoreHash();

  @$internal
  @override
  $ProviderElement<ScanStore> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  ScanStore create(Ref ref) {
    return scanStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScanStore value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<ScanStore>(value));
  }
}

String _$scanStoreHash() => r'fe831e6262ef36f5752e98dfc01150eb0323c7cd';
