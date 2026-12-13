import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:renewly/core/database/app_database.steps.dart';
import 'package:renewly/core/database/converters.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/core/database/tables.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/people/domain/person_kind.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

/// The on-device database: the source of truth for everything the UI shows (AGENTS.md §5).
///
/// Schema changes: bump [schemaVersion], add a step in [migration], then run
/// `dart run drift_dev make-migrations` to export the schema and generate migration tests.
@DriftDatabase(tables: [People, Items, Subscriptions, UserSettings, Families, FamilyMembers])
class AppDatabase extends _$AppDatabase {
  /// Pass an executor in tests (e.g. `NativeDatabase.memory()`).
  new([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'renewly'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        // Issue #30: keep the billing day of monthly and yearly subscriptions. Existing rows
        // start from the day of their next renewal, which is what they renewed on so far.
        await m.addColumn(schema.subscriptions, schema.subscriptions.billingDay);
        await customStatement(
          'UPDATE subscriptions SET billing_day = CAST(substr(next_renewal_on, 9, 2) AS INTEGER) '
          "WHERE billing_cycle IN ('monthly', 'yearly')",
        );
        // Settings: a null currency follows the device's region. SQLite can't drop NOT NULL in
        // place, so the one-row table is rebuilt.
        await m.alterTable(TableMigration(schema.userSettings));
      },
      from2To3: (m, schema) async {
        // Issue #73: document and subscription reminders can be turned off. Both start on.
        await m.addColumn(schema.userSettings, schema.userSettings.documentReminders);
        await m.addColumn(schema.userSettings, schema.userSettings.subscriptionReminders);
      },
      from3To4: (m, schema) async {
        // Family sharing (#92, ADR 0004). Existing rows are the user's own and unshared.
        await m.addColumn(schema.people, schema.people.ownerId);
        await m.addColumn(schema.items, schema.items.ownerId);
        await m.addColumn(schema.items, schema.items.sharedWithFamily);
        await m.addColumn(schema.subscriptions, schema.subscriptions.ownerId);
        await m.addColumn(schema.subscriptions, schema.subscriptions.sharedWithFamily);
        await m.createTable(schema.families);
        await m.createTable(schema.familyMembers);
      },
      from4To5: (m, schema) async {
        // Document types (#116, ADR 0005). Existing documents stay untyped.
        await m.addColumn(schema.items, schema.items.docType);
      },
    ),
    beforeOpen: (details) async {
      // SQLite leaves foreign keys off by default.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
}
