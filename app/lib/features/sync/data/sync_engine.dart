import 'package:drift/drift.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/converters.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/core/database/tables.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/core/utils/wire_value.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/people/domain/person_kind.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/sync/domain/sync_remote.dart';

/// Moves changes between the on-device database and Supabase (AGENTS.md §5).
///
/// - **Push:** rows marked `pending` are upserted, parents first (people before items). A row
///   is marked `synced` only if it didn't change while the push was in flight.
/// - **Pull:** rows changed on the server since this table's cursor are written locally,
///   unless the local row has a newer change still waiting to be pushed.
/// - **Conflicts:** last write wins on `updated_at`. The server enforces it too (migration
///   `keep_newer_rows`), so an older device can't overwrite a newer change.
///
/// Only item details sync. Document images, OCR text and reminders never leave the device.
class SyncEngine {
  /// `onLocalDataCleared` runs after another account's data was removed from this device,
  /// so files kept beside the database (scan images) can go too.
  new(this._db, this._remote, this._prefs, {this._onLocalDataCleared});

  final AppDatabase _db;
  final SyncRemote _remote;
  final DevicePreferences _prefs;
  final Future<void> Function()? _onLocalDataCleared;

  /// Rows per request.
  static const pageSize = 200;

  /// Pulls look back this far before the cursor, so rows from a transaction that committed
  /// late (its `server_updated_at` is its start time) aren't missed. Re-reading is harmless.
  static const overlap = Duration(minutes: 2);

  /// Pushes local changes, then pulls the server's, for the signed-in [userId].
  Future<void> sync(String userId) async {
    await claimDevice(userId);
    await _push();
    await _pull(userId);
  }

  // ---------------------------------------------------------------------------------------
  // One account per device (issue #55)

  /// Key of the account whose data is on this device.
  static const ownerKey = 'sync.owner';

  /// Makes this device's data [userId]'s before syncing.
  ///
  /// - Nobody has signed in here yet: what was created without an account becomes theirs and
  ///   is uploaded (first sign-in).
  /// - The same account: nothing to do.
  /// - Another account: its data is removed from this device (it is in that account), and
  ///   [userId]'s cursors restart, so all of their data comes down.
  Future<void> claimDevice(String userId) async {
    final owner = _prefs.getString(ownerKey);
    if (owner == userId) return;
    if (owner != null && owner.isNotEmpty) {
      await clearLocalData();
      try {
        await _onLocalDataCleared?.call();
      } on Object {
        // Leftover files must not stop the sync. The scan cleanup on app start retries.
      }
      await restartPull(_prefs, userId);
    }
    await _prefs.setString(ownerKey, userId);
  }

  /// Makes the next sync pull all of [userId]'s rows again, not only the changed ones: after
  /// another account's data left, or after a restore replaced this device's rows (#65).
  static Future<void> restartPull(DevicePreferences prefs, String userId) async {
    for (final table in _tables) {
      await prefs.setString(cursorKey(userId, table), '');
    }
  }

  static const _tables = ['people', 'items', 'subscriptions', 'user_settings'];

  /// Removes every synced table's rows from this device. Children before parents.
  Future<void> clearLocalData() => _db.transaction(() async {
    await _db.delete(_db.items).go();
    await _db.delete(_db.subscriptions).go();
    await _db.delete(_db.people).go();
    await _db.delete(_db.userSettings).go();
  });

  /// How many rows are waiting to be pushed, as it changes.
  static Stream<int> watchPendingCount(AppDatabase db) => db
      .customSelect(
        "SELECT (SELECT count(*) FROM people WHERE sync_state = 'pending')"
        " + (SELECT count(*) FROM items WHERE sync_state = 'pending')"
        " + (SELECT count(*) FROM subscriptions WHERE sync_state = 'pending')"
        " + (SELECT count(*) FROM user_settings WHERE sync_state = 'pending') AS n",
        readsFrom: {db.people, db.items, db.subscriptions, db.userSettings},
      )
      .watchSingle()
      .map((row) => row.read<int>('n'));

  // ---------------------------------------------------------------------------------------
  // Push

  Future<void> _push() async {
    await _pushTable(
      remoteTable: 'people',
      pending: () => (_db.select(_db.people)..where(_isPending)).get(),
      toRemote: _personToRemote,
      markSynced: (row) => _markSynced(_db.people, row.id, row.updatedAt),
    );
    await _pushTable(
      remoteTable: 'items',
      pending: () => (_db.select(_db.items)..where(_isPending)).get(),
      toRemote: _itemToRemote,
      markSynced: (row) => _markSynced(_db.items, row.id, row.updatedAt),
    );
    await _pushTable(
      remoteTable: 'subscriptions',
      pending: () => (_db.select(_db.subscriptions)..where(_isPending)).get(),
      toRemote: _subscriptionToRemote,
      markSynced: (row) => _markSynced(_db.subscriptions, row.id, row.updatedAt),
    );
    await _pushTable(
      remoteTable: 'user_settings',
      onConflict: 'user_id',
      pending: () => (_db.select(
        _db.userSettings,
      )..where((s) => s.syncState.equalsValue(SyncState.pending))).get(),
      toRemote: _settingsToRemote,
      markSynced: (row) =>
          (_db.update(_db.userSettings)
                ..where((s) => s.id.equals(row.id) & s.updatedAt.equals(row.updatedAt)))
              .write(const UserSettingsCompanion(syncState: Value(SyncState.synced))),
    );
  }

  // The mixin's column is typed by its SQL value, so compare with the stored text.
  static Expression<bool> _isPending(SyncColumns t) => t.syncState.equals(SyncState.pending.wire);

  Future<void> _pushTable<R>({
    required String remoteTable,
    required Future<List<R>> Function() pending,
    required Map<String, Object?> Function(R) toRemote,
    required Future<void> Function(R) markSynced,
    String onConflict = 'id',
  }) async {
    final rows = await pending();
    for (var start = 0; start < rows.length; start += pageSize) {
      final page = rows.skip(start).take(pageSize).toList();
      await _remote.upsert(remoteTable, page.map(toRemote).toList(), onConflict: onConflict);
      for (final row in page) {
        await markSynced(row);
      }
    }
  }

  /// Marks a row synced unless it was edited again during the push (then it stays pending).
  Future<void> _markSynced<T extends SyncColumns, D>(
    TableInfo<T, D> table,
    String id,
    DateTime updatedAt,
  ) async {
    await (_db.update(table)..where((t) => t.id.equals(id) & t.updatedAt.equals(updatedAt))).write(
      const RawValuesInsertable({'sync_state': Variable('synced')}),
    );
  }

  // ---------------------------------------------------------------------------------------
  // Pull

  Future<void> _pull(String userId) async {
    await _pullTable(userId, 'people', 'id', _applyPerson);
    await _pullTable(userId, 'items', 'id', _applyItem);
    await _pullTable(userId, 'subscriptions', 'id', _applySubscription);
    await _pullTable(userId, 'user_settings', 'user_id', _applySettings);
  }

  /// Key of this table's pull cursor: the latest `server_updated_at` seen, per user.
  static String cursorKey(String userId, String table) => 'sync.$userId.$table';

  Future<void> _pullTable(
    String userId,
    String table,
    String orderKey,
    Future<void> Function(Map<String, Object?>) apply,
  ) async {
    final key = cursorKey(userId, table);
    final cursor = DateTime.tryParse(_prefs.getString(key) ?? '');
    final since = cursor?.subtract(overlap);
    var latest = cursor;
    for (var offset = 0; ; offset += pageSize) {
      final rows = await _remote.changedSince(
        table,
        since: since,
        orderKey: orderKey,
        offset: offset,
        limit: pageSize,
      );
      await _db.transaction(() async {
        for (final row in rows) {
          await apply(row);
        }
      });
      for (final row in rows) {
        final changed = _time(row['server_updated_at']);
        if (changed != null && (latest == null || changed.isAfter(latest))) latest = changed;
      }
      if (rows.length < pageSize) break;
    }
    if (latest != null && latest != cursor) {
      await _prefs.setString(key, latest.toUtc().toIso8601String());
    }
  }

  /// Whether a pulled row should replace the local one: not when the local row is the same
  /// version (nothing to do) or has a newer change still waiting to be pushed.
  static bool _shouldApply({
    required DateTime? localUpdatedAt,
    required SyncState? localState,
    required DateTime remoteUpdatedAt,
  }) {
    if (localUpdatedAt == null) return true;
    if (localState == SyncState.pending) return remoteUpdatedAt.isAfter(localUpdatedAt);
    return !localUpdatedAt.isAtSameMomentAs(remoteUpdatedAt);
  }

  Future<void> _applyPerson(Map<String, Object?> r) async {
    final id = r['id']! as String;
    final local = await (_db.select(_db.people)..where((t) => t.id.equals(id))).getSingleOrNull();
    final updatedAt = _time(r['updated_at'])!;
    if (!_shouldApply(
      localUpdatedAt: local?.updatedAt,
      localState: local?.syncState,
      remoteUpdatedAt: updatedAt,
    )) {
      return;
    }
    await _db
        .into(_db.people)
        .insertOnConflictUpdate(
          PeopleCompanion.insert(
            id: id,
            name: r['name']! as String,
            kind: Value(_enum(PersonKind.values, r['kind'])),
            createdAt: Value(_time(r['created_at']) ?? updatedAt),
            updatedAt: Value(updatedAt),
            deletedAt: Value(_time(r['deleted_at'])),
            syncState: const Value(SyncState.synced),
          ),
        );
  }

  Future<void> _applyItem(Map<String, Object?> r) async {
    final id = r['id']! as String;
    final local = await (_db.select(_db.items)..where((t) => t.id.equals(id))).getSingleOrNull();
    final updatedAt = _time(r['updated_at'])!;
    if (!_shouldApply(
      localUpdatedAt: local?.updatedAt,
      localState: local?.syncState,
      remoteUpdatedAt: updatedAt,
    )) {
      return;
    }
    await _db
        .into(_db.items)
        .insertOnConflictUpdate(
          ItemsCompanion.insert(
            id: id,
            personId: Value(r['person_id'] as String?),
            title: r['title']! as String,
            category: Value(_enum(ItemCategory.values, r['category'])),
            issuedOn: Value(_date(r['issued_on'])),
            expiresOn: Value(_date(r['expires_on'])),
            originalLocation: Value(r['original_location'] as String?),
            notes: Value(r['notes'] as String?),
            reminderOffsetsDays: Value(_ints(r['reminder_offsets_days'])),
            status: Value(_enum(ItemStatus.values, r['status'])),
            createdAt: Value(_time(r['created_at']) ?? updatedAt),
            updatedAt: Value(updatedAt),
            deletedAt: Value(_time(r['deleted_at'])),
            syncState: const Value(SyncState.synced),
          ),
        );
  }

  Future<void> _applySubscription(Map<String, Object?> r) async {
    final id = r['id']! as String;
    final local = await (_db.select(
      _db.subscriptions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    final updatedAt = _time(r['updated_at'])!;
    if (!_shouldApply(
      localUpdatedAt: local?.updatedAt,
      localState: local?.syncState,
      remoteUpdatedAt: updatedAt,
    )) {
      return;
    }
    await _db
        .into(_db.subscriptions)
        .insertOnConflictUpdate(
          SubscriptionsCompanion.insert(
            id: id,
            serviceKey: Value(r['service_key'] as String?),
            name: r['name']! as String,
            amountMinor: Value((r['amount_minor']! as num).toInt()),
            currency: r['currency']! as String,
            billingCycle: Value(_enum(BillingCycle.values, r['billing_cycle'])),
            cycleDays: Value((r['cycle_days'] as num?)?.toInt()),
            billingDay: Value((r['billing_day'] as num?)?.toInt()),
            nextRenewalOn: _date(r['next_renewal_on'])!,
            subscribedVia: Value(_enum(SubscribedVia.values, r['subscribed_via'])),
            paymentLabel: Value(r['payment_label'] as String?),
            isTrial: Value(r['is_trial']! as bool),
            trialEndsOn: Value(_date(r['trial_ends_on'])),
            cancelUrl: Value(r['cancel_url'] as String?),
            cancelSteps: Value(r['cancel_steps'] as String?),
            reminderOffsetDays: Value((r['reminder_offset_days']! as num).toInt()),
            status: Value(_enum(SubscriptionStatus.values, r['status'])),
            startedOn: Value(_date(r['started_on'])),
            createdAt: Value(_time(r['created_at']) ?? updatedAt),
            updatedAt: Value(updatedAt),
            deletedAt: Value(_time(r['deleted_at'])),
            syncState: const Value(SyncState.synced),
          ),
        );
  }

  Future<void> _applySettings(Map<String, Object?> r) async {
    final local = await (_db.select(
      _db.userSettings,
    )..where((s) => s.id.equals(1))).getSingleOrNull();
    final updatedAt = _time(r['updated_at'])!;
    if (!_shouldApply(
      localUpdatedAt: local?.updatedAt,
      localState: local?.syncState,
      remoteUpdatedAt: updatedAt,
    )) {
      return;
    }
    final time = r['reminder_time']! as String;
    await _db
        .into(_db.userSettings)
        .insertOnConflictUpdate(
          UserSettingsCompanion.insert(
            id: const Value(1),
            defaultDocOffsetsDays: Value(_ints(r['default_doc_offsets_days'])),
            defaultSubOffsetDays: Value((r['default_sub_offset_days']! as num).toInt()),
            // Postgres `time` comes back as HH:mm:ss.
            reminderTime: Value(time.length > 5 ? time.substring(0, 5) : time),
            currency: Value(r['currency'] as String?),
            backupProvider: Value(r['backup_provider']! as String),
            // Missing until the #73 migration is on the server: keep reminders on.
            documentReminders: Value(r['document_reminders'] as bool? ?? true),
            subscriptionReminders: Value(r['subscription_reminders'] as bool? ?? true),
            updatedAt: Value(updatedAt),
            syncState: const Value(SyncState.synced),
          ),
        );
  }

  // ---------------------------------------------------------------------------------------
  // Mapping to the Supabase columns

  static Map<String, Object?> _personToRemote(PersonRow r) => {
    'id': r.id,
    'name': r.name,
    'kind': r.kind.wire,
    ..._syncColumns(r.createdAt, r.updatedAt, r.deletedAt),
  };

  static Map<String, Object?> _itemToRemote(ItemRow r) => {
    'id': r.id,
    'person_id': r.personId,
    'title': r.title,
    'category': r.category.wire,
    'issued_on': _dateText(r.issuedOn),
    'expires_on': _dateText(r.expiresOn),
    'original_location': r.originalLocation,
    'notes': r.notes,
    'reminder_offsets_days': r.reminderOffsetsDays,
    'status': r.status.wire,
    ..._syncColumns(r.createdAt, r.updatedAt, r.deletedAt),
  };

  static Map<String, Object?> _subscriptionToRemote(SubscriptionRow r) => {
    'id': r.id,
    'service_key': r.serviceKey,
    'name': r.name,
    'amount_minor': r.amountMinor,
    'currency': r.currency,
    'billing_cycle': r.billingCycle.wire,
    'cycle_days': r.cycleDays,
    'billing_day': r.billingDay,
    'next_renewal_on': _dateText(r.nextRenewalOn),
    'subscribed_via': r.subscribedVia.wire,
    'payment_label': r.paymentLabel,
    'is_trial': r.isTrial,
    'trial_ends_on': _dateText(r.trialEndsOn),
    'cancel_url': r.cancelUrl,
    'cancel_steps': r.cancelSteps,
    'reminder_offset_days': r.reminderOffsetDays,
    'status': r.status.wire,
    'started_on': _dateText(r.startedOn),
    ..._syncColumns(r.createdAt, r.updatedAt, r.deletedAt),
  };

  static Map<String, Object?> _settingsToRemote(UserSettingsRow r) => {
    'default_doc_offsets_days': r.defaultDocOffsetsDays,
    'default_sub_offset_days': r.defaultSubOffsetDays,
    'reminder_time': r.reminderTime,
    'currency': r.currency,
    'backup_provider': r.backupProvider,
    'document_reminders': r.documentReminders,
    'subscription_reminders': r.subscriptionReminders,
    'updated_at': r.updatedAt.toUtc().toIso8601String(),
  };

  static Map<String, Object?> _syncColumns(
    DateTime createdAt,
    DateTime updatedAt,
    DateTime? deletedAt,
  ) => {
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  static const _dates = DateOnlyConverter();

  static String? _dateText(DateTime? date) => date == null ? null : _dates.toSql(date);

  static DateTime? _date(Object? value) => value == null ? null : _dates.fromSql(value as String);

  static DateTime? _time(Object? value) => value == null ? null : DateTime.parse(value as String);

  static List<int> _ints(Object? value) =>
      (value! as List<Object?>).map((v) => (v! as num).toInt()).toList();

  static T _enum<T extends WireValue>(List<T> values, Object? wire) =>
      values.firstWhere((v) => v.wire == wire, orElse: () => values.first);
}
