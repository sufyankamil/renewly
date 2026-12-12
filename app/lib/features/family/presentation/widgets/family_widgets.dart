import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/isolated.dart';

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

/// Share with family (ADR 0004), above Save on the forms and on the owner's detail screens.
class ShareWithFamilyTile extends StatelessWidget {
  const new({required this.value, required this.hint, required this.onChanged, super.key});

  final bool value;
  final String hint;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(Icons.family_restroom, color: colors.primary),
      title: Text(l10n.shareWithFamily),
      subtitle: Text(hint),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// "Shared by Sara" on a shared item's detail screen, with what that means.
class SharedByBanner extends StatelessWidget {
  const new({required this.name, super.key, this.scanElsewhere = false});

  /// The owner's display name.
  final String name;

  /// For a document: its scan stays on the owner's phone.
  final bool scanElsewhere;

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
          Icon(Icons.family_restroom, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sharedBy(name),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  [
                    if (scanElsewhere) l10n.sharedScanOnPhone(name),
                    l10n.sharedReadOnly(name),
                  ].join(' · '),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small mark on list rows for items another member shared. Their detail screen names who.
class SharedMark extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Icon(
      Icons.family_restroom,
      size: 16,
      color: Theme.of(context).colorScheme.primary,
      semanticLabel: l10n.sharedBy(l10n.sharedSomeone),
    );
  }
}

/// A list row's title, with [SharedMark] after it for what another member shared.
class SharedTitle extends StatelessWidget {
  const new(this.text, {required this.shared, super.key});

  final String text;
  final bool shared;

  @override
  Widget build(BuildContext context) {
    final title = Text(isolated(context, text), maxLines: 1, overflow: TextOverflow.ellipsis);
    if (!shared) return title;
    return Row(
      children: [
        Flexible(child: title),
        const SizedBox(width: AppSpace.xs + 2),
        const SharedMark(),
      ],
    );
  }
}
