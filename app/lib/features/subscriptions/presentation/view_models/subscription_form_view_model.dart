import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/core/utils/ids.dart';
import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/billing.dart';
import 'package:renewly/features/subscriptions/domain/service_catalog.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_form_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_form_view_model.g.dart';

/// ViewModel for the subscription form (`s-sub-form`), for a new subscription or an edit.
///
/// [serviceKey] names a catalogue service to pre-fill a new subscription from; null starts a
/// custom one. [original] is a saved subscription to edit instead, and wins over
/// [serviceKey]. No Flutter UI imports allowed here (AGENTS.md §4).
@riverpod
class SubscriptionFormViewModel extends _$SubscriptionFormViewModel {
  @override
  SubscriptionFormState build(String? serviceKey, {Subscription? original}) {
    // Read once, then followed: watching would rebuild the form and lose what was typed.
    final inFamily = ref.read(inFamilyProvider);
    ref.listen(inFamilyProvider, (_, now) => state = state.copyWith(inFamily: now));
    if (original != null) return _fromSaved(original).copyWith(inFamily: inFamily);
    final service = ServiceCatalog.byKey(serviceKey);
    final today = ref.watch(todayProvider);
    return SubscriptionFormState(
      serviceKey: service?.key,
      name: service?.name ?? '',
      cancelUrl: service?.cancelUrl,
      subscribedVia: service?.usualVia ?? SubscribedVia.other,
      // Read once: a settings change must not reset what the user is typing.
      currency: ref.read(defaultCurrencyProvider),
      nextRenewalOn: Billing.next(today, BillingCycle.monthly),
      inFamily: inFamily,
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

  void setSharedWithFamily({required bool on}) => state = state.copyWith(sharedWithFamily: on);

  /// Validates and saves. Returns the subscription's id once saved (a new id for a new
  /// subscription, the same id for an edit), or null when nothing was saved.
  Future<String?> save() async {
    if (state.submission.isLoading) return null;
    state = state.copyWith(showErrors: true);
    if (state.errors.isNotEmpty) return null;

    final form = state;
    final paymentLabel = form.paymentLabel.trim();
    final original = form.original;
    final subscription = Subscription(
      id: original?.id ?? Ids.newId(),
      serviceKey: form.serviceKey,
      name: form.name.trim(),
      amountMinor: form.amountMinor!,
      currency: form.currency,
      billingCycle: form.billingCycle,
      cycleDays: form.billingCycle == BillingCycle.custom ? form.cycleDays : null,
      billingDay: _billingDay(form),
      nextRenewalOn: form.nextRenewalOn,
      subscribedVia: form.subscribedVia,
      paymentLabel: paymentLabel.isEmpty ? null : paymentLabel,
      isTrial: form.isTrial,
      trialEndsOn: form.isTrial ? form.trialEndsOn : null,
      cancelUrl: form.cancelUrl,
      reminderOffsetDays: form.reminderOffsetDays,
      cancelSteps: original?.cancelSteps,
      status: original?.status ?? SubscriptionStatus.active,
      startedOn: original == null ? ref.read(todayProvider) : original.startedOn,
      sharedWithFamily: form.sharedWithFamily,
    );

    state = state.copyWith(submission: const AsyncLoading());
    final result = await AsyncValue.guard(
      () => ref.read(subscriptionRepositoryProvider).save(subscription),
    );
    if (!ref.mounted) return null;
    state = state.copyWith(submission: result);
    return result.hasError ? null : subscription.id;
  }

  // An edit starts from the saved values. The renewal date counts as picked, so changing the
  // billing cycle doesn't move it.
  static SubscriptionFormState _fromSaved(Subscription saved) => SubscriptionFormState(
    original: saved,
    serviceKey: saved.serviceKey,
    name: saved.name,
    amountText: formatAmountMinor(saved.amountMinor, saved.currency),
    currency: saved.currency,
    billingCycle: saved.billingCycle,
    cycleDaysText: saved.cycleDays?.toString() ?? '',
    nextRenewalOn: saved.nextRenewalOn,
    renewalDateEdited: true,
    subscribedVia: saved.subscribedVia,
    paymentLabel: saved.paymentLabel ?? '',
    isTrial: saved.isTrial,
    trialEndsOn: saved.trialEndsOn,
    reminderOffsetDays: saved.reminderOffsetDays,
    cancelUrl: saved.cancelUrl,
    sharedWithFamily: saved.sharedWithFamily,
  );

  // The day of the picked renewal date. An edit that keeps the saved date keeps the saved
  // billing day too: a renewal clamped to 28 Feb still returns to the 31st (issue #30).
  static int? _billingDay(SubscriptionFormState form) {
    final day = Billing.billingDayFor(form.nextRenewalOn, form.billingCycle);
    final original = form.original;
    if (day == null || original == null || original.nextRenewalOn != form.nextRenewalOn) {
      return day;
    }
    return original.billingDay ?? day;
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
