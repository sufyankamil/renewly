import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/items/domain/document_type.dart';
import 'package:renewly/features/settings/data/home_country.dart';

import '../../../helpers/notifications.dart';

void main() {
  ProviderContainer containerWith(InMemoryDevicePreferences prefs, {String? region}) =>
      ProviderContainer.test(
        overrides: [
          devicePreferencesProvider.overrideWithValue(prefs),
          deviceRegionProvider.overrideWithValue(region),
        ],
      );

  test('follows the device region until the user picks', () {
    final container = containerWith(InMemoryDevicePreferences(), region: 'AE');
    expect(container.read(homeCountryPreferenceProvider), HomeCountry.unitedArabEmirates);
  });

  test('a region outside the launch countries is somewhere else', () {
    final container = containerWith(InMemoryDevicePreferences(), region: 'IN');
    expect(container.read(homeCountryPreferenceProvider), HomeCountry.other);
  });

  test("the user's pick wins over the region and is kept on this phone", () async {
    final prefs = InMemoryDevicePreferences();
    final container = containerWith(prefs, region: 'AE');
    await container.read(homeCountryPreferenceProvider.notifier).set(HomeCountry.saudiArabia);
    expect(container.read(homeCountryPreferenceProvider), HomeCountry.saudiArabia);
    expect(prefs.values[HomeCountryPreference.prefKey], 'SA');

    final later = containerWith(prefs, region: 'AE');
    expect(later.read(homeCountryPreferenceProvider), HomeCountry.saudiArabia);
  });

  test('a value from a newer app falls back to the region', () {
    final prefs = InMemoryDevicePreferences({HomeCountryPreference.prefKey: 'QA'});
    final container = containerWith(prefs, region: 'SA');
    expect(container.read(homeCountryPreferenceProvider), HomeCountry.saudiArabia);
  });
}
