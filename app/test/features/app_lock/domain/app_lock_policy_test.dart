import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/app_lock/domain/app_lock_policy.dart';

void main() {
  final leftAt = DateTime.utc(2026, 12, 12, 9);

  test('a quick look at another app does not lock', () {
    expect(
      AppLockPolicy.locksOnReturn(leftAt: leftAt, now: leftAt.add(const Duration(seconds: 29))),
      isFalse,
    );
  });

  test('30 seconds or more away locks', () {
    expect(
      AppLockPolicy.locksOnReturn(leftAt: leftAt, now: leftAt.add(AppLockPolicy.grace)),
      isTrue,
    );
    expect(
      AppLockPolicy.locksOnReturn(leftAt: leftAt, now: leftAt.add(const Duration(hours: 3))),
      isTrue,
    );
  });

  test('an unknown leaving time or a clock that went back locks', () {
    expect(AppLockPolicy.locksOnReturn(leftAt: null, now: leftAt), isTrue);
    expect(
      AppLockPolicy.locksOnReturn(leftAt: leftAt, now: leftAt.subtract(const Duration(minutes: 1))),
      isTrue,
    );
  });
}
