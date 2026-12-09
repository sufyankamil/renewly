import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/home/data/drift_due_item_repository.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/presentation/view_models/home_state.dart';
import 'package:renewly/features/reminders/data/notification_access.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_view_model.g.dart';

/// ViewModel for the Home timeline (`s-home`).
///
/// Watches the repository and groups items into Overdue / This week / This month / Later,
/// each sorted by date, and says when reminders can't reach the user. No Flutter UI imports
/// allowed here (AGENTS.md §4).
@riverpod
class HomeViewModel extends _$HomeViewModel {
  @override
  Stream<HomeState> build() {
    final today = ref.watch(todayProvider);
    final denied = ref.watch(notificationAccessProvider).value == NotificationAccess.denied;
    return ref
        .watch(dueItemRepositoryProvider)
        .watchDueItems()
        .map(
          (items) => _group(items, today).copyWith(notificationsOff: denied && items.isNotEmpty),
        );
  }

  /// Sends the user to turn notifications back on.
  Future<void> turnOnNotifications() => ref.read(notificationAccessProvider.notifier).turnOn();

  static HomeState _group(List<DueItem> items, DateTime today) {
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
