import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:renewly/core/database/app_database.dart';

/// A fresh in-memory database per test. Streams close synchronously so widget tests don't
/// leave timers pending.
AppDatabase testDatabase() =>
    AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
