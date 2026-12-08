// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the Vault tab (`s-vault`). No Flutter UI imports allowed here (AGENTS.md §4).

@ProviderFor(VaultViewModel)
final vaultViewModelProvider = VaultViewModelProvider._();

/// ViewModel for the Vault tab (`s-vault`). No Flutter UI imports allowed here (AGENTS.md §4).
final class VaultViewModelProvider extends $StreamNotifierProvider<VaultViewModel, VaultState> {
  /// ViewModel for the Vault tab (`s-vault`). No Flutter UI imports allowed here (AGENTS.md §4).
  VaultViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vaultViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vaultViewModelHash();

  @$internal
  @override
  VaultViewModel create() => VaultViewModel();
}

String _$vaultViewModelHash() => r'29bbbefb4bfe2d11ac549d03df7dd475ea2be259';

/// ViewModel for the Vault tab (`s-vault`). No Flutter UI imports allowed here (AGENTS.md §4).

abstract class _$VaultViewModel extends $StreamNotifier<VaultState> {
  Stream<VaultState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<VaultState>, VaultState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<VaultState>, VaultState>,
              AsyncValue<VaultState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
