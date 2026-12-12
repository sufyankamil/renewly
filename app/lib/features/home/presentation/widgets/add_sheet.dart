import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/icon_badge.dart';

/// "Add to Renewly" bottom sheet over Home (`s-add`).
///
/// Scanning and importing open the document form with the pages attached; "Add manually"
/// opens it empty. Importing takes photos only: PDFs come later.
class AddSheet extends StatelessWidget {
  const new({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    // Over the tab bar, not inside the Home tab, so the sheet gets the full height.
    useRootNavigator: true,
    // As tall as its options, instead of the default 9/16 of the screen, which cuts off the
    // last one on smaller phones. It still scrolls when large text makes it taller.
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const AddSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tones = AppTones.of(context);
    Widget badge(IconData icon, Color foreground, Color background) =>
        IconBadge(icon: icon, foreground: foreground, background: background);

    // Push from the page under the sheet: the sheet's own context goes away.
    void open(String location) {
      final router = GoRouter.of(context);
      Navigator.of(context).pop();
      unawaited(router.push(location));
    }

    // Scrolls when large text makes the options taller than the sheet.
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.xl, 0, AppSpace.xl, AppSpace.sm),
              child: Text(l10n.addSheetTitle, style: Theme.of(context).textTheme.titleLarge),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: 4),
              leading: badge(Icons.document_scanner_outlined, tones.document, tones.documentSoft),
              title: Text(l10n.addSheetScan),
              subtitle: Text(l10n.addSheetScanHint),
              onTap: () => open(AppRoutes.scanDocument),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: 4),
              leading: badge(Icons.autorenew, tones.subscription, tones.subscriptionSoft),
              title: Text(l10n.addSheetSubscription),
              subtitle: Text(l10n.addSheetSubscriptionHint),
              onTap: () => open(AppRoutes.newSubscription),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: 4),
              leading: badge(Icons.edit_note, tones.document, tones.documentSoft),
              title: Text(l10n.addSheetManual),
              subtitle: Text(l10n.addSheetManualHint),
              onTap: () => open(AppRoutes.newDocument),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: 4),
              leading: badge(Icons.photo_library_outlined, tones.document, tones.documentSoft),
              title: Text(l10n.addSheetImport),
              subtitle: Text(l10n.addSheetImportHint),
              onTap: () => open(AppRoutes.importDocument),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
