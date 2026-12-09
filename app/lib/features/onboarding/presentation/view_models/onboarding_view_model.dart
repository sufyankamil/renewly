import 'package:renewly/features/onboarding/data/preferences_onboarding_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_view_model.g.dart';

/// ViewModel for onboarding (`s-onboard`). The state is the slide on show. No Flutter UI
/// imports allowed here (AGENTS.md §4).
@riverpod
class OnboardingViewModel extends _$OnboardingViewModel {
  /// How many slides there are: Track, Get reminded, Private by default.
  static const slideCount = 3;

  @override
  int build() => 0;

  void showSlide(int index) => state = index.clamp(0, slideCount - 1);

  /// Remembers that onboarding is done, so the next launch opens Home. A failed write is
  /// ignored: the worst case is seeing onboarding once more.
  Future<void> finish() async {
    try {
      await ref.read(onboardingRepositoryProvider).complete();
    } on Object {
      // See above.
    }
  }
}
