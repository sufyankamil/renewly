import 'dart:ui' show Rect;

import 'package:renewly/core/services/file_sharer.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/family/presentation/view_models/family_view_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'family_invite_view_model.g.dart';

/// ViewModel for Invite someone (`s-family-invite`): the family's open code, or a new one.
/// Fails with a [FamilyException] when the server refuses (offline, family full).
/// A refused invite (offline, family full) is shown with Try again, not retried behind a
/// spinner.
Duration? _noRetry(int retryCount, Object error) => null;

@Riverpod(retry: _noRetry)
class FamilyInviteViewModel extends _$FamilyInviteViewModel {
  @override
  Future<FamilyInvite> build() => ref.read(familyRepositoryProvider).createInvite();

  /// Opens the share sheet with [message], which carries the code. The app sends nothing.
  Future<void> share(String message, {Rect? origin}) =>
      ref.read(fileSharerProvider).shareText(message, origin: origin);

  /// Cancels the code. Null when it worked.
  Future<FamilyProblem?> cancel() =>
      runFamilyChange(ref, () => ref.read(familyRepositoryProvider).cancelInvite());
}
