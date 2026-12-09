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
    final tones = AppTones.of(context);
    final colors = Theme.of(context).colorScheme;
    Widget badge(IconData icon, Color foreground, Color background, {bool enabled = true}) =>
        IconBadge(
          icon: icon,
          foreground: enabled ? foreground : colors.outline,
          background: enabled ? background : colors.surfaceContainer,
        );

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
              leading: badge(
                Icons.document_scanner_outlined,
                tones.subscription,
                tones.subscriptionSoft,
                enabled: false,
              ),
              title: Text(l10n.addSheetScan),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: 4),
              leading: badge(Icons.autorenew, tones.subscription, tones.subscriptionSoft),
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
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: 4),
              leading: badge(Icons.edit_note, tones.document, tones.documentSoft),
              title: Text(l10n.addSheetManual),
              subtitle: Text(l10n.addSheetManualHint),
              onTap: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                unawaited(router.push(AppRoutes.newDocument));
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: 4),
              leading: badge(Icons.upload_file, tones.document, tones.documentSoft, enabled: false),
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
