// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_country.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The device's region code, such as `AE`, or null if it has none. Override in tests.

@ProviderFor(deviceRegion)
final deviceRegionProvider = DeviceRegionProvider._();

/// The device's region code, such as `AE`, or null if it has none. Override in tests.

final class DeviceRegionProvider extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The device's region code, such as `AE`, or null if it has none. Override in tests.
  DeviceRegionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceRegionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceRegionHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return deviceRegion(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<String?>(value));
  }
}

String _$deviceRegionHash() => r'b1d68240ce5793e14e87240708d9ac8071efb280';

/// Settings → Where you live (ADR 0005): which country's document types the type picker
/// offers. Until the user picks, it follows the device's region. Kept on this phone only: it
/// never syncs.

@ProviderFor(HomeCountryPreference)
final homeCountryPreferenceProvider = HomeCountryPreferenceProvider._();

/// Settings → Where you live (ADR 0005): which country's document types the type picker
/// offers. Until the user picks, it follows the device's region. Kept on this phone only: it
/// never syncs.
final class HomeCountryPreferenceProvider
    extends $NotifierProvider<HomeCountryPreference, HomeCountry> {
  /// Settings → Where you live (ADR 0005): which country's document types the type picker
  /// offers. Until the user picks, it follows the device's region. Kept on this phone only: it
  /// never syncs.
  HomeCountryPreferenceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeCountryPreferenceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeCountryPreferenceHash();

  @$internal
  @override
  HomeCountryPreference create() => HomeCountryPreference();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeCountry value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeCountry>(value),
    );
  }
}

String _$homeCountryPreferenceHash() => r'8669457a0f09f6dbc1606e5c5f658b3b1aa93aed';

/// Settings → Where you live (ADR 0005): which country's document types the type picker
/// offers. Until the user picks, it follows the device's region. Kept on this phone only: it
/// never syncs.

abstract class _$HomeCountryPreference extends $Notifier<HomeCountry> {
  HomeCountry build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HomeCountry, HomeCountry>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HomeCountry, HomeCountry>,
              HomeCountry,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
