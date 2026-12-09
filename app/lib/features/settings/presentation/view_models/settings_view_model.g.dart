// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for the Settings tab (`s-settings`). No Flutter UI imports allowed here
/// (AGENTS.md §4).
///
/// Changes are saved straight away. Reminders follow a new time by themselves: `ReminderSync`
/// watches the same settings.

@ProviderFor(SettingsViewModel)
final settingsViewModelProvider = SettingsViewModelProvider._();

/// ViewModel for the Settings tab (`s-settings`). No Flutter UI imports allowed here
/// (AGENTS.md §4).
///
/// Changes are saved straight away. Reminders follow a new time by themselves: `ReminderSync`
/// watches the same settings.
final class SettingsViewModelProvider
    extends $StreamNotifierProvider<SettingsViewModel, SettingsState> {
  /// ViewModel for the Settings tab (`s-settings`). No Flutter UI imports allowed here
  /// (AGENTS.md §4).
  ///
  /// Changes are saved straight away. Reminders follow a new time by themselves: `ReminderSync`
  /// watches the same settings.
  SettingsViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsViewModelHash();

  @$internal
  @override
  SettingsViewModel create() => SettingsViewModel();
}

String _$settingsViewModelHash() => r'7c16f4590058216b75317fb4be392ed97b7a6ed8';

/// ViewModel for the Settings tab (`s-settings`). No Flutter UI imports allowed here
/// (AGENTS.md §4).
///
/// Changes are saved straight away. Reminders follow a new time by themselves: `ReminderSync`
/// watches the same settings.

abstract class _$SettingsViewModel extends $StreamNotifier<SettingsState> {
  Stream<SettingsState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<SettingsState>, SettingsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SettingsState>, SettingsState>,
              AsyncValue<SettingsState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
