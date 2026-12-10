import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/features/auth/domain/auth_repository.dart';
import 'package:renewly/features/auth/presentation/view_models/auth_state.dart';
import 'package:renewly/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// Sign up / log in (`s-auth`): Apple (iOS) and Google, or email and password. Log in is the
/// same screen with the title switched.
class AuthView extends ConsumerStatefulWidget {
  const new({required this.mode, super.key});

  /// The mode the screen opens in; the user can switch.
  final AuthMode mode;

  @override
  ConsumerState<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends ConsumerState<AuthView> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _obscure = true;
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  AuthViewModel get _viewModel => ref.read(authViewModelProvider(widget.mode).notifier);

  Future<void> _handle(Future<AuthOutcome> Function() action, {bool social = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final outcome = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    final l10n = AppLocalizations.of(context);
    final message = switch (outcome) {
      AuthOutcome.signedIn || AuthOutcome.invalid => null,
      AuthOutcome.checkEmail => l10n.authCheckEmail,
      AuthOutcome.unavailable => social ? l10n.authSocialComingSoon : l10n.authComingSoon,
      AuthOutcome.wrongCredentials => l10n.authWrongCredentials,
      AuthOutcome.emailInUse => l10n.authEmailInUse,
      AuthOutcome.notConfirmed => l10n.authNotConfirmed,
      AuthOutcome.tooManyAttempts => l10n.authTooManyAttempts,
      AuthOutcome.offline => l10n.authOffline,
      AuthOutcome.failed => l10n.authFailed,
    };
    if (outcome == AuthOutcome.signedIn) {
      context.go(AppRoutes.home);
    } else if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _submit() =>
      unawaited(_handle(() => _viewModel.submit(email: _email.text, password: _password.text)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(authViewModelProvider(widget.mode));
    final signUp = state.mode == AuthMode.signUp;
    final showApple =
        theme.platform == TargetPlatform.iOS || theme.platform == TargetPlatform.macOS;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpace.xl, 0, AppSpace.xl, AppSpace.xl),
            children: [
              const _BrandMark(),
              const SizedBox(height: AppSpace.xl),
              Semantics(
                header: true,
                child: Text(
                  signUp ? l10n.authSignUpTitle : l10n.authLogInTitle,
                  style: theme.textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                signUp ? l10n.authSignUpSubtitle : l10n.authLogInSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              if (showApple) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          _handle(
                            () => _viewModel.continueWith(SocialProvider.apple),
                            social: true,
                          ),
                        ),
                  icon: const Icon(Icons.apple),
                  label: Text(l10n.authContinueApple),
                ),
                const SizedBox(height: AppSpace.md),
              ],
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(backgroundColor: theme.colorScheme.surface),
                onPressed: _busy
                    ? null
                    : () => unawaited(
                        _handle(() => _viewModel.continueWith(SocialProvider.google), social: true),
                      ),
                icon: const _GoogleMark(),
                label: Text(l10n.authContinueGoogle),
              ),
              const SizedBox(height: AppSpace.xl),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
                    child: Text(
                      l10n.authOr,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: AppSpace.xl),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: l10n.authEmail,
                  hintText: l10n.authEmailHint,
                  prefixIcon: const Icon(Icons.mail_outline),
                  errorText: state.emailError == null ? null : l10n.authEmailInvalid,
                ),
              ),
              const SizedBox(height: AppSpace.md),
              TextField(
                controller: _password,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: [if (signUp) AutofillHints.newPassword else AutofillHints.password],
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.authPassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  errorText: state.passwordError == null
                      ? null
                      : l10n.authPasswordTooShort(minPasswordLength),
                  suffixIcon: IconButton(
                    tooltip: _obscure ? l10n.authShowPassword : l10n.authHidePassword,
                    icon: Icon(
                      _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Text(signUp ? l10n.authCreateAccount : l10n.authLogIn),
              ),
              const SizedBox(height: AppSpace.lg),
              const _PrivacyNote(),
              const SizedBox(height: AppSpace.md),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    signUp ? l10n.authHaveAccount : l10n.authNoAccount,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Typed details stay; only the errors of the other mode are cleared.
                      unawaited(HapticFeedback.selectionClick());
                      _viewModel.toggleMode();
                    },
                    child: Text(signUp ? l10n.authSwitchToLogIn : l10n.authSwitchToSignUp),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The app's mark: a refresh arrow on the brand gradient.
class _BrandMark extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ExcludeSemantics(
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: AppTones.of(context).heroGradient,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [
              BoxShadow(
                color: AppColors.teal.withValues(alpha: 0.3),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.autorenew, color: Colors.white, size: 32),
        ),
      ),
    );
  }
}

/// A plain "G" in Google's blue; no brand artwork is bundled.
class _GoogleMark extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: Text(
        'G',
        style: TextStyle(color: Color(0xFF4285F4), fontSize: 20, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.shield_outlined, color: theme.colorScheme.onPrimaryContainer, size: 20),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Text(
                l10n.authPrivacyNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
