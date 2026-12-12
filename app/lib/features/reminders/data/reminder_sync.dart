import 'dart:async';

import 'package:renewly/core/services/clock.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/reminders/data/local_notification_scheduler.dart';
import 'package:renewly/features/reminders/data/notification_access.dart';
import 'package:renewly/features/reminders/data/shared_reminders.dart';
import 'package:renewly/features/reminders/domain/reminder_planner.dart';
import 'package:renewly/features/reminders/domain/reminder_scheduler.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_sync.g.dart';

/// The reminder settings that change what gets scheduled.
typedef _Prefs = ({ReminderTime time, bool documents, bool subscriptions});

/// The notification scheduler. Override in tests.
@Riverpod(keepAlive: true)
ReminderScheduler reminderScheduler(Ref ref) => LocalNotificationScheduler(
  askPermission: () => ref.read(notificationAccessProvider.notifier).askIfNeverAsked(),
);

/// Keeps scheduled reminders in step with the data (AGENTS.md §5).
///
/// Watches active subscriptions, items and the reminder settings (time, which kinds are on,
/// and Shared by family); every change (and app start, and [refresh] on
/// resume) cancels all reminders and schedules them again from the latest data. The state is
/// how many reminders were scheduled last time.
@Riverpod(keepAlive: true)
class ReminderSync extends _$ReminderSync {
  List<Subscription>? _subscriptions;
  List<Item>? _items;
  _Prefs? _prefs;
  bool _shared = true;
  Future<void> _running = Future.value();
  bool _queued = false;

  @override
  int build() {
    // Kept on this phone; followed without rebuilding, so the data streams stay subscribed.
    _shared = ref.read(sharedRemindersProvider);
    ref.listen(sharedRemindersProvider, (_, on) {
      _shared = on;
      unawaited(_schedule());
    });
    final subscriptions = ref
        .watch(subscriptionRepositoryProvider)
        .watchActive()
        .listen((value) => _onData(subscriptions: value));
    final items = ref
        .watch(itemRepositoryProvider)
        .watchActive()
        .listen((value) => _onData(items: value));
    final prefs = ref
        .watch(settingsRepositoryProvider)
        .watch()
        .map(
          (settings) => (
            time: settings.reminderTime,
            documents: settings.documentReminders,
            subscriptions: settings.subscriptionReminders,
          ),
        )
        .distinct()
        .listen((value) => _onData(prefs: value));
    ref.onDispose(() {
      unawaited(subscriptions.cancel());
      unawaited(items.cancel());
      unawaited(prefs.cancel());
    });
    return 0;
  }

  /// Reschedules from the latest data, e.g. when the app returns to the foreground (the date
  /// or time zone may have changed).
  Future<void> refresh() => _schedule();

  void _onData({List<Subscription>? subscriptions, List<Item>? items, _Prefs? prefs}) {
    _subscriptions = subscriptions ?? _subscriptions;
    _items = items ?? _items;
    _prefs = prefs ?? _prefs;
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
    final prefs = _prefs;
    // Wait until everything has loaded, so a half-loaded start doesn't cancel reminders.
    if (subscriptions == null || items == null || prefs == null || !ref.mounted) return;

    // What other family members share gets reminders only while Shared by family is on.
    final reminders = ReminderPlanner.plan(
      subscriptions: _shared
          ? subscriptions
          : [
              for (final s in subscriptions)
                if (s.ownerId == null) s,
            ],
      items: _shared
          ? items
          : [
              for (final i in items)
                if (i.ownerId == null) i,
            ],
      now: ref.read(clockProvider)(),
      hour: prefs.time.hour,
      minute: prefs.time.minute,
      includeDocuments: prefs.documents,
      includeSubscriptions: prefs.subscriptions,
    );
    try {
      await ref.read(reminderSchedulerProvider).replaceAll(reminders);
      if (ref.mounted) state = reminders.length;
    } on Object {
      // A platform failure must never break the app; the next change tries again.
    }
  }
}
