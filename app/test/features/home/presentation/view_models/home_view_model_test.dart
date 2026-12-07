import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/features/home/data/in_memory_due_item_repository.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/domain/due_item_repository.dart';
import 'package:renewly/features/home/presentation/view_models/home_view_model.dart';

import '../../../../helpers/due_items.dart';

class _MockDueItemRepository extends Mock implements DueItemRepository;

void main() {
  late _MockDueItemRepository repository;

  setUp(() => repository = _MockDueItemRepository());

  ProviderContainer createContainer({bool retry = true}) {
    return ProviderContainer.test(
        overrides: [
          dueItemRepositoryProvider.overrideWithValue(repository),
          todayProvider.overrideWithValue(testToday),
        ],
        // Riverpod 3 retries failing providers by default; turn that off to observe errors.
        retry: retry ? null : (_, _) => null,
      )
      // Keep the auto-dispose ViewModel alive while the test awaits it, as a View would.
      ..listen(homeViewModelProvider, (_, _) {});
  }

  void stubItems(List<DueItem> items) =>
      when(() => repository.watchDueItems()).thenAnswer((_) => Stream.value(items));

  test('empty repository gives an empty state', () async {
    stubItems([]);
    final container = createContainer();

    final state = await container.read(homeViewModelProvider.future);

    expect(state.isEmpty, isTrue);
  });

  test('groups items into timeline sections, each sorted by date', () async {
    stubItems([
      dueItem('Passport', inDays: 142),
      dueItem('Gym', inDays: 5, kind: DueItemKind.subscription),
      dueItem('Car insurance', inDays: -2),
      dueItem('Netflix', inDays: 3, kind: DueItemKind.subscription),
      dueItem('Health card', inDays: 20),
    ]);
    final container = createContainer();

    final state = await container.read(homeViewModelProvider.future);

    List<String> titles(List<DueItem> items) => items.map((i) => i.title).toList();
    expect(titles(state.overdue), ['Car insurance']);
    expect(titles(state.thisWeek), ['Netflix', 'Gym']);
    expect(titles(state.thisMonth), ['Health card']);
    expect(titles(state.later), ['Passport']);
    expect(state.isEmpty, isFalse);
  });

  test('surfaces repository errors as AsyncError', () async {
    when(() => repository.watchDueItems()).thenAnswer((_) => Stream.error(StateError('db')));
    final container = createContainer(retry: false);

    await expectLater(container.read(homeViewModelProvider.future), throwsStateError);
  });
}
