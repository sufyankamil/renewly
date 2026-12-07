import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/domain/due_item_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'in_memory_due_item_repository.g.dart';

/// Temporary implementation until the drift database lands (it will be replaced by a
/// `DriftDueItemRepository` without changing any ViewModel or View).
class InMemoryDueItemRepository implements DueItemRepository {
  new([List<DueItem> items = const []]) : _items = List.unmodifiable(items);

  final List<DueItem> _items;

  @override
  Stream<List<DueItem>> watchDueItems() => Stream.value(_items);
}

@Riverpod(keepAlive: true)
DueItemRepository dueItemRepository(Ref ref) => InMemoryDueItemRepository();
