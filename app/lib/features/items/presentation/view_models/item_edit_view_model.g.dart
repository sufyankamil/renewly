// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_edit_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Loads the document that the edit screen starts from, once, so a change from elsewhere
/// (sync) doesn't overwrite what the user is typing. Null means it doesn't exist.

@ProviderFor(ItemEditViewModel)
final itemEditViewModelProvider = ItemEditViewModelFamily._();

/// Loads the document that the edit screen starts from, once, so a change from elsewhere
/// (sync) doesn't overwrite what the user is typing. Null means it doesn't exist.
final class ItemEditViewModelProvider extends $AsyncNotifierProvider<ItemEditViewModel, Item?> {
  /// Loads the document that the edit screen starts from, once, so a change from elsewhere
  /// (sync) doesn't overwrite what the user is typing. Null means it doesn't exist.
  ItemEditViewModelProvider._({
    required ItemEditViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'itemEditViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$itemEditViewModelHash();

  @override
  String toString() {
    return r'itemEditViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ItemEditViewModel create() => ItemEditViewModel();

  @override
  bool operator ==(Object other) {
    return other is ItemEditViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$itemEditViewModelHash() => r'99c7920facf1f1c300044f1b77b9ea67c3a709a8';

/// Loads the document that the edit screen starts from, once, so a change from elsewhere
/// (sync) doesn't overwrite what the user is typing. Null means it doesn't exist.

final class ItemEditViewModelFamily extends $Family
    with
        $ClassFamilyOverride<ItemEditViewModel, AsyncValue<Item?>, Item?, FutureOr<Item?>, String> {
  ItemEditViewModelFamily._()
    : super(
        retry: null,
        name: r'itemEditViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Loads the document that the edit screen starts from, once, so a change from elsewhere
  /// (sync) doesn't overwrite what the user is typing. Null means it doesn't exist.

  ItemEditViewModelProvider call(String id) =>
      ItemEditViewModelProvider._(argument: id, from: this);

  @override
  String toString() => r'itemEditViewModelProvider';
}

/// Loads the document that the edit screen starts from, once, so a change from elsewhere
/// (sync) doesn't overwrite what the user is typing. Null means it doesn't exist.

abstract class _$ItemEditViewModel extends $AsyncNotifier<Item?> {
  late final _$args = ref.$arg as String;
  String get id => _$args;

  FutureOr<Item?> build(String id);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Item?>, Item?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Item?>, Item?>,
              AsyncValue<Item?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
