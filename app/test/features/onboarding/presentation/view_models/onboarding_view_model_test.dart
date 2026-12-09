import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:renewly/features/onboarding/data/preferences_onboarding_repository.dart';
import 'package:renewly/features/onboarding/domain/onboarding_repository.dart';
import 'package:renewly/features/onboarding/presentation/view_models/onboarding_view_model.dart';

class _MockOnboardingRepository extends Mock implements OnboardingRepository;

void main() {
  late _MockOnboardingRepository repository;

  setUp(() => repository = _MockOnboardingRepository());

  ProviderContainer create() => ProviderContainer.test(
    overrides: [onboardingRepositoryProvider.overrideWithValue(repository)],
  )..listen(onboardingViewModelProvider, (_, _) {});

  test('starts on the first slide and follows swipes, within the three slides', () {
    final container = create();
    final viewModel = container.read(onboardingViewModelProvider.notifier);
    expect(container.read(onboardingViewModelProvider), 0);

    viewModel.showSlide(2);
    expect(container.read(onboardingViewModelProvider), 2);
    viewModel.showSlide(5);
    expect(container.read(onboardingViewModelProvider), 2);
  });

  test('finish remembers that onboarding is done', () async {
    when(() => repository.complete()).thenAnswer((_) async {});

    await create().read(onboardingViewModelProvider.notifier).finish();

    verify(() => repository.complete()).called(1);
  });

  test('finish never throws when the flag cannot be saved', () async {
    when(() => repository.complete()).thenThrow(Exception('disk full'));

    await expectLater(create().read(onboardingViewModelProvider.notifier).finish(), completes);
  });
}
