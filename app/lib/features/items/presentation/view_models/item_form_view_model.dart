import 'package:renewly/core/utils/ids.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/presentation/view_models/item_form_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'item_form_view_model.g.dart';

/// ViewModel for the document form (`s-review`), for a new document added by hand or an edit
/// of [original]. No Flutter UI imports allowed here (AGENTS.md §4).
@riverpod
class ItemFormViewModel extends _$ItemFormViewModel {
  @override
  ItemFormState build({Item? original}) => original == null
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
      id: original?.id ?? Ids.newId(),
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
    return result.hasError ? null : item.id;
  }
}
