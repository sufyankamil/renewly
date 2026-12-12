import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/features/home/data/drift_due_item_repository.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

import '../../../helpers/database.dart';

void main() {
  late AppDatabase db;
  late DriftDueItemRepository dueItems;
  late DriftItemRepository items;
  late DriftSubscriptionRepository subscriptions;

  setUp(() {
    db = testDatabase();
    dueItems = DriftDueItemRepository(db);
    items = DriftItemRepository(db);
    subscriptions = DriftSubscriptionRepository(db);
  });

  tearDown(() => db.close());

  Subscription netflix({bool trial = false}) => Subscription(
    id: 'netflix',
    name: 'Netflix',
    amountMinor: 5600,
    currency: 'AED',
    nextRenewalOn: DateTime(2026, 12, 9),
    isTrial: trial,
    trialEndsOn: trial ? DateTime(2026, 12, 21) : null,
  );

  test('combines dated items and active subscriptions', () async {
    await items.save(Item(id: 'passport', title: 'Passport', expiresOn: DateTime(2027, 4, 26)));
    await items.save(const Item(id: 'receipt', title: 'Undated receipt'));
    await subscriptions.save(netflix());

    final due = await dueItems.watchDueItems().first;

    expect(
      due,
      unorderedEquals([
        DueItem(
          id: 'passport',
          title: 'Passport',
          kind: DueItemKind.document,
          dueOn: DateTime(2027, 4, 26),
        ),
        DueItem(
          id: 'netflix',
          title: 'Netflix',
          kind: DueItemKind.subscription,
          dueOn: DateTime(2026, 12, 9),
          amountMinor: 5600,
          currency: 'AED',
        ),
      ]),
    );
  });

  test('a free trial is due on its trial end date', () async {
    await subscriptions.save(netflix(trial: true));

    final due = await dueItems.watchDueItems().first;

    expect(due.single.dueOn, DateTime(2026, 12, 21));
  });

  test('leaves out deleted, archived and cancelled records', () async {
    await items.save(
      Item(id: 'old', title: 'Old', expiresOn: DateTime(2026, 12), status: ItemStatus.archived),
    );
    await items.save(Item(id: 'gone', title: 'Gone', expiresOn: DateTime(2026, 12)));
    await items.delete('gone');
    await subscriptions.save(netflix().copyWith(status: SubscriptionStatus.cancelled));

    expect(await dueItems.watchDueItems().first, isEmpty);
  });

  test('re-emits when either table changes', () async {
    final counts = dueItems.watchDueItems().map((list) => list.length);

    expect(counts, emitsInOrder([0, 1, 2]));
    await pumpEventQueue();
    await subscriptions.save(netflix());
    await pumpEventQueue();
    await items.save(Item(id: 'passport', title: 'Passport', expiresOn: DateTime(2027, 4, 26)));
  });

  test('marks what another family member shares (#94)', () async {
    await subscriptions.save(netflix());
    await items.save(Item(id: 'passport', title: 'Passport', expiresOn: DateTime(2027, 4, 26)));
    await db.customStatement("UPDATE items SET owner_id = 'sara'");

    final due = await dueItems.watchDueItems().first;
    expect({for (final d in due) d.id: d.shared}, {'netflix': false, 'passport': true});
  });
}
