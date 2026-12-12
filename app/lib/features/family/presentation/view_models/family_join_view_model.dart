import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/family/presentation/view_models/family_view_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'family_join_view_model.freezed.dart';
part 'family_join_view_model.g.dart';

@freezed
abstract class FamilyJoinState with _$FamilyJoinState {
  const factory({
    /// The family behind the code typed so far: data(null) until it looks like a code, then
    /// loading, then the preview or a [FamilyException].
    @Default(AsyncData<InvitePreview?>(null)) AsyncValue<InvitePreview?> preview,

    /// A first guess at the name the family sees, from the account's email.
    @Default('') String suggestedName,
  }) = _FamilyJoinState;
}

/// ViewModel for Join a family (`s-family-join`): looks the code up as soon as it has 8
/// characters, shows who's in the family, then joins.
@riverpod
class FamilyJoinViewModel extends _$FamilyJoinViewModel {
  String _code = '';

  @override
  FamilyJoinState build() => FamilyJoinState(
    suggestedName: DisplayNames.suggest(ref.watch(currentUserProvider).value?.email),
  );

  /// Called on every change to the code field.
  Future<void> codeChanged(String typed) async {
    final code = InviteCodes.normalize(typed);
    if (code == _code) return;
    _code = code;
    if (!InviteCodes.looksValid(code)) {
      state = state.copyWith(preview: const AsyncData(null));
      return;
    }
    state = state.copyWith(preview: const AsyncLoading());
    final result = await AsyncValue.guard(() => ref.read(familyRepositoryProvider).preview(code));
    // A newer code was typed meanwhile.
    if (!ref.mounted || code != _code) return;
    state = state.copyWith(preview: result);
  }

  /// Joins with the code that was looked up. Null when it worked.
  Future<FamilyProblem?> join(String displayName) => runFamilyChange(
    ref,
    () => ref.read(familyRepositoryProvider).join(code: _code, displayName: displayName),
  );
}
