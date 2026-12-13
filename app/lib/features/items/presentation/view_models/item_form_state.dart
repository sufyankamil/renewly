import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/features/items/domain/document_type.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'item_form_state.freezed.dart';

/// A problem the document form shows next to a field.
enum ItemFormError { titleRequired, issuedAfterExpiry }

/// How opening the scanner went.
enum ScanOutcome {
  /// Pages were added to the form.
  scanned,

  /// The user closed the scanner without scanning anything.
  cancelled,

  /// The scanner couldn't open or failed. The form stays open to fill in by hand.
  failed,

  /// As [failed], because camera access was refused.
  permissionDenied,
}

/// Form fields a scan can fill in (issue #62).
enum ScanField { type, name, issued, expires }

/// Where AI reading of the scan stands (issue #64). It runs only when the user asks.
enum AiStatus {
  /// Not offered: no scan text, signed out, or no AI service in this build.
  off,

  /// Offered: the user can ask for it.
  ready,

  /// Waiting for the answer. The form stays editable.
  reading,

  /// Filled in at least one field.
  filled,

  /// Answered, but found nothing more to fill in.
  nothingNew,

  /// Today's readings are used up. Not offered again until tomorrow.
  limited,

  /// No connection. Can be tried again.
  offline,

  /// Failed. Can be tried again.
  failed;

  /// Whether the user can ask for a reading now.
  bool get canAsk => this == ready || this == offline || this == failed;
}

/// Reminder chips offered on the form, in days before the expiry date.
const itemReminderChoices = [90, 60, 30, 14, 7, 1];

/// Everything the document form (`s-review`) renders, filled in by hand or after a scan.
@freezed
abstract class ItemFormState with _$ItemFormState {
  const factory({
    @Default('') String title,
    @Default(ItemCategory.identity) ItemCategory category,

    /// The document type key (ADR 0005), or null for none. May be a key from a newer app that
    /// this version doesn't know: it is kept unless the user picks another.
    String? docType,

    /// The types the picker offers, for where the user lives.
    @Default(<DocumentType>[]) List<DocumentType> offeredTypes,
    DateTime? issuedOn,
    DateTime? expiresOn,
    @Default('') String originalLocation,
    @Default('') String notes,

    /// Days before the expiry date, largest first.
    @Default([60, 30, 7]) List<int> reminderOffsetsDays,

    /// Share with family (ADR 0004): the family sees it, read-only, and gets its reminders.
    @Default(false) bool sharedWithFamily,

    /// Whether the user is in a family, so the share switch is shown.
    @Default(false) bool inFamily,

    /// The saved document being edited, or null for a new one. Fields the form doesn't show
    /// (id, person, status) are kept from it on save.
    Item? original,

    /// Scanned page images, saved with the new document (`s-scan`). Empty when added by hand.
    @Default([]) List<String> pages,

    /// True while the scanner is open.
    @Default(false) bool scanning,

    /// True while the scan's text is being read.
    @Default(false) bool reading,

    /// Fields filled in from the scan and not changed since: marked for the user to check.
    @Default(<ScanField>{}) Set<ScanField> fromScan,

    /// Fields the scan couldn't fill in, still empty: highlighted for the user to add.
    @Default(<ScanField>{}) Set<ScanField> notFound,

    /// AI reading of the scan's text, offered after the scan is read on the device.
    @Default(AiStatus.off) AiStatus ai,

    /// Fields filled in by AI reading and not changed since: marked "AI" for the user to check.
    @Default(<ScanField>{}) Set<ScanField> fromAi,

    /// Errors stay hidden until the first save attempt.
    @Default(false) bool showErrors,

    /// The last save: loading while writing, an error if it failed.
    @Default(AsyncData<void>(null)) AsyncValue<void> submission,
  }) = _ItemFormState;

  const new _();

  bool get isEditing => original != null;

  bool get hasScan => pages.isNotEmpty;

  /// The picked type, or null for none or a type this version doesn't know.
  DocumentType? get knownDocType => DocumentType.fromWire(docType);

  Set<ItemFormError> get errors => {
    if (title.trim().isEmpty || title.trim().length > 120) ItemFormError.titleRequired,
    if (issuedOn != null && expiresOn != null && issuedOn!.isAfter(expiresOn!))
      ItemFormError.issuedAfterExpiry,
  };

  /// The errors to display: none until the user has tried to save.
  Set<ItemFormError> get visibleErrors => showErrors ? errors : const {};
}
