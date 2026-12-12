import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/link_opener.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/billing.dart';
import 'package:renewly/features/subscriptions/domain/cancel_guide.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_detail_view_model.freezed.dart';
part 'subscription_detail_view_model.g.dart';

/// What the subscription detail screen (`s-sub-detail`) shows.
@freezed
abstract class SubscriptionDetailState with _$SubscriptionDetailState {
  const factory({
    required Subscription subscription,

    /// The next date that matters: the trial end for a free trial, otherwise the renewal.
    required DateTime dueOn,

    /// Whole days from today to [dueOn]. Negative once it has passed.
    required int daysLeft,

    /// Share of the current cycle still to go, from 0 to 1, for the ring.
    required double cycleLeft,

    /// The price over a year, in minor units of the subscription's currency.
    required int yearlyMinor,
    required CancelGuide cancel,

    /// Whether the user is in a family: the owner then sees the Share with family switch.
    @Default(false) bool inFamily,

    /// For a subscription another member shared: their name, or '' while it isn't known.
    String? sharedBy,
  }) = _SubscriptionDetailState;

  const new _();

  bool get isCancelled => subscription.status == SubscriptionStatus.cancelled;

  /// Another member's subscription: read-only here (ADR 0004).
  bool get isShared => subscription.ownerId != null;
}

/// ViewModel for the subscription detail screen (`s-sub-detail`).
///
/// Emits null when the subscription doesn't exist, for example after it was deleted on another
/// device.
@riverpod
class SubscriptionDetailViewModel extends _$SubscriptionDetailViewModel {
  @override
  Stream<SubscriptionDetailState?> build(String id) {
    final today = ref.watch(todayProvider);
    final family = ref.watch(familyNowProvider);
    return ref
        .watch(subscriptionRepositoryProvider)
        .watch(id)
        .map((subscription) => subscription == null ? null : _stateOf(subscription, today, family));
  }

  /// Opens the cancel page outside the app. Returns false when there is none or it couldn't
  /// be opened, so the View can say so.
  Future<bool> openCancelPage() {
    final url = state.value?.cancel.url;
    if (url == null) return Future.syncValue(false);
    return ref.read(linkOpenerProvider).open(url);
  }

  /// Marks the subscription as cancelled: it leaves Home and its reminders stop. Returns true
  /// when saved, so the View can close.
  Future<bool> markCancelled() async {
    final current = state.value;
    if (current == null || current.isCancelled) return false;
    try {
      await ref
          .read(subscriptionRepositoryProvider)
          .save(current.subscription.copyWith(status: SubscriptionStatus.cancelled));
      return true;
    } on Object {
      return false;
    }
  }

  /// Turns Share with family on or off. Returns true when saved.
  Future<bool> setSharedWithFamily({required bool on}) async {
    final current = state.value;
    if (current == null) return false;
    try {
      await ref
          .read(subscriptionRepositoryProvider)
          .save(current.subscription.copyWith(sharedWithFamily: on));
      return true;
    } on Object {
      return false;
    }
  }

  static SubscriptionDetailState _stateOf(
    Subscription subscription,
    DateTime today,
    Family? family,
  ) {
    final trialEnds = subscription.isTrial ? subscription.trialEndsOn : null;
    final dueOn = trialEnds ?? subscription.nextRenewalOn;
    final daysLeft = daysBetween(today, dueOn);
    final cycleDays = Billing.cycleLengthDays(
      today,
      subscription.billingCycle,
      cycleDays: subscription.cycleDays,
    );
    return SubscriptionDetailState(
      subscription: subscription,
      dueOn: dueOn,
      daysLeft: daysLeft,
      cycleLeft: (daysLeft / cycleDays).clamp(0, 1).toDouble(),
      yearlyMinor: Billing.yearlyMinor(
        subscription.amountMinor,
        subscription.billingCycle,
        cycleDays: subscription.cycleDays,
      ),
      cancel: CancelGuide.of(subscription),
      inFamily: family != null,
      sharedBy: switch (subscription.ownerId) {
        null => null,
        final owner => family?.nameOf(owner) ?? '',
      },
    );
  }
}
