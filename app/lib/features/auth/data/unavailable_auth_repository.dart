import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'unavailable_auth_repository.g.dart';

/// Stands in until Supabase Auth is wired up: every call says accounts aren't available yet.
/// Never sends or keeps what was typed.
class UnavailableAuthRepository implements AuthRepository {
  const new();

  @override
  Future<void> signUp({required String email, required String password}) =>
      Future.error(const AuthUnavailableException());

  @override
  Future<void> logIn({required String email, required String password}) =>
      Future.error(const AuthUnavailableException());

  @override
  Future<void> continueWith(SocialProvider provider) =>
      Future.error(const AuthUnavailableException());
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => const UnavailableAuthRepository();
