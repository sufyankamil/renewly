import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/features/family/presentation/widgets/family_widgets.dart';
import 'package:renewly/features/items/presentation/view_models/item_detail_view_model.dart';
import 'package:renewly/features/items/presentation/widgets/document_type_ui.dart';
import 'package:renewly/features/items/presentation/widgets/item_category_ui.dart';
import 'package:renewly/features/items/presentation/widgets/scan_page_image.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/countdown_pill.dart';
import 'package:renewly/shared/widgets/icon_badge.dart';
import 'package:renewly/shared/widgets/isolated.dart';

/// One document (`s-doc-detail`): when it expires, where the original is kept and its
/// reminders.
class ItemDetailView extends ConsumerWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(itemDetailViewModelProvider(id));

    return Scaffold(
      appBar: AppBar(
        title: Text(isolated(context, state.value?.item.title ?? '')),
        actions: [
          if (state.value case final detail? when !detail.isShared)
            TextButton(
              onPressed: () => unawaited(context.push(AppRoutes.editDocument(id))),
              child: Text(l10n.docDetailEdit),
            ),
        ],
      ),
      body: switch (state) {
        AsyncData(value: final detail?) => _Details(detail: detail),
        AsyncData() => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.docDetailNotFound, textAlign: TextAlign.center),
          ),
        ),
        AsyncError() => Center(child: Text(l10n.docDetailError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
      bottomNavigationBar: switch (state) {
        AsyncData(value: final detail?) when !detail.isShared => _Actions(id: id, detail: detail),
        _ => null,
      },
    );
  }
}

class _Details extends ConsumerWidget {
  const new({required this.detail});

  final ItemDetailState detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final item = detail.item;
    final owner = switch (detail.sharedBy) {
      null => null,
      '' => l10n.sharedSomeone,
      final name => name,
    };
    final expires = item.expiresOn;
    final days = detail.daysLeft;
    final expired = days != null && days < 0;
    final offsets = [...item.reminderOffsetsDays]..sort((a, b) => b - a);

    final tones = AppTones.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.page, AppSpace.sm, AppSpace.page, AppSpace.xl),
      children: [
        if (owner != null) ...[
          SharedByBanner(name: owner, scanElsewhere: true),
          const SizedBox(height: AppSpace.md),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              children: [
                if (detail.pages.isNotEmpty)
                  _ScanPreview(id: item.id, pages: detail.pages)
                else
                  IconBadge(
                    icon: item.category.icon,
                    size: 80,
                    foreground: tones.document,
                    background: tones.documentSoft,
                  ),
                const SizedBox(height: AppSpace.lg),
                Text(
                  expires == null
                      ? l10n.docDetailNoExpiry
                      : expired
                      ? l10n.docDetailExpired(date.format(expires))
                      : l10n.docDetailExpires(date.format(expires)),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                if (days != null) ...[
                  const SizedBox(height: AppSpace.md),
                  CountdownPill(days: days),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.xs),
            child: Column(
              children: [
                if (docTypeLabel(item.docType, l10n) case final type?) ...[
                  _Row(icon: Icons.description_outlined, label: l10n.docFormDocType, value: type),
                  const Divider(),
                ],
                _Row(
                  icon: Icons.category_outlined,
                  label: l10n.docDetailCategory,
                  value: item.category.label(l10n),
                ),
                const Divider(),
                _Row(
                  icon: Icons.event_outlined,
                  label: l10n.docFormIssued,
                  value: item.issuedOn == null ? l10n.docFormNoDate : date.format(item.issuedOn!),
                ),
                const Divider(),
                _Row(
                  icon: Icons.place_outlined,
                  label: l10n.docFormOriginal,
                  value: item.originalLocation ?? l10n.docFormNoDate,
                ),
                const Divider(),
                _Row(
                  icon: Icons.notifications_outlined,
                  label: l10n.docDetailReminders,
                  value: expires == null || offsets.isEmpty
                      ? l10n.docDetailNone
                      : l10n.docDetailRemindersValue(offsets.join(', ')),
                ),
              ],
            ),
          ),
        ),
        if (detail.inFamily && !detail.isShared) ...[
          const SizedBox(height: AppSpace.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
              child: ShareWithFamilyTile(
                value: item.sharedWithFamily,
                hint: l10n.shareDocumentHint,
                onChanged: (on) async {
                  final saved = await ref
                      .read(itemDetailViewModelProvider(item.id).notifier)
                      .setSharedWithFamily(on: on);
                  if (!saved && context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.shareSaveFailed)));
                  }
                },
              ),
            ),
          ),
        ],
        if (item.notes case final notes?) ...[
          const SizedBox(height: AppSpace.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.docFormNotes,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(notes),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The first scanned page. Tapping it opens every page full screen.
class _ScanPreview extends StatelessWidget {
  const new({required this.id, required this.pages});

  final String id;
  final List<String> pages;

  static const _height = 200.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AppRadius.md);
    return Semantics(
      button: true,
      label: l10n.docDetailImage(pages.length),
      excludeSemantics: true,
      child: Material(
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        color: theme.colorScheme.surfaceContainer,
        child: InkWell(
          onTap: () => unawaited(context.push(AppRoutes.documentPages(id))),
          child: SizedBox(
            height: _height,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) =>
                      ScanPageImage(path: pages.first, decodeWidth: constraints.maxWidth),
                ),
                if (pages.length > 1)
                  PositionedDirectional(
                    end: AppSpace.sm,
                    bottom: AppSpace.sm,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.inverseSurface.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.sm,
                          vertical: AppSpace.xs,
                        ),
                        child: Text(
                          l10n.docDetailPageCount(pages.length),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onInverseSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const new({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpace.md),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends ConsumerWidget {
  const new({required this.id, required this.detail});

  final String id;
  final ItemDetailState detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final title = detail.item.title;
    final viewModel = ref.read(itemDetailViewModelProvider(id).notifier);

    Future<void> markRenewed() async {
      final now = ref.read(todayProvider);
      final current = detail.item.expiresOn;
      final suggested = current != null && current.isAfter(now)
          ? DateTime(current.year + 1, current.month, current.day)
          : DateTime(now.year + 1, now.month, now.day);
      final picked = await showDatePicker(
        context: context,
        helpText: l10n.docDetailNewExpiry,
        initialDate: suggested,
        firstDate: DateTime(now.year - 1),
        lastDate: DateTime(now.year + 50),
      );
      if (picked == null || !context.mounted) return;
      final saved = await viewModel.markRenewed(picked);
      if (!context.mounted) return;
      final when = DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(picked);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(saved ? l10n.docDetailRenewed(title, when) : l10n.docDetailRenewFailed),
        ),
      );
    }

    Future<void> delete() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.docDetailDeleteTitle(title)),
          content: Text(l10n.docDetailDeleteBody),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.docDetailDelete),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      final deleted = await viewModel.delete();
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      if (!deleted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.docDetailDeleteFailed)));
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.docDetailDeleted(title))));
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.vault);
      }
    }

    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(AppSpace.page, AppSpace.sm, AppSpace.page, AppSpace.lg),
      child: Row(
        children: [
          Expanded(
            child: FilledButton(
              onPressed: () => unawaited(markRenewed()),
              child: Text(l10n.docDetailMarkRenewed),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: () => unawaited(delete()),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.error,
              side: BorderSide(color: AppColors.danger.withValues(alpha: 0.4)),
            ),
            child: Text(l10n.docDetailDelete),
          ),
        ],
      ),
    );
  }
}
