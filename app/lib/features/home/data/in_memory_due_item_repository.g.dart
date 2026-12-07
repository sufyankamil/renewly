// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'in_memory_due_item_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dueItemRepository)
final dueItemRepositoryProvider = DueItemRepositoryProvider._();

final class DueItemRepositoryProvider
    extends $FunctionalProvider<DueItemRepository, DueItemRepository, DueItemRepository>
    with $Provider<DueItemRepository> {
  DueItemRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dueItemRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dueItemRepositoryHash();

  @$internal
  @override
  $ProviderElement<DueItemRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DueItemRepository create(Ref ref) {
    return dueItemRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DueItemRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DueItemRepository>(value),
    );
  }
}

String _$dueItemRepositoryHash() => r'310026b4c225a5622926c3bc63ef58e6ff9dcf24';
