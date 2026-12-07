// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drift_due_item_repository.dart';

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

String _$dueItemRepositoryHash() => r'a9a63c45a6f930cafffa8c1ada1382b24542b8b5';
