import 'dart:async';

import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/network/supabase_client.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/auth/data/unavailable_auth_repository.dart';
import 'package:renewly/features/sync/data/supabase_sync_remote.dart';
import 'package:renewly/features/sync/data/sync_engine.dart';
import 'package:renewly/features/sync/domain/sync_remote.dart';
import 'package:renewly/features/sync/domain/sync_status.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sync_controller.g.dart';

/// The server side of sync, or null when this build has no Supabase project.
@Riverpod(keepAlive: true)
SyncRemote? syncRemote(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseSyncRemote(client);
}

/// Runs [SyncEngine] while someone is signed in: right after sign-in and app start, shortly
/// after local changes, and when the app comes back to the foreground (`RenewlyApp` calls
/// [syncNow]). Signed out or offline, the app keeps working on the device alone.
@Riverpod(keepAlive: true)
class SyncController extends _$SyncController {
  /// Local changes are pushed this long after the last one, so a burst of edits is one sync.
  static const debounce = Duration(seconds: 3);

  String? _userId;
  SyncEngine? _engine;
  bool _running = false;
  bool _again = false;

  @override
  SyncStatus build() {
    final user = ref.watch(currentUserProvider).value;
    final remote = ref.watch(syncRemoteProvider);
    _userId = user?.id;
    _engine = null;
    if (user == null || remote == null) return const SyncStatus(SyncPhase.signedOut);

    final db = ref.watch(appDatabaseProvider);
    final prefs = ref.watch(devicePreferencesProvider);
    _engine = SyncEngine(db, remote, prefs);

    Timer? timer;
    final pending = _pendingCount(db).listen((count) {
      if (count == 0) return;
      timer?.cancel();
      timer = Timer(debounce, () => unawaited(syncNow()));
    });
    ref.onDispose(() {
      timer?.cancel();
      unawaited(pending.cancel());
    });

    // First sync for this account on this device, or since the app started.
    unawaited(Future.microtask(syncNow));
    final last = DateTime.tryParse(prefs.getString(_lastSyncedKey(user.id)) ?? '');
    return SyncStatus(SyncPhase.upToDate, lastSyncedAt: last);
  }

  /// Syncs now. A call while a sync runs makes it run once more afterwards.
  Future<void> syncNow() async {
    final userId = _userId;
    final engine = _engine;
    if (userId == null || engine == null) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    final last = state.lastSyncedAt;
    state = SyncStatus(SyncPhase.syncing, lastSyncedAt: last);
    try {
      await engine.sync(userId);
      if (_userId != userId) return; // Signed out meanwhile.
      final now = ref.read(clockProvider)().toUtc();
      await ref.read(devicePreferencesProvider).setString(_lastSyncedKey(userId), '$now');
      state = SyncStatus(SyncPhase.upToDate, lastSyncedAt: now);
    } on SyncOfflineException {
      if (_userId == userId) state = SyncStatus(SyncPhase.offline, lastSyncedAt: last);
    } on Object {
      // No personal data in logs (AGENTS.md §6): the status is all the user needs.
      if (_userId == userId) state = SyncStatus(SyncPhase.failed, lastSyncedAt: last);
    } finally {
      _running = false;
    }
    if (_again) {
      _again = false;
      await syncNow();
    }
  }

  static String _lastSyncedKey(String userId) => 'sync.$userId.lastSyncedAt';

  /// How many rows are waiting to be pushed, as it changes.
  static Stream<int> _pendingCount(AppDatabase db) => db
      .customSelect(
        "SELECT (SELECT count(*) FROM people WHERE sync_state = 'pending')"
        " + (SELECT count(*) FROM items WHERE sync_state = 'pending')"
        " + (SELECT count(*) FROM subscriptions WHERE sync_state = 'pending')"
        " + (SELECT count(*) FROM user_settings WHERE sync_state = 'pending') AS n",
        readsFrom: {db.people, db.items, db.subscriptions, db.userSettings},
      )
      .watchSingle()
      .map((row) => row.read<int>('n'));
}
