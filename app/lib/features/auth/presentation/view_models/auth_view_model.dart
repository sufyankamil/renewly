import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/auth/presentation/view_models/auth_state.dart';
import 'package:renewly/features/onboarding/data/preferences_onboarding_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_view_model.g.dart';

/// ViewModel for sign up / log in (`s-auth`). Checks the form, switches between the two
/// modes and calls [AuthRepository]. No Flutter UI imports allowed here (AGENTS.md §4).
@riverpod
class AuthViewModel extends _$AuthViewModel {
  @override
  AuthState build(AuthMode initialMode) => AuthState(mode: initialMode);

  /// Create account ↔ Log in. Clears field errors from the other mode.
  void toggleMode() =>
      state = AuthState(mode: state.mode == AuthMode.signUp ? AuthMode.logIn : AuthMode.signUp);

  /// Checks the form, then creates the account or logs in.
  Future<AuthOutcome> submit({required String email, required String password}) async {
    final emailError = isValidEmail(email) ? null : EmailError.invalid;
    // Only a new password has a length rule; an existing one is checked by the server.
    final passwordError = state.mode == AuthMode.signUp && password.length < minPasswordLength
        ? PasswordError.tooShort
        : null;
    state = state.copyWith(emailError: emailError, passwordError: passwordError);
    if (emailError != null || passwordError != null) return AuthOutcome.invalid;

    final repository = ref.read(authRepositoryProvider);
    return await _run(
      () => state.mode == AuthMode.signUp
          ? repository.signUp(email: email.trim(), password: password)
          : repository.logIn(email: email.trim(), password: password),
    );
  }

  /// Continue with Apple or Google.
  Future<AuthOutcome> continueWith(SocialProvider provider) =>
      _run(() => ref.read(authRepositoryProvider).continueWith(provider));

  Future<AuthOutcome> _run(Future<void> Function() call) async {
    try {
      await call();
    } on AuthUnavailableException {
      return AuthOutcome.unavailable;
    } on Object {
      return AuthOutcome.failed;
    }
    // Signed in: onboarding is done too, whichever way the user came in.
    try {
      await ref.read(onboardingRepositoryProvider).complete();
    } on Object {
      // The worst case is seeing onboarding once more.
    }
    return AuthOutcome.signedIn;
  }
}
