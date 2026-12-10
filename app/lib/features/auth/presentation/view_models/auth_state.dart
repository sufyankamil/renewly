import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';

part 'auth_state.freezed.dart';

/// What went wrong with a field, shown under it.
enum EmailError { invalid }

enum PasswordError { tooShort }

/// How a submit or provider button ended, for the View to turn into navigation or a message.
enum AuthOutcome {
  /// Signed in: leave the screen.
  signedIn,

  /// The form has field errors; they are in the state.
  invalid,

  /// The account was created; the user must confirm their email, then log in.
  checkEmail,

  /// This way of signing in isn't available on this build.
  unavailable,

  /// Wrong email or password.
  wrongCredentials,

  /// An account with this email already exists.
  emailInUse,

  /// The email address hasn't been confirmed yet.
  notConfirmed,

  /// Too many attempts; wait a few minutes.
  tooManyAttempts,

  /// No connection.
  offline,

  /// Anything else.
  failed,
}

/// Everything the sign up / log in screen (`s-auth`) renders.
@freezed
abstract class AuthState with _$AuthState {
  const factory({required AuthMode mode, EmailError? emailError, PasswordError? passwordError}) =
      _AuthState;
}
