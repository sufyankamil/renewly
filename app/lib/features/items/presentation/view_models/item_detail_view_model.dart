import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';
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

    /// Scanned page images on this device, in order. Empty for a document added by hand, or
    /// one scanned on another device.
    @Default([]) List<String> pages,

    /// Whether the user is in a family: the owner then sees the Share with family switch.
    @Default(false) bool inFamily,

    /// For a document another member shared: their name, or '' while it isn't known.
    String? sharedBy,
  }) = _ItemDetailState;

  const new _();

  /// Another member's document: read-only here (ADR 0004).
  bool get isShared => item.ownerId != null;
}

/// ViewModel for the document detail screen (`s-doc-detail`). Emits null when the document
/// doesn't exist, for example after it was deleted.
@riverpod
class ItemDetailViewModel extends _$ItemDetailViewModel {
  @override
  Stream<ItemDetailState?> build(String id) async* {
    final today = ref.watch(todayProvider);
    final repository = ref.watch(itemRepositoryProvider);
    final family = ref.watch(familyNowProvider);
    // Pages only change when the document is added or deleted, so they're read once.
    final pages = await _pages();
    yield* repository.watch(id).map((item) {
      if (item == null) return null;
      final expires = item.expiresOn;
      return ItemDetailState(
        item: item,
        daysLeft: expires == null ? null : daysBetween(today, expires),
        pages: pages,
        inFamily: family != null,
        sharedBy: switch (item.ownerId) {
          null => null,
          final owner => family?.nameOf(owner) ?? '',
        },
      );
    });
  }

  /// A missing or unreadable scan still shows the document.
  Future<List<String>> _pages() async {
    try {
      return await ref.read(scanStoreProvider).pages(id);
    } on Object {
      return const [];
    }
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

  /// Turns Share with family on or off. Returns true when saved.
  Future<bool> setSharedWithFamily({required bool on}) async {
    final item = state.value?.item;
    if (item == null) return false;
    try {
      await ref.read(itemRepositoryProvider).save(item.copyWith(sharedWithFamily: on));
      return true;
    } on Object {
      return false;
    }
  }

  /// Deletes the document on every device, and its scan on this one. Returns true when done.
  Future<bool> delete() async {
    if (state.value == null) return false;
    final store = ref.read(scanStoreProvider);
    try {
      await ref.read(itemRepositoryProvider).delete(id);
    } on Object {
      return false;
    }
    // The document is gone either way. Images that couldn't be removed now go on the next app
    // start (ScanCleanup).
    await store.deletePages(id).catchError((Object _) {});
    return true;
  }
}
