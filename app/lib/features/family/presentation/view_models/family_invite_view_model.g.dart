// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_invite_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FamilyInviteViewModel)
final familyInviteViewModelProvider = FamilyInviteViewModelProvider._();

final class FamilyInviteViewModelProvider
    extends $AsyncNotifierProvider<FamilyInviteViewModel, FamilyInvite> {
  FamilyInviteViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'familyInviteViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$familyInviteViewModelHash();

  @$internal
  @override
  FamilyInviteViewModel create() => FamilyInviteViewModel();
}

String _$familyInviteViewModelHash() => r'ddb1ec8215f6f18895c5a1396d7f0640d25322a5';

abstract class _$FamilyInviteViewModel extends $AsyncNotifier<FamilyInvite> {
  FutureOr<FamilyInvite> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<FamilyInvite>, FamilyInvite>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<FamilyInvite>, FamilyInvite>,
              AsyncValue<FamilyInvite>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
