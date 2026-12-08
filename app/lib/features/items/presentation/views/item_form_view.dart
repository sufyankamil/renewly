import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_state.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_view_model.dart';
import 'package:renewly/features/items/presentation/widgets/item_category_ui.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// Document form (`s-review`, filled in by hand). With [original] it edits that saved
/// document instead of adding one.
class ItemFormView extends ConsumerStatefulWidget {
  const new({this.original, super.key});

  final Item? original;

  @override
  ConsumerState<ItemFormView> createState() => _ItemFormViewState();
}

class _ItemFormViewState extends ConsumerState<ItemFormView> {
  // Text controllers are View-only: they push every change to the ViewModel, which owns the
  // values.
  late final TextEditingController _title;
  late final TextEditingController _original;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(itemFormViewModelProvider(original: widget.original));
    _title = TextEditingController(text: initial.title);
    _original = TextEditingController(text: initial.originalLocation);
    _notes = TextEditingController(text: initial.notes);
  }

  @override
  void dispose() {
    _title.dispose();
    _original.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = itemFormViewModelProvider(original: widget.original);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final errors = state.visibleErrors;
    final dateFormat = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final theme = Theme.of(context);

    Future<DateTime?> pickDate(DateTime? initial) {
      final now = DateTime.now();
      return showDatePicker(
        context: context,
        initialDate: initial ?? now,
        firstDate: DateTime(now.year - 50),
        lastDate: DateTime(now.year + 50),
      );
    }

    Future<void> save() async {
      final id = await viewModel.save();
      if (id == null || !context.mounted) return;
      final title = state.title.trim();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.isEditing ? l10n.docFormUpdated(title) : l10n.docFormSaved(title)),
        ),
      );
      if (state.isEditing && context.canPop()) {
        // Back to the detail screen, which already shows the change.
        context.pop();
      } else {
        // Replaces the form with the new document, over whichever tab it was started from.
        final router = GoRouter.of(context);
        while (router.canPop()) {
          router.pop();
        }
        unawaited(router.push(AppRoutes.documentDetail(id)));
      }
    }

    final dateError = errors.contains(ItemFormError.issuedAfterExpiry)
        ? l10n.docFormDateError
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(state.isEditing ? l10n.docFormEditTitle : l10n.docFormNewTitle)),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          DropdownButtonFormField<ItemCategory>(
            initialValue: state.category,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.docFormType),
            items: [
              for (final category in ItemCategory.values)
                DropdownMenuItem(
                  value: category,
                  child: Row(
                    children: [
                      Icon(category.icon, size: 20),
                      const SizedBox(width: 12),
                      Flexible(child: Text(category.label(l10n), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
            ],
            onChanged: (category) => category == null ? null : viewModel.setCategory(category),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            onChanged: viewModel.setTitle,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.docFormName,
              hintText: l10n.docFormNameHint,
              counterText: '',
              errorText: errors.contains(ItemFormError.titleRequired)
                  ? l10n.docFormNameError
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _DateField(
                  label: l10n.docFormIssued,
                  value: state.issuedOn,
                  format: dateFormat,
                  onPick: () async {
                    final date = await pickDate(state.issuedOn);
                    if (date != null) viewModel.setIssued(date);
                  },
                  onClear: () => viewModel.setIssued(null),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateField(
                  label: l10n.docFormExpires,
                  value: state.expiresOn,
                  format: dateFormat,
                  onPick: () async {
                    final date = await pickDate(state.expiresOn);
                    if (date != null) viewModel.setExpires(date);
                  },
                  onClear: () => viewModel.setExpires(null),
                ),
              ),
            ],
          ),
          if (dateError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                dateError,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _original,
            onChanged: viewModel.setOriginalLocation,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.docFormOriginal,
              hintText: l10n.docFormOriginalHint,
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            onChanged: viewModel.setNotes,
            maxLength: 2000,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.docFormNotes,
              helperText: l10n.docFormNotesHelper,
              counterText: '',
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 8),
            child: Text(l10n.docFormRemindMe, style: theme.textTheme.labelLarge),
          ),
          if (state.expiresOn == null)
            Text(
              l10n.docFormRemindNeedsDate,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final days in {
                  ...itemReminderChoices,
                  ...state.reminderOffsetsDays,
                }.toList()..sort((a, b) => b - a))
                  FilterChip(
                    label: Text(l10n.daysBefore(days)),
                    selected: state.reminderOffsetsDays.contains(days),
                    onSelected: (_) => viewModel.toggleReminder(days),
                  ),
              ],
            ),
          if (state.submission.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                l10n.docFormSaveError,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
          child: FilledButton(
            onPressed: state.submission.isLoading ? null : save,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: state.submission.isLoading
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator())
                : Text(l10n.save),
          ),
        ),
      ),
    );
  }
}

/// A read-only date field: tap to pick a date, or clear it with the button at the end.
class _DateField extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.format,
    required this.onPick,
    required this.onClear,
  });

  final String label;
  final DateTime? value;
  final DateFormat format;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = value;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(4),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: date == null
                ? const Icon(Icons.calendar_today_outlined)
                : IconButton(
                    tooltip: l10n.docFormClearDate,
                    icon: const Icon(Icons.close),
                    onPressed: onClear,
                  ),
          ),
          child: Text(date == null ? l10n.docFormNoDate : format.format(date)),
        ),
      ),
    );
  }
}
