import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/document_scanner.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/features/family/presentation/widgets/family_widgets.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_state.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_view_model.dart';
import 'package:renewly/features/items/presentation/widgets/document_type_ui.dart';
import 'package:renewly/features/items/presentation/widgets/item_category_ui.dart';
import 'package:renewly/features/items/presentation/widgets/scan_page_image.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// Document form (`s-review`). Filled in by hand, or after a scan when [scanSource] is set: it
/// opens the scanner (`s-scan`) first and keeps the pages with the new document. With
/// [original] it edits that saved document instead of adding one.
class ItemFormView extends ConsumerStatefulWidget {
  const new({this.original, this.scanSource, super.key});

  final Item? original;
  final ScanSource? scanSource;

  @override
  ConsumerState<ItemFormView> createState() => _ItemFormViewState();
}

class _ItemFormViewState extends ConsumerState<ItemFormView> {
  // Text controllers are View-only: they push every change to the ViewModel, which owns the
  // values.
  late final TextEditingController _title;
  late final TextEditingController _original;
  late final TextEditingController _notes;

  ItemFormViewModelProvider get _provider =>
      itemFormViewModelProvider(original: widget.original, scanSource: widget.scanSource);

  @override
  void initState() {
    super.initState();
    final initial = ref.read(_provider);
    _title = TextEditingController(text: initial.title);
    _original = TextEditingController(text: initial.originalLocation);
    _notes = TextEditingController(text: initial.notes);
    if (widget.scanSource != null && widget.original == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_scan()));
    }
  }

  /// Opens the scanner over the form. Cancelling it closes the form too: nothing was added.
  Future<void> _scan() async {
    final l10n = AppLocalizations.of(context);
    final outcome = await ref.read(_provider.notifier).scan(nameFor: (kind) => kind.label(l10n));
    if (!mounted) return;
    void tell(String message) =>
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    switch (outcome) {
      case ScanOutcome.scanned:
        break;
      case ScanOutcome.cancelled:
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.home);
        }
      case ScanOutcome.failed:
        tell(l10n.docFormScanFailed);
      case ScanOutcome.permissionDenied:
        tell(l10n.docFormScanPermission);
    }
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
    final provider = _provider;
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final errors = state.visibleErrors;
    final dateFormat = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final theme = Theme.of(context);
    final tones = AppTones.of(context);

    // The scan can fill the name in after the field was built.
    ref.listen(provider.select((s) => s.title), (_, title) {
      if (_title.text != title) _title.text = title;
    });

    /// Marks a field the scan or AI filled in, or highlights one neither could.
    InputDecoration fromScan(InputDecoration decoration, ScanField field) {
      if (state.fromAi.contains(field)) {
        return decoration.copyWith(
          helper: _ScanHint(
            icon: Icons.auto_awesome,
            text: l10n.docFormFromAi,
            color: theme.colorScheme.primary,
          ),
        );
      }
      if (state.fromScan.contains(field)) {
        return decoration.copyWith(
          helper: _ScanHint(
            icon: Icons.auto_awesome,
            text: l10n.docFormFromScan,
            color: theme.colorScheme.primary,
          ),
        );
      }
      if (state.notFound.contains(field)) {
        final border = theme.inputDecorationTheme.enabledBorder ?? const OutlineInputBorder();
        return decoration.copyWith(
          helper: _ScanHint(
            icon: Icons.help_outline,
            text: l10n.docFormNotFound,
            color: tones.soon,
          ),
          enabledBorder: border.copyWith(borderSide: BorderSide(color: tones.soon, width: 1.5)),
        );
      }
      return decoration;
    }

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
      appBar: AppBar(
        title: Text(
          state.isEditing
              ? l10n.docFormEditTitle
              : state.hasScan
              ? l10n.docFormScanTitle
              : l10n.docFormNewTitle,
        ),
        actions: [
          if (state.hasScan)
            TextButton(onPressed: viewModel.skipScan, child: Text(l10n.docFormSkipScan)),
        ],
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          if (state.hasScan) ...[
            _ScanStrip(pages: state.pages),
            const SizedBox(height: AppSpace.md),
            _ScanBanner(
              reading: state.reading,
              readSomething: state.fromScan.isNotEmpty || state.fromAi.isNotEmpty,
            ),
            if (state.ai != AiStatus.off) ...[
              const SizedBox(height: AppSpace.md),
              _AiPanel(
                status: state.ai,
                onAsk: () => viewModel.readWithAi(nameFor: (kind) => kind.label(l10n)),
              ),
            ],
            const SizedBox(height: AppSpace.xl),
          ],
          _SheetField(
            decoration: InputDecoration(
              labelText: l10n.docFormDocType,
              hintText: l10n.docFormDocTypeHint,
              // Keeps the hint visible while no type is picked.
              floatingLabelBehavior: FloatingLabelBehavior.always,
            ),
            value: docTypeLabel(state.docType, l10n),
            icon: state.knownDocType?.icon,
            onTap: () async {
              final picked = await DocumentTypeSheet.show(
                context,
                types: state.offeredTypes,
                selected: state.docType,
              );
              if (picked != null) viewModel.setDocType(picked.type);
            },
          ),
          const SizedBox(height: 16),
          // A sheet rather than a dropdown menu, which would cover the field it belongs to.
          _SheetField(
            decoration: fromScan(InputDecoration(labelText: l10n.docFormCategory), ScanField.type),
            value: state.category.label(l10n),
            icon: state.category.icon,
            onTap: () async {
              final picked = await _CategorySheet.show(context, state.category);
              if (picked != null) viewModel.setCategory(picked);
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            onChanged: viewModel.setTitle,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: fromScan(
              InputDecoration(
                labelText: l10n.docFormName,
                hintText: l10n.docFormNameHint,
                counterText: '',
                errorText: errors.contains(ItemFormError.titleRequired)
                    ? l10n.docFormNameError
                    : null,
              ),
              ScanField.name,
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
                  decorate: (decoration) => fromScan(decoration, ScanField.issued),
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
                  decorate: (decoration) => fromScan(decoration, ScanField.expires),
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
          if (state.inFamily) ...[
            const SizedBox(height: 16),
            ShareWithFamilyTile(
              value: state.sharedWithFamily,
              hint: l10n.shareDocumentHint,
              onChanged: (on) => viewModel.setSharedWithFamily(on: on),
            ),
          ],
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
          padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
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

/// What happened to the scan's text: being read, read, or not readable.
/// A form field that shows [value] with its [icon], or the hint, and opens a sheet on tap:
/// the document type and category pickers. Unlike a dropdown menu, the sheet never covers the
/// field.
class _SheetField extends StatelessWidget {
  const new({
    required this.decoration,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final InputDecoration decoration;

  /// What is picked, or null for nothing.
  final String? value;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: InputDecorator(
          isEmpty: value == null,
          decoration: decoration.copyWith(suffixIcon: const Icon(Icons.arrow_drop_down)),
          child: value == null
              ? null
              : Row(
                  children: [
                    if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 12)],
                    Flexible(
                      child: Text(
                        value,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Bottom sheet to pick a document's category.
class _CategorySheet extends StatelessWidget {
  const new({required this.selected});

  final ItemCategory selected;

  static Future<ItemCategory?> show(BuildContext context, ItemCategory selected) =>
      showModalBottomSheet<ItemCategory>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => _CategorySheet(selected: selected),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l10n.docFormCategory, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final category in ItemCategory.values)
              ListTile(
                leading: Icon(category.icon),
                title: Text(category.label(l10n)),
                trailing: category == selected ? const Icon(Icons.check) : null,
                onTap: () => Navigator.of(context).pop(category),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScanBanner extends StatelessWidget {
  const new({required this.reading, required this.readSomething});

  final bool reading;
  final bool readSomething;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tones = AppTones.of(context);
    final (title, body) = reading
        ? (l10n.docFormReading, null)
        : readSomething
        ? (l10n.docFormReadTitle, l10n.docFormReadBody)
        : (l10n.docFormNotReadTitle, l10n.docFormNotReadBody);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: readSomething || reading ? tones.documentSoft : tones.soonSoft,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (reading)
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  readSomething ? Icons.auto_awesome : Icons.edit_note,
                  size: 20,
                  color: readSomething ? tones.document : tones.soon,
                ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    if (body != null) ...[
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        body,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// AI reading of the scan (issue #64, ADR 0003): what it sends and to whom, the button to ask
/// for it, and how it went. Only shown to a signed-in user whose scan had text.
class _AiPanel extends StatelessWidget {
  const new({required this.status, required this.onAsk});

  final AiStatus status;
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final message = switch (status) {
      AiStatus.off || AiStatus.ready => null,
      AiStatus.reading => l10n.docFormAiReading,
      AiStatus.filled => l10n.docFormAiFilled,
      AiStatus.nothingNew => l10n.docFormAiNothing,
      AiStatus.limited => l10n.docFormAiLimited,
      AiStatus.offline => l10n.docFormAiOffline,
      AiStatus.failed => l10n.docFormAiFailed,
    };
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message != null)
            Row(
              children: [
                if (status == AiStatus.reading) ...[
                  const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: AppSpace.sm),
                ],
                Expanded(child: Text(message, style: theme.textTheme.bodyMedium)),
              ],
            ),
          if (status.canAsk) ...[
            if (message != null) const SizedBox(height: AppSpace.sm),
            OutlinedButton.icon(
              onPressed: onAsk,
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: Text(l10n.docFormAiAction),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(l10n.docFormAiNote, style: muted),
          ],
        ],
      ),
    );
  }
}

/// A small line under a field: "From your scan", "Filled in by AI" or "Not found on the scan".
class _ScanHint extends StatelessWidget {
  const new({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: color);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: AppSpace.xs),
        Flexible(child: Text(text, style: style)),
      ],
    );
  }
}

/// Thumbnails of the scanned pages, side by side.
class _ScanStrip extends StatelessWidget {
  const new({required this.pages});

  final List<String> pages;

  static const _height = 140.0;
  static const double _width = _height * 0.75;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final outline = Theme.of(context).colorScheme.outlineVariant;
    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: pages.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.sm),
        itemBuilder: (context, index) => Semantics(
          image: true,
          label: l10n.scanPageLabel(index + 1, pages.length),
          child: Container(
            width: _width,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: outline),
            ),
            child: ScanPageImage(path: pages[index], decodeWidth: _width),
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
    required this.decorate,
  });

  final String label;
  final DateTime? value;
  final DateFormat format;
  final VoidCallback onPick;
  final VoidCallback onClear;

  /// Adds the scan's mark or highlight, if any.
  final InputDecoration Function(InputDecoration) decorate;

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
          decoration: decorate(
            InputDecoration(
              labelText: label,
              suffixIcon: date == null
                  ? const Icon(Icons.calendar_today_outlined)
                  : IconButton(
                      tooltip: l10n.docFormClearDate,
                      icon: const Icon(Icons.close),
                      onPressed: onClear,
                    ),
            ),
          ),
          child: Text(date == null ? l10n.docFormNoDate : format.format(date)),
        ),
      ),
    );
  }
}
