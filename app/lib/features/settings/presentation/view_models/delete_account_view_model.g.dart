// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_account_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the Delete account screen (`s-delete-account`, #105). It shows what deleting
/// costs and offers what to do instead, before the user decides. No Flutter UI imports allowed
/// here (AGENTS.md §4).

@ProviderFor(DeleteAccountViewModel)
final deleteAccountViewModelProvider = DeleteAccountViewModelProvider._();

/// ViewModel for the Delete account screen (`s-delete-account`, #105). It shows what deleting
/// costs and offers what to do instead, before the user decides. No Flutter UI imports allowed
/// here (AGENTS.md §4).
final class DeleteAccountViewModelProvider
    extends $StreamNotifierProvider<DeleteAccountViewModel, DeleteAccountState> {
  /// ViewModel for the Delete account screen (`s-delete-account`, #105). It shows what deleting
  /// costs and offers what to do instead, before the user decides. No Flutter UI imports allowed
  /// here (AGENTS.md §4).
  DeleteAccountViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteAccountViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteAccountViewModelHash();

  @$internal
  @override
  DeleteAccountViewModel create() => DeleteAccountViewModel();
}

String _$deleteAccountViewModelHash() => r'86229da6a75a0b8402cdca0aff307273027af7df';

/// ViewModel for the Delete account screen (`s-delete-account`, #105). It shows what deleting
/// costs and offers what to do instead, before the user decides. No Flutter UI imports allowed
/// here (AGENTS.md §4).

abstract class _$DeleteAccountViewModel extends $StreamNotifier<DeleteAccountState> {
  Stream<DeleteAccountState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<DeleteAccountState>, DeleteAccountState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<DeleteAccountState>, DeleteAccountState>,
              AsyncValue<DeleteAccountState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
