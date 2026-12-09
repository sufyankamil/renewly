/// Sign up or log in (`s-auth`). One screen, with the title switched.
enum AuthMode { signUp, logIn }

/// Sign-in providers offered above the email form.
enum SocialProvider { apple, google }

/// Creates accounts and signs in. Implemented with Supabase Auth once it is set up.
abstract interface class AuthRepository {
  Future<void> signUp({required String email, required String password});

  Future<void> logIn({required String email, required String password});

  Future<void> continueWith(SocialProvider provider);
}

/// Thrown while accounts can't be created on this build yet.
class AuthUnavailableException implements Exception {
  const new();
}

/// A loose check that catches typos (missing @ or domain); the server has the final word.
bool isValidEmail(String email) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(email.trim());

/// Shortest password accepted for a new account.
const minPasswordLength = 8;
