import 'package:freezed_annotation/freezed_annotation.dart';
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

/// Reminder chips offered on the form, in days before the expiry date.
const itemReminderChoices = [90, 60, 30, 14, 7, 1];

/// Everything the document form (`s-review`) renders, filled in by hand or after a scan.
@freezed
abstract class ItemFormState with _$ItemFormState {
  const factory({
    @Default('') String title,
    @Default(ItemCategory.identity) ItemCategory category,
    DateTime? issuedOn,
    DateTime? expiresOn,
    @Default('') String originalLocation,
    @Default('') String notes,

    /// Days before the expiry date, largest first.
    @Default([60, 30, 7]) List<int> reminderOffsetsDays,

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

    /// Errors stay hidden until the first save attempt.
    @Default(false) bool showErrors,

    /// The last save: loading while writing, an error if it failed.
    @Default(AsyncData<void>(null)) AsyncValue<void> submission,
  }) = _ItemFormState;

  const new _();

  bool get isEditing => original != null;

  bool get hasScan => pages.isNotEmpty;

  Set<ItemFormError> get errors => {
    if (title.trim().isEmpty || title.trim().length > 120) ItemFormError.titleRequired,
    if (issuedOn != null && expiresOn != null && issuedOn!.isAfter(expiresOn!))
      ItemFormError.issuedAfterExpiry,
  };

  /// The errors to display: none until the user has tried to save.
  Set<ItemFormError> get visibleErrors => showErrors ? errors : const {};
}
