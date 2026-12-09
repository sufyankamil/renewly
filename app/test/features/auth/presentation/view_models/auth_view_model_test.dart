import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/auth/presentation/view_models/auth_state.dart';
import 'package:renewly/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:renewly/features/onboarding/data/preferences_onboarding_repository.dart';

import '../../../../helpers/notifications.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository repository;
  late InMemoryDevicePreferences prefs;

  setUpAll(() => registerFallbackValue(SocialProvider.google));

  setUp(() {
    repository = _MockAuthRepository();
    prefs = InMemoryDevicePreferences();
  });

  ProviderContainer create({AuthRepository? auth}) => ProviderContainer.test(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth ?? repository),
      devicePreferencesProvider.overrideWithValue(prefs),
    ],
  );

  AuthViewModel viewModel(ProviderContainer c, AuthMode mode) {
    c.listen(authViewModelProvider(mode), (_, _) {});
    return c.read(authViewModelProvider(mode).notifier);
  }

  test('opens in the mode it was given and toggles', () {
    final c = create();
    final vm = viewModel(c, AuthMode.logIn);
    expect(c.read(authViewModelProvider(AuthMode.logIn)).mode, AuthMode.logIn);

    vm.toggleMode();
    expect(c.read(authViewModelProvider(AuthMode.logIn)).mode, AuthMode.signUp);
  });

  test('sign up checks the email and password length before calling the repository', () async {
    final c = create();
    final vm = viewModel(c, AuthMode.signUp);

    final outcome = await vm.submit(email: 'nope', password: 'short');

    expect(outcome, AuthOutcome.invalid);
    final state = c.read(authViewModelProvider(AuthMode.signUp));
    expect(state.emailError, EmailError.invalid);
    expect(state.passwordError, PasswordError.tooShort);
    verifyZeroInteractions(repository);
  });

  test('log in has no length rule for the password', () async {
    when(
      () => repository.logIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    final c = create();
    final vm = viewModel(c, AuthMode.logIn);

    final outcome = await vm.submit(email: ' me@mail.org ', password: 'abc');

    expect(outcome, AuthOutcome.signedIn);
    verify(() => repository.logIn(email: 'me@mail.org', password: 'abc')).called(1);
  });

  test('signing in also finishes onboarding', () async {
    when(
      () => repository.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    final c = create();

    final outcome = await viewModel(
      c,
      AuthMode.signUp,
    ).submit(email: 'me@mail.org', password: 'long enough');

    expect(outcome, AuthOutcome.signedIn);
    expect(prefs.values[PreferencesOnboardingRepository.key], isTrue);
  });

  test('says when accounts are not available yet, and when signing in fails', () async {
    final unavailable = create(auth: const UnavailableAuthRepository());
    expect(
      await viewModel(unavailable, AuthMode.logIn).continueWith(SocialProvider.apple),
      AuthOutcome.unavailable,
    );

    when(() => repository.continueWith(any())).thenThrow(Exception('network'));
    expect(
      await viewModel(create(), AuthMode.logIn).continueWith(SocialProvider.google),
      AuthOutcome.failed,
    );
    expect(prefs.values[PreferencesOnboardingRepository.key], isNull);
  });
}
