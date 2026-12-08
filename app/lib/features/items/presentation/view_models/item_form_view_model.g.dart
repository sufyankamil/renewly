// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the document form (`s-review`), for a new document added by hand or an edit
/// of [original]. No Flutter UI imports allowed here (AGENTS.md §4).

@ProviderFor(ItemFormViewModel)
final itemFormViewModelProvider = ItemFormViewModelFamily._();

/// ViewModel for the document form (`s-review`), for a new document added by hand or an edit
/// of [original]. No Flutter UI imports allowed here (AGENTS.md §4).
final class ItemFormViewModelProvider extends $NotifierProvider<ItemFormViewModel, ItemFormState> {
  /// ViewModel for the document form (`s-review`), for a new document added by hand or an edit
  /// of [original]. No Flutter UI imports allowed here (AGENTS.md §4).
  ItemFormViewModelProvider._({
    required ItemFormViewModelFamily super.from,
    required Item? super.argument,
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
        '($argument)';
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

String _$itemFormViewModelHash() => r'14b9a6eefa3b7abf225d49c29dc70e68c89af1ee';

/// ViewModel for the document form (`s-review`), for a new document added by hand or an edit
/// of [original]. No Flutter UI imports allowed here (AGENTS.md §4).

final class ItemFormViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          ItemFormViewModel,
          ItemFormState,
          ItemFormState,
          ItemFormState,
          Item?
        > {
  ItemFormViewModelFamily._()
    : super(
        retry: null,
        name: r'itemFormViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// ViewModel for the document form (`s-review`), for a new document added by hand or an edit
  /// of [original]. No Flutter UI imports allowed here (AGENTS.md §4).

  ItemFormViewModelProvider call({Item? original}) =>
      ItemFormViewModelProvider._(argument: original, from: this);

  @override
  String toString() => r'itemFormViewModelProvider';
}

/// ViewModel for the document form (`s-review`), for a new document added by hand or an edit
/// of [original]. No Flutter UI imports allowed here (AGENTS.md §4).

abstract class _$ItemFormViewModel extends $Notifier<ItemFormState> {
  late final _$args = ref.$arg as Item?;
  Item? get original => _$args;

  ItemFormState build({Item? original});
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
    return element.handleCreate(ref, () => build(original: _$args));
  }
}
