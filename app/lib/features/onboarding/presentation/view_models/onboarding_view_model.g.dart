// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for onboarding (`s-onboard`). The state is the slide on show. No Flutter UI
/// imports allowed here (AGENTS.md §4).

@ProviderFor(OnboardingViewModel)
final onboardingViewModelProvider = OnboardingViewModelProvider._();

/// ViewModel for onboarding (`s-onboard`). The state is the slide on show. No Flutter UI
/// imports allowed here (AGENTS.md §4).
final class OnboardingViewModelProvider extends $NotifierProvider<OnboardingViewModel, int> {
  /// ViewModel for onboarding (`s-onboard`). The state is the slide on show. No Flutter UI
  /// imports allowed here (AGENTS.md §4).
  OnboardingViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingViewModelHash();

  @$internal
  @override
  OnboardingViewModel create() => OnboardingViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<int>(value));
  }
}

String _$onboardingViewModelHash() => r'3262c62a79531eeb13e008c3803b3dc99a2b4338';

/// ViewModel for onboarding (`s-onboard`). The state is the slide on show. No Flutter UI
/// imports allowed here (AGENTS.md §4).

abstract class _$OnboardingViewModel extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<int, int>, int, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
