/// Sign up or log in (`s-auth`). One screen, with the title switched.
enum AuthMode { signUp, logIn }

/// Sign-in providers offered above the email form.
enum SocialProvider { apple, google }

/// The signed-in account. Only what the app shows; no tokens.
class AuthUser {
  const new({required this.id, required this.email});

  final String id;

  /// Null for accounts without an email (for example some Apple sign-ins).
  final String? email;
}

/// What creating an account led to.
enum SignUpResult {
  /// The account exists and the user is signed in.
  signedIn,

  /// The account was created, but the email address must be confirmed before logging in.
  confirmEmail,
}

/// Creates accounts, signs in and out, and reports who is signed in.
abstract interface class AuthRepository {
  /// The signed-in account, or null. Emits the current value first.
  Stream<AuthUser?> watchUser();

  Future<SignUpResult> signUp({required String email, required String password});

  Future<void> logIn({required String email, required String password});

  Future<void> continueWith(SocialProvider provider);

  Future<void> logOut();

  /// Deletes the signed-in account and everything synced to it from the server, then signs
  /// out on this phone (#105). Data on the phone isn't touched here.
  ///
  /// Throws [AuthOfflineException] when the server can't be reached, and
  /// [AccountDeletionFailedException] for anything else.
  Future<void> deleteAccount();
}

/// Thrown while this way of signing in isn't available on this build.
class AuthUnavailableException implements Exception {
  const new();
}

/// The email and password don't match an account.
class InvalidCredentialsException implements Exception {
  const new();
}

/// An account with this email already exists.
class EmailInUseException implements Exception {
  const new();
}

/// The account exists but its email address hasn't been confirmed yet.
class EmailNotConfirmedException implements Exception {
  const new();
}

/// The server refused the email address (for example one that can't receive mail).
class InvalidEmailException implements Exception {
  const new();
}

/// Too many attempts in a short time; the server asks to wait.
class TooManyAttemptsException implements Exception {
  const new();
}

/// The account couldn't be deleted (not signed in, or the server refused or failed).
class AccountDeletionFailedException implements Exception {
  const new();
}

/// The server couldn't be reached.
class AuthOfflineException implements Exception {
  const new();
}

/// A loose check that catches typos (missing @ or domain); the server has the final word.
bool isValidEmail(String email) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(email.trim());

/// Shortest password accepted for a new account.
const minPasswordLength = 8;
