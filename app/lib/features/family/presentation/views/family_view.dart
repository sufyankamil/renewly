import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/family/presentation/view_models/family_view_model.dart';
import 'package:renewly/features/family/presentation/widgets/family_widgets.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/empty_state.dart';
import 'package:renewly/shared/widgets/section_header.dart';

/// Family (`s-family`): create or join a family, or see its members, invite, remove and
/// leave (ADR 0004).
class FamilyView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(familyViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.familyTitle)),
      body: switch (state) {
        AsyncData(:final value) when !value.signedIn => EmptyState(
          icon: Icons.family_restroom,
          title: l10n.familyEmptyTitle,
          message: l10n.familyProblemSignedOut,
          action: FilledButton(
            onPressed: () => context.push(AppRoutes.signUp),
            child: Text(l10n.settingsSignUp),
          ),
        ),
        AsyncData(:final value) when value.family == null => _NoFamily(value),
        AsyncData(:final value) => _Members(value.family!),
        AsyncError() => EmptyState(
          icon: Icons.error_outline,
          title: l10n.familyTitle,
          message: l10n.familyProblemFailed,
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Runs a family change and shows why it didn't work, if it didn't.
Future<bool> _report(BuildContext context, Future<FamilyProblem?> change) async {
  final problem = await change;
  if (problem == null) return true;
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(familyProblemText(AppLocalizations.of(context), problem))),
    );
  }
  return false;
}

class _NoFamily extends ConsumerWidget {
  const new(this.state);

  final FamilyState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpace.page),
      children: [
        EmptyState(
          icon: Icons.family_restroom,
          title: l10n.familyEmptyTitle,
          message: l10n.familyEmptyBody,
          compact: true,
        ),
        const SizedBox(height: AppSpace.xl),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => _CreateSheet.show(context, state.suggestedName),
          icon: const Icon(Icons.add),
          label: Text(l10n.familyCreate),
        ),
        const SizedBox(height: AppSpace.md),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => context.push(AppRoutes.familyJoin),
          icon: const Icon(Icons.vpn_key_outlined),
          label: Text(l10n.familyJoinWithCode),
        ),
      ],
    );
  }
}

class _Members extends ConsumerWidget {
  const new(this.family);

  final Family family;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final viewModel = ref.read(familyViewModelProvider.notifier);

    Future<void> leave() async {
      final others = family.otherNames;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.familyLeaveTitle),
          content: Text(
            others.isEmpty
                ? l10n.familyLeaveBodyAlone
                : l10n.familyLeaveBody(joinNames(l10n, others)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: colors.error),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.familyLeave),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      await _report(context, viewModel.leave());
    }

    Future<void> remove(FamilyMember member) async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.familyRemoveTitle(member.displayName)),
          content: Text(l10n.familyRemoveBody(member.displayName)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: colors.error),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.familyRemove),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      await _report(context, viewModel.remove(member.userId));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.page, AppSpace.sm, AppSpace.page, AppSpace.xl),
      children: [
        _FamilyCard(family),
        SectionHeader(l10n.familyMembers),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, member) in family.members.indexed) ...[
                if (i > 0) const Divider(indent: 72),
                _MemberRow(
                  member,
                  onRemove: family.youOwn && !member.isYou ? () => remove(member) : null,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        if (family.youOwn && !family.isFull) ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () => context.push(AppRoutes.familyInvite),
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: Text(l10n.familyInvite),
          ),
          const SizedBox(height: AppSpace.md),
        ],
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: colors.error,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: leave,
          icon: const Icon(Icons.logout),
          label: Text(l10n.familyLeave),
        ),
      ],
    );
  }
}

/// The family's name and size on the teal gradient.
class _FamilyCard extends StatelessWidget {
  const new(this.family);

  final Family family;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    const onHero = Colors.white;
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        gradient: AppTones.of(context).heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: onHero.withValues(alpha: 0.2),
              ),
              child: const Icon(Icons.family_restroom, color: onHero),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  family.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: onHero,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  '${l10n.familyMemberCount(family.members.length, Family.maxMembers)} · '
                  '${l10n.familyYouShare(family.sharedByYou)}, '
                  '${l10n.familyTheyShare(family.sharedByOthers)}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: onHero.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const new(this.member, {required this.onRemove});

  final FamilyMember member;

  /// Only the owner gets the ⋯ on the other members.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final date = DateFormat.MMMd(Localizations.localeOf(context).toString());
    final first = member.isOwner
        ? l10n.familyOwner
        : l10n.familyJoined(date.format(member.joinedAt.toLocal()));
    final letter = member.displayName.isEmpty ? '?' : member.displayName[0].toUpperCase();
    return ListTile(
      minTileHeight: 64,
      leading: ExcludeSemantics(
        child: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: Text(letter),
        ),
      ),
      title: Text(member.isYou ? l10n.familyYou(member.displayName) : member.displayName),
      subtitle: Text('$first · ${l10n.familyMemberShares(member.sharedCount)}'),
      trailing: onRemove == null
          ? null
          : PopupMenuButton<void>(
              tooltip: l10n.familyMemberOptions(member.displayName),
              icon: const Icon(Icons.more_horiz),
              itemBuilder: (context) => [
                PopupMenuItem<void>(
                  onTap: onRemove,
                  child: Text(l10n.familyRemove, style: TextStyle(color: colors.error)),
                ),
              ],
            ),
    );
  }
}

/// Create a family: its name and the user's own name.
class _CreateSheet extends ConsumerStatefulWidget {
  const new(this.suggestedName);

  final String suggestedName;

  static Future<void> show(BuildContext context, String suggestedName) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => _CreateSheet(suggestedName),
      );

  @override
  ConsumerState<_CreateSheet> createState() => _CreateSheetState();
}

class _CreateSheetState extends ConsumerState<_CreateSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  late final _you = TextEditingController(text: widget.suggestedName);
  bool _busy = false;
  FamilyProblem? _problem;

  @override
  void dispose() {
    _name.dispose();
    _you.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final problem = await ref
        .read(familyViewModelProvider.notifier)
        .create(name: _name.text, displayName: _you.text);
    if (!mounted) return;
    if (problem == null) {
      Navigator.pop(context);
    } else {
      setState(() {
        _busy = false;
        _problem = problem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.page,
        0,
        AppSpace.page,
        AppSpace.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.familyCreate, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpace.lg),
            TextFormField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              decoration: InputDecoration(
                labelText: l10n.familyNameLabel,
                hintText: l10n.familyNameHint,
                counterText: '',
              ),
              validator: (value) => (value ?? '').trim().isEmpty ? l10n.familyNameRequired : null,
            ),
            const SizedBox(height: AppSpace.md),
            DisplayNameField(controller: _you),
            if (_problem case final problem?) ...[
              const SizedBox(height: AppSpace.md),
              Text(
                familyProblemText(l10n, problem),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: AppSpace.xl),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: _busy ? null : _create,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.familyCreateAction),
            ),
          ],
        ),
      ),
    );
  }
}
