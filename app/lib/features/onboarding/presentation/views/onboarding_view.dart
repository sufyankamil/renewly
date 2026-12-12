import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/features/onboarding/presentation/view_models/onboarding_view_model.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/countdown_pill.dart';
import 'package:renewly/shared/widgets/icon_badge.dart';

/// Onboarding (`s-onboard`): three illustrated slides, shown on first launch only.
///
/// "Get started" goes to Home with no account; "I already have an account" opens log in
/// (`s-auth`). Notification permission is not asked here.
class OnboardingView extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends ConsumerState<OnboardingView> {
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _getStarted() async {
    await ref.read(onboardingViewModelProvider.notifier).finish();
    if (mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final slide = ref.watch(onboardingViewModelProvider);
    final slides = [
      (const _TrackArt(), l10n.onboardingTrackTitle, l10n.onboardingTrackBody),
      (const _RemindArt(), l10n.onboardingRemindTitle, l10n.onboardingRemindBody),
      (const _PrivateArt(), l10n.onboardingPrivateTitle, l10n.onboardingPrivateBody),
    ];

    return Scaffold(
      body: DecoratedBox(
        // A soft wash of brand colour at the top, fading into the page.
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.55],
            colors: [theme.colorScheme.primaryContainer, theme.scaffoldBackgroundColor],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.md, AppSpace.xl, AppSpace.md),
            child: Column(
              children: [
                const _Brand(),
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: ref.read(onboardingViewModelProvider.notifier).showSlide,
                    children: [
                      for (final (art, title, body) in slides)
                        _Slide(art: art, title: title, body: body),
                    ],
                  ),
                ),
                Semantics(
                  label: l10n.onboardingSlideLabel(slide + 1, slides.length),
                  excludeSemantics: true,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [for (var i = 0; i < slides.length; i++) _Dot(active: i == slide)],
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    onPressed: () => unawaited(_getStarted()),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(l10n.onboardingGetStarted),
                        const SizedBox(width: AppSpace.sm),
                        const Icon(Icons.arrow_forward, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                TextButton(
                  onPressed: () => unawaited(context.push(AppRoutes.logIn)),
                  child: Text(l10n.onboardingHaveAccount),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: AppTones.of(context).heroGradient,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(Icons.autorenew, color: Colors.white, size: 20),
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        Text(
          l10n.appTitle,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(letterSpacing: -0.3),
        ),
      ],
    );
  }
}

class _Slide extends StatelessWidget {
  const new({required this.art, required this.title, required this.body});

  final Widget art;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: _Entrance(
                  child: SizedBox(height: 300, width: double.infinity, child: art),
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              Text(title, style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: AppSpace.md),
              Text(
                body,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fades and lifts the illustration in when its slide appears.
class _Entrance extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}

/// A white card with a soft shadow, for the illustrations.
class _Floating extends StatelessWidget {
  const new({required this.child, this.angle = 0, this.padding});

  final Widget child;
  final double angle;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle * math.pi / 180,
      child: Container(
        padding: padding ?? const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// A soft tinted disc behind each illustration.
class _Halo extends StatelessWidget {
  const new();

  static const size = 260.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [AppColors.mint.withValues(alpha: 0.35), AppColors.mint.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

/// Slide 1: three items with their countdowns, stacked like a timeline.
class _TrackArt extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tones = AppTones.of(context);
    Widget row(String title, IconData icon, Color fg, Color bg, int days, double angle) =>
        _Floating(
          angle: angle,
          child: SizedBox(
            width: 260,
            child: Row(
              children: [
                IconBadge(icon: icon, foreground: fg, background: bg, size: 40),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                CountdownPill(days: days),
              ],
            ),
          ),
        );

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        const _Halo(),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.translate(
              offset: const Offset(-18, 0),
              child: row(
                l10n.onboardingSampleInsurance,
                Icons.directions_car_outlined,
                tones.document,
                tones.documentSoft,
                -2,
                -3,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Transform.translate(
              offset: const Offset(16, 0),
              child: row(
                l10n.onboardingSampleMusic,
                Icons.music_note_outlined,
                tones.subscription,
                tones.subscriptionSoft,
                3,
                2,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Transform.translate(
              offset: const Offset(-8, 0),
              child: row(
                l10n.onboardingSamplePassport,
                Icons.badge_outlined,
                tones.document,
                tones.documentSoft,
                142,
                -1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Slide 2: a bell on the brand gradient, with a sample reminder over it.
class _RemindArt extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        const _Halo(),
        Positioned(
          top: 24,
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTones.of(context).heroGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.teal.withValues(alpha: 0.35),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: const Icon(Icons.notifications_active, size: 68, color: Colors.white),
          ),
        ),
        Positioned(
          bottom: 16,
          child: _Floating(
            angle: -2,
            padding: const EdgeInsets.all(AppSpace.md + 2),
            child: SizedBox(
              width: 280,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: AppTones.of(context).heroGradient,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(Icons.autorenew, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.appTitle,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Text(
                              l10n.onboardingSampleNow,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.onboardingSampleNotificationTitle,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          l10n.onboardingSampleNotificationBody,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Slide 3: a locked phone, with what "private by default" means as chips.
class _PrivateArt extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget chip(IconData icon, String label, double angle) => _Floating(
      angle: angle,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpace.sm),
          Text(label, style: theme.textTheme.labelLarge),
        ],
      ),
    );

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        const _Halo(),
        Positioned(
          top: 8,
          child: Container(
            width: 112,
            height: 176,
            decoration: BoxDecoration(
              gradient: AppTones.of(context).heroGradient,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white, width: 5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.teal.withValues(alpha: 0.35),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            alignment: const Alignment(0, -0.5),
            child: const Icon(Icons.lock_rounded, size: 48, color: Colors.white),
          ),
        ),
        PositionedDirectional(
          start: 4,
          top: 108,
          child: chip(Icons.phone_iphone, l10n.onboardingChipOnDevice, -4),
        ),
        PositionedDirectional(
          end: 4,
          top: 160,
          child: chip(Icons.person_off_outlined, l10n.onboardingChipNoAccount, 3),
        ),
        Positioned(
          bottom: 20,
          child: chip(Icons.cloud_done_outlined, l10n.onboardingChipBackup, -1.5),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const new({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: active ? 28 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? colors.primary : colors.outlineVariant,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
