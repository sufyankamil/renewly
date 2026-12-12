import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_colors.dart';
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
        // Hidden from touch and screen readers while locked.
        ExcludeSemantics(
          excluding: lock.locked,
          child: IgnorePointer(ignoring: lock.locked, child: child),
        ),
        if (lock.locked) const LockView() else if (lock.covered) const _Cover(),
      ],
    );
  }
}

/// The lock screen. It shows the system prompt by itself once, and again from Unlock.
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
    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.page),
          child: Column(
            children: [
              const Spacer(),
              ExcludeSemantics(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Icon(Icons.lock_outline, size: 36, color: theme.colorScheme.primary),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              Semantics(
                header: true,
                child: Text(
                  l10n.appLockTitle,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                l10n.appLockMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _asking ? null : () => unawaited(_unlock()),
                  icon: const Icon(Icons.fingerprint),
                  label: Text(l10n.appLockUnlock),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the app switcher shows while App lock is on.
class _Cover extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExcludeSemantics(
      child: ColoredBox(
        color: theme.colorScheme.surface,
        child: Center(child: Icon(Icons.lock_outline, size: 48, color: theme.colorScheme.primary)),
      ),
    );
  }
}
