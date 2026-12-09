/// Remembers whether this device has been through onboarding (`s-onboard`).
abstract interface class OnboardingRepository {
  /// True once the user has tapped "Get started" on this device.
  bool get isComplete;

  Future<void> complete();
}
