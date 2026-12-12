import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/features/home/domain/due_item.dart';

part 'home_state.freezed.dart';

/// Which rows the Home timeline shows.
enum HomeFilter { all, documents, subscriptions }

/// One day of the week strip on Home: the date and how many shown items are due on it.
typedef WeekDay = ({DateTime day, int count});

/// Part of the day, for the greeting at the top of Home.
enum DayPart { morning, afternoon, evening }

/// Everything the Home timeline (`s-home`) renders, already filtered, grouped and sorted.
@freezed
abstract class HomeState with _$HomeState {
  const factory({
    @Default([]) List<DueItem> overdue,
    @Default([]) List<DueItem> thisWeek,
    @Default([]) List<DueItem> thisMonth,
    @Default([]) List<DueItem> later,
    @Default(HomeFilter.all) HomeFilter filter,
    @Default(DayPart.morning) DayPart dayPart,

    /// How many items there are before filtering, so an empty filter isn't mistaken for an
    /// empty app.
    @Default(0) int totalCount,

    /// The user said no to notifications and has something to be reminded about.
    @Default(false) bool notificationsOff,

    /// Today, for the date line at the top.
    DateTime? today,

    /// The user's display name in their family, for "Good evening, Sara"; null when not in
    /// one. Never guessed from the email.
    String? name,

    /// Today and the next 6 days, with what's due on each (#98).
    @Default([]) List<WeekDay> week,

    /// The day picked in the week strip; the list then shows only [onDay].
    DateTime? selectedDay,
    @Default([]) List<DueItem> onDay,
  }) = _HomeState;

  const new _();

  /// Nothing shown with the current filter.
  bool get isEmpty => overdue.isEmpty && thisWeek.isEmpty && thisMonth.isEmpty && later.isEmpty;

  /// Nothing saved at all.
  bool get hasNothing => totalCount == 0;

  /// Overdue or due within the week: the number on the summary card.
  int get needsAttention => overdue.length + thisWeek.length;

  /// The first thing coming up (not overdue), for the summary card.
  DueItem? get next => [...thisWeek, ...thisMonth, ...later].firstOrNull;
}
