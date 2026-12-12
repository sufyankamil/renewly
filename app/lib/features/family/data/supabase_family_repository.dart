import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/network/supabase_client.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/family/domain/family_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'supabase_family_repository.g.dart';

/// [FamilyRepository] over the server's family functions (migration `family_sharing`), with
/// reads from the drift copy that sync keeps. Nothing about the family is logged.
class SupabaseFamilyRepository implements FamilyRepository {
  const new(this._client, this._db);

  /// Null when this build has no Supabase project: every change then fails as signed out.
  final SupabaseClient? _client;
  final AppDatabase _db;

  static const _timeout = Duration(seconds: 20);

  @override
  Stream<Family?> watch(String? youId) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.families, _db.familyMembers, _db.items, _db.subscriptions},
      )
      .watchSingle()
      .asyncMap((_) => _load(youId));

  Future<Family?> _load(String? youId) async {
    final family = await _db.select(_db.families).getSingleOrNull();
    if (family == null) return null;
    final rows = await (_db.select(
      _db.familyMembers,
    )..where((m) => m.familyId.equals(family.id))).get();

    // Shared rows per owner: copies carry the member's id; the user's own have none.
    final counts = <String?, int>{};
    for (final table in ['items', 'subscriptions']) {
      final result = await _db
          .customSelect(
            'SELECT owner_id, count(*) AS n FROM $table '
            'WHERE deleted_at IS NULL AND shared_with_family = 1 GROUP BY owner_id',
          )
          .get();
      for (final r in result) {
        final owner = r.read<String?>('owner_id');
        counts[owner] = (counts[owner] ?? 0) + r.read<int>('n');
      }
    }

    final members =
        [
          for (final m in rows)
            FamilyMember(
              userId: m.userId,
              displayName: m.displayName,
              isOwner: m.role == 'owner',
              joinedAt: m.joinedAt,
              sharedCount: m.userId == youId ? counts[null] ?? 0 : counts[m.userId] ?? 0,
              isYou: m.userId == youId,
            ),
        ]..sort((a, b) {
          if (a.isOwner != b.isOwner) return a.isOwner ? -1 : 1;
          return a.joinedAt.compareTo(b.joinedAt);
        });
    return Family(
      id: family.id,
      name: family.name,
      members: members,
      sharedByYou: counts[null] ?? 0,
      sharedByOthers: counts.entries.where((e) => e.key != null).fold(0, (sum, e) => sum + e.value),
    );
  }

  @override
  Future<void> create({required String name, required String displayName}) =>
      _rpc('create_family', {'p_name': name.trim(), 'p_display_name': displayName.trim()});

  @override
  Future<FamilyInvite> createInvite() async {
    final rows = await _rpc('create_family_invite', const {});
    final row = (rows! as List).cast<Map<String, Object?>>().single;
    return FamilyInvite(
      code: row['invite_code']! as String,
      expiresAt: DateTime.parse(row['invite_expires_at']! as String),
    );
  }

  @override
  Future<void> cancelInvite() => _rpc('cancel_family_invite', const {});

  @override
  Future<InvitePreview> preview(String code) async {
    final rows = await _rpc('preview_family_invite', {'p_code': InviteCodes.normalize(code)});
    final row = (rows! as List).cast<Map<String, Object?>>().single;
    return InvitePreview(
      familyName: row['family_name']! as String,
      memberNames: (row['member_names']! as List).cast<String>(),
    );
  }

  @override
  Future<void> join({required String code, required String displayName}) => _rpc('join_family', {
    'p_code': InviteCodes.normalize(code),
    'p_display_name': displayName.trim(),
  });

  @override
  Future<void> leave() => _rpc('leave_family', const {});

  @override
  Future<void> remove(String userId) => _rpc('remove_family_member', {'p_user_id': userId});

  Future<Object?> _rpc(String function, Map<String, Object?> params) async {
    final client = _client;
    if (client == null || client.auth.currentSession == null) {
      throw const FamilyException(FamilyProblem.notSignedIn);
    }
    try {
      return await client.rpc<Object?>(function, params: params).timeout(_timeout);
    } on PostgrestException catch (error) {
      throw FamilyException(problemFor(error.message, error.code));
    } on SocketException {
      throw const FamilyException(FamilyProblem.offline);
    } on http.ClientException {
      throw const FamilyException(FamilyProblem.offline);
    } on TimeoutException {
      throw const FamilyException(FamilyProblem.offline);
    }
  }

  /// The server raises short codes as the error message (`supabase/README.md`).
  static FamilyProblem problemFor(String message, String? code) => switch (message) {
    'already_in_family' => FamilyProblem.alreadyInFamily,
    'not_in_family' => FamilyProblem.notInFamily,
    'not_owner' || 'cannot_remove_self' || 'not_a_member' => FamilyProblem.notOwner,
    'family_full' => FamilyProblem.familyFull,
    'invite_invalid' => FamilyProblem.inviteInvalid,
    'not_signed_in' => FamilyProblem.notSignedIn,
    _ when code == '42501' => FamilyProblem.notSignedIn,
    _ => FamilyProblem.failed,
  };
}

@Riverpod(keepAlive: true)
FamilyRepository familyRepository(Ref ref) =>
    SupabaseFamilyRepository(ref.watch(supabaseClientProvider), ref.watch(appDatabaseProvider));

/// The signed-in user's family, from the device's copy; null when signed out or not in one.
@riverpod
Stream<Family?> currentFamily(Ref ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(familyRepositoryProvider).watch(user.id);
}

/// The user's family as it is now, null while loading or when not in one. Listeners are told
/// only when the family itself changes, not when it merely finishes loading.
@riverpod
Family? familyNow(Ref ref) => ref.watch(currentFamilyProvider).value;

/// Whether the signed-in user is in a family: the share switches show only then.
@riverpod
bool inFamily(Ref ref) => ref.watch(familyNowProvider) != null;
