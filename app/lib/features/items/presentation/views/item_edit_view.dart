import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/features/items/presentation/view_models/item_edit_view_model.dart';
import 'package:renewly/features/items/presentation/views/item_form_view.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// Edit a saved document: the document form filled in with its values, opened from the
/// detail screen (`s-doc-detail`).
class ItemEditView extends ConsumerWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(itemEditViewModelProvider(id))) {
      AsyncData(value: final item?) => ItemFormView(original: item),
      AsyncData() => _Message(l10n.docDetailNotFound),
      AsyncError() => _Message(l10n.docDetailError),
      _ => Scaffold(
        appBar: AppBar(title: Text(l10n.docFormEditTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

class _Message extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).docFormEditTitle)),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(text, textAlign: TextAlign.center),
      ),
    ),
  );
}
