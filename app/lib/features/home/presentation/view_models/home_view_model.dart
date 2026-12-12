import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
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

/// The day picked in the Home week strip, or null for every day.
@riverpod
class HomeDaySelection extends _$HomeDaySelection {
  @override
  DateTime? build() => null;

  DateTime? get selected => state;
  set selected(DateTime? day) => state = day;
}

/// The user's display name in their family, for the Home greeting. Listeners hear only when
/// the name itself changes.
@riverpod
String? homeName(Ref ref) => ref.watch(currentFamilyProvider).value?.you?.displayName;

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
    final name = ref.watch(homeNameProvider);
    final selectedDay = ref.watch(homeDaySelectionProvider);
    return ref.watch(dueItemRepositoryProvider).watchDueItems().map((items) {
      final shown = items.where((item) => _shows(filter, item)).toList();
      return _group(shown, today).copyWith(
        filter: filter,
        dayPart: dayPart,
        totalCount: items.length,
        notificationsOff: denied && items.isNotEmpty,
        today: today,
        name: name,
        week: weekOf(shown, today),
        selectedDay: selectedDay,
        onDay: selectedDay == null
            ? const []
            : (shown.where((i) => i.dueOn == selectedDay).toList()
                ..sort((a, b) => a.title.compareTo(b.title))),
      );
    });
  }

  /// Shows only documents, only subscriptions, or everything.
  // A ViewModel event the View calls, not a property.
  // ignore: use_setters_to_change_properties
  void selectFilter(HomeFilter filter) =>
      ref.read(homeFilterSelectionProvider.notifier).selected = filter;

  /// Shows only what's due on [day], or everything again when it's already picked.
  void selectDay(DateTime day) {
    final selection = ref.read(homeDaySelectionProvider.notifier);
    selection.selected = selection.selected == day ? null : day;
  }

  /// Shows every day again.
  void clearDay() => ref.read(homeDaySelectionProvider.notifier).selected = null;

  /// Today and the next 6 days, each with how many of [items] are due on it.
  static List<WeekDay> weekOf(List<DueItem> items, DateTime today) => [
    for (var i = 0; i < 7; i++)
      (
        day: DateTime(today.year, today.month, today.day + i),
        count: items
            .where((item) => item.dueOn == DateTime(today.year, today.month, today.day + i))
            .length,
      ),
  ];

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
