import 'package:renewly/features/sync/domain/sync_remote.dart';

/// An in-memory Supabase for sync tests: each user's tables, keyed like the real ones, with
/// the server's rules: `server_updated_at` is set on every write, an update older than the
/// stored row is skipped (migration `keep_newer_rows`), and members of a family can read the
/// rows the others share, and the people those documents are for (migration `family_sharing`).
class FakeSyncRemote implements SyncRemote {
  final _data = <String, Map<String, Map<String, Map<String, Object?>>>>{};

  /// The signed-in user; RLS shows each user only their own rows.
  String user = 'user-1';

  /// The signed-in user's tables.
  Map<String, Map<String, Map<String, Object?>>> get tables => _data.putIfAbsent(user, () => {});

  /// Called after each upsert, before it returns (to simulate edits during a push).
  Future<void> Function(String table)? afterUpsert;

  /// Families by id: `id`, `name`, `reset_at`.
  final Map<String, Map<String, Object?>> families = {};

  /// Family members by user id: `user_id`, `family_id`, `display_name`, `role`, `joined_at`.
  final Map<String, Map<String, Object?>> members = {};

  /// Puts [user] in [familyId] (creating it), as joining does on the server.
  void join(String user, String familyId, {String? name, String role = 'member'}) {
    families.putIfAbsent(
      familyId,
      () => {'id': familyId, 'name': 'The family', 'reset_at': _tick().toIso8601String()},
    );
    members[user] = {
      'user_id': user,
      'family_id': familyId,
      'display_name': name ?? user,
      'role': role,
      'joined_at': _tick().toIso8601String(),
    };
    families[familyId]!['reset_at'] = _tick().toIso8601String();
  }

  /// Takes [user] out of their family, as leaving does on the server.
  void leave(String user) {
    final family = members.remove(user)?['family_id'];
    if (family != null) families[family]!['reset_at'] = _tick().toIso8601String();
  }

  /// Changes [user]'s row in [table] as if from another device of theirs.
  void edit(String user, String table, String id, Map<String, Object?> changes) {
    _data[user]![table]![id]!
      ..addAll(changes)
      ..['server_updated_at'] = _tick().toIso8601String();
    if (changes['shared_with_family'] == false) {
      final family = members[user]?['family_id'];
      if (family != null) families[family]!['reset_at'] = _tick().toIso8601String();
    }
  }

  /// When true, every call fails as if offline.
  bool offline = false;

  /// The `since` of each pull, per table, for assertions.
  final Map<String, List<DateTime?>> pulls = {};

  var _clock = DateTime.utc(2026, 12, 10, 12);

  DateTime _tick() => _clock = _clock.add(const Duration(seconds: 1));

  @override
  Future<void> upsert(
    String table,
    List<Map<String, Object?>> rows, {
    required String onConflict,
  }) async {
    if (offline) throw const SyncOfflineException();
    final stored = tables.putIfAbsent(table, () => {});
    for (final row in rows) {
      // user_settings is keyed by the signed-in user.
      final key = (row[onConflict] ?? 'me') as String;
      final old = stored[key];
      if (old != null &&
          DateTime.parse(row['updated_at']! as String)
              .isBefore(DateTime.parse(old['updated_at']! as String))) {
        continue;
      }
      stored[key] = {
        ...?old,
        ...row,
        'user_id': onConflict == 'user_id' ? 'me' : user,
        'server_updated_at': _tick().toIso8601String(),
      };
    }
    await afterUpsert?.call(table);
  }

  @override
  Future<List<Map<String, Object?>>> changedSince(
    String table, {
    required DateTime? since,
    required String orderKey,
    required int offset,
    required int limit,
  }) async {
    if (offline) throw const SyncOfflineException();
    if (offset == 0) pulls.putIfAbsent(table, () => []).add(since);
    final rows =
        [...?tables[table]?.values, ..._sharedWithMe(table)]
            .where(
              (r) =>
                  since == null ||
                  !DateTime.parse(r['server_updated_at']! as String).isBefore(since),
            )
            .toList()
          ..sort(
            (a, b) =>
                (a['server_updated_at']! as String).compareTo(b['server_updated_at']! as String),
          );
    return rows.skip(offset).take(limit).map((r) => {...r}).toList();
  }

  @override
  Future<List<Map<String, Object?>>> all(String table) async {
    if (offline) throw const SyncOfflineException();
    final family = members[user]?['family_id'];
    if (family == null) return [];
    return switch (table) {
      'families' => [
        {...families[family]!},
      ],
      'family_members' => [
        for (final m in members.values)
          if (m['family_id'] == family) {...m},
      ],
      _ => throw ArgumentError(table),
    };
  }

  /// Rows the other members of the signed-in user's family share in [table].
  List<Map<String, Object?>> _sharedWithMe(String table) {
    final family = members[user]?['family_id'];
    if (family == null) return [];
    final others = [
      for (final m in members.values)
        if (m['family_id'] == family && m['user_id'] != user) m['user_id']! as String,
    ];
    final shared = <Map<String, Object?>>[];
    for (final other in others) {
      final theirs = _data[other] ?? {};
      if (table == 'people') {
        final people = {
          for (final item in theirs['items']?.values ?? <Map<String, Object?>>[])
            if (item['shared_with_family'] == true && item['person_id'] != null) item['person_id'],
        };
        shared.addAll([
          for (final p in theirs['people']?.values ?? <Map<String, Object?>>[])
            if (people.contains(p['id'])) p,
        ]);
      } else if (table == 'items' || table == 'subscriptions') {
        shared.addAll([
          for (final r in theirs[table]?.values ?? <Map<String, Object?>>[])
            if (r['shared_with_family'] == true) r,
        ]);
      }
    }
    return shared;
  }
}
