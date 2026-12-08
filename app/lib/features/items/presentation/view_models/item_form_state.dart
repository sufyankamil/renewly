import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'item_form_state.freezed.dart';

/// A problem the document form shows next to a field.
enum ItemFormError { titleRequired, issuedAfterExpiry }

/// Reminder chips offered on the form, in days before the expiry date.
const itemReminderChoices = [90, 60, 30, 14, 7, 1];

/// Everything the document form (`s-review`, filled in by hand) renders.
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

    /// Errors stay hidden until the first save attempt.
    @Default(false) bool showErrors,

    /// The last save: loading while writing, an error if it failed.
    @Default(AsyncData<void>(null)) AsyncValue<void> submission,
  }) = _ItemFormState;

  const new _();

  bool get isEditing => original != null;

  Set<ItemFormError> get errors => {
    if (title.trim().isEmpty || title.trim().length > 120) ItemFormError.titleRequired,
    if (issuedOn != null && expiresOn != null && issuedOn!.isAfter(expiresOn!))
      ItemFormError.issuedAfterExpiry,
  };

  /// The errors to display: none until the user has tried to save.
  Set<ItemFormError> get visibleErrors => showErrors ? errors : const {};
}
