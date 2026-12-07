import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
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
@DriftDatabase(tables: [People, Items, Subscriptions, UserSettings])
class AppDatabase extends _$AppDatabase {
  /// Pass an executor in tests (e.g. `NativeDatabase.memory()`).
  new([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'renewly'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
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
