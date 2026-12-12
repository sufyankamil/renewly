// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_cleanup.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Removes scan images whose document is gone (issue #61).
///
/// Deleting a document here removes its images straight away. This catches the rest:
/// documents deleted on another device, documents removed when another account signed in,
/// and scans left behind if the app closed before the form was saved or cancelled. It runs
/// on app start, before any form is open, so it never removes a scan still being filled in.

@ProviderFor(ScanCleanup)
final scanCleanupProvider = ScanCleanupProvider._();

/// Removes scan images whose document is gone (issue #61).
///
/// Deleting a document here removes its images straight away. This catches the rest:
/// documents deleted on another device, documents removed when another account signed in,
/// and scans left behind if the app closed before the form was saved or cancelled. It runs
/// on app start, before any form is open, so it never removes a scan still being filled in.
final class ScanCleanupProvider extends $NotifierProvider<ScanCleanup, void> {
  /// Removes scan images whose document is gone (issue #61).
  ///
  /// Deleting a document here removes its images straight away. This catches the rest:
  /// documents deleted on another device, documents removed when another account signed in,
  /// and scans left behind if the app closed before the form was saved or cancelled. It runs
  /// on app start, before any form is open, so it never removes a scan still being filled in.
  ScanCleanupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scanCleanupProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scanCleanupHash();

  @$internal
  @override
  ScanCleanup create() => ScanCleanup();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$scanCleanupHash() => r'3a5542b563eaa1b30fbe3ad62ada78cecd2bdfb5';

/// Removes scan images whose document is gone (issue #61).
///
/// Deleting a document here removes its images straight away. This catches the rest:
/// documents deleted on another device, documents removed when another account signed in,
/// and scans left behind if the app closed before the form was saved or cancelled. It runs
/// on app start, before any form is open, so it never removes a scan still being filled in.

abstract class _$ScanCleanup extends $Notifier<void> {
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
