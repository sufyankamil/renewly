import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

import '../../../helpers/database.dart';

void main() {
  late AppDatabase db;
  late DriftSubscriptionRepository repository;
  var now = DateTime.utc(2026, 12, 6, 9);

  Subscription subscription(String id, {required DateTime renews, String name = 'Netflix'}) =>
      Subscription(
        id: id,
        name: name,
        amountMinor: 5600,
        currency: 'AED',
        nextRenewalOn: renews,
        subscribedVia: SubscribedVia.appStore,
        paymentLabel: 'Visa ending 4821',
      );

  setUp(() {
    db = testDatabase();
    repository = DriftSubscriptionRepository(db, now: () => now);
  });

  tearDown(() => db.close());

  test('saves and reads back every field', () async {
    final original = subscription('a', renews: DateTime(2026, 12, 9)).copyWith(
      billingCycle: BillingCycle.yearly,
      billingDay: 31,
      isTrial: true,
      trialEndsOn: DateTime(2026, 12, 21),
      cancelUrl: 'https://www.netflix.com/cancelplan',
      startedOn: DateTime(2024, 3),
    );

    await repository.save(original);

    expect(await repository.watch('a').first, original);
  });

  test('watchActive sorts by renewal date and hides deleted and cancelled ones', () async {
    await repository.save(subscription('gym', name: 'Gym', renews: DateTime(2026, 12, 11)));
    await repository.save(subscription('netflix', renews: DateTime(2026, 12, 9)));
    await repository.save(
      subscription(
        'old',
        name: 'Old',
        renews: DateTime(2026, 12, 7),
      ).copyWith(status: SubscriptionStatus.cancelled),
    );
    await repository.save(subscription('gone', name: 'Gone', renews: DateTime(2026, 12, 8)));
    await repository.delete('gone');

    final active = await repository.watchActive().first;

    expect(active.map((s) => s.id), ['netflix', 'gym']);
  });

  test('every write marks the row pending sync and stamps updated_at', () async {
    await repository.save(subscription('a', renews: DateTime(2026, 12, 9)));
    final created = await db.select(db.subscriptions).getSingle();
    expect(created.syncState, SyncState.pending);
    expect(created.updatedAt, now);

    now = now.add(const Duration(hours: 1));
    await repository.save(subscription('a', renews: DateTime(2027, 1, 9)));
    final updated = await db.select(db.subscriptions).getSingle();

    expect(updated.updatedAt, now);
    expect(updated.createdAt, created.createdAt, reason: 'an update keeps createdAt');
  });

  test('delete is soft, so it can sync', () async {
    await repository.save(subscription('a', renews: DateTime(2026, 12, 9)));

    await repository.delete('a');

    expect(await repository.watch('a').first, isNull);
    final row = await db.select(db.subscriptions).getSingle();
    expect(row.deletedAt, now);
    expect(row.syncState, SyncState.pending);
  });

  test('refuses to save a card number as the payment label', () async {
    final unsafe = subscription(
      'a',
      renews: DateTime(2026, 12, 9),
    ).copyWith(paymentLabel: '4111111111111111');

    await expectLater(repository.save(unsafe), throwsA(isA<InvalidSubscriptionException>()));
    expect(await db.select(db.subscriptions).get(), isEmpty);
  });

  test('watchActive emits again when data changes', () async {
    final emissions = repository.watchActive().map((list) => list.length);

    expect(emissions, emitsInOrder([0, 1]));
    await pumpEventQueue();
    await repository.save(subscription('a', renews: DateTime(2026, 12, 9)));
  });
}
