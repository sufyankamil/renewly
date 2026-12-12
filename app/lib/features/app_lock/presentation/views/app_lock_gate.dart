import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/services/device_auth.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/features/app_lock/presentation/view_models/lock_view_model.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// Puts the lock screen (`s-lock`) over the whole app while it is locked, and a plain cover
/// while it is out of the foreground, so the app switcher never shows documents (#76).
class AppLockGate extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(lockViewModelProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        // Hidden from touch and screen readers while locked. The app's own status bar style
        // sits under everything, so the lock screen's white one doesn't stay after unlocking.
        AnnotatedRegion<SystemUiOverlayStyle>(
          value: Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: ExcludeSemantics(
            excluding: lock.locked,
            child: IgnorePointer(ignoring: lock.locked, child: child),
          ),
        ),
        if (lock.locked) const LockView() else if (lock.covered) const _Cover(),
      ],
    );
  }
}

/// The lock screen: the app's gradient, a lock badge, and one button named for how this
/// phone unlocks. It shows the system prompt by itself once, and again from the button.
class LockView extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<LockView> createState() => _LockViewState();
}

class _LockViewState extends ConsumerState<LockView> {
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_unlock()));
  }

  Future<void> _unlock() async {
    if (_asking || !mounted) return;
    setState(() => _asking = true);
    final reason = AppLocalizations.of(context).appLockUnlockReason;
    await ref.read(lockViewModelProvider.notifier).unlock(reason);
    if (mounted) setState(() => _asking = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final method = ref.watch(unlockMethodProvider).value ?? UnlockMethod.passcode;
    final (icon, label) = switch (method) {
      UnlockMethod.face => (Icons.face_outlined, l10n.appLockUnlockFace),
      UnlockMethod.fingerprint => (Icons.fingerprint, l10n.appLockUnlockFingerprint),
      UnlockMethod.passcode => (Icons.dialpad, l10n.appLockUnlockPasscode),
    };
    const onHero = Colors.white;

    return _HeroBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.page,
            AppSpace.lg,
            AppSpace.page,
            AppSpace.lg,
          ),
          child: Column(
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.appTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: onHero.withValues(alpha: 0.9),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(flex: 3),
              const _LockBadge(),
              const SizedBox(height: AppSpace.xl),
              Text(
                l10n.appLockTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: onHero,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                l10n.appLockMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: onHero.withValues(alpha: 0.85)),
              ),
              const Spacer(flex: 4),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: onHero,
                    foregroundColor: AppColors.tealDeep,
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    textStyle: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  // Stays white while the prompt is up; a second tap is ignored.
                  onPressed: () => unawaited(_unlock()),
                  icon: Icon(icon),
                  label: Text(label),
                ),
              ),
              const SizedBox(height: AppSpace.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shield_outlined, size: 16, color: onHero.withValues(alpha: 0.8)),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.appLockPrivacy,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: onHero.withValues(alpha: 0.8),
                      ),
                    ),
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

/// A lock in two soft rings, like the summary card on Home.
class _LockBadge extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 132,
        height: 132,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.10),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5),
          ),
          child: const Icon(Icons.lock_rounded, size: 44, color: Colors.white),
        ),
      ),
    );
  }
}

/// The app's teal gradient with two faint circles for depth; purely decorative.
class _HeroBackground extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget circle(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.07),
      ),
    );
    // White status bar text on the teal gradient.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: AppTones.of(context).heroGradient),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PositionedDirectional(
                top: -80,
                end: -90,
                child: ExcludeSemantics(child: circle(260)),
              ),
              PositionedDirectional(
                bottom: -120,
                start: -100,
                child: ExcludeSemantics(child: circle(300)),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// What the app switcher shows while App lock is on: the same gradient and badge, no text.
class _Cover extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: _HeroBackground(child: Center(child: _LockBadge())),
    );
  }
}
