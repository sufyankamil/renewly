import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';

import '../../../helpers/database.dart';

void main() {
  late AppDatabase db;
  late DriftSettingsRepository repository;
  final now = DateTime.utc(2026, 12, 8, 10);

  setUp(() {
    db = testDatabase();
    repository = DriftSettingsRepository(db, now: () => now);
  });

  tearDown(() => db.close());

  test('gives the defaults before anything is saved', () async {
    expect(await repository.watch().first, const AppSettings());
    expect(await db.select(db.userSettings).get(), isEmpty);
  });

  test('saves the reminder time and the currency in one row', () async {
    await repository.setReminderTime(const ReminderTime(7, 30));
    await repository.setCurrency('EUR');

    expect(
      await repository.watch().first,
      const AppSettings(reminderTime: ReminderTime(7, 30), currency: 'EUR'),
    );
    final row = (await db.select(db.userSettings).get()).single;
    expect(row.reminderTime, '07:30');
    expect(row.updatedAt, now);
    expect(row.syncState, SyncState.pending);
  });

  test('a change keeps the other settings', () async {
    await repository.setCurrency('GBP');
    await repository.setReminderTime(const ReminderTime(20, 0));

    expect((await repository.watch().first).currency, 'GBP');
  });

  test('null currency follows the device again', () async {
    await repository.setCurrency('EUR');
    await repository.setCurrency(null);

    expect((await repository.watch().first).currency, isNull);
  });

  test('refuses a currency that is not an ISO 4217 code', () async {
    expect(() => repository.setCurrency('eur'), throwsArgumentError);
    expect(() => repository.setCurrency('EURO'), throwsArgumentError);
  });

  test('watch emits every change', () async {
    final seen = <ReminderTime>[];
    final subscription = repository.watch().listen((s) => seen.add(s.reminderTime));
    await pumpEventQueue();

    await repository.setReminderTime(const ReminderTime(6, 0));
    await pumpEventQueue();
    await subscription.cancel();

    expect(seen, [ReminderTime.standard, const ReminderTime(6, 0)]);
  });

  test('both kinds of reminders start on and can be turned off one at a time (#73)', () async {
    expect(await repository.watch().first, const AppSettings());

    await repository.setSubscriptionReminders(on: false);
    var settings = await repository.watch().first;
    expect(settings.subscriptionReminders, isFalse);
    expect(settings.documentReminders, isTrue);

    await repository.setDocumentReminders(on: false);
    await repository.setSubscriptionReminders(on: true);
    settings = await repository.watch().first;
    expect(settings.documentReminders, isFalse);
    expect(settings.subscriptionReminders, isTrue);
    expect((await db.select(db.userSettings).getSingle()).syncState, SyncState.pending);
  });
}
