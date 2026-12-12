// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_reminders.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Settings → Reminders → Shared by family (ADR 0004): whether what other members share
/// gets reminders on this phone. On to start, and kept on this phone only.

@ProviderFor(SharedReminders)
final sharedRemindersProvider = SharedRemindersProvider._();

/// Settings → Reminders → Shared by family (ADR 0004): whether what other members share
/// gets reminders on this phone. On to start, and kept on this phone only.
final class SharedRemindersProvider extends $NotifierProvider<SharedReminders, bool> {
  /// Settings → Reminders → Shared by family (ADR 0004): whether what other members share
  /// gets reminders on this phone. On to start, and kept on this phone only.
  SharedRemindersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedRemindersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedRemindersHash();

  @$internal
  @override
  SharedReminders create() => SharedReminders();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }
}

String _$sharedRemindersHash() => r'e5f3aaa7f72664e28c593fc2a887419a12461371';

/// Settings → Reminders → Shared by family (ADR 0004): whether what other members share
/// gets reminders on this phone. On to start, and kept on this phone only.

abstract class _$SharedReminders extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
