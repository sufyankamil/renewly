// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_detail_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the document detail screen (`s-doc-detail`). Emits null when the document
/// doesn't exist, for example after it was deleted.

@ProviderFor(ItemDetailViewModel)
final itemDetailViewModelProvider = ItemDetailViewModelFamily._();

/// ViewModel for the document detail screen (`s-doc-detail`). Emits null when the document
/// doesn't exist, for example after it was deleted.
final class ItemDetailViewModelProvider
    extends $StreamNotifierProvider<ItemDetailViewModel, ItemDetailState?> {
  /// ViewModel for the document detail screen (`s-doc-detail`). Emits null when the document
  /// doesn't exist, for example after it was deleted.
  ItemDetailViewModelProvider._({
    required ItemDetailViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'itemDetailViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$itemDetailViewModelHash();

  @override
  String toString() {
    return r'itemDetailViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ItemDetailViewModel create() => ItemDetailViewModel();

  @override
  bool operator ==(Object other) {
    return other is ItemDetailViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$itemDetailViewModelHash() => r'd523a6fd01e3df087f0eb40e65b9f67348226bbc';

/// ViewModel for the document detail screen (`s-doc-detail`). Emits null when the document
/// doesn't exist, for example after it was deleted.

final class ItemDetailViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          ItemDetailViewModel,
          AsyncValue<ItemDetailState?>,
          ItemDetailState?,
          Stream<ItemDetailState?>,
          String
        > {
  ItemDetailViewModelFamily._()
    : super(
        retry: null,
        name: r'itemDetailViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// ViewModel for the document detail screen (`s-doc-detail`). Emits null when the document
  /// doesn't exist, for example after it was deleted.

  ItemDetailViewModelProvider call(String id) =>
      ItemDetailViewModelProvider._(argument: id, from: this);

  @override
  String toString() => r'itemDetailViewModelProvider';
}

/// ViewModel for the document detail screen (`s-doc-detail`). Emits null when the document
/// doesn't exist, for example after it was deleted.

abstract class _$ItemDetailViewModel extends $StreamNotifier<ItemDetailState?> {
  late final _$args = ref.$arg as String;
  String get id => _$args;

  Stream<ItemDetailState?> build(String id);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ItemDetailState?>, ItemDetailState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ItemDetailState?>, ItemDetailState?>,
              AsyncValue<ItemDetailState?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
