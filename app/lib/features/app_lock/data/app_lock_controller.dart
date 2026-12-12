import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/device_auth.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/app_lock/domain/app_lock_policy.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_lock_controller.freezed.dart';
part 'app_lock_controller.g.dart';

/// Whether App lock is on, and whether the app is locked right now.
@freezed
abstract class AppLockState with _$AppLockState {
  const factory({
    @Default(false) bool enabled,
    @Default(false) bool locked,

    /// Out of the foreground (or behind a system prompt) with App lock on: the app switcher
    /// snapshot shows a cover instead of the screen.
    @Default(false) bool covered,
  }) = _AppLockState;
}

/// App lock (issue #76): asks for Face ID, Touch ID, fingerprint or the device passcode on
/// a cold start and when coming back after [AppLockPolicy.grace]. The switch is kept on this
/// device only and never syncs.
@Riverpod(keepAlive: true)
class AppLockController extends _$AppLockController {
  static const prefKey = 'app_lock_enabled';

  DateTime? _leftAt;

  /// True while the system prompt is up. It moves the app out of the foreground on some
  /// devices, which mustn't count as leaving.
  bool _authenticating = false;

  @override
  AppLockState build() {
    final enabled = ref.read(devicePreferencesProvider).getBool(prefKey) ?? false;
    return AppLockState(enabled: enabled, locked: enabled);
  }

  /// The app is no longer visible (another app, the home screen, the switcher).
  void left() {
    if (_authenticating || !state.enabled) return;
    _leftAt ??= ref.read(clockProvider)();
    state = state.copyWith(covered: true);
  }

  /// The app may be about to be hidden, or a system sheet covers it.
  void obscured() {
    if (!state.enabled) return;
    state = state.copyWith(covered: true);
  }

  /// Back in the foreground: locks if the person was away long enough.
  void returned() {
    final leftAt = _leftAt;
    _leftAt = null;
    if (!state.enabled) return;
    if (_authenticating) return;
    final away = leftAt != null;
    final lock =
        state.locked ||
        (away && AppLockPolicy.locksOnReturn(leftAt: leftAt, now: ref.read(clockProvider)()));
    state = state.copyWith(locked: lock, covered: false);
  }

  /// Shows the system prompt and unlocks if it passes. False if it didn't.
  Future<bool> unlock(String reason) async {
    if (!state.locked) return true;
    final ok = await _authenticate(reason);
    if (ok) state = state.copyWith(locked: false, covered: false);
    return ok;
  }

  /// Turns App lock on or off. Either way the person proves who they are first, so someone
  /// holding an unlocked phone can't quietly turn it off.
  Future<AppLockChange> setEnabled({required bool on, required String reason}) async {
    if (on == state.enabled) return AppLockChange.done;
    if (!await ref.read(deviceAuthProvider).isAvailable()) return AppLockChange.unavailable;
    if (!await _authenticate(reason)) return AppLockChange.cancelled;
    await ref.read(devicePreferencesProvider).setBool(prefKey, value: on);
    state = AppLockState(enabled: on);
    return AppLockChange.done;
  }

  Future<bool> _authenticate(String reason) async {
    _authenticating = true;
    try {
      return await ref.read(deviceAuthProvider).authenticate(reason);
    } finally {
      _authenticating = false;
      _leftAt = null;
      state = state.copyWith(covered: false);
    }
  }
}

/// Whether App lock is on. Changes only when the switch does, not on every lock or cover.
@Riverpod(keepAlive: true)
bool appLockEnabled(Ref ref) => ref.watch(appLockControllerProvider).enabled;
