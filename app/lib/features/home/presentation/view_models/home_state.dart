import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/features/home/domain/due_item.dart';

part 'home_state.freezed.dart';

/// Which rows the Home timeline shows.
enum HomeFilter { all, documents, subscriptions }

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
