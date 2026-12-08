import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_edit_view_model.dart';
import 'package:renewly/features/subscriptions/presentation/views/subscription_form_view.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// Edit a saved subscription: the subscription form (`s-sub-form`) filled in with its values,
/// opened from the detail screen (`s-sub-detail`).
class SubscriptionEditView extends ConsumerWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(subscriptionEditViewModelProvider(id));
    return switch (state) {
      AsyncData(value: final subscription?) => SubscriptionFormView(
        serviceKey: subscription.serviceKey,
        original: subscription,
      ),
      AsyncData() => _Message(l10n.subDetailNotFound),
      AsyncError() => _Message(l10n.subDetailError),
      _ => Scaffold(
        appBar: AppBar(title: Text(l10n.subFormEditTitle)),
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
    appBar: AppBar(title: Text(AppLocalizations.of(context).subFormEditTitle)),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(text, textAlign: TextAlign.center),
      ),
    ),
  );
}
