import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/reminders/domain/reminder.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

/// Works out every reminder to schedule from the data. Pure Dart: no plugins, no clock.
abstract final class ReminderPlanner {
  /// iOS keeps at most 64 pending notifications per app.
  static const maxPending = 64;

  /// Reminders for active [subscriptions] and [items], soonest first.
  ///
  /// - A subscription gets one reminder `reminderOffsetDays` before its next renewal, or
  ///   before the trial end while on a free trial.
  /// - An item gets one reminder per entry in `reminderOffsetsDays` before it expires.
  /// - Each fires at [hour]:[minute] local time on its day. Reminders whose time has passed
  ///   by [now] are left out, and only the soonest [limit] are kept.
  /// - [includeDocuments] or [includeSubscriptions] false leaves out that kind (Settings, #73).
  static List<Reminder> plan({
    required Iterable<Subscription> subscriptions,
    required Iterable<Item> items,
    required DateTime now,
    int hour = 9,
    int minute = 0,
    int limit = maxPending,
    bool includeDocuments = true,
    bool includeSubscriptions = true,
  }) {
    Reminder? at(ReminderKind kind, String id, String title, DateTime dueOn, int daysBefore) {
      final fireAt = DateTime(dueOn.year, dueOn.month, dueOn.day - daysBefore, hour, minute);
      if (!fireAt.isAfter(now)) return null;
      return Reminder(
        kind: kind,
        sourceId: id,
        title: title,
        dueOn: DateTime(dueOn.year, dueOn.month, dueOn.day),
        daysBefore: daysBefore,
        fireAt: fireAt,
      );
    }

    final reminders = <Reminder>[
      if (includeSubscriptions)
        for (final s in subscriptions)
          if (s.status == SubscriptionStatus.active)
            if (s.isTrial && s.trialEndsOn != null)
              ?at(ReminderKind.trialEnd, s.id, s.name, s.trialEndsOn!, s.reminderOffsetDays)
            else
              ?at(ReminderKind.renewal, s.id, s.name, s.nextRenewalOn, s.reminderOffsetDays),
      if (includeDocuments)
        for (final item in items)
          if (item.status == ItemStatus.active && item.expiresOn != null)
            for (final days in {...item.reminderOffsetsDays})
              ?at(ReminderKind.expiry, item.id, item.title, item.expiresOn!, days),
    ]..sort(_soonestFirst);

    return reminders.take(limit).toList();
  }

  static int _soonestFirst(Reminder a, Reminder b) {
    final byTime = a.fireAt.compareTo(b.fireAt);
    return byTime != 0 ? byTime : a.title.compareTo(b.title);
  }
}
