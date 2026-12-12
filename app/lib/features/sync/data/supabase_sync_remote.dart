import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' show ClientException;
import 'package:renewly/features/sync/domain/sync_remote.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [SyncRemote] over Supabase's Data API. Row Level Security limits every call to the
/// signed-in user's rows and what their family shares; `user_id` is filled in by the server.
class SupabaseSyncRemote implements SyncRemote {
  const new(this._client);

  final SupabaseClient _client;

  @override
  Future<void> upsert(
    String table,
    List<Map<String, Object?>> rows, {
    required String onConflict,
  }) => _guard(() => _client.from(table).upsert(rows, onConflict: onConflict));

  @override
  Future<List<Map<String, Object?>>> changedSince(
    String table, {
    required DateTime? since,
    required String orderKey,
    required int offset,
    required int limit,
  }) => _guard(() async {
    var query = _client.from(table).select();
    if (since != null) query = query.gte('server_updated_at', since.toUtc().toIso8601String());
    final rows = await query
        .order('server_updated_at', ascending: true)
        .order(orderKey, ascending: true)
        .range(offset, offset + limit - 1);
    return rows.cast<Map<String, Object?>>();
  });

  @override
  Future<List<Map<String, Object?>>> all(String table) => _guard(() async {
    final rows = await _client.from(table).select();
    return rows.cast<Map<String, Object?>>();
  });

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on SocketException {
      throw const SyncOfflineException();
    } on ClientException {
      throw const SyncOfflineException();
    } on TimeoutException {
      throw const SyncOfflineException();
    }
  }
}
