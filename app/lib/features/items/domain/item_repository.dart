import 'package:renewly/features/family/domain/shared_row_read_only.dart';
import 'package:renewly/features/items/domain/item.dart';

abstract interface class ItemRepository {
  /// Active, non-deleted items, soonest expiry first (items without a date last).
  Stream<List<Item>> watchActive();

  /// One item, or null if it doesn't exist or was deleted.
  Stream<Item?> watch(String id);

  /// The ids of every saved document, whatever its status. Deleted ones are left out.
  Future<Set<String>> savedIds();

  /// The user's own documents that aren't deleted, whatever their status (for Export, issue
  /// #74). Documents other family members shared are left out.
  Future<List<Item>> all();

  /// Inserts or updates. Throws [InvalidItemException] if the rules aren't met, and
  /// [SharedRowReadOnlyException] for a document another family member shared.
  Future<void> save(Item item);

  /// Soft delete, so the deletion syncs to other devices. Does nothing to a document another
  /// family member shared.
  Future<void> delete(String id);
}
