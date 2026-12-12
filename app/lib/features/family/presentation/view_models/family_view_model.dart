import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/sync/data/sync_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'family_view_model.freezed.dart';
part 'family_view_model.g.dart';

@freezed
abstract class FamilyState with _$FamilyState {
  const factory({
    /// The user's family, or null when they aren't in one.
    Family? family,

    /// Family sharing needs an account.
    @Default(false) bool signedIn,

    /// A first guess at the name the family sees, from the account's email.
    @Default('') String suggestedName,
  }) = _FamilyState;
}

/// ViewModel for the Family screen (`s-family`): no family yet (create or join), or the
/// members with invite, remove and leave.
@riverpod
class FamilyViewModel extends _$FamilyViewModel {
  @override
  Stream<FamilyState> build() {
    final user = ref.watch(currentUserProvider).value;
    return ref
        .watch(familyRepositoryProvider)
        .watch(user?.id)
        .map(
          (family) => FamilyState(
            family: family,
            signedIn: user != null,
            suggestedName: DisplayNames.suggest(user?.email),
          ),
        );
  }

  /// Starts a family with the user as owner. Null when it worked.
  Future<FamilyProblem?> create({required String name, required String displayName}) =>
      runFamilyChange(
        ref,
        () => ref.read(familyRepositoryProvider).create(name: name, displayName: displayName),
      );

  /// Leaves the family. Null when it worked.
  Future<FamilyProblem?> leave() =>
      runFamilyChange(ref, () => ref.read(familyRepositoryProvider).leave());

  /// Removes another member (owner only). Null when it worked.
  Future<FamilyProblem?> remove(String userId) =>
      runFamilyChange(ref, () => ref.read(familyRepositoryProvider).remove(userId));
}

/// Runs a family change, then syncs so the device's copy of the family and what it shares
/// catches up. Returns why it was refused, or null.
Future<FamilyProblem?> runFamilyChange(Ref ref, Future<void> Function() change) async {
  try {
    await change();
  } on FamilyException catch (error) {
    return error.problem;
  } on Object {
    return FamilyProblem.failed;
  }
  await ref.read(syncControllerProvider.notifier).syncNow();
  return null;
}
