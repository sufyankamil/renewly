import 'dart:ui' show PlatformDispatcher;

import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/items/domain/document_type.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_country.g.dart';

/// The device's region code, such as `AE`, or null if it has none. Override in tests.
@riverpod
String? deviceRegion(Ref ref) => PlatformDispatcher.instance.locale.countryCode;

/// Settings → Where you live (ADR 0005): which country's document types the type picker
/// offers. Until the user picks, it follows the device's region. Kept on this phone only: it
/// never syncs.
@Riverpod(keepAlive: true)
class HomeCountryPreference extends _$HomeCountryPreference {
  static const prefKey = 'documents.home_country';

  @override
  HomeCountry build() {
    final stored = ref.read(devicePreferencesProvider).getString(prefKey);
    for (final country in HomeCountry.values) {
      if (country.wire == stored) return country;
    }
    // Not picked yet, or a value from a newer app version: follow the region.
    return HomeCountry.fromRegion(ref.read(deviceRegionProvider));
  }

  /// Saves the user's pick.
  Future<void> set(HomeCountry country) async {
    state = country;
    await ref.read(devicePreferencesProvider).setString(prefKey, country.wire);
  }
}
