import 'package:renewly/features/family/domain/family.dart';

/// The user's family (ADR 0004). Reads come from the device's copy, which sync refreshes;
/// changes go to the server's family functions and throw [FamilyException] when refused.
/// After a change, sync brings the device's copy up to date.
abstract interface class FamilyRepository {
  /// The family, or null when the user isn't in one. [youId] marks the user's own entry.
  Stream<Family?> watch(String? youId);

  /// Starts a family with the user as its owner. [displayName] is how the others see them.
  Future<void> create({required String name, required String displayName});

  /// The family's open invite code, or a new one. Owner only.
  Future<FamilyInvite> createInvite();

  /// Cancels the open code. Owner only.
  Future<void> cancelInvite();

  /// The family a code belongs to, before joining.
  Future<InvitePreview> preview(String code);

  /// Joins the family [code] belongs to.
  Future<void> join({required String code, required String displayName});

  /// Leaves the family. The user's items stay theirs and stop being shared.
  Future<void> leave();

  /// Removes another member. Owner only.
  Future<void> remove(String userId);
}
