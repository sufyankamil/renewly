// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_preferences.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The device preferences. `main.dart` overrides this with the loaded store; tests override
/// it with an in-memory one.

@ProviderFor(devicePreferences)
final devicePreferencesProvider = DevicePreferencesProvider._();

/// The device preferences. `main.dart` overrides this with the loaded store; tests override
/// it with an in-memory one.

final class DevicePreferencesProvider
    extends $FunctionalProvider<DevicePreferences, DevicePreferences, DevicePreferences>
    with $Provider<DevicePreferences> {
  /// The device preferences. `main.dart` overrides this with the loaded store; tests override
  /// it with an in-memory one.
  DevicePreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'devicePreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$devicePreferencesHash();

  @$internal
  @override
  $ProviderElement<DevicePreferences> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DevicePreferences create(Ref ref) {
    return devicePreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DevicePreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DevicePreferences>(value),
    );
  }
}

String _$devicePreferencesHash() => r'792e0158dd6018e9d8f92b5ddd8998c0a5e4a90a';
