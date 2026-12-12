import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/domain/subscription_overview.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscriptions_view_model.freezed.dart';
part 'subscriptions_view_model.g.dart';

/// One row of the Subscriptions list: the subscription and the next date that matters.
typedef SubscriptionListItem = ({Subscription subscription, DateTime dueOn, int daysLeft});

/// What the Subscriptions tab (`s-subs`) shows.
@freezed
abstract class SubscriptionsState with _$SubscriptionsState {
  const factory({
    /// Active subscriptions, in [sort] order.
    required List<SubscriptionListItem> active,

    /// Cancelled subscriptions, A to Z.
    required List<SubscriptionListItem> archived,

    /// What the user's own active, paid subscriptions cost, one entry per currency, the main
    /// one first (the default currency, else the one with the most subscriptions). What the
    /// family shares is listed but not counted: someone else pays for it.
    required List<CurrencyTotal> totals,

    /// True when an active subscription is in a free trial, which [totals] leave out.
    required bool hasTrials,
    @Default(SubscriptionSort.nextRenewal) SubscriptionSort sort,
  }) = _SubscriptionsState;

  const new _();

  bool get isEmpty => active.isEmpty && archived.isEmpty;
}

/// ViewModel for the Subscriptions tab (`s-subs`). No Flutter UI imports allowed here
/// (AGENTS.md §4).
@riverpod
class SubscriptionsViewModel extends _$SubscriptionsViewModel {
  SubscriptionSort _sort = SubscriptionSort.nextRenewal;
  List<Subscription> _latest = const [];
  String? _main;

  @override
  Stream<SubscriptionsState> build() {
    final today = ref.watch(todayProvider);
    _main = ref.watch(defaultCurrencyProvider);
    return ref.watch(subscriptionRepositoryProvider).watchAll().map((all) {
      _latest = all;
      return _stateOf(all, today, _sort, _main);
    });
  }

  /// Orders the active list. The choice lasts while the tab is open.
  void setSort(SubscriptionSort sort) {
    if (sort == _sort) return;
    _sort = sort;
    if (state.hasValue) {
      state = AsyncData(_stateOf(_latest, ref.read(todayProvider), sort, _main));
    }
  }

  static SubscriptionsState _stateOf(
    List<Subscription> all,
    DateTime today,
    SubscriptionSort sort,
    String? main,
  ) {
    SubscriptionListItem itemOf(Subscription s) {
      final dueOn = SubscriptionOverview.dueOn(s);
      return (subscription: s, dueOn: dueOn, daysLeft: daysBetween(today, dueOn));
    }

    final active = all.where((s) => s.status == SubscriptionStatus.active).toList();
    final archived = all.where((s) => s.status != SubscriptionStatus.active);
    final own = active.where((s) => s.ownerId == null).toList();
    return SubscriptionsState(
      active: SubscriptionOverview.sorted(active, sort).map(itemOf).toList(),
      archived: SubscriptionOverview.sorted(archived, SubscriptionSort.name).map(itemOf).toList(),
      totals: SubscriptionOverview.totals(own, main: main),
      hasTrials: own.any((s) => s.isTrial),
      sort: sort,
    );
  }
}
