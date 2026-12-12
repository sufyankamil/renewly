import 'dart:async';

import 'package:renewly/core/services/device_auth.dart';

/// A [DeviceAuth] that passes or fails as told, and counts prompts.
class FakeDeviceAuth implements DeviceAuth {
  new({this.available = true, this.passes = true});

  bool available;
  bool passes;
  int prompts = 0;
  final reasons = <String>[];

  /// Runs while the prompt is up, before it answers (for example, the app being hidden).
  void Function()? whilePrompting;

  UnlockMethod unlockMethod = UnlockMethod.face;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<UnlockMethod> method() async => unlockMethod;

  @override
  Future<bool> authenticate(String reason) async {
    prompts++;
    reasons.add(reason);
    whilePrompting?.call();
    await Future<void>.delayed(Duration.zero);
    return passes;
  }
}
