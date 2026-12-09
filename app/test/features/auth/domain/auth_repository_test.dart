import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';

void main() {
  test('isValidEmail accepts ordinary addresses and rejects typos', () {
    for (final ok in ['a@b.co', 'name.surname@example.com', '  me@mail.org  ']) {
      expect(isValidEmail(ok), isTrue, reason: ok);
    }
    for (final bad in ['', 'name', 'name@', '@example.com', 'name@example', 'a b@c.com']) {
      expect(isValidEmail(bad), isFalse, reason: bad);
    }
  });
}
