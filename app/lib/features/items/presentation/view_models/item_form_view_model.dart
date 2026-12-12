import 'dart:async';

import 'package:renewly/core/services/document_scanner.dart';
import 'package:renewly/core/utils/ids.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'item_form_view_model.g.dart';

/// ViewModel for the document form (`s-review`): a new document added by hand, a new one
/// from [scanSource] (`s-scan`), or an edit of [original]. No Flutter UI imports allowed here
/// (AGENTS.md §4).
@riverpod
class ItemFormViewModel extends _$ItemFormViewModel {
  /// The document's id, chosen up front so scanned pages can be stored under it before the
  /// document is saved.
  late String _id;
  bool _saved = false;

  @override
  ItemFormState build({Item? original, ScanSource? scanSource}) {
    _id = original?.id ?? Ids.newId();
    _saved = false;
    if (scanSource != null && original == null) {
      final store = ref.read(scanStoreProvider);
      final id = _id;
      // Leaving without saving drops the scan, so no images are kept for a document that
      // doesn't exist. Anything missed here goes on the next app start (ScanCleanup).
      ref.onDispose(() {
        if (!_saved) unawaited(store.deletePages(id).catchError((Object _) {}));
      });
    }
    return original == null
        ? const ItemFormState()
        : ItemFormState(
            original: original,
            title: original.title,
            category: original.category,
            issuedOn: original.issuedOn,
            expiresOn: original.expiresOn,
            originalLocation: original.originalLocation ?? '',
            notes: original.notes ?? '',
            reminderOffsetsDays: original.reminderOffsetsDays,
          );
  }

  /// Opens the scanner and adds what it captured. The View closes the form when this returns
  /// [ScanOutcome.cancelled].
  Future<ScanOutcome> scan() async {
    final source = scanSource;
    if (source == null || original != null || state.scanning) return ScanOutcome.cancelled;
    state = state.copyWith(scanning: true);
    final store = ref.read(scanStoreProvider);
    try {
      final paths = await ref.read(documentScannerProvider).scan(source);
      if (!ref.mounted) return ScanOutcome.cancelled;
      if (paths == null) {
        state = state.copyWith(scanning: false);
        return ScanOutcome.cancelled;
      }
      final pages = await store.addPages(_id, paths);
      if (!ref.mounted) return ScanOutcome.cancelled;
      state = state.copyWith(scanning: false, pages: pages);
      return ScanOutcome.scanned;
    } on Object catch (error) {
      // Don't keep half a scan.
      await store.deletePages(_id).catchError((Object _) {});
      if (!ref.mounted) return ScanOutcome.cancelled;
      state = state.copyWith(scanning: false, pages: const []);
      return error is ScanFailedException && error.permissionDenied
          ? ScanOutcome.permissionDenied
          : ScanOutcome.failed;
    }
  }

  /// "Skip scan": drops the pages and carries on as a document added by hand.
  void skipScan() {
    if (!state.hasScan) return;
    unawaited(ref.read(scanStoreProvider).deletePages(_id).catchError((Object _) {}));
    state = state.copyWith(pages: const []);
  }

  void setTitle(String value) => state = state.copyWith(title: value);

  void setCategory(ItemCategory value) => state = state.copyWith(category: value);

  void setIssued(DateTime? date) => state = state.copyWith(issuedOn: date);

  void setExpires(DateTime? date) => state = state.copyWith(expiresOn: date);

  void setOriginalLocation(String value) => state = state.copyWith(originalLocation: value);

  void setNotes(String value) => state = state.copyWith(notes: value);

  /// Turns one reminder on or off.
  void toggleReminder(int days) {
    final offsets = {...state.reminderOffsetsDays};
    if (!offsets.remove(days)) offsets.add(days);
    state = state.copyWith(reminderOffsetsDays: offsets.toList()..sort((a, b) => b - a));
  }

  /// Validates and saves. Returns the document's id once saved, or null when nothing was
  /// saved.
  Future<String?> save() async {
    if (state.submission.isLoading) return null;
    state = state.copyWith(showErrors: true);
    if (state.errors.isNotEmpty) return null;

    final form = state;
    final original = form.original;
    String? optional(String value) => value.trim().isEmpty ? null : value.trim();
    final item = Item(
      id: _id,
      title: form.title.trim(),
      category: form.category,
      personId: original?.personId,
      issuedOn: form.issuedOn,
      expiresOn: form.expiresOn,
      originalLocation: optional(form.originalLocation),
      notes: optional(form.notes),
      reminderOffsetsDays: form.reminderOffsetsDays,
      status: original?.status ?? ItemStatus.active,
    );

    state = state.copyWith(submission: const AsyncLoading());
    final result = await AsyncValue.guard(() => ref.read(itemRepositoryProvider).save(item));
    if (!ref.mounted) return null;
    state = state.copyWith(submission: result);
    if (result.hasError) return null;
    _saved = true;
    return item.id;
  }
}
