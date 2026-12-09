import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/features/onboarding/presentation/view_models/onboarding_view_model.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// Onboarding (`s-onboard`): three slides, shown on first launch only.
///
/// "Get started" goes to Home with no account. "I already have an account" waits for
/// sign-in (`s-auth`). Notification permission is not asked here.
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
    final slide = ref.watch(onboardingViewModelProvider);
    final slides = [
      (Icons.event_available_outlined, l10n.onboardingTrackTitle, l10n.onboardingTrackBody),
      (Icons.notifications_active_outlined, l10n.onboardingRemindTitle, l10n.onboardingRemindBody),
      (Icons.lock_outline, l10n.onboardingPrivateTitle, l10n.onboardingPrivateBody),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: ref.read(onboardingViewModelProvider.notifier).showSlide,
                  children: [
                    for (final (icon, title, body) in slides)
                      _Slide(icon: icon, title: title, body: body),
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
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: () => unawaited(_getStarted()),
                  child: Text(l10n.onboardingGetStarted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const new({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 48),
          CircleAvatar(
            radius: 72,
            backgroundColor: theme.colorScheme.secondaryContainer,
            child: Icon(icon, size: 72, color: theme.colorScheme.onSecondaryContainer),
          ),
          const SizedBox(height: 40),
          Text(title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(
            body,
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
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
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: active ? 20 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? colors.primary : colors.outlineVariant,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
