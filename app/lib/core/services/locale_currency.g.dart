// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_currency.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The currency a new subscription starts with: the one for the device's region, or USD.
/// Override in tests.

@ProviderFor(defaultCurrency)
final defaultCurrencyProvider = DefaultCurrencyProvider._();

/// The currency a new subscription starts with: the one for the device's region, or USD.
/// Override in tests.

final class DefaultCurrencyProvider extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The currency a new subscription starts with: the one for the device's region, or USD.
  /// Override in tests.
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

String _$defaultCurrencyHash() => r'8e522ec1accf9e3161b9e1a547a15ecddad42c17';
