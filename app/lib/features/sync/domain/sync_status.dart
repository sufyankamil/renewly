/// Where sync stands, for the Settings account row.
enum SyncPhase {
  /// Nobody is signed in (or this build has no Supabase project): nothing syncs.
  signedOut,

  /// Signed in; a sync is running.
  syncing,

  /// Signed in; the last sync finished.
  upToDate,

  /// Signed in, but the server couldn't be reached. Changes wait on the device.
  offline,

  /// Signed in, but the last sync failed for another reason. It is tried again later.
  failed,
}

class SyncStatus {
  const new(this.phase, {this.lastSyncedAt});

  final SyncPhase phase;

  /// When a sync last finished, on this device for this account (UTC), or null if never.
  final DateTime? lastSyncedAt;
}
