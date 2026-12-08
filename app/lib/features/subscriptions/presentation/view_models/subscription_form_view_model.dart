import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/core/utils/ids.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/billing.dart';
import 'package:renewly/features/subscriptions/domain/service_catalog.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_form_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_form_view_model.g.dart';

/// ViewModel for the new subscription form (`s-sub-form`).
///
/// [serviceKey] names a catalogue service to pre-fill from; null starts a custom
/// subscription. No Flutter UI imports allowed here (AGENTS.md §4).
@riverpod
class SubscriptionFormViewModel extends _$SubscriptionFormViewModel {
  @override
  SubscriptionFormState build(String? serviceKey) {
    final service = ServiceCatalog.byKey(serviceKey);
    final today = ref.watch(todayProvider);
    return SubscriptionFormState(
      serviceKey: service?.key,
      name: service?.name ?? '',
      cancelUrl: service?.cancelUrl,
      subscribedVia: service?.usualVia ?? SubscribedVia.other,
      currency: ref.watch(defaultCurrencyProvider),
      nextRenewalOn: Billing.next(today, BillingCycle.monthly),
    );
  }

  void setName(String value) => state = state.copyWith(name: value);

  void setAmount(String value) => state = state.copyWith(amountText: value);

  void setCurrency(String value) => state = state.copyWith(currency: value);

  void setBillingCycle(BillingCycle cycle) {
    state = state.copyWith(billingCycle: cycle);
    _followCycle();
  }

  void setCycleDays(String value) {
    state = state.copyWith(cycleDaysText: value);
    _followCycle();
  }

  void setNextRenewal(DateTime date) =>
      state = state.copyWith(nextRenewalOn: date, renewalDateEdited: true);

  void setSubscribedVia(SubscribedVia via) => state = state.copyWith(subscribedVia: via);

  void setPaymentLabel(String value) => state = state.copyWith(paymentLabel: value);

  void setTrial({required bool isTrial}) =>
      state = state.copyWith(isTrial: isTrial, trialEndsOn: isTrial ? state.trialEndsOn : null);

  void setTrialEnd(DateTime date) => state = state.copyWith(trialEndsOn: date);

  void setReminderOffset(int days) => state = state.copyWith(reminderOffsetDays: days);

  /// Validates and saves. Returns the new subscription's id once saved, so the View can open
  /// it, or null when nothing was saved.
  Future<String?> save() async {
    if (state.submission.isLoading) return null;
    state = state.copyWith(showErrors: true);
    if (state.errors.isNotEmpty) return null;

    final form = state;
    final paymentLabel = form.paymentLabel.trim();
    final subscription = Subscription(
      id: Ids.newId(),
      serviceKey: form.serviceKey,
      name: form.name.trim(),
      amountMinor: form.amountMinor!,
      currency: form.currency,
      billingCycle: form.billingCycle,
      cycleDays: form.billingCycle == BillingCycle.custom ? form.cycleDays : null,
      nextRenewalOn: form.nextRenewalOn,
      subscribedVia: form.subscribedVia,
      paymentLabel: paymentLabel.isEmpty ? null : paymentLabel,
      isTrial: form.isTrial,
      trialEndsOn: form.isTrial ? form.trialEndsOn : null,
      cancelUrl: form.cancelUrl,
      reminderOffsetDays: form.reminderOffsetDays,
      startedOn: ref.read(todayProvider),
    );

    state = state.copyWith(submission: const AsyncLoading());
    final result = await AsyncValue.guard(
      () => ref.read(subscriptionRepositoryProvider).save(subscription),
    );
    if (!ref.mounted) return null;
    state = state.copyWith(submission: result);
    return result.hasError ? null : subscription.id;
  }

  // Until the user picks a date, the next renewal is one cycle from today.
  void _followCycle() {
    if (state.renewalDateEdited) return;
    final cycle = state.billingCycle;
    final days = state.cycleDays;
    if (cycle == BillingCycle.custom && days == null) return;
    state = state.copyWith(
      nextRenewalOn: Billing.next(ref.read(todayProvider), cycle, cycleDays: days),
    );
  }
}
