// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supabase_family_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(familyRepository)
final familyRepositoryProvider = FamilyRepositoryProvider._();

final class FamilyRepositoryProvider
    extends $FunctionalProvider<FamilyRepository, FamilyRepository, FamilyRepository>
    with $Provider<FamilyRepository> {
  FamilyRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'familyRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$familyRepositoryHash();

  @$internal
  @override
  $ProviderElement<FamilyRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FamilyRepository create(Ref ref) {
    return familyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FamilyRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FamilyRepository>(value),
    );
  }
}

String _$familyRepositoryHash() => r'149e56683712883a60ba8dbba2fab6921c25e842';

/// The signed-in user's family, from the device's copy; null when signed out or not in one.

@ProviderFor(currentFamily)
final currentFamilyProvider = CurrentFamilyProvider._();

/// The signed-in user's family, from the device's copy; null when signed out or not in one.

final class CurrentFamilyProvider
    extends $FunctionalProvider<AsyncValue<Family?>, Family?, Stream<Family?>>
    with $FutureModifier<Family?>, $StreamProvider<Family?> {
  /// The signed-in user's family, from the device's copy; null when signed out or not in one.
  CurrentFamilyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentFamilyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentFamilyHash();

  @$internal
  @override
  $StreamProviderElement<Family?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Family?> create(Ref ref) {
    return currentFamily(ref);
  }
}

String _$currentFamilyHash() => r'62d1f13a4a2b616e376a7190c160e1b0554dbcef';
