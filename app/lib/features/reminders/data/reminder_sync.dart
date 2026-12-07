import 'dart:async';

import 'package:renewly/core/services/clock.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/reminders/data/local_notification_scheduler.dart';
import 'package:renewly/features/reminders/domain/reminder_planner.dart';
import 'package:renewly/features/reminders/domain/reminder_scheduler.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_sync.g.dart';

/// The notification scheduler. Override in tests.
@Riverpod(keepAlive: true)
ReminderScheduler reminderScheduler(Ref ref) => LocalNotificationScheduler();

/// Keeps scheduled reminders in step with the data (AGENTS.md §5).
///
/// Watches active subscriptions and items; every change (and app start, and [refresh] on
/// resume) cancels all reminders and schedules them again from the latest data. The state is
/// how many reminders were scheduled last time.
@Riverpod(keepAlive: true)
class ReminderSync extends _$ReminderSync {
  List<Subscription>? _subscriptions;
  List<Item>? _items;
  Future<void> _running = Future.value();
  bool _queued = false;

  @override
  int build() {
    final subscriptions = ref
        .watch(subscriptionRepositoryProvider)
        .watchActive()
        .listen((value) => _onData(subscriptions: value));
    final items = ref
        .watch(itemRepositoryProvider)
        .watchActive()
        .listen((value) => _onData(items: value));
    ref.onDispose(() {
      unawaited(subscriptions.cancel());
      unawaited(items.cancel());
    });
    return 0;
  }

  /// Reschedules from the latest data, e.g. when the app returns to the foreground (the date
  /// or time zone may have changed).
  Future<void> refresh() => _schedule();

  void _onData({List<Subscription>? subscriptions, List<Item>? items}) {
    _subscriptions = subscriptions ?? _subscriptions;
    _items = items ?? _items;
    unawaited(_schedule());
  }

  // Runs one reschedule at a time, in order, so an older batch never overwrites a newer one.
  // A run that hasn't started yet reads the latest data, so further requests join it.
  Future<void> _schedule() {
    if (_queued) return _running;
    _queued = true;
    return _running = _running.then((_) => _reschedule());
  }

  Future<void> _reschedule() async {
    _queued = false;
    final subscriptions = _subscriptions;
    final items = _items;
    // Wait until both lists have loaded, so a half-loaded start doesn't cancel reminders.
    if (subscriptions == null || items == null || !ref.mounted) return;

    final reminders = ReminderPlanner.plan(
      subscriptions: subscriptions,
      items: items,
      now: ref.read(clockProvider)(),
    );
    try {
      await ref.read(reminderSchedulerProvider).replaceAll(reminders);
      if (ref.mounted) state = reminders.length;
    } on Object {
      // A platform failure must never break the app; the next change tries again.
    }
  }
}
