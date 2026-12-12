import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/utils/wire_value.dart';

part 'subscription.freezed.dart';

enum BillingCycle implements WireValue {
  weekly('weekly'),
  monthly('monthly'),
  yearly('yearly'),
  custom('custom');

  new(this.wire);

  @override
  final String wire;
}

/// Where the user subscribed: decides the "How to cancel" steps (`s-sub-detail`).
enum SubscribedVia implements WireValue {
  appStore('app_store'),
  playStore('play_store'),
  website('website'),
  other('other');

  new(this.wire);

  @override
  final String wire;
}

enum SubscriptionStatus implements WireValue {
  active('active'),
  cancelled('cancelled');

  new(this.wire);

  @override
  final String wire;
}

/// A recurring payment or free trial (`s-sub-form`, `s-sub-detail`).
///
/// Money is integer minor units plus an ISO 4217 [currency] (AGENTS.md §5).
@freezed
abstract class Subscription with _$Subscription {
  const factory({
    required String id,
    required String name,
    required int amountMinor,
    required String currency,
    required DateTime nextRenewalOn,
    @Default(BillingCycle.monthly) BillingCycle billingCycle,
    int? cycleDays,

    /// Day of the month (1 to 31) a monthly or yearly subscription renews on, kept when a
    /// shorter month clamps [nextRenewalOn] (issue #30). Null for weekly and custom cycles,
    /// and for rows saved before it existed (the day of [nextRenewalOn] is used then).
    int? billingDay,
    @Default(SubscribedVia.other) SubscribedVia subscribedVia,

    /// A label such as "Visa ending 4821". Never a card number (see [SubscriptionRules]).
    String? paymentLabel,
    String? serviceKey,
    @Default(false) bool isTrial,
    DateTime? trialEndsOn,
    String? cancelUrl,
    String? cancelSteps,
    @Default(3) int reminderOffsetDays,
    @Default(SubscriptionStatus.active) SubscriptionStatus status,
    DateTime? startedOn,

    /// The family can see it, read-only (ADR 0004). Set by the owner.
    @Default(false) bool sharedWithFamily,

    /// Null when it's the user's own. Otherwise the family member who shared it: a read-only
    /// copy that can't be saved or deleted here.
    String? ownerId,
  }) = _Subscription;
}

enum SubscriptionProblem {
  emptyName,
  negativeAmount,
  invalidCurrency,
  customCycleNeedsDays,
  invalidBillingDay,
  unsafePaymentLabel,
  trialEndWithoutTrial,
  insecureCancelUrl,
  reminderOffsetOutOfRange,
}

/// The same rules the Supabase schema enforces, checked before saving so users get a clear
/// message instead of a sync failure.
abstract final class SubscriptionRules {
  static final _currency = RegExp(r'^[A-Z]{3}$');
  static final _cardLikeDigits = RegExp('[0-9]{5,}');

  static final _digitSeparators = RegExp(r'[\s.\-_/]');

  /// True when [label] can't contain a card number: at most 60 characters and no run of five
  /// or more digits, even when the digits are split by spaces, dashes or dots
  /// (`4111 1111 1111 1111`).
  static bool isSafePaymentLabel(String? label) =>
      label == null ||
      (label.length <= 60 && !_cardLikeDigits.hasMatch(label.replaceAll(_digitSeparators, '')));

  static List<SubscriptionProblem> validate(Subscription s) => [
    if (s.name.trim().isEmpty || s.name.length > 80) SubscriptionProblem.emptyName,
    if (s.amountMinor < 0) SubscriptionProblem.negativeAmount,
    if (!_currency.hasMatch(s.currency)) SubscriptionProblem.invalidCurrency,
    if ((s.billingCycle == BillingCycle.custom) != (s.cycleDays != null))
      SubscriptionProblem.customCycleNeedsDays,
    if (s.billingDay != null &&
        (s.billingDay! < 1 ||
            s.billingDay! > 31 ||
            s.billingCycle == BillingCycle.weekly ||
            s.billingCycle == BillingCycle.custom))
      SubscriptionProblem.invalidBillingDay,
    if (!isSafePaymentLabel(s.paymentLabel)) SubscriptionProblem.unsafePaymentLabel,
    if (!s.isTrial && s.trialEndsOn != null) SubscriptionProblem.trialEndWithoutTrial,
    if (s.cancelUrl != null && !s.cancelUrl!.startsWith('https://'))
      SubscriptionProblem.insecureCancelUrl,
    if (s.reminderOffsetDays < 0 || s.reminderOffsetDays > 60)
      SubscriptionProblem.reminderOffsetOutOfRange,
  ];
}

class InvalidSubscriptionException implements Exception {
  const new(this.problems);

  final List<SubscriptionProblem> problems;

  @override
  String toString() => 'InvalidSubscriptionException($problems)';
}
