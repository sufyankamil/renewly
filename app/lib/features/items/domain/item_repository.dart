import 'package:renewly/features/items/domain/item.dart';

abstract interface class ItemRepository {
  /// Active, non-deleted items, soonest expiry first (items without a date last).
  Stream<List<Item>> watchActive();

  /// One item, or null if it doesn't exist or was deleted.
  Stream<Item?> watch(String id);

  /// The ids of every saved document, whatever its status. Deleted ones are left out.
  Future<Set<String>> savedIds();

  /// Every document that isn't deleted, whatever its status (for Export, issue #74).
  Future<List<Item>> all();

  /// Inserts or updates. Throws [InvalidItemException] if the rules aren't met.
  Future<void> save(Item item);

  /// Soft delete, so the deletion syncs to other devices.
  Future<void> delete(String id);
}
