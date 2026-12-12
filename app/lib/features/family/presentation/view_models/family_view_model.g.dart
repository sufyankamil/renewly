// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the Family screen (`s-family`): no family yet (create or join), or the
/// members with invite, remove and leave.

@ProviderFor(FamilyViewModel)
final familyViewModelProvider = FamilyViewModelProvider._();

/// ViewModel for the Family screen (`s-family`): no family yet (create or join), or the
/// members with invite, remove and leave.
final class FamilyViewModelProvider extends $StreamNotifierProvider<FamilyViewModel, FamilyState> {
  /// ViewModel for the Family screen (`s-family`): no family yet (create or join), or the
  /// members with invite, remove and leave.
  FamilyViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'familyViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$familyViewModelHash();

  @$internal
  @override
  FamilyViewModel create() => FamilyViewModel();
}

String _$familyViewModelHash() => r'c7df3d9e7dbdc45a3b8fe4000d361e89f6d27cbf';

/// ViewModel for the Family screen (`s-family`): no family yet (create or join), or the
/// members with invite, remove and leave.

abstract class _$FamilyViewModel extends $StreamNotifier<FamilyState> {
  Stream<FamilyState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<FamilyState>, FamilyState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<FamilyState>, FamilyState>,
              AsyncValue<FamilyState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
