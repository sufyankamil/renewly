import 'package:drift/drift.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/settings/domain/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_settings_repository.g.dart';

/// Settings in the one-row `user_settings` table. The row is created on the first change;
/// until then [watch] gives the defaults.
class DriftSettingsRepository implements SettingsRepository {
  new(this._db, {DateTime Function()? now}) : _now = now ?? (() => DateTime.now().toUtc());

  static final _currency = RegExp(r'^[A-Z]{3}$');

  final AppDatabase _db;
  final DateTime Function() _now;

  @override
  Stream<AppSettings> watch() {
    final query = _db.select(_db.userSettings)..where((s) => s.id.equals(1));
    return query.watchSingleOrNull().map(
      (row) => row == null
          ? const AppSettings()
          : AppSettings(
              reminderTime: ReminderTime.tryParse(row.reminderTime) ?? ReminderTime.standard,
              currency: row.currency,
              documentReminders: row.documentReminders,
              subscriptionReminders: row.subscriptionReminders,
            ),
    );
  }

  @override
  Future<void> setReminderTime(ReminderTime time) =>
      _write(UserSettingsCompanion(reminderTime: Value(time.toHhMm())));

  @override
  Future<void> setCurrency(String? currency) {
    if (currency != null && !_currency.hasMatch(currency)) {
      throw ArgumentError.value(currency, 'currency', 'Must be an ISO 4217 code');
    }
    return _write(UserSettingsCompanion(currency: Value(currency)));
  }

  @override
  Future<void> setDocumentReminders({required bool on}) =>
      _write(UserSettingsCompanion(documentReminders: Value(on)));

  @override
  Future<void> setSubscriptionReminders({required bool on}) =>
      _write(UserSettingsCompanion(subscriptionReminders: Value(on)));

  // Inserts the row with [changes] (other columns take their defaults), or updates only
  // [changes] when it exists. Every change is marked for sync.
  Future<void> _write(UserSettingsCompanion changes) {
    final update = changes.copyWith(
      updatedAt: Value(_now()),
      syncState: const Value(SyncState.pending),
    );
    return _db
        .into(_db.userSettings)
        .insert(update.copyWith(id: const Value(1)), onConflict: DoUpdate((_) => update));
  }
}

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    DriftSettingsRepository(ref.watch(appDatabaseProvider));

/// The current settings, for code outside the Settings screen (default currency, reminders).
@Riverpod(keepAlive: true)
Stream<AppSettings> appSettings(Ref ref) => ref.watch(settingsRepositoryProvider).watch();
