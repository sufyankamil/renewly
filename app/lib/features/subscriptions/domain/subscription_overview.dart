import 'package:renewly/features/subscriptions/domain/billing.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

/// What subscriptions in one currency cost (`s-subs`, "You spend"), in its minor units.
typedef CurrencyTotal = ({String currency, int monthlyMinor, int yearlyMinor});

/// How the Subscriptions list is ordered (`s-subs`).
enum SubscriptionSort {
  /// Soonest renewal or trial end first.
  nextRenewal,

  /// Highest monthly cost first.
  cost,

  /// A to Z.
  name,
}

/// Totals and ordering for the Subscriptions list. Pure Dart.
abstract final class SubscriptionOverview {
  /// The next date that matters: the trial end for a free trial, otherwise the renewal.
  static DateTime dueOn(Subscription subscription) =>
      (subscription.isTrial ? subscription.trialEndsOn : null) ?? subscription.nextRenewalOn;

  /// The subscription's average cost a month, in minor units of its currency.
  static int monthlyMinor(Subscription subscription) => Billing.monthlyMinor(
    subscription.amountMinor,
    subscription.billingCycle,
    cycleDays: subscription.cycleDays,
  );

  /// What the active, paid subscriptions cost, one entry per currency. [main] (the user's
  /// default currency) comes first, then the currencies with the most subscriptions, then A
  /// to Z.
  ///
  /// Amounts in different currencies are never added together: there is no exchange rate
  /// offline. Free trials and cancelled subscriptions cost nothing yet, so they are left out.
  static List<CurrencyTotal> totals(Iterable<Subscription> subscriptions, {String? main}) {
    final monthly = <String, int>{};
    final yearly = <String, int>{};
    final count = <String, int>{};
    for (final s in subscriptions) {
      if (s.status != SubscriptionStatus.active || s.isTrial) continue;
      count[s.currency] = (count[s.currency] ?? 0) + 1;
      monthly[s.currency] = (monthly[s.currency] ?? 0) + monthlyMinor(s);
      yearly[s.currency] =
          (yearly[s.currency] ?? 0) +
          Billing.yearlyMinor(s.amountMinor, s.billingCycle, cycleDays: s.cycleDays);
    }
    final currencies = monthly.keys.toList()
      ..sort((a, b) {
        if (a == main || b == main) return a == main ? -1 : 1;
        final byCount = count[b]!.compareTo(count[a]!);
        return byCount != 0 ? byCount : a.compareTo(b);
      });
    return [
      for (final currency in currencies)
        (currency: currency, monthlyMinor: monthly[currency]!, yearlyMinor: yearly[currency]!),
    ];
  }

  /// [subscriptions] in [sort] order. Ties fall back to name, then id, so the order is stable.
  static List<Subscription> sorted(Iterable<Subscription> subscriptions, SubscriptionSort sort) {
    int byName(Subscription a, Subscription b) {
      final name = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return name != 0 ? name : a.id.compareTo(b.id);
    }

    final primary = switch (sort) {
      SubscriptionSort.nextRenewal => (Subscription a, Subscription b) => dueOn(
        a,
      ).compareTo(dueOn(b)),
      SubscriptionSort.cost => (Subscription a, Subscription b) => monthlyMinor(
        b,
      ).compareTo(monthlyMinor(a)),
      SubscriptionSort.name => (Subscription a, Subscription b) => 0,
    };
    return [...subscriptions]..sort((a, b) {
      final first = primary(a, b);
      return first != 0 ? first : byName(a, b);
    });
  }
}
