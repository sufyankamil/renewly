import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/onboarding/domain/onboarding_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'preferences_onboarding_repository.g.dart';

/// Keeps the onboarding flag in [DevicePreferences]: it is about this device, so it never
/// syncs, and a new phone shows onboarding again.
class PreferencesOnboardingRepository implements OnboardingRepository {
  const new(this._prefs);

  final DevicePreferences _prefs;

  static const key = 'onboarding_complete';

  @override
  bool get isComplete => _prefs.getBool(key) ?? false;

  @override
  Future<void> complete() => _prefs.setBool(key, value: true);
}

@Riverpod(keepAlive: true)
OnboardingRepository onboardingRepository(Ref ref) =>
    PreferencesOnboardingRepository(ref.watch(devicePreferencesProvider));
