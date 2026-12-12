// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_pages_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the full-screen scan viewer, opened from the document detail screen
/// (`s-doc-detail`, "tap to view full"). Its state is the document's page images in order.

@ProviderFor(ScanPagesViewModel)
final scanPagesViewModelProvider = ScanPagesViewModelFamily._();

/// ViewModel for the full-screen scan viewer, opened from the document detail screen
/// (`s-doc-detail`, "tap to view full"). Its state is the document's page images in order.
final class ScanPagesViewModelProvider
    extends $AsyncNotifierProvider<ScanPagesViewModel, List<String>> {
  /// ViewModel for the full-screen scan viewer, opened from the document detail screen
  /// (`s-doc-detail`, "tap to view full"). Its state is the document's page images in order.
  ScanPagesViewModelProvider._({
    required ScanPagesViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'scanPagesViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$scanPagesViewModelHash();

  @override
  String toString() {
    return r'scanPagesViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ScanPagesViewModel create() => ScanPagesViewModel();

  @override
  bool operator ==(Object other) {
    return other is ScanPagesViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$scanPagesViewModelHash() => r'1b8ae539b3da00e199b40332ca2afdcf9059c37d';

/// ViewModel for the full-screen scan viewer, opened from the document detail screen
/// (`s-doc-detail`, "tap to view full"). Its state is the document's page images in order.

final class ScanPagesViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          ScanPagesViewModel,
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>,
          String
        > {
  ScanPagesViewModelFamily._()
    : super(
        retry: null,
        name: r'scanPagesViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// ViewModel for the full-screen scan viewer, opened from the document detail screen
  /// (`s-doc-detail`, "tap to view full"). Its state is the document's page images in order.

  ScanPagesViewModelProvider call(String id) =>
      ScanPagesViewModelProvider._(argument: id, from: this);

  @override
  String toString() => r'scanPagesViewModelProvider';
}

/// ViewModel for the full-screen scan viewer, opened from the document detail screen
/// (`s-doc-detail`, "tap to view full"). Its state is the document's page images in order.

abstract class _$ScanPagesViewModel extends $AsyncNotifier<List<String>> {
  late final _$args = ref.$arg as String;
  String get id => _$args;

  FutureOr<List<String>> build(String id);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<String>>, List<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<String>>, List<String>>,
              AsyncValue<List<String>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
