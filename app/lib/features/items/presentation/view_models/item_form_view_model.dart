import 'dart:async';

import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/document_scanner.dart';
import 'package:renewly/core/services/ocr_service.dart';
import 'package:renewly/core/utils/ids.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';
import 'package:renewly/features/items/data/supabase_extraction_service.dart';
import 'package:renewly/features/items/domain/document_type.dart';
import 'package:renewly/features/items/domain/extraction.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/domain/scan_reading.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_state.dart';
import 'package:renewly/features/settings/data/home_country.dart';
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

  /// Whether the user has changed the reminders. Picking a type then leaves them alone.
  bool _remindersTouched = false;

  /// The scan's text without document numbers: what AI reading may send, if the user asks.
  String _redactedText = '';

  @override
  ItemFormState build({Item? original, ScanSource? scanSource}) {
    _id = original?.id ?? Ids.newId();
    _saved = false;
    _touched.clear();
    _remindersTouched = false;
    _redactedText = '';
    if (scanSource != null && original == null) {
      final store = ref.read(scanStoreProvider);
      final id = _id;
      // Leaving without saving drops the scan, so no images are kept for a document that
      // doesn't exist. Anything missed here goes on the next app start (ScanCleanup).
      ref.onDispose(() {
        if (!_saved) unawaited(store.deletePages(id).catchError((Object _) {}));
      });
    }
    // Read once, then followed: watching would rebuild the form and lose what was typed.
    final inFamily = ref.read(inFamilyProvider);
    ref.listen(inFamilyProvider, (_, now) => state = state.copyWith(inFamily: now));
    final offeredTypes = DocumentType.offeredIn(ref.read(homeCountryPreferenceProvider));
    return original == null
        ? ItemFormState(inFamily: inFamily, offeredTypes: offeredTypes)
        : ItemFormState(
            original: original,
            inFamily: inFamily,
            offeredTypes: offeredTypes,
            docType: original.docType,
            sharedWithFamily: original.sharedWithFamily,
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
      _redactedText = ScanText.redact(text);
      // No details logged on failure: the text is a person's document (AGENTS.md §6).
      await ref.read(scanStoreProvider).saveText(_id, _redactedText).catchError((Object _) {});
      if (!ref.mounted) return;
    }
    final ai = await _aiOffered() ? AiStatus.ready : AiStatus.off;
    if (!ref.mounted) return;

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
      ai: ai,
      fromScan: filled,
      notFound: {
        if (!filled.contains(ScanField.name) && next.title.trim().isEmpty) ScanField.name,
        if (!filled.contains(ScanField.issued) && next.issuedOn == null) ScanField.issued,
        if (!filled.contains(ScanField.expires) && next.expiresOn == null) ScanField.expires,
      },
    );
  }

  /// AI reading is offered when the scan had text, the user is signed in and this build can
  /// reach the service. Offline is found out when the user asks.
  Future<bool> _aiOffered() async {
    if (_redactedText.trim().isEmpty || ref.read(extractionServiceProvider) == null) return false;
    try {
      return await ref.read(currentUserProvider.future) != null;
    } on Object {
      return false;
    }
  }

  /// "Improve with AI": sends the scan's redacted text, never the images, for AI reading
  /// (ADR 0003), then fills in what it found in the fields the user hasn't changed. The form
  /// stays editable while it waits; a field changed meanwhile is left alone. AI guesses replace
  /// on-device ones. A field AI didn't find keeps what the device read. [nameFor] names a kind
  /// of document when AI found the kind but no name.
  Future<void> readWithAi({required String Function(DocumentKind) nameFor}) async {
    final service = ref.read(extractionServiceProvider);
    if (!state.ai.canAsk || service == null || _redactedText.trim().isEmpty) return;
    state = state.copyWith(ai: AiStatus.reading);

    AiReading reading;
    try {
      reading = await service.extract(_redactedText);
    } on ExtractionException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        ai: switch (error.problem) {
          ExtractionProblem.limited => AiStatus.limited,
          ExtractionProblem.offline => AiStatus.offline,
          ExtractionProblem.notSignedIn || ExtractionProblem.failed => AiStatus.failed,
        },
      );
      return;
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(ai: AiStatus.failed);
      return;
    }
    if (!ref.mounted || !state.hasScan) return;

    final filled = <ScanField>{};
    var next = state;
    bool open(ScanField field) => !_touched.contains(field);

    final kind = reading.kind;
    if (kind != null && open(ScanField.type)) {
      next = next.copyWith(category: kind.value.category);
      filled.add(ScanField.type);
    }
    final name = reading.name;
    if (open(ScanField.name)) {
      final fromDevice = state.fromScan.contains(ScanField.name);
      if (name != null) {
        next = next.copyWith(title: name.value);
        filled.add(ScanField.name);
      } else if (kind != null && (next.title.trim().isEmpty || fromDevice)) {
        next = next.copyWith(title: nameFor(kind.value));
        filled.add(ScanField.name);
      }
    }
    final issued = reading.issuedOn;
    if (issued != null && open(ScanField.issued)) {
      next = next.copyWith(issuedOn: issued.value);
      filled.add(ScanField.issued);
    }
    final expires = reading.expiresOn;
    if (expires != null && open(ScanField.expires)) {
      next = next.copyWith(expiresOn: expires.value);
      filled.add(ScanField.expires);
    }

    state = next.copyWith(
      ai: filled.isEmpty ? AiStatus.nothingNew : AiStatus.filled,
      fromAi: {...state.fromAi, ...filled},
      fromScan: {...state.fromScan}..removeAll(filled),
      notFound: {...state.notFound}..removeAll(filled),
    );
  }

  /// "Skip scan": drops the pages, and what was filled in from them, and carries on as a
  /// document added by hand.
  void skipScan() {
    if (!state.hasScan) return;
    unawaited(ref.read(scanStoreProvider).deletePages(_id).catchError((Object _) {}));
    final fromScan = {...state.fromScan, ...state.fromAi};
    const blank = ItemFormState();
    _redactedText = '';
    state = state.copyWith(
      pages: const [],
      reading: false,
      ai: AiStatus.off,
      fromScan: const {},
      fromAi: const {},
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
    if (state.fromScan.contains(field) ||
        state.fromAi.contains(field) ||
        state.notFound.contains(field)) {
      state = state.copyWith(
        fromScan: {...state.fromScan}..remove(field),
        fromAi: {...state.fromAi}..remove(field),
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

  /// Picks a document type (ADR 0005), or none with null. A type sets the category, and
  /// suggests reminders while the user hasn't changed them.
  void setDocType(DocumentType? type) {
    if (type == null) {
      state = state.copyWith(docType: null);
      return;
    }
    _touch(ScanField.type);
    state = state.copyWith(
      docType: type.wire,
      category: type.category,
      reminderOffsetsDays: _remindersTouched
          ? state.reminderOffsetsDays
          : type.suggestedReminders(itemReminderChoices),
    );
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

  void setSharedWithFamily({required bool on}) => state = state.copyWith(sharedWithFamily: on);

  /// Turns one reminder on or off.
  void toggleReminder(int days) {
    _remindersTouched = true;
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
      docType: form.docType,
      personId: original?.personId,
      issuedOn: form.issuedOn,
      expiresOn: form.expiresOn,
      originalLocation: optional(form.originalLocation),
      notes: optional(form.notes),
      reminderOffsetsDays: form.reminderOffsetsDays,
      status: original?.status ?? ItemStatus.active,
      sharedWithFamily: form.sharedWithFamily,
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
