import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

class DueItemTile extends ConsumerWidget {
  const new({required this.item, super.key, this.onTap});

  final DueItem item;

  /// Opens the item. Null while its kind has no detail screen.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final days = daysBetween(ref.watch(todayProvider), item.dueOn);
    final overdue = days < 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          item.kind == DueItemKind.document ? Icons.description_outlined : Icons.autorenew,
        ),
        title: Text(item.title),
        subtitle: item.subtitle == null ? null : Text(item.subtitle!),
        trailing: Text(
          overdue ? l10n.overdueByDays(-days) : l10n.dueInDays(days),
          style: TextStyle(color: overdue ? colors.error : null),
        ),
      ),
    );
  }
}
