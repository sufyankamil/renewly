import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/data/renewal_roll_forward.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/domain/subscription_repository.dart';

class _FakeRepository implements SubscriptionRepository {
  new(this.active);

  List<Subscription> active;
  final saved = <Subscription>[];
  final failFor = <String>{};
  Completer<void>? gate;
  int reads = 0;

  @override
  Stream<List<Subscription>> watchActive() async* {
    reads++;
    await gate?.future;
    yield active;
  }

  @override
  Future<void> save(Subscription subscription) async {
    if (failFor.contains(subscription.id)) {
      throw const InvalidSubscriptionException([SubscriptionProblem.emptyName]);
    }
    saved.add(subscription);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late _FakeRepository repository;
  late DateTime now;

  Subscription sub(String id, DateTime renewsOn) =>
      Subscription(id: id, name: id, amountMinor: 1000, currency: 'AED', nextRenewalOn: renewsOn);

  RenewalRollForward create() {
    final container = ProviderContainer.test(
      overrides: [
        subscriptionRepositoryProvider.overrideWithValue(repository),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    return container.read(renewalRollForwardProvider.notifier);
  }

  setUp(() {
    now = DateTime(2027, 1, 8, 7, 30);
    repository = _FakeRepository([
      sub('passed', DateTime(2027, 1, 7)),
      sub('today', DateTime(2027, 1, 8)),
      sub('later', DateTime(2027, 1, 20)),
    ]);
  });

  test('saves only the subscriptions whose dates passed', () async {
    expect(await create().run(), 1);

    expect(repository.saved, [
      sub('passed', DateTime(2027, 1, 7)).copyWith(nextRenewalOn: DateTime(2027, 2, 7)),
    ]);
  });

  test('uses the date at the time of each run', () async {
    final roller = create();
    await roller.run();
    repository
      ..active = [sub('today', DateTime(2027, 1, 8))]
      ..saved.clear();
    now = DateTime(2027, 1, 9);

    expect(await roller.run(), 1);
    expect(repository.saved.single.nextRenewalOn, DateTime(2027, 2, 8));
  });

  test('a failed save does not stop the others', () async {
    repository
      ..active = [sub('bad', DateTime(2027)), sub('good', DateTime(2027, 1, 2))]
      ..failFor.add('bad');

    expect(await create().run(), 1);
    expect(repository.saved.single.id, 'good');
  });

  test('a call during a run joins it instead of saving twice', () async {
    repository.gate = Completer<void>();
    final roller = create();

    final first = roller.run();
    final second = roller.run();
    repository.gate!.complete();

    expect(await first, 1);
    expect(await second, 1);
    expect(repository.reads, 1);
    expect(repository.saved, hasLength(1));
  });
}
