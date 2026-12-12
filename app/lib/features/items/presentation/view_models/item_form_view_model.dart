import 'dart:async';

import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/document_scanner.dart';
import 'package:renewly/core/services/ocr_service.dart';
import 'package:renewly/core/utils/ids.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/domain/scan_reading.dart';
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

  /// Fields the user has changed. A scan read afterwards leaves them alone.
  final _touched = <ScanField>{};

  @override
  ItemFormState build({Item? original, ScanSource? scanSource}) {
    _id = original?.id ?? Ids.newId();
    _saved = false;
    _touched.clear();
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

  /// Opens the scanner, adds what it captured, then reads it and fills in what it can. The
  /// View closes the form when this returns [ScanOutcome.cancelled]. [nameFor] gives a kind
  /// of document's name in the user's language, which becomes the suggested name.
  Future<ScanOutcome> scan({required String Function(DocumentKind) nameFor}) async {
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
      state = state.copyWith(scanning: false, pages: pages, reading: true);
      await _read(pages, nameFor);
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

  /// Reads the pages on the device and fills in the fields the user hasn't touched. The text
  /// is kept with the pages, without document numbers, for search later. Reading is a help:
  /// when it fails the form is simply left to fill in.
  Future<void> _read(List<String> pages, String Function(DocumentKind) nameFor) async {
    var text = '';
    try {
      text = await ref.read(ocrServiceProvider).readText(pages);
    } on Object {
      // Nothing read.
    }
    if (!ref.mounted) return;
    if (text.trim().isNotEmpty) {
      // No details logged on failure: the text is a person's document (AGENTS.md §6).
      await ref
          .read(scanStoreProvider)
          .saveText(_id, ScanText.redact(text))
          .catchError((Object _) {});
      if (!ref.mounted) return;
    }

    final reading = ScanReader.read(text, today: ref.read(todayProvider));
    final filled = <ScanField>{};
    var next = state;
    bool open(ScanField field) => !_touched.contains(field);

    final kind = reading.kind;
    if (kind != null && kind.confident) {
      if (open(ScanField.type)) {
        next = next.copyWith(category: kind.value.category);
        filled.add(ScanField.type);
      }
      if (open(ScanField.name) && next.title.trim().isEmpty) {
        next = next.copyWith(title: nameFor(kind.value));
        filled.add(ScanField.name);
      }
    }
    final issued = reading.issuedOn;
    if (issued != null && issued.confident && open(ScanField.issued)) {
      next = next.copyWith(issuedOn: issued.value);
      filled.add(ScanField.issued);
    }
    final expires = reading.expiresOn;
    if (expires != null && expires.confident && open(ScanField.expires)) {
      next = next.copyWith(expiresOn: expires.value);
      filled.add(ScanField.expires);
    }

    state = next.copyWith(
      reading: false,
      fromScan: filled,
      notFound: {
        if (!filled.contains(ScanField.name) && next.title.trim().isEmpty) ScanField.name,
        if (!filled.contains(ScanField.issued) && next.issuedOn == null) ScanField.issued,
        if (!filled.contains(ScanField.expires) && next.expiresOn == null) ScanField.expires,
      },
    );
  }

  /// "Skip scan": drops the pages, and what was filled in from them, and carries on as a
  /// document added by hand.
  void skipScan() {
    if (!state.hasScan) return;
    unawaited(ref.read(scanStoreProvider).deletePages(_id).catchError((Object _) {}));
    final fromScan = state.fromScan;
    const blank = ItemFormState();
    state = state.copyWith(
      pages: const [],
      reading: false,
      fromScan: const {},
      notFound: const {},
      title: fromScan.contains(ScanField.name) ? blank.title : state.title,
      category: fromScan.contains(ScanField.type) ? blank.category : state.category,
      issuedOn: fromScan.contains(ScanField.issued) ? null : state.issuedOn,
      expiresOn: fromScan.contains(ScanField.expires) ? null : state.expiresOn,
    );
  }

  /// The user changed [field]: it's theirs now, no longer marked as read or missing.
  void _touch(ScanField field) {
    _touched.add(field);
    if (state.fromScan.contains(field) || state.notFound.contains(field)) {
      state = state.copyWith(
        fromScan: {...state.fromScan}..remove(field),
        notFound: {...state.notFound}..remove(field),
      );
    }
  }

  void setTitle(String value) {
    if (value == state.title) return;
    _touch(ScanField.name);
    state = state.copyWith(title: value);
  }

  void setCategory(ItemCategory value) {
    _touch(ScanField.type);
    state = state.copyWith(category: value);
  }

  void setIssued(DateTime? date) {
    _touch(ScanField.issued);
    state = state.copyWith(issuedOn: date);
  }

  void setExpires(DateTime? date) {
    _touch(ScanField.expires);
    state = state.copyWith(expiresOn: date);
  }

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
