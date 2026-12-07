import 'package:renewly/features/home/domain/due_item.dart';

/// Source of the Home timeline. Implementations live in `data/`.
abstract interface class DueItemRepository {
  /// Emits every active item with a due date, and again whenever any of them changes.
  Stream<List<DueItem>> watchDueItems();
}
