// dart format width=80
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('v1 to v2 sets the billing day and keeps settings', () async {
    v1.SubscriptionsData oldSub(String id, String cycle, String renews) =>
        v1.SubscriptionsData(
          id: id,
          createdAt: '2026-12-01T00:00:00.000Z',
          updatedAt: '2026-12-01T00:00:00.000Z',
          syncState: 'pending',
          name: id,
          amountMinor: 100,
          currency: 'AED',
          billingCycle: cycle,
          cycleDays: cycle == 'custom' ? 30 : null,
          nextRenewalOn: renews,
          subscribedVia: 'other',
          isTrial: 0,
          reminderOffsetDays: 3,
          status: 'active',
        );
    v2.SubscriptionsData newSub(
      String id,
      String cycle,
      String renews,
      int? billingDay,
    ) => v2.SubscriptionsData(
      id: id,
      createdAt: '2026-12-01T00:00:00.000Z',
      updatedAt: '2026-12-01T00:00:00.000Z',
      syncState: 'pending',
      name: id,
      amountMinor: 100,
      currency: 'AED',
      billingCycle: cycle,
      cycleDays: cycle == 'custom' ? 30 : null,
      billingDay: billingDay,
      nextRenewalOn: renews,
      subscribedVia: 'other',
      isTrial: 0,
      reminderOffsetDays: 3,
      status: 'active',
    );

    const oldSettings = v1.UserSettingsData(
      id: 1,
      defaultDocOffsetsDays: '[60,30,7]',
      defaultSubOffsetDays: 3,
      reminderTime: '08:30',
      currency: 'AED',
      backupProvider: 'none',
      updatedAt: '2026-12-01T00:00:00.000Z',
      syncState: 'pending',
    );

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insertAll(oldDb.subscriptions, [
            oldSub('monthly', 'monthly', '2027-02-28'),
            oldSub('yearly', 'yearly', '2028-02-29'),
            oldSub('weekly', 'weekly', '2027-01-09'),
            oldSub('custom', 'custom', '2027-01-31'),
          ])
          ..insert(oldDb.userSettings, oldSettings);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.subscriptions).get(), [
          newSub('monthly', 'monthly', '2027-02-28', 28),
          newSub('yearly', 'yearly', '2028-02-29', 29),
          newSub('weekly', 'weekly', '2027-01-09', null),
          newSub('custom', 'custom', '2027-01-31', null),
        ]);
        expect(await newDb.select(newDb.userSettings).get(), [
          const v2.UserSettingsData(
            id: 1,
            defaultDocOffsetsDays: '[60,30,7]',
            defaultSubOffsetDays: 3,
            reminderTime: '08:30',
            currency: 'AED',
            backupProvider: 'none',
            updatedAt: '2026-12-01T00:00:00.000Z',
            syncState: 'pending',
          ),
        ]);
      },
    );
  });

  test(
    'v2 to v3 turns both kinds of reminders on and keeps settings',
    () async {
      await verifier.testWithDataIntegrity(
        oldVersion: 2,
        newVersion: 3,
        createOld: v2.DatabaseAtV2.new,
        createNew: v3.DatabaseAtV3.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insert(
            oldDb.userSettings,
            const v2.UserSettingsData(
              id: 1,
              defaultDocOffsetsDays: '[60,30,7]',
              defaultSubOffsetDays: 3,
              reminderTime: '08:30',
              backupProvider: 'none',
              updatedAt: '2026-12-01T00:00:00.000Z',
              syncState: 'synced',
            ),
          );
        },
        validateItems: (newDb) async {
          expect(await newDb.select(newDb.userSettings).get(), [
            const v3.UserSettingsData(
              id: 1,
              defaultDocOffsetsDays: '[60,30,7]',
              defaultSubOffsetDays: 3,
              reminderTime: '08:30',
              backupProvider: 'none',
              documentReminders: 1,
              subscriptionReminders: 1,
              updatedAt: '2026-12-01T00:00:00.000Z',
              syncState: 'synced',
            ),
          ]);
        },
      );
    },
  );

  test("v3 to v4 keeps documents as the user's own and unshared", () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.items,
          const v3.ItemsData(
            id: 'item-1',
            createdAt: '2026-12-01T00:00:00.000Z',
            updatedAt: '2026-12-01T00:00:00.000Z',
            syncState: 'synced',
            title: 'Passport',
            category: 'identity',
            reminderOffsetsDays: '[60,30,7]',
            status: 'active',
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.items).get(), [
          const v4.ItemsData(
            id: 'item-1',
            createdAt: '2026-12-01T00:00:00.000Z',
            updatedAt: '2026-12-01T00:00:00.000Z',
            syncState: 'synced',
            title: 'Passport',
            category: 'identity',
            reminderOffsetsDays: '[60,30,7]',
            status: 'active',
            sharedWithFamily: 0,
          ),
        ]);
        expect(await newDb.select(newDb.families).get(), isEmpty);
      },
    );
  });

  test('v4 to v5 keeps documents untyped', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.items,
          const v4.ItemsData(
            id: 'item-1',
            createdAt: '2026-12-01T00:00:00.000Z',
            updatedAt: '2026-12-01T00:00:00.000Z',
            syncState: 'synced',
            title: 'Passport',
            category: 'identity',
            reminderOffsetsDays: '[60,30,7]',
            status: 'active',
            sharedWithFamily: 1,
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.items).get(), [
          const v5.ItemsData(
            id: 'item-1',
            createdAt: '2026-12-01T00:00:00.000Z',
            updatedAt: '2026-12-01T00:00:00.000Z',
            syncState: 'synced',
            title: 'Passport',
            category: 'identity',
            reminderOffsetsDays: '[60,30,7]',
            status: 'active',
            sharedWithFamily: 1,
          ),
        ]);
      },
    );
  });
}
