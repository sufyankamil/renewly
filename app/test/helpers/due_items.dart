import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/domain/due_item_repository.dart';

/// Fixed "today" used across tests.
final testToday = DateTime(2026, 12, 6);

DueItem dueItem(String title, {required int inDays, DueItemKind kind = DueItemKind.document}) =>
    DueItem(
      id: title,
      title: title,
      kind: kind,
      dueOn: testToday.add(Duration(days: inDays)),
    );

/// Emits a fixed list. For widget tests that don't need a database.
class FakeDueItemRepository implements DueItemRepository {
  new(this.items);

  final List<DueItem> items;

  @override
  Stream<List<DueItem>> watchDueItems() => Stream.value(items);
}
