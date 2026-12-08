import 'package:renewly/features/subscriptions/domain/billing.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

/// Keeps a subscription's dates current as time passes (`s-sub-detail`: "Next renewal rolls
/// forward automatically each cycle"). Pure Dart.
abstract final class SubscriptionRenewals {
  /// [subscription] with its dates brought up to [today], or null if nothing has passed.
  ///
  /// - A next renewal before [today] moves forward by whole billing cycles to the first renewal
  ///   on or after [today], keeping the billing day (a 31st comes back after February). A
  ///   renewal due today stays today.
  /// - A free trial whose end date is before [today] is over: it is no longer a trial.
  /// - Cancelled subscriptions are left alone.
  static Subscription? rollForward(Subscription subscription, DateTime today) {
    if (subscription.status != SubscriptionStatus.active) return null;

    final nextRenewalOn = Billing.firstOnOrAfter(
      subscription.nextRenewalOn,
      today,
      subscription.billingCycle,
      cycleDays: subscription.cycleDays,
      billingDay: subscription.billingDay,
    );
    final trialEnds = subscription.trialEndsOn;
    final trialOver = subscription.isTrial && trialEnds != null && trialEnds.isBefore(today);

    if (nextRenewalOn == subscription.nextRenewalOn && !trialOver) return null;
    return subscription.copyWith(
      nextRenewalOn: nextRenewalOn,
      isTrial: subscription.isTrial && !trialOver,
      trialEndsOn: trialOver ? null : subscription.trialEndsOn,
    );
  }
}
