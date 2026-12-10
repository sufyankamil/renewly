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
    if (state.mode == AuthMode.logIn) {
      return await _run(() => repository.logIn(email: email.trim(), password: password));
    }
    var result = SignUpResult.signedIn;
    final outcome = await _run(
      () async => result = await repository.signUp(email: email.trim(), password: password),
    );
    if (outcome != AuthOutcome.signedIn || result == SignUpResult.signedIn) return outcome;
    // Created, but the email must be confirmed first: the next step is logging in.
    state = const AuthState(mode: AuthMode.logIn);
    return AuthOutcome.checkEmail;
  }

  /// Continue with Apple or Google.
  Future<AuthOutcome> continueWith(SocialProvider provider) =>
      _run(() => ref.read(authRepositoryProvider).continueWith(provider));

  /// The server refused the address: show it on the email field, like a typo.
  AuthOutcome _rejectEmail() {
    state = state.copyWith(emailError: EmailError.invalid);
    return AuthOutcome.invalid;
  }

  Future<AuthOutcome> _run(Future<void> Function() call) async {
    try {
      await call();
    } on Object catch (error) {
      return switch (error) {
        AuthUnavailableException() => AuthOutcome.unavailable,
        InvalidCredentialsException() => AuthOutcome.wrongCredentials,
        EmailInUseException() => AuthOutcome.emailInUse,
        EmailNotConfirmedException() => AuthOutcome.notConfirmed,
        InvalidEmailException() => _rejectEmail(),
        TooManyAttemptsException() => AuthOutcome.tooManyAttempts,
        AuthOfflineException() => AuthOutcome.offline,
        _ => AuthOutcome.failed,
      };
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
