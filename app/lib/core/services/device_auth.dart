import 'package:local_auth/local_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_auth.g.dart';

/// Face ID, Touch ID, fingerprint or the device passcode, through the system prompt
/// (App lock, issue #76). Nothing about the result leaves the device.
abstract interface class DeviceAuth {
  /// Whether this device can check who is holding it (biometrics or a passcode is set up).
  Future<bool> isAvailable();

  /// Shows the system prompt with [reason]. True only when the person passed it; a cancel or
  /// any error is false.
  Future<bool> authenticate(String reason);
}

/// [DeviceAuth] through `local_auth`. Falls back to the device passcode when biometrics
/// aren't set up or fail.
class LocalDeviceAuth implements DeviceAuth {
  new([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);
    } on Object {
      return false;
    }
  }
}

@Riverpod(keepAlive: true)
DeviceAuth deviceAuth(Ref ref) => LocalDeviceAuth();
