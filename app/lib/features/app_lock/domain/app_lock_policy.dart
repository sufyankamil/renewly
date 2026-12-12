/// What turning App lock on or off did.
enum AppLockChange { done, cancelled, unavailable }

/// When App lock asks again (issue #76). Pure Dart.
abstract final class AppLockPolicy {
  /// Coming back sooner than this after leaving the app doesn't lock it, so a quick look at
  /// another app (copying a code, answering a message) doesn't ask again.
  static const grace = Duration(seconds: 30);

  /// Whether returning at [now] after leaving at [leftAt] needs unlocking. Leaving time
  /// unknown (the app was killed) always locks; so does a clock that went backwards.
  static bool locksOnReturn({required DateTime? leftAt, required DateTime now}) {
    if (leftAt == null) return true;
    final away = now.difference(leftAt);
    return away.isNegative || away >= grace;
  }
}
