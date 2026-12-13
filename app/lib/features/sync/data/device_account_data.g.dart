// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_account_data.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(deviceAccountData)
final deviceAccountDataProvider = DeviceAccountDataProvider._();

final class DeviceAccountDataProvider
    extends $FunctionalProvider<DeviceAccountData, DeviceAccountData, DeviceAccountData>
    with $Provider<DeviceAccountData> {
  DeviceAccountDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceAccountDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceAccountDataHash();

  @$internal
  @override
  $ProviderElement<DeviceAccountData> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceAccountData create(Ref ref) {
    return deviceAccountData(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceAccountData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceAccountData>(value),
    );
  }
}

String _$deviceAccountDataHash() => r'f3233cc527f16a759cbfa0d0064dbb8718f7f83c';
