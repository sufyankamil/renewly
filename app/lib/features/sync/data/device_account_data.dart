import 'package:drift/drift.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';
import 'package:renewly/features/items/domain/scan_store.dart';
import 'package:renewly/features/sync/data/sync_engine.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_account_data.g.dart';

/// How much of the user's own data is on this phone (not what the family shares, not deleted).
typedef OwnDataCounts = ({int documents, int subscriptions});

/// This phone's data around deleting its account (#105): what there is, and what happens to it
/// once the account is gone.
class DeviceAccountData {
  const new(this._db, this._prefs, this._scans);

  final AppDatabase _db;
  final DevicePreferences _prefs;
  final ScanStore _scans;

  /// Counts of the user's own documents and subscriptions, as they change.
  Stream<OwnDataCounts> watchOwnCounts() => _db
      .customSelect(
        'SELECT (SELECT count(*) FROM items WHERE owner_id IS NULL AND deleted_at IS NULL) AS d,'
        ' (SELECT count(*) FROM subscriptions WHERE owner_id IS NULL AND deleted_at IS NULL)'
        ' AS s',
        readsFrom: {_db.items, _db.subscriptions},
      )
      .watchSingle()
      .map((row) => (documents: row.read<int>('d'), subscriptions: row.read<int>('s')));

  /// Keeps the user's own documents, subscriptions and settings on this phone, as if they had
  /// been made without an account: what the family shared goes, every own row waits to be
  /// uploaded again, and the phone belongs to no account, so the next account to sign in here
  /// takes the data over (as on a first sign-in, `SyncEngine.claimDevice`).
  Future<void> release() async {
    await _db.transaction(() async {
      await (_db.delete(_db.items)..where((t) => t.ownerId.isNotNull())).go();
      await (_db.delete(_db.subscriptions)..where((t) => t.ownerId.isNotNull())).go();
      await (_db.delete(_db.people)..where((t) => t.ownerId.isNotNull())).go();
      await _db.delete(_db.familyMembers).go();
      await _db.delete(_db.families).go();
      await _db
          .update(_db.people)
          .write(const PeopleCompanion(syncState: Value(SyncState.pending)));
      await _db.update(_db.items).write(const ItemsCompanion(syncState: Value(SyncState.pending)));
      await _db
          .update(_db.subscriptions)
          .write(const SubscriptionsCompanion(syncState: Value(SyncState.pending)));
      await _db
          .update(_db.userSettings)
          .write(const UserSettingsCompanion(syncState: Value(SyncState.pending)));
    });
    await _prefs.setString(SyncEngine.ownerKey, '');
  }

  /// Removes everything the account had on this phone: documents, subscriptions, people,
  /// settings, the family, and the scans kept beside the database.
  Future<void> erase() async {
    await _db.transaction(() async {
      await _db.delete(_db.items).go();
      await _db.delete(_db.subscriptions).go();
      await _db.delete(_db.people).go();
      await _db.delete(_db.userSettings).go();
      await _db.delete(_db.familyMembers).go();
      await _db.delete(_db.families).go();
    });
    await _scans.deleteAllExcept(const {});
    await _prefs.setString(SyncEngine.ownerKey, '');
  }
}

@riverpod
DeviceAccountData deviceAccountData(Ref ref) => DeviceAccountData(
  ref.watch(appDatabaseProvider),
  ref.watch(devicePreferencesProvider),
  ref.watch(scanStoreProvider),
);
