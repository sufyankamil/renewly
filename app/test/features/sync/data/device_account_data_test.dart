import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/features/sync/data/device_account_data.dart';
import 'package:renewly/features/sync/data/sync_engine.dart';

import '../../../helpers/database.dart';
import '../../../helpers/notifications.dart';
import '../../../helpers/scans.dart';

void main() {
  late AppDatabase db;
  late InMemoryDevicePreferences prefs;
  late InMemoryScanStore scans;
  late DeviceAccountData data;

  setUp(() async {
    db = testDatabase();
    prefs = InMemoryDevicePreferences();
    scans = InMemoryScanStore();
    data = DeviceAccountData(db, prefs, scans);

    // This phone belongs to "me", is in a family, and holds a copy of what Sara shares.
    await prefs.setString(SyncEngine.ownerKey, 'me');
    await db
        .into(db.people)
        .insert(
          PeopleCompanion.insert(
            id: 'p-mine',
            name: 'Adam',
            syncState: const Value(SyncState.synced),
          ),
        );
    await db
        .into(db.people)
        .insert(PeopleCompanion.insert(id: 'p-sara', name: 'Lina', ownerId: const Value('sara')));
    await db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            id: 'i-mine',
            title: 'Passport',
            personId: const Value('p-mine'),
            syncState: const Value(SyncState.synced),
          ),
        );
    await db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            id: 'i-sara',
            title: 'Lina visa',
            personId: const Value('p-sara'),
            ownerId: const Value('sara'),
            syncState: const Value(SyncState.synced),
          ),
        );
    await db
        .into(db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            id: 's-mine',
            name: 'Music',
            currency: 'AED',
            nextRenewalOn: DateTime(2027, 1, 5),
            syncState: const Value(SyncState.synced),
          ),
        );
    await db
        .into(db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            id: 's-sara',
            name: 'Gym',
            currency: 'AED',
            nextRenewalOn: DateTime(2027, 1, 5),
            ownerId: const Value('sara'),
            syncState: const Value(SyncState.synced),
          ),
        );
    await db
        .into(db.families)
        .insert(
          FamiliesCompanion.insert(id: 'f1', name: 'The Kamil family', resetAt: DateTime.utc(2026)),
        );
    await db
        .into(db.familyMembers)
        .insert(
          FamilyMembersCompanion.insert(
            userId: 'me',
            familyId: 'f1',
            displayName: 'Me',
            role: 'owner',
            joinedAt: DateTime.utc(2026),
          ),
        );
    await scans.saveText('i-mine', 'PASSPORT');
  });

  tearDown(() => db.close());

  Future<List<String>> ids<T extends Table, R>(
    TableInfo<T, R> table,
    String Function(R) id,
  ) async => (await db.select(table).get()).map(id).toList();

  test("counts only the user's own documents and subscriptions, not deleted ones", () async {
    await db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            id: 'i-gone',
            title: 'Old receipt',
            deletedAt: Value(DateTime.utc(2026, 12)),
          ),
        );

    expect(await data.watchOwnCounts().first, (documents: 1, subscriptions: 1));
  });

  test('release keeps own rows, ready to upload, and drops the family and its copies', () async {
    await data.release();

    expect(await ids(db.people, (r) => r.id), ['p-mine']);
    expect(await ids(db.items, (r) => r.id), ['i-mine']);
    expect(await ids(db.subscriptions, (r) => r.id), ['s-mine']);
    expect(await db.select(db.families).get(), isEmpty);
    expect(await db.select(db.familyMembers).get(), isEmpty);

    expect((await db.select(db.people).getSingle()).syncState, SyncState.pending);
    expect((await db.select(db.items).getSingle()).syncState, SyncState.pending);
    expect((await db.select(db.subscriptions).getSingle()).syncState, SyncState.pending);

    // Belongs to no account: the next one to sign in takes the data over.
    expect(prefs.getString(SyncEngine.ownerKey), '');
    expect(await scans.text('i-mine'), 'PASSPORT');
  });

  test('erase removes everything, scans included', () async {
    await data.erase();

    expect(await db.select(db.people).get(), isEmpty);
    expect(await db.select(db.items).get(), isEmpty);
    expect(await db.select(db.subscriptions).get(), isEmpty);
    expect(await db.select(db.userSettings).get(), isEmpty);
    expect(await db.select(db.families).get(), isEmpty);
    expect(await db.select(db.familyMembers).get(), isEmpty);
    expect(await scans.text('i-mine'), isNull);
    expect(prefs.getString(SyncEngine.ownerKey), '');
  });
}
