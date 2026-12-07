import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/home/data/in_memory_due_item_repository.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/presentation/view_models/home_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_view_model.g.dart';

/// ViewModel for the Home timeline (`s-home`).
///
/// Watches the repository and groups items into Overdue / This week / This month / Later,
/// each sorted by date. No Flutter UI imports allowed here (AGENTS.md §4).
@riverpod
class HomeViewModel extends _$HomeViewModel {
  @override
  Stream<HomeState> build() {
    final today = ref.watch(todayProvider);
    return ref
        .watch(dueItemRepositoryProvider)
        .watchDueItems()
        .map((items) => _group(items, today));
  }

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
