import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/family/presentation/widgets/family_widgets.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/shared/widgets/countdown_pill.dart';
import 'package:renewly/shared/widgets/icon_badge.dart';

/// A row on the Home timeline: tinted kind badge, title, subtitle and a countdown pill.
class DueItemTile extends ConsumerWidget {
  const new({required this.item, super.key, this.onTap});

  final DueItem item;

  /// Opens the item. Null while its kind has no detail screen.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tones = AppTones.of(context);
    final days = daysBetween(ref.watch(todayProvider), item.dueOn);
    final document = item.kind == DueItemKind.document;
    // A subscription shows its price, a document where its original is kept (#98).
    final amount = item.amountMinor;
    final currency = item.currency;
    final subtitle =
        item.subtitle ??
        (document
            ? item.location
            : amount == null || currency == null
            ? null
            : formatMoney(amount, currency));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: 6),
        leading: IconBadge(
          icon: document ? Icons.description_outlined : Icons.autorenew,
          foreground: document ? tones.document : tones.subscription,
          background: document ? tones.documentSoft : tones.subscriptionSoft,
        ),
        title: SharedTitle(item.title, shared: item.shared),
        subtitle: subtitle == null
            ? null
            : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: CountdownPill(days: days),
      ),
    );
  }
}
