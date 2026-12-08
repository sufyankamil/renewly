import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'item_edit_view_model.g.dart';

/// Loads the document that the edit screen starts from, once, so a change from elsewhere
/// (sync) doesn't overwrite what the user is typing. Null means it doesn't exist.
@riverpod
class ItemEditViewModel extends _$ItemEditViewModel {
  @override
  Future<Item?> build(String id) => ref.watch(itemRepositoryProvider).watch(id).first;
}
