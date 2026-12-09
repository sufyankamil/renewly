import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/home/data/drift_due_item_repository.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/presentation/view_models/home_state.dart';
import 'package:renewly/features/reminders/data/notification_access.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_view_model.g.dart';

/// The Home filter chip that is on. Kept apart from the ViewModel so a new list of items
/// doesn't reset it.
@riverpod
class HomeFilterSelection extends _$HomeFilterSelection {
  @override
  HomeFilter build() => HomeFilter.all;

  HomeFilter get selected => state;

  set selected(HomeFilter filter) => state = filter;
}

/// ViewModel for the Home timeline (`s-home`).
///
/// Watches the repository, applies the filter chip, and groups items into Overdue / This week
/// / This month / Later, each sorted by date. Also says when reminders can't reach the user.
/// No Flutter UI imports allowed here (AGENTS.md §4).
@riverpod
class HomeViewModel extends _$HomeViewModel {
  @override
  Stream<HomeState> build() {
    final today = ref.watch(todayProvider);
    final filter = ref.watch(homeFilterSelectionProvider);
    final dayPart = dayPartAt(ref.watch(clockProvider)().hour);
    final denied = ref.watch(notificationAccessProvider).value == NotificationAccess.denied;
    return ref
        .watch(dueItemRepositoryProvider)
        .watchDueItems()
        .map(
          (items) => _group(items.where((item) => _shows(filter, item)), today).copyWith(
            filter: filter,
            dayPart: dayPart,
            totalCount: items.length,
            notificationsOff: denied && items.isNotEmpty,
          ),
        );
  }

  /// Shows only documents, only subscriptions, or everything.
  // A ViewModel event the View calls, not a property.
  // ignore: use_setters_to_change_properties
  void selectFilter(HomeFilter filter) =>
      ref.read(homeFilterSelectionProvider.notifier).selected = filter;

  /// Sends the user to turn notifications back on.
  Future<void> turnOnNotifications() => ref.read(notificationAccessProvider.notifier).turnOn();

  /// Morning until noon, afternoon until 6 pm, evening after that.
  static DayPart dayPartAt(int hour) => switch (hour) {
    < 12 => DayPart.morning,
    < 18 => DayPart.afternoon,
    _ => DayPart.evening,
  };

  static bool _shows(HomeFilter filter, DueItem item) => switch (filter) {
    HomeFilter.all => true,
    HomeFilter.documents => item.kind == DueItemKind.document,
    HomeFilter.subscriptions => item.kind == DueItemKind.subscription,
  };

  static HomeState _group(Iterable<DueItem> items, DateTime today) {
    final sorted = [...items]..sort((a, b) => a.dueOn.compareTo(b.dueOn));
    final buckets = {for (final bucket in DueBucket.values) bucket: <DueItem>[]};
    for (final item in sorted) {
      buckets[bucketFor(dueOn: item.dueOn, today: today)]!.add(item);
    }
    return HomeState(
      overdue: buckets[DueBucket.overdue]!,
      thisWeek: buckets[DueBucket.thisWeek]!,
      thisMonth: buckets[DueBucket.thisMonth]!,
      later: buckets[DueBucket.later]!,
    );
  }
}
