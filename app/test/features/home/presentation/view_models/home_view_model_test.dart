import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/features/family/data/supabase_family_repository.dart';
import 'package:renewly/features/family/domain/family.dart';
import 'package:renewly/features/home/data/drift_due_item_repository.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/domain/due_item_repository.dart';
import 'package:renewly/features/home/presentation/view_models/home_state.dart';
import 'package:renewly/features/home/presentation/view_models/home_view_model.dart';
import 'package:renewly/features/reminders/data/notification_access.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';

import '../../../../helpers/due_items.dart';
import '../../../../helpers/notifications.dart';

class _MockDueItemRepository extends Mock implements DueItemRepository;

void main() {
  late _MockDueItemRepository repository;
  late FakeNotificationPermission permission;

  setUp(() {
    repository = _MockDueItemRepository();
    permission = FakeNotificationPermission();
  });

  ProviderContainer createContainer({bool retry = true}) {
    return ProviderContainer.test(
        overrides: [
          dueItemRepositoryProvider.overrideWithValue(repository),
          todayProvider.overrideWithValue(testToday),
          notificationPermissionProvider.overrideWithValue(permission),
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

  test('the filter shows only documents or only subscriptions, and keeps the total', () async {
    stubItems([
      dueItem('Passport', inDays: 142),
      dueItem('Netflix', inDays: 3, kind: DueItemKind.subscription),
      dueItem('Car insurance', inDays: -2),
    ]);
    final container = createContainer();
    await container.read(homeViewModelProvider.future);

    container.read(homeViewModelProvider.notifier).selectFilter(HomeFilter.subscriptions);
    var state = await container.read(homeViewModelProvider.future);
    expect(state.filter, HomeFilter.subscriptions);
    expect([...state.overdue, ...state.thisWeek, ...state.later].map((i) => i.title), ['Netflix']);
    expect(state.totalCount, 3);
    expect(state.hasNothing, isFalse);

    container.read(homeViewModelProvider.notifier).selectFilter(HomeFilter.documents);
    state = await container.read(homeViewModelProvider.future);
    expect(state.overdue.map((i) => i.title), ['Car insurance']);
    expect(state.later.map((i) => i.title), ['Passport']);
    expect(state.thisWeek, isEmpty);
  });

  test('summary: what needs attention and what comes next', () async {
    stubItems([
      dueItem('Passport', inDays: 142),
      dueItem('Gym', inDays: 5, kind: DueItemKind.subscription),
      dueItem('Car insurance', inDays: -2),
    ]);
    final container = createContainer();

    final state = await container.read(homeViewModelProvider.future);

    expect(state.needsAttention, 2);
    expect(state.next?.title, 'Gym');
  });

  test('day part follows the hour', () {
    expect(HomeViewModel.dayPartAt(6), DayPart.morning);
    expect(HomeViewModel.dayPartAt(11), DayPart.morning);
    expect(HomeViewModel.dayPartAt(12), DayPart.afternoon);
    expect(HomeViewModel.dayPartAt(17), DayPart.afternoon);
    expect(HomeViewModel.dayPartAt(18), DayPart.evening);
    expect(HomeViewModel.dayPartAt(23), DayPart.evening);
  });

  test('surfaces repository errors as AsyncError', () async {
    when(() => repository.watchDueItems()).thenAnswer((_) => Stream.error(StateError('db')));
    final container = createContainer(retry: false);

    await expectLater(container.read(homeViewModelProvider.future), throwsStateError);
  });

  group('notifications off', () {
    Future<bool> notificationsOff(ProviderContainer container) async {
      await container.read(notificationAccessProvider.future);
      return (await container.read(homeViewModelProvider.future)).notificationsOff;
    }

    test('when denied and there is something to be reminded about', () async {
      permission.access = NotificationAccess.denied;
      stubItems([dueItem('Netflix', inDays: 3)]);

      expect(await notificationsOff(createContainer()), isTrue);
    });

    test('not when there is nothing to be reminded about', () async {
      permission.access = NotificationAccess.denied;
      stubItems([]);

      expect(await notificationsOff(createContainer()), isFalse);
    });

    test('not before the user has been asked, nor once allowed', () async {
      stubItems([dueItem('Netflix', inDays: 3)]);
      for (final access in [NotificationAccess.notAsked, NotificationAccess.granted]) {
        permission.access = access;
        expect(await notificationsOff(createContainer()), isFalse, reason: '$access');
      }
    });

    test('turnOnNotifications opens the system settings after a no', () async {
      permission.access = NotificationAccess.denied;
      stubItems([dueItem('Netflix', inDays: 3)]);
      final container = createContainer();
      await notificationsOff(container);

      await container.read(homeViewModelProvider.notifier).turnOnNotifications();

      expect(permission.settingsOpened, 1);
    });
  });

  group('week strip (#98)', () {
    test('today and the next 6 days, with what is due on each', () async {
      stubItems([
        dueItem('Netflix', inDays: 3, kind: DueItemKind.subscription),
        dueItem('Gym', inDays: 3, kind: DueItemKind.subscription),
        dueItem('Passport', inDays: 6),
        dueItem('Car insurance', inDays: -2),
        dueItem('Health card', inDays: 7),
      ]);
      final state = await createContainer().read(homeViewModelProvider.future);

      expect(state.today, testToday);
      expect(state.week.map((d) => d.day).first, testToday);
      expect(state.week.map((d) => d.count).toList(), [0, 0, 0, 2, 0, 0, 1]);
    });

    test('picking a day lists only what is due on it; picking it again clears it', () async {
      stubItems([
        dueItem('Netflix', inDays: 3, kind: DueItemKind.subscription),
        dueItem('Gym', inDays: 3, kind: DueItemKind.subscription),
        dueItem('Passport', inDays: 6),
      ]);
      final container = createContainer();
      await container.read(homeViewModelProvider.future);
      final day = DateTime(testToday.year, testToday.month, testToday.day + 3);

      container.read(homeViewModelProvider.notifier).selectDay(day);
      var state = await container.read(homeViewModelProvider.future);
      expect(state.selectedDay, day);
      expect(state.onDay.map((i) => i.title), ['Gym', 'Netflix']);

      container.read(homeViewModelProvider.notifier).selectDay(day);
      state = await container.read(homeViewModelProvider.future);
      expect(state.selectedDay, isNull);
      expect(state.onDay, isEmpty);
    });

    test('the filter chips narrow the week too', () async {
      stubItems([
        dueItem('Netflix', inDays: 3, kind: DueItemKind.subscription),
        dueItem('Passport', inDays: 3),
      ]);
      final container = createContainer();
      await container.read(homeViewModelProvider.future);
      container.read(homeViewModelProvider.notifier).selectFilter(HomeFilter.documents);
      final state = await container.read(homeViewModelProvider.future);
      expect(state.week[3].count, 1);
    });
  });

  test('greets by the family display name, and by nothing without one (#98)', () async {
    stubItems([dueItem('Passport', inDays: 6)]);
    expect((await createContainer().read(homeViewModelProvider.future)).name, isNull);

    final family = Family(
      id: 'f1',
      name: 'Home',
      members: [
        FamilyMember(
          userId: 'me',
          displayName: 'Sara',
          isOwner: true,
          joinedAt: DateTime.utc(2026, 12),
          sharedCount: 0,
          isYou: true,
        ),
      ],
      sharedByYou: 0,
      sharedByOthers: 0,
    );
    final container = ProviderContainer.test(
      overrides: [
        dueItemRepositoryProvider.overrideWithValue(repository),
        todayProvider.overrideWithValue(testToday),
        notificationPermissionProvider.overrideWithValue(permission),
        currentFamilyProvider.overrideWith((ref) => Stream.value(family)),
      ],
    )..listen(homeViewModelProvider, (_, _) {});
    await container.read(currentFamilyProvider.future);
    await Future<void>.delayed(Duration.zero);
    expect((await container.read(homeViewModelProvider.future)).name, 'Sara');
  });
}
