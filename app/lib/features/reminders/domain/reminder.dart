import 'package:freezed_annotation/freezed_annotation.dart';

part 'reminder.freezed.dart';

/// What a reminder is about.
enum ReminderKind {
  /// A subscription renews (charges again).
  renewal,

  /// A free trial ends and the first charge follows.
  trialEnd,

  /// A document, warranty or receipt expires.
  expiry,
}

/// One notification to show, derived from the data. Never stored (AGENTS.md §5).
@freezed
abstract class Reminder with _$Reminder {
  const factory({
    required ReminderKind kind,

    /// The subscription or item id.
    required String sourceId,

    /// The subscription or item name, shown as the notification title.
    required String title,

    /// The renewal, trial end or expiry date.
    required DateTime dueOn,

    /// How many days before [dueOn] this reminder fires.
    required int daysBefore,

    /// Local wall-clock time to show it.
    required DateTime fireAt,
  }) = _Reminder;
}
