import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/features/home/domain/due_item.dart';

part 'home_state.freezed.dart';

/// Everything the Home timeline (`s-home`) renders, already grouped and sorted.
@freezed
abstract class HomeState with _$HomeState {
  const factory({
    @Default([]) List<DueItem> overdue,
    @Default([]) List<DueItem> thisWeek,
    @Default([]) List<DueItem> thisMonth,
    @Default([]) List<DueItem> later,

    /// The user said no to notifications and has something to be reminded about.
    @Default(false) bool notificationsOff,
  }) = _HomeState;

  const new _();

  bool get isEmpty => overdue.isEmpty && thisWeek.isEmpty && thisMonth.isEmpty && later.isEmpty;
}
