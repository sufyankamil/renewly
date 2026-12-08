import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/domain/subscription_repository.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_form_state.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_form_view_model.dart';

import '../../../../helpers/due_items.dart';

class _MockSubscriptionRepository extends Mock implements SubscriptionRepository;

void main() {
  late _MockSubscriptionRepository repository;

  setUpAll(
    () => registerFallbackValue(
      Subscription(id: '', name: '', amountMinor: 0, currency: 'USD', nextRenewalOn: testToday),
    ),
  );

  setUp(() {
    repository = _MockSubscriptionRepository();
    when(() => repository.save(any())).thenAnswer((_) async {});
  });

  ({ProviderContainer container, SubscriptionFormViewModel viewModel}) create(String? key) {
    final provider = subscriptionFormViewModelProvider(key);
    final container = ProviderContainer.test(
      overrides: [
        subscriptionRepositoryProvider.overrideWithValue(repository),
        todayProvider.overrideWithValue(testToday),
        defaultCurrencyProvider.overrideWithValue('AED'),
      ],
    )..listen(provider, (_, _) {});
    return (container: container, viewModel: container.read(provider.notifier));
  }

  SubscriptionFormState stateOf(ProviderContainer container, String? key) =>
      container.read(subscriptionFormViewModelProvider(key));

  Subscription savedSubscription() =>
      verify(() => repository.save(captureAny())).captured.single as Subscription;

  test('a catalogue service pre-fills its name, cancel link and usual store', () {
    final (:container, viewModel: _) = create('icloud_plus');
    final state = stateOf(container, 'icloud_plus');

    expect(state.name, 'iCloud+');
    expect(state.isCatalogService, isTrue);
    expect(state.cancelUrl, 'https://apps.apple.com/account/subscriptions');
    expect(state.subscribedVia, SubscribedVia.appStore);
  });

  test('defaults: device currency, monthly, renewal one month from today, remind 3 days', () {
    final (:container, viewModel: _) = create(null);
    final state = stateOf(container, null);

    expect(state.isCatalogService, isFalse);
    expect(state.name, isEmpty);
    expect(state.currency, 'AED');
    expect(state.billingCycle, BillingCycle.monthly);
    expect(state.nextRenewalOn, DateTime(2027, 1, 6));
    expect(state.reminderOffsetDays, 3);
    expect(state.visibleErrors, isEmpty);
  });

  test('the renewal date follows the cycle until the user picks one', () {
    final (:container, :viewModel) = create(null);

    viewModel.setBillingCycle(BillingCycle.yearly);
    expect(stateOf(container, null).nextRenewalOn, DateTime(2027, 12, 6));

    viewModel
      ..setBillingCycle(BillingCycle.custom)
      ..setCycleDays('10');
    expect(stateOf(container, null).nextRenewalOn, DateTime(2026, 12, 16));

    viewModel
      ..setNextRenewal(DateTime(2026, 12, 20))
      ..setBillingCycle(BillingCycle.weekly);
    expect(stateOf(container, null).nextRenewalOn, DateTime(2026, 12, 20));
  });

  test('saving an empty custom form shows errors and saves nothing', () async {
    final (:container, :viewModel) = create(null);

    expect(await viewModel.save(), isNull);

    expect(stateOf(container, null).visibleErrors, {
      SubscriptionFormError.nameRequired,
      SubscriptionFormError.amountInvalid,
    });
    verifyNever(() => repository.save(any()));
  });

  test('refuses a card number as the payment label', () async {
    final (:container, :viewModel) = create('netflix');
    viewModel
      ..setAmount('56')
      ..setPaymentLabel('4111 1111 1111 1111');

    expect(await viewModel.save(), isNull);
    expect(stateOf(container, 'netflix').visibleErrors, {SubscriptionFormError.unsafePaymentLabel});
  });

  test('custom cycle needs days and a trial needs its end date', () async {
    final (:container, :viewModel) = create('netflix');
    viewModel
      ..setAmount('56')
      ..setBillingCycle(BillingCycle.custom)
      ..setTrial(isTrial: true);

    expect(await viewModel.save(), isNull);
    expect(stateOf(container, 'netflix').visibleErrors, {
      SubscriptionFormError.cycleDaysInvalid,
      SubscriptionFormError.trialEndRequired,
    });
  });

  test('saves a catalogue subscription with every field', () async {
    final (:container, :viewModel) = create('netflix');
    viewModel
      ..setAmount('56')
      ..setSubscribedVia(SubscribedVia.appStore)
      ..setPaymentLabel('  Visa ending 4821 ')
      ..setTrial(isTrial: true)
      ..setTrialEnd(DateTime(2026, 12, 21))
      ..setReminderOffset(1);

    final id = await viewModel.save();

    final saved = savedSubscription();
    expect(saved.id, isNotEmpty);
    expect(id, saved.id);
    expect(
      saved,
      Subscription(
        id: saved.id,
        serviceKey: 'netflix',
        name: 'Netflix',
        amountMinor: 5600,
        currency: 'AED',
        nextRenewalOn: DateTime(2027, 1, 6),
        subscribedVia: SubscribedVia.appStore,
        paymentLabel: 'Visa ending 4821',
        isTrial: true,
        trialEndsOn: DateTime(2026, 12, 21),
        cancelUrl: 'https://www.netflix.com/cancelplan',
        reminderOffsetDays: 1,
        startedOn: testToday,
      ),
    );
    expect(stateOf(container, 'netflix').submission, isA<AsyncData<void>>());
  });

  test('a custom subscription keeps its typed name and custom days', () async {
    final (container: _, :viewModel) = create(null);
    viewModel
      ..setName('  Gym membership ')
      ..setAmount('150')
      ..setBillingCycle(BillingCycle.custom)
      ..setCycleDays('28')
      ..setTrial(isTrial: true)
      ..setTrialEnd(DateTime(2026, 12, 10))
      ..setTrial(isTrial: false);

    expect(await viewModel.save(), isNotNull);

    final saved = savedSubscription();
    expect(saved.name, 'Gym membership');
    expect(saved.serviceKey, isNull);
    expect(saved.cycleDays, 28);
    expect(saved.isTrial, isFalse);
    expect(saved.trialEndsOn, isNull);
    expect(saved.paymentLabel, isNull);
  });

  test('a failed save is exposed as an error and reported as not saved', () async {
    when(() => repository.save(any())).thenThrow(Exception('disk full'));
    final (:container, :viewModel) = create('netflix');
    viewModel.setAmount('56');

    expect(await viewModel.save(), isNull);
    expect(stateOf(container, 'netflix').submission.hasError, isTrue);
  });
}
