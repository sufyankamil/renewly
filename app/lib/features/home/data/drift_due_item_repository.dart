import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/converters.dart';
import 'package:renewly/features/home/domain/due_item.dart';
import 'package:renewly/features/home/domain/due_item_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_due_item_repository.g.dart';

/// Builds the Home timeline from active items with an expiry date and active subscriptions.
///
/// One query over both tables, so the stream re-emits whenever either changes. For a
/// subscription on a free trial, the trial end date is what's due.
class DriftDueItemRepository implements DueItemRepository {
  new(this._db);

  final AppDatabase _db;

  static const _dates = DateOnlyConverter();

  static const _sql = '''
    SELECT id, title, 'document' AS kind, expires_on AS due_on,
           NULL AS amount_minor, NULL AS currency, original_location AS location,
           owner_id IS NOT NULL AS shared
      FROM items
     WHERE deleted_at IS NULL AND status = 'active' AND expires_on IS NOT NULL
    UNION ALL
    SELECT id, name, 'subscription',
           COALESCE(CASE WHEN is_trial = 1 THEN trial_ends_on END, next_renewal_on),
           amount_minor, currency, NULL,
           owner_id IS NOT NULL
      FROM subscriptions
     WHERE deleted_at IS NULL AND status = 'active'
  ''';

  @override
  Stream<List<DueItem>> watchDueItems() {
    return _db
        .customSelect(_sql, readsFrom: {_db.items, _db.subscriptions})
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              DueItem(
                id: row.read<String>('id'),
                title: row.read<String>('title'),
                kind: row.read<String>('kind') == 'document'
                    ? DueItemKind.document
                    : DueItemKind.subscription,
                dueOn: _dates.fromSql(row.read<String>('due_on')),
                amountMinor: row.readNullable<int>('amount_minor'),
                currency: row.readNullable<String>('currency'),
                location: row.readNullable<String>('location'),
                shared: row.read<bool>('shared'),
              ),
          ],
        );
  }
}

@Riverpod(keepAlive: true)
DueItemRepository dueItemRepository(Ref ref) =>
    DriftDueItemRepository(ref.watch(appDatabaseProvider));
