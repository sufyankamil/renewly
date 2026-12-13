import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// [AuthRepository] backed by Supabase Auth (email and password). The session is kept and
/// refreshed by the Supabase client, so the user stays signed in across launches. Deleting the
/// account goes through the `delete-account` Edge Function (`supabase/README.md`).
class SupabaseAuthRepository implements AuthRepository {
  const new(this._auth, this._functions);

  final sb.GoTrueClient _auth;
  final sb.FunctionsClient _functions;

  static const _deleteTimeout = Duration(seconds: 30);

  static AuthUser? _toUser(sb.User? user) =>
      user == null ? null : AuthUser(id: user.id, email: user.email);

  @override
  Stream<AuthUser?> watchUser() async* {
    yield _toUser(_auth.currentUser);
    yield* _auth.onAuthStateChange.map((change) => _toUser(change.session?.user));
  }

  @override
  Future<SignUpResult> signUp({required String email, required String password}) =>
      _guard(() async {
        final response = await _auth.signUp(email: email, password: password);
        // With email confirmation on, an existing address comes back as a user with no
        // identities (Supabase hides whether the account exists).
        final identities = response.user?.identities;
        if (identities != null && identities.isEmpty) throw const EmailInUseException();
        return response.session == null ? SignUpResult.confirmEmail : SignUpResult.signedIn;
      });

  @override
  Future<void> logIn({required String email, required String password}) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  /// Apple and Google need client IDs that don't exist yet (#51 follow-up).
  @override
  Future<void> continueWith(SocialProvider provider) =>
      Future.error(const AuthUnavailableException());

  @override
  Future<void> logOut() => _guard(_auth.signOut);

  @override
  Future<void> deleteAccount() async {
    if (_auth.currentSession == null) throw const AccountDeletionFailedException();
    try {
      // The functions client sends the signed-in user's access token; the function deletes
      // only that account.
      await _functions.invoke('delete-account').timeout(_deleteTimeout);
    } on sb.FunctionException {
      throw const AccountDeletionFailedException();
    } on SocketException {
      throw const AuthOfflineException();
    } on http.ClientException {
      throw const AuthOfflineException();
    } on TimeoutException {
      throw const AccountDeletionFailedException();
    }
    // The account is gone, so its session can't be revoked on the server any more. Forgetting
    // it here is what matters.
    try {
      await _auth.signOut(); // Local scope by default.
    } on Object {
      // signOut drops the local session even when its server call fails.
    }
  }

  /// Turns Supabase errors into the domain's exceptions, so no SDK type leaves this class.
  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on sb.AuthRetryableFetchException {
      throw const AuthOfflineException();
    } on SocketException {
      throw const AuthOfflineException();
    } on sb.AuthException catch (e) {
      throw mapAuthError(code: e.code, statusCode: e.statusCode);
    }
  }
}

/// Maps a Supabase Auth error code to a domain exception. Visible for tests.
Exception mapAuthError({String? code, String? statusCode}) => switch (code) {
  'invalid_credentials' => const InvalidCredentialsException(),
  'user_already_exists' || 'email_exists' => const EmailInUseException(),
  'email_not_confirmed' => const EmailNotConfirmedException(),
  'email_address_invalid' => const InvalidEmailException(),
  'over_email_send_rate_limit' || 'over_request_rate_limit' => const TooManyAttemptsException(),
  _ => Exception('Auth failed (${code ?? statusCode ?? 'unknown'})'),
};
