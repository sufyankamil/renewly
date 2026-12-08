import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/link_opener.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/cancel_guide.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/domain/subscription_repository.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_detail_view_model.dart';

import '../../../../helpers/due_items.dart';

class _FakeRepository implements SubscriptionRepository {
  final controller = StreamController<Subscription?>.broadcast();
  final saved = <Subscription>[];
  bool fail = false;

  @override
  Stream<Subscription?> watch(String id) => controller.stream;

  @override
  Future<void> save(Subscription subscription) async {
    if (fail) throw const InvalidSubscriptionException([SubscriptionProblem.emptyName]);
    saved.add(subscription);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeLinkOpener implements LinkOpener {
  final opened = <Uri>[];
  bool result = true;

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return result;
  }
}

void main() {
  late _FakeRepository repository;
  late _FakeLinkOpener links;
  late ProviderContainer container;
  final provider = subscriptionDetailViewModelProvider('n');

  // testToday is 6 Dec 2026.
  final netflix = Subscription(
    id: 'n',
    name: 'Netflix',
    amountMinor: 5600,
    currency: 'AED',
    nextRenewalOn: DateTime(2026, 12, 9),
    subscribedVia: SubscribedVia.appStore,
    cancelUrl: 'https://www.netflix.com/cancelplan',
  );

  setUp(() {
    repository = _FakeRepository();
    links = _FakeLinkOpener();
    container = ProviderContainer.test(
      overrides: [
        subscriptionRepositoryProvider.overrideWithValue(repository),
        linkOpenerProvider.overrideWithValue(links),
        todayProvider.overrideWithValue(testToday),
      ],
    )..listen(provider, (_, _) {});
  });

  tearDown(() => repository.controller.close());

  Future<SubscriptionDetailState?> emit(Subscription? subscription) async {
    repository.controller.add(subscription);
    // Let the stream deliver it before reading.
    await Future<void>.delayed(Duration.zero);
    return await container.read(provider.future);
  }

  test('shows days left, the yearly cost and how to cancel', () async {
    final state = (await emit(netflix))!;

    expect(state.dueOn, DateTime(2026, 12, 9));
    expect(state.daysLeft, 3);
    expect(state.cycleLeft, closeTo(3 / 31, 0.001));
    expect(state.yearlyMinor, 67200);
    expect(state.cancel.route, CancelRoute.appStore);
    expect(state.isCancelled, isFalse);
  });

  test('a free trial counts down to the end of the trial', () async {
    final state = (await emit(
      netflix.copyWith(isTrial: true, trialEndsOn: DateTime(2026, 12, 7)),
    ))!;

    expect(state.dueOn, DateTime(2026, 12, 7));
    expect(state.daysLeft, 1);
  });

  test('a missing subscription is null', () async {
    expect(await emit(null), isNull);
  });

  test('opens the cancel page and reports when it could not', () async {
    await emit(netflix);
    final viewModel = container.read(provider.notifier);

    expect(await viewModel.openCancelPage(), isTrue);
    expect(links.opened, [CancelGuide.appStoreUrl]);

    links.result = false;
    expect(await viewModel.openCancelPage(), isFalse);
  });

  test('no page to open is reported as not opened', () async {
    await emit(netflix.copyWith(subscribedVia: SubscribedVia.other, cancelUrl: null));

    expect(await container.read(provider.notifier).openCancelPage(), isFalse);
    expect(links.opened, isEmpty);
  });

  test('marking as cancelled saves the cancelled status and nothing else', () async {
    await emit(netflix);

    expect(await container.read(provider.notifier).markCancelled(), isTrue);
    expect(repository.saved, [netflix.copyWith(status: SubscriptionStatus.cancelled)]);
  });

  test('a failed save is reported, and a cancelled one is not saved again', () async {
    await emit(netflix);
    repository.fail = true;
    expect(await container.read(provider.notifier).markCancelled(), isFalse);

    await emit(netflix.copyWith(status: SubscriptionStatus.cancelled));
    repository.fail = false;
    expect(await container.read(provider.notifier).markCancelled(), isFalse);
    expect(repository.saved, isEmpty);
  });
}
