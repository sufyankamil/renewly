import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/auth/data/supabase_auth_repository.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';

void main() {
  test('Supabase error codes map to domain errors', () {
    expect(mapAuthError(code: 'invalid_credentials'), isA<InvalidCredentialsException>());
    expect(mapAuthError(code: 'user_already_exists'), isA<EmailInUseException>());
    expect(mapAuthError(code: 'email_exists'), isA<EmailInUseException>());
    expect(mapAuthError(code: 'email_not_confirmed'), isA<EmailNotConfirmedException>());
    final other = mapAuthError(code: 'over_request_rate_limit');
    expect(other, isNot(isA<InvalidCredentialsException>()));
    expect('$other', contains('over_request_rate_limit'));
  });

  test('without a Supabase project nobody is signed in and sign-in is unavailable', () async {
    const repository = UnavailableAuthRepository();
    expect(await repository.watchUser().first, isNull);
    await expectLater(
      repository.logIn(email: 'me@mail.org', password: 'x'),
      throwsA(isA<AuthUnavailableException>()),
    );
  });
}
