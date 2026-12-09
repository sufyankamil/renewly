// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_access.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The notification permission. Override in tests.

@ProviderFor(notificationPermission)
final notificationPermissionProvider = NotificationPermissionProvider._();

/// The notification permission. Override in tests.

final class NotificationPermissionProvider
    extends
        $FunctionalProvider<NotificationPermission, NotificationPermission, NotificationPermission>
    with $Provider<NotificationPermission> {
  /// The notification permission. Override in tests.
  NotificationPermissionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPermissionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPermissionHash();

  @$internal
  @override
  $ProviderElement<NotificationPermission> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NotificationPermission create(Ref ref) {
    return notificationPermission(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationPermission value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationPermission>(value),
    );
  }
}

String _$notificationPermissionHash() => r'bbcab007af24785321a2f91aa21b6a7488d790b5';

/// Whether reminders can reach the user, shared by Home and Settings.
///
/// Read again by [refresh] when the app returns to the foreground, since the user may have
/// changed it in the system settings.

@ProviderFor(NotificationAccessNotifier)
final notificationAccessProvider = NotificationAccessNotifierProvider._();

/// Whether reminders can reach the user, shared by Home and Settings.
///
/// Read again by [refresh] when the app returns to the foreground, since the user may have
/// changed it in the system settings.
final class NotificationAccessNotifierProvider
    extends $AsyncNotifierProvider<NotificationAccessNotifier, NotificationAccess> {
  /// Whether reminders can reach the user, shared by Home and Settings.
  ///
  /// Read again by [refresh] when the app returns to the foreground, since the user may have
  /// changed it in the system settings.
  NotificationAccessNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationAccessProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationAccessNotifierHash();

  @$internal
  @override
  NotificationAccessNotifier create() => NotificationAccessNotifier();
}

String _$notificationAccessNotifierHash() => r'6914eb2b79e68fc13ab3af2e94386c9a5914cb2c';

/// Whether reminders can reach the user, shared by Home and Settings.
///
/// Read again by [refresh] when the app returns to the foreground, since the user may have
/// changed it in the system settings.

abstract class _$NotificationAccessNotifier extends $AsyncNotifier<NotificationAccess> {
  FutureOr<NotificationAccess> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NotificationAccess>, NotificationAccess>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NotificationAccess>, NotificationAccess>,
              AsyncValue<NotificationAccess>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
