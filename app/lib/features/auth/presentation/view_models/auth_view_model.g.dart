// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel for sign up / log in (`s-auth`). Checks the form, switches between the two
/// modes and calls [AuthRepository]. No Flutter UI imports allowed here (AGENTS.md §4).

@ProviderFor(AuthViewModel)
final authViewModelProvider = AuthViewModelFamily._();

/// ViewModel for sign up / log in (`s-auth`). Checks the form, switches between the two
/// modes and calls [AuthRepository]. No Flutter UI imports allowed here (AGENTS.md §4).
final class AuthViewModelProvider extends $NotifierProvider<AuthViewModel, AuthState> {
  /// ViewModel for sign up / log in (`s-auth`). Checks the form, switches between the two
  /// modes and calls [AuthRepository]. No Flutter UI imports allowed here (AGENTS.md §4).
  AuthViewModelProvider._({
    required AuthViewModelFamily super.from,
    required AuthMode super.argument,
  }) : super(
         retry: null,
         name: r'authViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$authViewModelHash();

  @override
  String toString() {
    return r'authViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AuthViewModel create() => AuthViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthState value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<AuthState>(value));
  }

  @override
  bool operator ==(Object other) {
    return other is AuthViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$authViewModelHash() => r'4df393ba342d10d0e55567f678ee567aadd09d37';

/// ViewModel for sign up / log in (`s-auth`). Checks the form, switches between the two
/// modes and calls [AuthRepository]. No Flutter UI imports allowed here (AGENTS.md §4).

final class AuthViewModelFamily extends $Family
    with $ClassFamilyOverride<AuthViewModel, AuthState, AuthState, AuthState, AuthMode> {
  AuthViewModelFamily._()
    : super(
        retry: null,
        name: r'authViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// ViewModel for sign up / log in (`s-auth`). Checks the form, switches between the two
  /// modes and calls [AuthRepository]. No Flutter UI imports allowed here (AGENTS.md §4).

  AuthViewModelProvider call(AuthMode initialMode) =>
      AuthViewModelProvider._(argument: initialMode, from: this);

  @override
  String toString() => r'authViewModelProvider';
}

/// ViewModel for sign up / log in (`s-auth`). Checks the form, switches between the two
/// modes and calls [AuthRepository]. No Flutter UI imports allowed here (AGENTS.md §4).

abstract class _$AuthViewModel extends $Notifier<AuthState> {
  late final _$args = ref.$arg as AuthMode;
  AuthMode get initialMode => _$args;

  AuthState build(AuthMode initialMode);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AuthState, AuthState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AuthState, AuthState>,
              AuthState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
