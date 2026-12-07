import 'dart:async';

import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription_renewals.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'renewal_roll_forward.g.dart';

/// Rolls every active subscription's dates forward once they pass (issue #29).
///
/// Runs on app start and whenever the app returns to the foreground. Each changed
/// subscription is saved through the repository like any other edit, so it syncs, and Home
/// and the reminders update from the drift stream.
@Riverpod(keepAlive: true)
class RenewalRollForward extends _$RenewalRollForward {
  Future<int>? _running;

  @override
  void build() {}

  /// Brings every active subscription up to today and returns how many changed. A call while
  /// a run is in progress joins that run.
  Future<int> run() => _running ??= _run().whenComplete(() => _running = null);

  Future<int> _run() async {
    final repository = ref.read(subscriptionRepositoryProvider);
    final today = dateOnly(ref.read(clockProvider)());
    final subscriptions = await repository.watchActive().first;

    var changed = 0;
    for (final subscription in subscriptions) {
      final rolled = SubscriptionRenewals.rollForward(subscription, today);
      if (rolled == null) continue;
      try {
        await repository.save(rolled);
        changed++;
      } on Object {
        // One bad row must not stop the others. It is retried on the next run. No details
        // are logged: they would include personal data (AGENTS.md §6).
      }
    }
    return changed;
  }
}
