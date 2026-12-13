import 'package:renewly/core/network/supabase_client.dart';
import 'package:renewly/features/auth/data/supabase_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'unavailable_auth_repository.g.dart';

/// Used when this build has no Supabase project: nobody is signed in and every sign-in says
/// accounts aren't available. Never sends or keeps what was typed.
class UnavailableAuthRepository implements AuthRepository {
  const new();

  @override
  Stream<AuthUser?> watchUser() => Stream.value(null);

  @override
  Future<SignUpResult> signUp({required String email, required String password}) =>
      Future.error(const AuthUnavailableException());

  @override
  Future<void> logIn({required String email, required String password}) =>
      Future.error(const AuthUnavailableException());

  @override
  Future<void> continueWith(SocialProvider provider) =>
      Future.error(const AuthUnavailableException());

  @override
  Future<void> logOut() async {}

  @override
  Future<void> deleteAccount() => Future.error(const AccountDeletionFailedException());
}

/// Supabase Auth when the build has a project, otherwise [UnavailableAuthRepository].
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null
      ? const UnavailableAuthRepository()
      : SupabaseAuthRepository(client.auth, client.functions);
}

/// The signed-in account, or null.
@Riverpod(keepAlive: true)
Stream<AuthUser?> currentUser(Ref ref) => ref.watch(authRepositoryProvider).watchUser();
