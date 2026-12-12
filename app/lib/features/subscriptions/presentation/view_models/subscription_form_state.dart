import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_form_state.freezed.dart';

/// A problem the form shows next to a field.
enum SubscriptionFormError {
  nameRequired,
  amountInvalid,
  cycleDaysInvalid,
  trialEndRequired,
  unsafePaymentLabel,
}

/// Reminder offsets offered on the form, in days before the renewal or trial end.
const reminderOffsetChoices = [1, 3, 7, 14];

/// Everything the subscription form (`s-sub-form`) renders. Text fields are kept as typed;
/// they are parsed only when validating and saving.
@freezed
abstract class SubscriptionFormState with _$SubscriptionFormState {
  const factory({
    required String currency,
    required DateTime nextRenewalOn,
    String? serviceKey,
    @Default('') String name,
    @Default('') String amountText,
    @Default(BillingCycle.monthly) BillingCycle billingCycle,
    @Default('') String cycleDaysText,
    @Default(SubscribedVia.other) SubscribedVia subscribedVia,
    @Default('') String paymentLabel,
    @Default(false) bool isTrial,
    DateTime? trialEndsOn,
    @Default(3) int reminderOffsetDays,
    String? cancelUrl,

    /// Share with family (ADR 0004): the family sees it, read-only, and gets its reminders.
    @Default(false) bool sharedWithFamily,

    /// Whether the user is in a family, so the share switch is shown.
    @Default(false) bool inFamily,

    /// The saved subscription being edited, or null for a new one. Fields the form doesn't
    /// show (id, status, start date, cancel steps) are kept from it on save.
    Subscription? original,

    /// True once the user picked a renewal date; until then it follows the billing cycle.
    @Default(false) bool renewalDateEdited,

    /// Errors stay hidden until the first save attempt.
    @Default(false) bool showErrors,

    /// The last save: loading while writing, an error if it failed.
    @Default(AsyncData<void>(null)) AsyncValue<void> submission,
  }) = _SubscriptionFormState;

  const new _();

  /// Editing a saved subscription rather than adding one.
  bool get isEditing => original != null;

  /// A catalogue service, as opposed to a custom subscription (whose name is typed).
  bool get isCatalogService => serviceKey != null;

  int? get amountMinor => parseAmountMinor(amountText, currency);

  int? get cycleDays {
    final days = int.tryParse(cycleDaysText.trim());
    return days != null && days >= 1 && days <= 3650 ? days : null;
  }

  Set<SubscriptionFormError> get errors => {
    if (name.trim().isEmpty || name.trim().length > 80) SubscriptionFormError.nameRequired,
    if (amountMinor == null) SubscriptionFormError.amountInvalid,
    if (billingCycle == BillingCycle.custom && cycleDays == null)
      SubscriptionFormError.cycleDaysInvalid,
    if (isTrial && trialEndsOn == null) SubscriptionFormError.trialEndRequired,
    if (!SubscriptionRules.isSafePaymentLabel(paymentLabel.trim()))
      SubscriptionFormError.unsafePaymentLabel,
  };

  /// The errors to display: none until the user has tried to save.
  Set<SubscriptionFormError> get visibleErrors => showErrors ? errors : const {};
}
