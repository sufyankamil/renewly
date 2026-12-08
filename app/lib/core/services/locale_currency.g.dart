// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_currency.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The currency a new subscription starts with: the one picked in Settings, else the one for
/// the device's region. Override in tests.

@ProviderFor(defaultCurrency)
final defaultCurrencyProvider = DefaultCurrencyProvider._();

/// The currency a new subscription starts with: the one picked in Settings, else the one for
/// the device's region. Override in tests.

final class DefaultCurrencyProvider extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The currency a new subscription starts with: the one picked in Settings, else the one for
  /// the device's region. Override in tests.
  DefaultCurrencyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'defaultCurrencyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$defaultCurrencyHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return defaultCurrency(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<String>(value));
  }
}

String _$defaultCurrencyHash() => r'83193640b35a5e0ab223fb00aae25cc9f97441d6';

/// The currency for the device's region, or USD. Override in tests.

@ProviderFor(deviceCurrency)
final deviceCurrencyProvider = DeviceCurrencyProvider._();

/// The currency for the device's region, or USD. Override in tests.

final class DeviceCurrencyProvider extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The currency for the device's region, or USD. Override in tests.
  DeviceCurrencyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceCurrencyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceCurrencyHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return deviceCurrency(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<String>(value));
  }
}

String _$deviceCurrencyHash() => r'c70e8a09bbb6c39a3ae3e2fb488ef2f496305534';
