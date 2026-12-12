import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/family/presentation/view_models/family_join_view_model.dart';
import 'package:renewly/features/family/presentation/widgets/family_widgets.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// Join a family (`s-family-join`): enter the code, see who's in the family, then join.
class FamilyJoinView extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<FamilyJoinView> createState() => _FamilyJoinViewState();
}

class _FamilyJoinViewState extends ConsumerState<FamilyJoinView> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _you = TextEditingController();
  bool _busy = false;
  FamilyProblem? _problem;

  @override
  void initState() {
    super.initState();
    _you.text = ref.read(familyJoinViewModelProvider).suggestedName;
  }

  @override
  void dispose() {
    _code.dispose();
    _you.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final problem = await ref.read(familyJoinViewModelProvider.notifier).join(_you.text);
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
    final state = ref.watch(familyJoinViewModelProvider);
    final viewModel = ref.read(familyJoinViewModelProvider.notifier);
    final preview = state.preview;
    final found = preview.value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.familyJoinTitle)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.page),
          children: [
            TextField(
              controller: _code,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              maxLength: InviteCodes.length + 1,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9- ]')),
                TextInputFormatter.withFunction(
                  (old, value) => value.copyWith(text: value.text.toUpperCase()),
                ),
              ],
              style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 3),
              decoration: InputDecoration(
                labelText: l10n.familyCodeLabel,
                hintText: 'K7QM-4XPA',
                counterText: '',
                suffixIcon: preview.isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(AppSpace.md),
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : found != null
                    ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                    : null,
                errorText: preview.hasError && !preview.isLoading
                    ? familyProblemText(l10n, familyProblemOf(preview.error!))
                    : null,
              ),
              onChanged: viewModel.codeChanged,
            ),
            if (found != null) ...[
              const SizedBox(height: AppSpace.xl),
              Text(
                l10n.familyJoining(found.familyName),
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                l10n.familyJoinBody(joinNames(l10n, found.memberNames)),
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpace.xl),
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
                onPressed: _busy ? null : _join,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.familyJoinAction),
              ),
            ],
            const SizedBox(height: AppSpace.sm),
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.familyNotNow),
            ),
            const SizedBox(height: AppSpace.xl),
            const FamilyPrivacyNote(),
          ],
        ),
      ),
    );
  }
}
