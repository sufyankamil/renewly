// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the document form (`s-review`): a new document added by hand, a new one
/// from [scanSource] (`s-scan`), or an edit of [original]. No Flutter UI imports allowed here
/// (AGENTS.md §4).

@ProviderFor(ItemFormViewModel)
final itemFormViewModelProvider = ItemFormViewModelFamily._();

/// ViewModel for the document form (`s-review`): a new document added by hand, a new one
/// from [scanSource] (`s-scan`), or an edit of [original]. No Flutter UI imports allowed here
/// (AGENTS.md §4).
final class ItemFormViewModelProvider extends $NotifierProvider<ItemFormViewModel, ItemFormState> {
  /// ViewModel for the document form (`s-review`): a new document added by hand, a new one
  /// from [scanSource] (`s-scan`), or an edit of [original]. No Flutter UI imports allowed here
  /// (AGENTS.md §4).
  ItemFormViewModelProvider._({
    required ItemFormViewModelFamily super.from,
    required ({Item? original, ScanSource? scanSource}) super.argument,
  }) : super(
         retry: null,
         name: r'itemFormViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$itemFormViewModelHash();

  @override
  String toString() {
    return r'itemFormViewModelProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  ItemFormViewModel create() => ItemFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ItemFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ItemFormState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ItemFormViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$itemFormViewModelHash() => r'c3104357a884d4461908fc4b035d272e26a9d7fe';

/// ViewModel for the document form (`s-review`): a new document added by hand, a new one
/// from [scanSource] (`s-scan`), or an edit of [original]. No Flutter UI imports allowed here
/// (AGENTS.md §4).

final class ItemFormViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          ItemFormViewModel,
          ItemFormState,
          ItemFormState,
          ItemFormState,
          ({Item? original, ScanSource? scanSource})
        > {
  ItemFormViewModelFamily._()
    : super(
        retry: null,
        name: r'itemFormViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// ViewModel for the document form (`s-review`): a new document added by hand, a new one
  /// from [scanSource] (`s-scan`), or an edit of [original]. No Flutter UI imports allowed here
  /// (AGENTS.md §4).

  ItemFormViewModelProvider call({Item? original, ScanSource? scanSource}) =>
      ItemFormViewModelProvider._(
        argument: (original: original, scanSource: scanSource),
        from: this,
      );

  @override
  String toString() => r'itemFormViewModelProvider';
}

/// ViewModel for the document form (`s-review`): a new document added by hand, a new one
/// from [scanSource] (`s-scan`), or an edit of [original]. No Flutter UI imports allowed here
/// (AGENTS.md §4).

abstract class _$ItemFormViewModel extends $Notifier<ItemFormState> {
  late final _$args = ref.$arg as ({Item? original, ScanSource? scanSource});
  Item? get original => _$args.original;
  ScanSource? get scanSource => _$args.scanSource;

  ItemFormState build({Item? original, ScanSource? scanSource});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ItemFormState, ItemFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ItemFormState, ItemFormState>,
              ItemFormState,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(original: _$args.original, scanSource: _$args.scanSource),
    );
  }
}
