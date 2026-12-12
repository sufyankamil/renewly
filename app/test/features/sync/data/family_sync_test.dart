import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/features/family/domain/shared_row_read_only.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/sync/data/sync_engine.dart';

import '../../../helpers/database.dart';
import '../../../helpers/fake_sync_remote.dart';
import '../../../helpers/notifications.dart';

/// Family sharing on the device (#92, ADR 0004): Sara shares, Sam reads.
void main() {
  const sara = 'sara';
  const sam = 'sam';
  const family = 'family-1';
  const adam = '0193f0a0-0000-7000-8000-0000000000a1';
  const passport = '0193f0a0-0000-7000-8000-0000000000b1';
  const warranty = '0193f0a0-0000-7000-8000-0000000000b2';
  const disney = '0193f0a0-0000-7000-8000-0000000000c1';
  late FakeSyncRemote remote;
  late AppDatabase saraPhone;
  late AppDatabase samPhone;
  late SyncEngine saraSync;
  late SyncEngine samSync;

  Future<void> syncAs(String user) async {
    remote.user = user;
    await (user == sara ? saraSync : samSync).sync(user);
  }

  setUp(() async {
    remote = FakeSyncRemote();
    saraPhone = testDatabase();
    samPhone = testDatabase();
    saraSync = SyncEngine(saraPhone, remote, InMemoryDevicePreferences());
    samSync = SyncEngine(samPhone, remote, InMemoryDevicePreferences());

    // Sara has a passport for Adam (shared), a warranty (not shared) and Disney+ (shared).
    await saraPhone.into(saraPhone.people).insert(PeopleCompanion.insert(id: adam, name: 'Adam'));
    await saraPhone
        .into(saraPhone.items)
        .insert(
          ItemsCompanion.insert(
            id: passport,
            title: 'Adam passport',
            personId: const Value(adam),
            expiresOn: Value(DateTime(2030, 1, 2)),
            sharedWithFamily: const Value(true),
          ),
        );
    await saraPhone
        .into(saraPhone.items)
        .insert(ItemsCompanion.insert(id: warranty, title: 'Fridge warranty'));
    await saraPhone
        .into(saraPhone.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            id: disney,
            name: 'Disney+',
            currency: 'AED',
            nextRenewalOn: DateTime(2027, 1, 5),
            sharedWithFamily: const Value(true),
          ),
        );
    remote
      ..join(sara, family, name: 'Sara', role: 'owner')
      ..join(sam, family, name: 'Sam');
    await syncAs(sara);
  });

  tearDown(() async {
    await saraPhone.close();
    await samPhone.close();
  });

  Future<List<ItemRow>> items(AppDatabase db) =>
      (db.select(db.items)..orderBy([(i) => OrderingTerm.asc(i.id)])).get();

  test('pushes the share switch with the row', () async {
    final pushed = remote.tables['items']![passport]!;
    expect(pushed['shared_with_family'], isTrue);
    expect(remote.tables['items']![warranty]!['shared_with_family'], isFalse);
    expect(remote.tables['subscriptions']![disney]!['shared_with_family'], isTrue);
  });

  test('a member gets what the others share as read-only copies, and the family', () async {
    await syncAs(sam);

    final shared = await items(samPhone);
    expect(shared.map((i) => i.title), ['Adam passport']);
    expect(shared.single.ownerId, sara);
    expect(shared.single.sharedWithFamily, isTrue);
    expect(shared.single.personId, adam);
    expect(shared.single.syncState, SyncState.synced);

    final person = await samPhone.select(samPhone.people).getSingle();
    expect((person.name, person.ownerId), ('Adam', sara));

    final sub = await samPhone.select(samPhone.subscriptions).getSingle();
    expect((sub.name, sub.ownerId), ('Disney+', sara));

    final members = await (samPhone.select(
      samPhone.familyMembers,
    )..orderBy([(m) => OrderingTerm.asc(m.displayName)])).get();
    expect(members.map((m) => (m.displayName, m.role)), [('Sam', 'member'), ('Sara', 'owner')]);
    expect((await samPhone.select(samPhone.families).getSingle()).name, 'The family');
  });

  test('copies of shared rows are never pushed, even if marked pending', () async {
    await syncAs(sam);
    await (samPhone.update(samPhone.items)..where((i) => i.id.equals(passport))).write(
      const ItemsCompanion(title: Value('Changed'), syncState: Value(SyncState.pending)),
    );

    await syncAs(sam);

    expect(remote.tables['items'], isNull, reason: "nothing reached Sam's tables");
    remote.user = sara;
    expect(remote.tables['items']![passport]!['title'], 'Adam passport');
  });

  test('when the owner stops sharing, the copy disappears at the next sync', () async {
    await syncAs(sam);
    remote.edit(sara, 'items', passport, {'shared_with_family': false});

    await syncAs(sam);

    expect(await items(samPhone), isEmpty);
    // The rest is pulled again and stays.
    expect((await samPhone.select(samPhone.subscriptions).getSingle()).name, 'Disney+');
  });

  test('a change to a shared row reaches the member', () async {
    await syncAs(sam);
    remote.edit(sara, 'items', passport, {
      'title': 'Adam passport (renewed)',
      'updated_at': DateTime.utc(2027).toIso8601String(),
    });

    await syncAs(sam);

    expect((await items(samPhone)).single.title, 'Adam passport (renewed)');
  });

  test('after leaving, the copies and the family are gone; own rows stay', () async {
    await samPhone
        .into(samPhone.items)
        .insert(ItemsCompanion.insert(id: '0193f0a0-0000-7000-8000-0000000000d1', title: 'Mine'));
    await syncAs(sam);
    remote.leave(sam);

    await syncAs(sam);

    expect((await items(samPhone)).map((i) => i.title), ['Mine']);
    expect(await samPhone.select(samPhone.people).get(), isEmpty);
    expect(await samPhone.select(samPhone.subscriptions).get(), isEmpty);
    expect(await samPhone.select(samPhone.families).get(), isEmpty);
    expect(await samPhone.select(samPhone.familyMembers).get(), isEmpty);
  });

  group('repositories', () {
    setUp(() => syncAs(sam));

    test('a shared document cannot be saved or deleted, and Export leaves it out', () async {
      final repository = DriftItemRepository(samPhone);
      final copy = (await repository.watchActive().first).single;
      expect(copy.ownerId, sara);
      expect(copy.sharedWithFamily, isTrue);

      await expectLater(
        repository.save(copy.copyWith(title: 'Changed')),
        throwsA(isA<SharedRowReadOnlyException>()),
      );
      await repository.delete(passport);
      expect((await items(samPhone)).single.deletedAt, isNull);
      expect(await repository.all(), isEmpty);
    });

    test('a shared subscription cannot be saved or deleted, and Export leaves it out', () async {
      final repository = DriftSubscriptionRepository(samPhone);
      final copy = (await repository.watchActive().first).single;

      await expectLater(
        repository.save(copy.copyWith(name: 'Changed')),
        throwsA(isA<SharedRowReadOnlyException>()),
      );
      await repository.delete(disney);
      expect((await samPhone.select(samPhone.subscriptions).getSingle()).deletedAt, isNull);
      expect(await repository.all(), isEmpty);
    });

    test('the owner saves the share switch', () async {
      final repository = DriftItemRepository(saraPhone);
      await repository.save(
        const Item(id: warranty, title: 'Fridge warranty', sharedWithFamily: true),
      );
      expect((await items(saraPhone)).last.sharedWithFamily, isTrue);
    });
  });
}
