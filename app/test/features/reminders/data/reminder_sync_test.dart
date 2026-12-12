import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/domain/item_repository.dart';
import 'package:renewly/features/reminders/data/reminder_sync.dart';
import 'package:renewly/features/reminders/data/shared_reminders.dart';
import 'package:renewly/features/reminders/domain/reminder.dart';
import 'package:renewly/features/reminders/domain/reminder_scheduler.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/settings/domain/settings_repository.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/domain/subscription_repository.dart';

import '../../../helpers/notifications.dart';

class _FakeScheduler implements ReminderScheduler {
  final batches = <List<Reminder>>[];
  Exception? failWith;

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    if (failWith != null) throw failWith!;
    batches.add(reminders);
  }
}

class _SubscriptionsStream implements SubscriptionRepository {
  final controller = StreamController<List<Subscription>>.broadcast();

  @override
  Stream<List<Subscription>> watchActive() => controller.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _ItemsStream implements ItemRepository {
  final controller = StreamController<List<Item>>.broadcast();

  @override
  Stream<List<Item>> watchActive() => controller.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _SettingsStream implements SettingsRepository {
  final controller = StreamController<AppSettings>.broadcast();

  @override
  Stream<AppSettings> watch() => controller.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late _FakeScheduler scheduler;
  late _SubscriptionsStream subscriptions;
  late _ItemsStream items;
  late _SettingsStream settings;
  late DateTime now;
  late ProviderContainer container;

  final netflix = Subscription(
    id: 'netflix',
    name: 'Netflix',
    amountMinor: 5600,
    currency: 'AED',
    nextRenewalOn: DateTime(2026, 12, 20),
  );

  setUp(() {
    scheduler = _FakeScheduler();
    subscriptions = _SubscriptionsStream();
    items = _ItemsStream();
    settings = _SettingsStream();
    now = DateTime(2026, 12, 6, 8);
    container = ProviderContainer.test(
      overrides: [
        reminderSchedulerProvider.overrideWithValue(scheduler),
        subscriptionRepositoryProvider.overrideWithValue(subscriptions),
        itemRepositoryProvider.overrideWithValue(items),
        settingsRepositoryProvider.overrideWithValue(settings),
        clockProvider.overrideWithValue(() => now),
        devicePreferencesProvider.overrideWithValue(InMemoryDevicePreferences()),
      ],
    )..read(reminderSyncProvider);
  });

  tearDown(() async {
    await subscriptions.controller.close();
    await items.controller.close();
    await settings.controller.close();
  });

  Future<void> emit({
    List<Subscription>? subs,
    List<Item>? its,
    AppSettings? settingsValue = const AppSettings(),
  }) async {
    if (subs != null) subscriptions.controller.add(subs);
    if (its != null) items.controller.add(its);
    if (settingsValue != null) settings.controller.add(settingsValue);
    await pumpEventQueue();
  }

  test('waits for both lists and the settings before scheduling anything', () async {
    await emit(subs: [netflix], settingsValue: null);
    expect(scheduler.batches, isEmpty);

    await emit(its: [], settingsValue: null);
    expect(scheduler.batches, isEmpty);

    await emit();
    expect(scheduler.batches.single.single.sourceId, 'netflix');
    expect(container.read(reminderSyncProvider), 1);
  });

  test('changes that arrive together are scheduled once', () async {
    await emit(subs: [netflix], its: []);
    expect(scheduler.batches, hasLength(1));
  });

  test('every change replaces the whole set of reminders', () async {
    await emit(subs: [netflix], its: []);
    await emit(subs: [netflix.copyWith(reminderOffsetDays: 7)]);
    await emit(subs: []);

    expect(scheduler.batches.map((b) => b.map((r) => r.fireAt).toList()), [
      [DateTime(2026, 12, 17, 9)],
      [DateTime(2026, 12, 13, 9)],
      <DateTime>[],
    ]);
    expect(container.read(reminderSyncProvider), 0);
  });

  test('refresh reschedules with the current time, dropping passed reminders', () async {
    await emit(subs: [netflix], its: []);
    expect(scheduler.batches.last, hasLength(1));

    now = DateTime(2026, 12, 17, 10);
    await container.read(reminderSyncProvider.notifier).refresh();

    expect(scheduler.batches.last, isEmpty);
  });

  test('a scheduler failure is swallowed and the next change tries again', () async {
    scheduler.failWith = Exception('no permission');
    await emit(subs: [netflix], its: []);
    expect(scheduler.batches, isEmpty);

    scheduler.failWith = null;
    await emit(subs: [netflix]);
    expect(scheduler.batches, hasLength(1));
  });

  test('a new reminder time in Settings reschedules every reminder at that time', () async {
    await emit(subs: [netflix], its: []);
    await emit(settingsValue: const AppSettings(reminderTime: ReminderTime(18, 30)));

    expect(scheduler.batches.map((b) => b.single.fireAt).toList(), [
      DateTime(2026, 12, 17, 9),
      DateTime(2026, 12, 17, 18, 30),
    ]);
  });

  test('a settings change that keeps the time does not reschedule', () async {
    await emit(subs: [netflix], its: []);
    await emit(settingsValue: const AppSettings(currency: 'EUR'));

    expect(scheduler.batches, hasLength(1));
  });

  test('turning subscription reminders off in Settings cancels them (#73)', () async {
    await emit(subs: [netflix], its: []);
    await emit(settingsValue: const AppSettings(subscriptionReminders: false));
    await emit();

    expect(scheduler.batches.map((b) => b.length).toList(), [1, 0, 1]);
  });

  test('Shared by family off drops reminders for what others share, on this phone (#94)', () async {
    final shared = netflix.copyWith(id: 'shared', ownerId: 'sara');
    await emit(subs: [netflix, shared], its: []);
    expect(scheduler.batches.last.map((r) => r.sourceId), unorderedEquals(['netflix', 'shared']));

    await container.read(sharedRemindersProvider.notifier).set(on: false);
    await pumpEventQueue();
    expect(scheduler.batches.last.map((r) => r.sourceId), ['netflix']);

    await container.read(sharedRemindersProvider.notifier).set(on: true);
    await pumpEventQueue();
    expect(scheduler.batches.last, hasLength(2));
  });
}
