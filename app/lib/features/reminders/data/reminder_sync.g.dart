// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_sync.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The notification scheduler. Override in tests.

@ProviderFor(reminderScheduler)
final reminderSchedulerProvider = ReminderSchedulerProvider._();

/// The notification scheduler. Override in tests.

final class ReminderSchedulerProvider
    extends $FunctionalProvider<ReminderScheduler, ReminderScheduler, ReminderScheduler>
    with $Provider<ReminderScheduler> {
  /// The notification scheduler. Override in tests.
  ReminderSchedulerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderSchedulerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderSchedulerHash();

  @$internal
  @override
  $ProviderElement<ReminderScheduler> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReminderScheduler create(Ref ref) {
    return reminderScheduler(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReminderScheduler value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReminderScheduler>(value),
    );
  }
}

String _$reminderSchedulerHash() => r'046b77873f3b6dad62a979373971d0a4364637a8';

/// Keeps scheduled reminders in step with the data (AGENTS.md §5).
///
/// Watches active subscriptions, items and the reminder settings (time, which kinds are on,
/// and Shared by family); every change (and app start, and [refresh] on
/// resume) cancels all reminders and schedules them again from the latest data. The state is
/// how many reminders were scheduled last time.

@ProviderFor(ReminderSync)
final reminderSyncProvider = ReminderSyncProvider._();

/// Keeps scheduled reminders in step with the data (AGENTS.md §5).
///
/// Watches active subscriptions, items and the reminder settings (time, which kinds are on,
/// and Shared by family); every change (and app start, and [refresh] on
/// resume) cancels all reminders and schedules them again from the latest data. The state is
/// how many reminders were scheduled last time.
final class ReminderSyncProvider extends $NotifierProvider<ReminderSync, int> {
  /// Keeps scheduled reminders in step with the data (AGENTS.md §5).
  ///
  /// Watches active subscriptions, items and the reminder settings (time, which kinds are on,
  /// and Shared by family); every change (and app start, and [refresh] on
  /// resume) cancels all reminders and schedules them again from the latest data. The state is
  /// how many reminders were scheduled last time.
  ReminderSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderSyncHash();

  @$internal
  @override
  ReminderSync create() => ReminderSync();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<int>(value));
  }
}

String _$reminderSyncHash() => r'02c2d1caaff4c76809f00f4c41e3d312e43af37d';

/// Keeps scheduled reminders in step with the data (AGENTS.md §5).
///
/// Watches active subscriptions, items and the reminder settings (time, which kinds are on,
/// and Shared by family); every change (and app start, and [refresh] on
/// resume) cancels all reminders and schedules them again from the latest data. The state is
/// how many reminders were scheduled last time.

abstract class _$ReminderSync extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<int, int>, int, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
