import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/reminders/domain/reminder.dart';
import 'package:renewly/features/reminders/domain/reminder_planner.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

void main() {
  // 6 Dec 2026, 08:00 local: before the 09:00 reminder time.
  final now = DateTime(2026, 12, 6, 8);

  Subscription sub(
    String id, {
    required DateTime renews,
    int offset = 3,
    bool trial = false,
    DateTime? trialEnds,
    SubscriptionStatus status = SubscriptionStatus.active,
  }) => Subscription(
    id: id,
    name: id,
    amountMinor: 100,
    currency: 'AED',
    nextRenewalOn: renews,
    reminderOffsetDays: offset,
    isTrial: trial,
    trialEndsOn: trialEnds,
    status: status,
  );

  List<Reminder> plan({
    List<Subscription> subscriptions = const [],
    List<Item> items = const [],
    DateTime? at,
    int limit = ReminderPlanner.maxPending,
    bool documents = true,
    bool subs = true,
  }) => ReminderPlanner.plan(
    subscriptions: subscriptions,
    items: items,
    now: at ?? now,
    limit: limit,
    includeDocuments: documents,
    includeSubscriptions: subs,
  );

  test('a subscription is reminded its offset before renewal, at 09:00', () {
    expect(plan(subscriptions: [sub('netflix', renews: DateTime(2026, 12, 20))]), [
      Reminder(
        kind: ReminderKind.renewal,
        sourceId: 'netflix',
        title: 'netflix',
        dueOn: DateTime(2026, 12, 20),
        daysBefore: 3,
        fireAt: DateTime(2026, 12, 17, 9),
      ),
    ]);
  });

  test('a free trial is reminded before the trial ends, not the renewal', () {
    final reminders = plan(
      subscriptions: [
        sub('chatgpt', renews: DateTime(2027), trial: true, trialEnds: DateTime(2026, 12, 21)),
      ],
    );

    expect(reminders.single.kind, ReminderKind.trialEnd);
    expect(reminders.single.fireAt, DateTime(2026, 12, 18, 9));
  });

  test('a document gets one reminder per offset; duplicate offsets count once', () {
    final passport = Item(
      id: 'passport',
      title: 'Passport',
      expiresOn: DateTime(2027, 3),
      reminderOffsetsDays: [60, 30, 7, 30],
    );

    final reminders = plan(items: [passport]);

    expect(reminders.map((r) => r.daysBefore), [60, 30, 7]);
    expect(reminders.map((r) => r.fireAt), [
      DateTime(2026, 12, 31, 9),
      DateTime(2027, 1, 30, 9),
      DateTime(2027, 2, 22, 9),
    ]);
    expect(reminders.every((r) => r.kind == ReminderKind.expiry), isTrue);
  });

  test('reminders whose time has passed are skipped', () {
    final passport = Item(
      id: 'passport',
      title: 'Passport',
      expiresOn: DateTime(2026, 12, 20),
      reminderOffsetsDays: [60, 30, 14, 7],
    );
    // 14 days before is 09:00 today: still ahead at 08:00, gone at 09:00.
    expect(plan(items: [passport]).map((r) => r.daysBefore), [14, 7]);
    expect(plan(items: [passport], at: DateTime(2026, 12, 6, 9)).map((r) => r.daysBefore), [7]);
  });

  test('renewing sooner than the offset gives no reminder', () {
    expect(plan(subscriptions: [sub('gym', renews: DateTime(2026, 12, 7))]), isEmpty);
  });

  test('cancelled, archived, undated and deleted-status records are ignored', () {
    final reminders = plan(
      subscriptions: [sub('old', renews: DateTime(2027), status: SubscriptionStatus.cancelled)],
      items: [
        const Item(id: 'receipt', title: 'Receipt'),
        Item(
          id: 'renewed',
          title: 'Renewed',
          expiresOn: DateTime(2027),
          status: ItemStatus.renewed,
        ),
        Item(
          id: 'archived',
          title: 'Archived',
          expiresOn: DateTime(2027),
          status: ItemStatus.archived,
        ),
      ],
    );

    expect(reminders, isEmpty);
  });

  test('soonest first across subscriptions and documents, capped at the limit', () {
    final reminders = plan(
      subscriptions: [
        sub('b-late', renews: DateTime(2027, 2)),
        sub('a-soon', renews: DateTime(2026, 12, 12)),
      ],
      items: [
        Item(id: 'id', title: 'ID card', expiresOn: DateTime(2027), reminderOffsetsDays: [7]),
      ],
    );
    expect(reminders.map((r) => r.sourceId), ['a-soon', 'id', 'b-late']);

    final many = [for (var i = 0; i < 80; i++) sub('s$i', renews: DateTime(2027, 1, 1 + i))];
    final capped = plan(subscriptions: many);
    expect(capped, hasLength(ReminderPlanner.maxPending));
    expect(capped.first.sourceId, 's0');
    expect(capped.last.sourceId, 's63');
  });

  test('month and year boundaries use calendar days', () {
    final reminders = plan(subscriptions: [sub('x', renews: DateTime(2027, 1, 2), offset: 7)]);
    expect(reminders.single.fireAt, DateTime(2026, 12, 26, 9));
  });

  group('turned off in Settings (#73)', () {
    final netflix = sub('netflix', renews: DateTime(2026, 12, 20));
    final trial = sub(
      'trial',
      renews: DateTime(2027),
      trial: true,
      trialEnds: DateTime(2026, 12, 21),
    );
    final passport = Item(
      id: 'passport',
      title: 'Passport',
      expiresOn: DateTime(2027, 3),
      reminderOffsetsDays: const [30],
    );

    test('subscriptions off leaves renewals and trial ends out, documents stay', () {
      final reminders = plan(subscriptions: [netflix, trial], items: [passport], subs: false);
      expect(reminders.map((r) => r.kind), [ReminderKind.expiry]);
    });

    test('documents off leaves expiries out, subscriptions stay', () {
      final reminders = plan(subscriptions: [netflix, trial], items: [passport], documents: false);
      expect(reminders.map((r) => r.kind), [ReminderKind.renewal, ReminderKind.trialEnd]);
    });

    test('both off schedules nothing', () {
      expect(
        plan(subscriptions: [netflix], items: [passport], documents: false, subs: false),
        isEmpty,
      );
    });
  });
}
