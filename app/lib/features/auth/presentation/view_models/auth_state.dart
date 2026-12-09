import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';

part 'auth_state.freezed.dart';

/// What went wrong with a field, shown under it.
enum EmailError { invalid }

enum PasswordError { tooShort }

/// How a submit or provider button ended, for the View to turn into navigation or a message.
enum AuthOutcome { signedIn, invalid, unavailable, failed }

/// Everything the sign up / log in screen (`s-auth`) renders.
@freezed
abstract class AuthState with _$AuthState {
  const factory({required AuthMode mode, EmailError? emailError, PasswordError? passwordError}) =
      _AuthState;
}
