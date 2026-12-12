import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/domain/subscription_overview.dart';
import 'package:renewly/features/subscriptions/domain/subscription_repository.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscriptions_view_model.dart';

import '../../../../helpers/due_items.dart';

import '../../domain/subscription_overview_test.dart' show sub;

class _FakeRepository implements SubscriptionRepository {
  final controller = StreamController<List<Subscription>>.broadcast();

  @override
  Stream<List<Subscription>> watchAll() => controller.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late _FakeRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = _FakeRepository();
    container = ProviderContainer.test(
      overrides: [
        subscriptionRepositoryProvider.overrideWithValue(repository),
        todayProvider.overrideWithValue(testToday), // 6 Dec 2026
        defaultCurrencyProvider.overrideWithValue('AED'),
      ],
    )..listen(subscriptionsViewModelProvider, (_, _) {});
  });

  Future<SubscriptionsState> emit(List<Subscription> subscriptions) async {
    repository.controller.add(subscriptions);
    await Future<void>.delayed(Duration.zero);
    return container.read(subscriptionsViewModelProvider).requireValue;
  }

  final netflix = sub('Netflix', 5600, renews: DateTime(2026, 12, 9));
  final gym = sub('Gym', 25000, renews: DateTime(2026, 12, 20));
  final trial = sub('ChatGPT', 7300, trial: true, trialEnds: DateTime(2026, 12, 8));
  final old = sub('Old gym', 9900, status: SubscriptionStatus.cancelled);

  test('splits active and archived, with totals and days left', () async {
    final state = await emit([gym, old, trial, netflix]);

    expect(state.active.map((i) => i.subscription.name), ['ChatGPT', 'Netflix', 'Gym']);
    expect(state.active.map((i) => i.daysLeft), [2, 3, 14]);
    expect(state.archived.map((i) => i.subscription.name), ['Old gym']);
    expect(state.totals, [(currency: 'AED', monthlyMinor: 30600, yearlyMinor: 367200)]);
    expect(state.hasTrials, isTrue);
    expect(state.isEmpty, isFalse);
  });

  test('changing the sort reorders the list and lasts across updates', () async {
    await emit([netflix, gym]);

    container.read(subscriptionsViewModelProvider.notifier).setSort(SubscriptionSort.cost);
    var state = container.read(subscriptionsViewModelProvider).requireValue;
    expect(state.sort, SubscriptionSort.cost);
    expect(state.active.map((i) => i.subscription.name), ['Gym', 'Netflix']);

    state = await emit([netflix, gym, trial]);
    expect(state.active.map((i) => i.subscription.name), ['Gym', 'ChatGPT', 'Netflix']);
  });

  test('no subscriptions is empty', () async {
    final state = await emit([]);

    expect(state.isEmpty, isTrue);
    expect(state.totals, isEmpty);
  });

  test('what the family shares is listed but not counted in what you spend (#94)', () async {
    final shared = sub('Spotify', 2000).copyWith(ownerId: 'sara');
    final sharedTrial = sub('Max', 3000, trial: true, trialEnds: DateTime(2026, 12, 8));
    final state = await emit([netflix, shared, sharedTrial.copyWith(ownerId: 'sara')]);

    expect(state.active.map((i) => i.subscription.name), containsAll(['Spotify', 'Max']));
    expect(state.totals, [(currency: 'AED', monthlyMinor: 5600, yearlyMinor: 67200)]);
    expect(state.hasTrials, isFalse);
  });
}
