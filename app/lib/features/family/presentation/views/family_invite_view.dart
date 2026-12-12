import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/features/family/presentation/view_models/family_invite_view_model.dart';
import 'package:renewly/features/family/presentation/widgets/family_widgets.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/empty_state.dart';

/// Invite someone (`s-family-invite`): the family's code, to share however the user likes.
class FamilyInviteView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final invite = ref.watch(familyInviteViewModelProvider);
    final viewModel = ref.read(familyInviteViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.familyInvite)),
      body: switch (invite) {
        AsyncData(:final value) => ListView(
          padding: const EdgeInsets.all(AppSpace.page),
          children: [
            Text(l10n.familyInviteBody, style: theme.textTheme.bodyLarge),
            const SizedBox(height: AppSpace.xl),
            Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.xl),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                children: [
                  Semantics(
                    label: value.code.split('').join(' '),
                    excludeSemantics: true,
                    child: SelectableText(
                      value.display,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 4,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    l10n.familyInviteExpiry(
                      DateFormat.MMMd(Localizations.localeOf(context).toString())
                          .format(value.expiresAt.toLocal()),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            Builder(
              builder: (button) => FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () {
                  final box = button.findRenderObject() as RenderBox?;
                  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
                  unawaited(
                    viewModel.share(l10n.familyInviteMessage(value.display), origin: origin),
                  );
                },
                icon: const Icon(Icons.ios_share),
                label: Text(l10n.familyInviteShare),
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: () async {
                final problem = await viewModel.cancel();
                if (!context.mounted) return;
                if (problem == null) {
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(familyProblemText(l10n, problem))));
                }
              },
              child: Text(l10n.familyInviteCancel),
            ),
            const SizedBox(height: AppSpace.xl),
            const FamilyPrivacyNote(),
          ],
        ),
        AsyncError(:final error) => EmptyState(
          icon: Icons.error_outline,
          title: l10n.familyInvite,
          message: familyProblemText(l10n, familyProblemOf(error)),
          action: OutlinedButton(
            onPressed: () => ref.invalidate(familyInviteViewModelProvider),
            child: Text(l10n.familyTryAgain),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
