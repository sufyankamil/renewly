// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_join_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for Join a family (`s-family-join`): looks the code up as soon as it has 8
/// characters, shows who's in the family, then joins.

@ProviderFor(FamilyJoinViewModel)
final familyJoinViewModelProvider = FamilyJoinViewModelProvider._();

/// ViewModel for Join a family (`s-family-join`): looks the code up as soon as it has 8
/// characters, shows who's in the family, then joins.
final class FamilyJoinViewModelProvider
    extends $NotifierProvider<FamilyJoinViewModel, FamilyJoinState> {
  /// ViewModel for Join a family (`s-family-join`): looks the code up as soon as it has 8
  /// characters, shows who's in the family, then joins.
  FamilyJoinViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'familyJoinViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$familyJoinViewModelHash();

  @$internal
  @override
  FamilyJoinViewModel create() => FamilyJoinViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FamilyJoinState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FamilyJoinState>(value),
    );
  }
}

String _$familyJoinViewModelHash() => r'ef81596ed63692f1c878f994e37fb703bc41b240';

/// ViewModel for Join a family (`s-family-join`): looks the code up as soon as it has 8
/// characters, shows who's in the family, then joins.

abstract class _$FamilyJoinViewModel extends $Notifier<FamilyJoinState> {
  FamilyJoinState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FamilyJoinState, FamilyJoinState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FamilyJoinState, FamilyJoinState>,
              FamilyJoinState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
