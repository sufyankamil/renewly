import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/onboarding/data/preferences_onboarding_repository.dart';

import '../../../helpers/notifications.dart';

void main() {
  test('is not complete on a new device, and stays complete once finished', () async {
    final prefs = InMemoryDevicePreferences();
    final repository = PreferencesOnboardingRepository(prefs);
    expect(repository.isComplete, isFalse);

    await repository.complete();

    expect(repository.isComplete, isTrue);
    expect(PreferencesOnboardingRepository(prefs).isComplete, isTrue);
  });
}
