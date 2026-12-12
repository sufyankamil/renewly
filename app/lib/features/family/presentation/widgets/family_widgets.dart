import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// One line for each reason a family action didn't work.
String familyProblemText(AppLocalizations l10n, FamilyProblem problem) => switch (problem) {
  FamilyProblem.offline => l10n.familyProblemOffline,
  FamilyProblem.inviteInvalid => l10n.familyProblemInvite,
  FamilyProblem.familyFull => l10n.familyProblemFull,
  FamilyProblem.alreadyInFamily => l10n.familyProblemAlreadyIn,
  FamilyProblem.notOwner => l10n.familyProblemNotOwner,
  FamilyProblem.notSignedIn => l10n.familyProblemSignedOut,
  FamilyProblem.notInFamily || FamilyProblem.failed => l10n.familyProblemFailed,
};

/// The problem behind an error from a family call.
FamilyProblem familyProblemOf(Object error) =>
    error is FamilyException ? error.problem : FamilyProblem.failed;

/// Names as one phrase: "Sara", "Sara and Adam", "Sufyan, Sara and Adam".
String joinNames(AppLocalizations l10n, List<String> names) {
  if (names.isEmpty) return '';
  if (names.length == 1) return names.single;
  return l10n.familyAnd(names.sublist(0, names.length - 1).join(', '), names.last);
}

/// "Only what you choose": what the family can and can't see (invite and join screens).
class FamilyPrivacyNote extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.familyPrivacyTitle,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(l10n.familyPrivacyBody, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The "Your name" field on the create sheet and the join screen.
class DisplayNameField extends StatelessWidget {
  const new({required this.controller, super.key, this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      textCapitalization: TextCapitalization.words,
      maxLength: DisplayNames.maxLength,
      autofillHints: const [AutofillHints.givenName],
      decoration: InputDecoration(
        labelText: l10n.familyYourName,
        hintText: l10n.familyYourNameHint,
        helperText: l10n.familyYourNameHelp,
        counterText: '',
      ),
      validator: (value) => (value ?? '').trim().isEmpty ? l10n.familyYourNameRequired : null,
    );
  }
}
