import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'item_detail_view_model.freezed.dart';
part 'item_detail_view_model.g.dart';

/// What the document detail screen (`s-doc-detail`) shows.
@freezed
abstract class ItemDetailState with _$ItemDetailState {
  const factory({
    required Item item,

    /// Whole days from today to the expiry date: negative once it has passed, null when the
    /// document doesn't expire.
    int? daysLeft,
  }) = _ItemDetailState;
}

/// ViewModel for the document detail screen (`s-doc-detail`). Emits null when the document
/// doesn't exist, for example after it was deleted.
@riverpod
class ItemDetailViewModel extends _$ItemDetailViewModel {
  @override
  Stream<ItemDetailState?> build(String id) {
    final today = ref.watch(todayProvider);
    return ref.watch(itemRepositoryProvider).watch(id).map((item) {
      if (item == null) return null;
      final expires = item.expiresOn;
      return ItemDetailState(
        item: item,
        daysLeft: expires == null ? null : daysBetween(today, expires),
      );
    });
  }

  /// The document was renewed: it now expires on [expiresOn], and its reminders follow the new
  /// date. Returns true when saved.
  Future<bool> markRenewed(DateTime expiresOn) async {
    final item = state.value?.item;
    if (item == null) return false;
    final issued = item.issuedOn;
    try {
      await ref
          .read(itemRepositoryProvider)
          .save(
            item.copyWith(
              expiresOn: expiresOn,
              // The renewal is newer than the old issue date, which no longer applies.
              issuedOn: issued != null && issued.isAfter(expiresOn) ? null : issued,
            ),
          );
      return true;
    } on Object {
      return false;
    }
  }

  /// Deletes the document on every device. Returns true when done.
  Future<bool> delete() async {
    if (state.value == null) return false;
    try {
      await ref.read(itemRepositoryProvider).delete(id);
      return true;
    } on Object {
      return false;
    }
  }
}
