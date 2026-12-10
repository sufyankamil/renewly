import 'package:renewly/features/sync/domain/sync_remote.dart';

/// An in-memory Supabase for sync tests: each user's tables, keyed like the real ones, with
/// the server's rules: `server_updated_at` is set on every write, and an update older than
/// the stored row is skipped (migration `keep_newer_rows`).
class FakeSyncRemote implements SyncRemote {
  final _data = <String, Map<String, Map<String, Map<String, Object?>>>>{};

  /// The signed-in user; RLS shows each user only their own rows.
  String user = 'user-1';

  /// The signed-in user's tables.
  Map<String, Map<String, Map<String, Object?>>> get tables => _data.putIfAbsent(user, () => {});

  /// Called after each upsert, before it returns (to simulate edits during a push).
  Future<void> Function(String table)? afterUpsert;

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
        if (onConflict == 'user_id') 'user_id': 'me',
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
        (tables[table]?.values.toList() ?? [])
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
}
