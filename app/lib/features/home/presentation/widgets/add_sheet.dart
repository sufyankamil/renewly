import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// "Add to Renewly" bottom sheet over Home (`s-add`).
///
/// Subscriptions and documents added by hand work so far; scanning and importing are shown,
/// disabled, until their issues land.
class AddSheet extends StatelessWidget {
  const new({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    // Over the tab bar, not inside the Home tab, so the sheet gets the full height.
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) => const AddSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // Scrolls when large text makes the options taller than the sheet.
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l10n.addSheetTitle, style: Theme.of(context).textTheme.titleMedium),
            ),
            ListTile(
              leading: const Icon(Icons.document_scanner_outlined),
              title: Text(l10n.addSheetScan),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
            ),
            ListTile(
              leading: const Icon(Icons.autorenew),
              title: Text(l10n.addSheetSubscription),
              subtitle: Text(l10n.addSheetSubscriptionHint),
              onTap: () {
                // Push from the page under the sheet: the sheet's own context goes away.
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                unawaited(router.push(AppRoutes.newSubscription));
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_note),
              title: Text(l10n.addSheetManual),
              subtitle: Text(l10n.addSheetManualHint),
              onTap: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                unawaited(router.push(AppRoutes.newDocument));
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload_file),
              title: Text(l10n.addSheetImport),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
