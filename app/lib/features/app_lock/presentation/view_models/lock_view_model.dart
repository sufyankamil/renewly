import 'package:renewly/core/services/device_auth.dart';
import 'package:renewly/features/app_lock/data/app_lock_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'lock_view_model.g.dart';

/// ViewModel for the lock screen and the app switcher cover (`s-lock`, issue #76). No
/// Flutter UI imports allowed here (AGENTS.md §4).
@riverpod
class LockViewModel extends _$LockViewModel {
  @override
  AppLockState build() => ref.watch(appLockControllerProvider);

  /// Shows the system prompt with [reason]. False if it didn't pass.
  Future<bool> unlock(String reason) => ref.read(appLockControllerProvider.notifier).unlock(reason);
}

/// Face, fingerprint or passcode, so the lock screen names the one this phone uses.
@riverpod
Future<UnlockMethod> unlockMethod(Ref ref) => ref.watch(deviceAuthProvider).method();
