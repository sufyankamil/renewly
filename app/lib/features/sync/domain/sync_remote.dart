/// The server side of sync: Supabase in the app, an in-memory fake in tests.
///
/// Rows are plain JSON maps with the Supabase column names (snake_case). The server keeps the
/// row with the later `updated_at` (migration `keep_newer_rows`), so pushing is a plain upsert.
abstract interface class SyncRemote {
  /// Inserts or updates [rows] in [table], matched on [onConflict].
  Future<void> upsert(String table, List<Map<String, Object?>> rows, {required String onConflict});

  /// The signed-in user's rows in [table] whose `server_updated_at` is at or after [since]
  /// (all rows when null), ordered by `server_updated_at` then [orderKey]. One page.
  Future<List<Map<String, Object?>>> changedSince(
    String table, {
    required DateTime? since,
    required String orderKey,
    required int offset,
    required int limit,
  });
}

/// The server couldn't be reached. Sync tries again later.
class SyncOfflineException implements Exception {
  const new();
}
