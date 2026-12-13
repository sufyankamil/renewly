import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/sync/data/sync_engine.dart';
import 'package:renewly/features/sync/domain/sync_remote.dart';

import '../../../helpers/database.dart';
import '../../../helpers/fake_sync_remote.dart';
import '../../../helpers/notifications.dart';

void main() {
  const user = 'user-1';
  const itemId = '0193f0a0-0000-7000-8000-000000000001';
  late FakeSyncRemote remote;
  late AppDatabase phone;
  late AppDatabase tablet;
  late SyncEngine phoneSync;
  late SyncEngine tabletSync;

  setUp(() {
    remote = FakeSyncRemote();
    phone = testDatabase();
    tablet = testDatabase();
    phoneSync = SyncEngine(phone, remote, InMemoryDevicePreferences());
    tabletSync = SyncEngine(tablet, remote, InMemoryDevicePreferences());
  });

  tearDown(() async {
    await phone.close();
    await tablet.close();
  });

  Future<void> saveItem(AppDatabase db, String title, DateTime at, {DateTime? deletedAt}) => db
      .into(db.items)
      .insertOnConflictUpdate(
        ItemsCompanion.insert(
          id: itemId,
          title: title,
          category: const Value(ItemCategory.identity),
          docType: const Value('passport'),
          expiresOn: Value(DateTime(2031, 5, 4)),
          reminderOffsetsDays: const Value([30, 7]),
          updatedAt: Value(at),
          deletedAt: Value(deletedAt),
          syncState: const Value(SyncState.pending),
        ),
      );

  Future<ItemRow> item(AppDatabase db) =>
      (db.select(db.items)..where((i) => i.id.equals(itemId))).getSingle();

  test('pushes pending rows in the Supabase shape and marks them synced', () async {
    await saveItem(phone, 'Passport', DateTime.utc(2026, 12, 10, 9));
    await phone
        .into(phone.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            id: '0193f0a0-0000-7000-8000-000000000002',
            name: 'Music',
            currency: 'AED',
            amountMinor: const Value(2199),
            billingDay: const Value(31),
            nextRenewalOn: DateTime(2027, 1, 31),
            subscribedVia: const Value(SubscribedVia.appStore),
          ),
        );

    await phoneSync.sync(user);

    final pushed = remote.tables['items']![itemId]!;
    expect(pushed['title'], 'Passport');
    expect(pushed['category'], 'identity');
    expect(pushed['doc_type'], 'passport');
    expect(pushed['expires_on'], '2031-05-04');
    expect(pushed['reminder_offsets_days'], [30, 7]);
    expect(pushed['updated_at'], '2026-12-10T09:00:00.000Z');
    final sub = remote.tables['subscriptions']!.values.single;
    expect(sub['amount_minor'], 2199);
    expect(sub['subscribed_via'], 'app_store');
    expect(sub['next_renewal_on'], '2027-01-31');
    expect(remote.tables['user_settings'], isNull, reason: 'settings were never changed');
    expect((await item(phone)).syncState, SyncState.synced);
  });

  test('another device pulls what was pushed', () async {
    await saveItem(phone, 'Passport', DateTime.utc(2026, 12, 10, 9));
    await phoneSync.sync(user);

    await tabletSync.sync(user);

    final pulled = await item(tablet);
    expect(pulled.title, 'Passport');
    expect(pulled.category, ItemCategory.identity);
    expect(pulled.docType, 'passport');
    expect(pulled.expiresOn, DateTime(2031, 5, 4));
    expect(pulled.reminderOffsetsDays, [30, 7]);
    expect(pulled.syncState, SyncState.synced);
  });

  test('the later edit wins on both devices, whichever syncs first', () async {
    await saveItem(phone, 'Passport', DateTime.utc(2026, 12, 10, 9));
    await phoneSync.sync(user);
    await tabletSync.sync(user);

    // Offline edits: the tablet's is later, but the phone syncs last.
    await saveItem(tablet, 'Passport (tablet)', DateTime.utc(2026, 12, 10, 11));
    await saveItem(phone, 'Passport (phone)', DateTime.utc(2026, 12, 10, 10));
    await tabletSync.sync(user);
    await phoneSync.sync(user);
    await tabletSync.sync(user);

    expect(remote.tables['items']![itemId]!['title'], 'Passport (tablet)');
    expect((await item(phone)).title, 'Passport (tablet)');
    expect((await item(tablet)).title, 'Passport (tablet)');
  });

  test('a newer local edit is not overwritten by an older remote row', () async {
    await saveItem(tablet, 'Passport (old)', DateTime.utc(2026, 12, 10, 9));
    await tabletSync.sync(user);
    await saveItem(phone, 'Passport (new)', DateTime.utc(2026, 12, 10, 10));
    remote.offline = true;
    await expectLater(phoneSync.sync(user), throwsA(isA<SyncOfflineException>()));
    remote.offline = false;

    await phoneSync.sync(user);

    expect((await item(phone)).title, 'Passport (new)');
    expect(remote.tables['items']![itemId]!['title'], 'Passport (new)');
  });

  test('deletions reach the other device', () async {
    await saveItem(phone, 'Passport', DateTime.utc(2026, 12, 10, 9));
    await phoneSync.sync(user);
    await tabletSync.sync(user);

    final deletedAt = DateTime.utc(2026, 12, 10, 10);
    await saveItem(phone, 'Passport', deletedAt, deletedAt: deletedAt);
    await phoneSync.sync(user);
    await tabletSync.sync(user);

    expect((await item(tablet)).deletedAt, deletedAt);
  });

  test('a row edited while its push was in flight stays pending', () async {
    await saveItem(phone, 'Passport', DateTime.utc(2026, 12, 10, 9));
    remote.afterUpsert = (table) async {
      if (table == 'items') await saveItem(phone, 'Passport 2', DateTime.utc(2026, 12, 10, 9, 1));
    };

    await phoneSync.sync(user);

    final row = await item(phone);
    expect(row.title, 'Passport 2');
    expect(row.syncState, SyncState.pending);
  });

  test('settings sync both ways', () async {
    await phone
        .into(phone.userSettings)
        .insertOnConflictUpdate(
          UserSettingsCompanion.insert(
            reminderTime: const Value('07:30'),
            currency: const Value('EUR'),
            subscriptionReminders: const Value(false),
            updatedAt: Value(DateTime.utc(2026, 12, 10, 9)),
            syncState: const Value(SyncState.pending),
          ),
        );
    await phoneSync.sync(user);
    expect(remote.tables['user_settings']!.values.single['reminder_time'], '07:30');
    expect(remote.tables['user_settings']!.values.single['subscription_reminders'], isFalse);
    expect(remote.tables['user_settings']!.values.single['document_reminders'], isTrue);

    // Postgres returns time as HH:mm:ss.
    remote.tables['user_settings']!.values.single['reminder_time'] = '07:30:00';
    await tabletSync.sync(user);

    final settings = await tablet.select(tablet.userSettings).getSingle();
    expect(settings.reminderTime, '07:30');
    expect(settings.currency, 'EUR');
    expect(settings.subscriptionReminders, isFalse);
    expect(settings.documentReminders, isTrue);
    expect(settings.syncState, SyncState.synced);
  });

  test('later pulls only ask for rows changed since the cursor, with a little overlap', () async {
    await saveItem(phone, 'Passport', DateTime.utc(2026, 12, 10, 9));
    await phoneSync.sync(user);
    await phoneSync.sync(user);

    final since = remote.pulls['items']!;
    expect(since.first, isNull);
    final cursor = DateTime.parse(remote.tables['items']![itemId]!['server_updated_at']! as String);
    expect(since.last, cursor.subtract(SyncEngine.overlap));
  });

  group('one account per device (#55)', () {
    test('what was made before the first sign-in goes to that account', () async {
      await saveItem(phone, 'Passport', DateTime.utc(2026, 12, 10, 9));

      await phoneSync.sync(user);

      expect(remote.tables['items']![itemId]!['title'], 'Passport');
    });

    test("another account signing in removes the previous account's data", () async {
      await saveItem(phone, 'Passport (A)', DateTime.utc(2026, 12, 10, 9));
      await phoneSync.sync(user);

      // B already has a subscription on the server.
      remote.user = 'user-2';
      await tablet
          .into(tablet.subscriptions)
          .insert(
            SubscriptionsCompanion.insert(
              id: '0193f0a0-0000-7000-8000-0000000000b1',
              name: 'Gym',
              currency: 'AED',
              nextRenewalOn: DateTime(2027, 1, 15),
            ),
          );
      await tabletSync.sync('user-2');

      await phoneSync.sync('user-2');

      expect(await phone.select(phone.items).get(), isEmpty);
      expect((await phone.select(phone.subscriptions).getSingle()).name, 'Gym');
      expect(remote.tables['items'], isNull, reason: "A's item never reaches B");
    });

    test("removing the previous account's data lets scans be removed too", () async {
      var cleared = 0;
      final sync = SyncEngine(
        phone,
        remote,
        InMemoryDevicePreferences(),
        onLocalDataCleared: () async => cleared++,
      );
      await saveItem(phone, 'Passport (A)', DateTime.utc(2026, 12, 10, 9));
      await sync.sync(user);
      await sync.sync(user);
      expect(cleared, 0, reason: 'the same account keeps its data');

      remote.user = 'user-2';
      await sync.sync('user-2');
      expect(cleared, 1);
    });

    test('a failure removing scans does not stop the sync', () async {
      final sync = SyncEngine(
        phone,
        remote,
        InMemoryDevicePreferences(),
        onLocalDataCleared: () async => throw const FileSystemException('busy'),
      );
      await sync.sync(user);
      remote.user = 'user-2';

      await expectLater(sync.sync('user-2'), completes);
    });

    test('the same account logging back in keeps everything', () async {
      await saveItem(phone, 'Passport', DateTime.utc(2026, 12, 10, 9));
      await phoneSync.sync(user);

      await phoneSync.sync(user);

      expect((await item(phone)).title, 'Passport');
    });

    test('an account that comes back after someone else gets all its data again', () async {
      await saveItem(phone, 'Passport (A)', DateTime.utc(2026, 12, 10, 9));
      await phoneSync.sync(user);
      remote.user = 'user-2';
      await phoneSync.sync('user-2');
      expect(await phone.select(phone.items).get(), isEmpty);

      remote.user = user;
      await phoneSync.sync(user);

      expect((await item(phone)).title, 'Passport (A)');
    });
  });
}
