import 'package:drift/drift.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/features/family/domain/shared_row_read_only.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/domain/item_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_item_repository.g.dart';

class DriftItemRepository implements ItemRepository {
  new(this._db, {DateTime Function()? now}) : _now = now ?? (() => DateTime.now().toUtc());

  final AppDatabase _db;
  final DateTime Function() _now;

  @override
  Stream<List<Item>> watchActive() {
    final query = _db.select(_db.items)
      ..where((i) => i.deletedAt.isNull() & i.status.equalsValue(ItemStatus.active))
      ..orderBy([
        (i) => OrderingTerm(expression: i.expiresOn, nulls: NullsOrder.last),
        (i) => OrderingTerm.asc(i.title),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<Item?> watch(String id) {
    final query = _db.select(_db.items)..where((i) => i.id.equals(id) & i.deletedAt.isNull());
    return query.watchSingleOrNull().map((row) => row == null ? null : _toDomain(row));
  }

  @override
  Future<Set<String>> savedIds() async {
    final query = _db.selectOnly(_db.items)
      ..addColumns([_db.items.id])
      ..where(_db.items.deletedAt.isNull());
    final rows = await query.get();
    return {for (final row in rows) row.read(_db.items.id)!};
  }

  @override
  Future<List<Item>> all() async {
    final query = _db.select(_db.items)..where((i) => i.deletedAt.isNull() & i.ownerId.isNull());
    return (await query.get()).map(_toDomain).toList();
  }

  @override
  Future<void> save(Item item) async {
    final problems = ItemRules.validate(item);
    if (problems.isNotEmpty) throw InvalidItemException(problems);
    final shared = await (_db.select(
      _db.items,
    )..where((i) => i.id.equals(item.id) & i.ownerId.isNotNull())).getSingleOrNull();
    if (shared != null) throw const SharedRowReadOnlyException();

    await _db
        .into(_db.items)
        .insertOnConflictUpdate(
          ItemsCompanion(
            id: Value(item.id),
            personId: Value(item.personId),
            title: Value(item.title.trim()),
            category: Value(item.category),
            docType: Value(item.docType),
            issuedOn: Value(item.issuedOn),
            expiresOn: Value(item.expiresOn),
            originalLocation: Value(item.originalLocation),
            notes: Value(item.notes),
            reminderOffsetsDays: Value(item.reminderOffsetsDays),
            status: Value(item.status),
            sharedWithFamily: Value(item.sharedWithFamily),
            updatedAt: Value(_now()),
            deletedAt: const Value(null),
            syncState: const Value(SyncState.pending),
          ),
        );
  }

  @override
  Future<void> delete(String id) async {
    final now = _now();
    await (_db.update(_db.items)..where((i) => i.id.equals(id) & i.ownerId.isNull())).write(
      ItemsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncState: const Value(SyncState.pending),
      ),
    );
  }

  static Item _toDomain(ItemRow row) => Item(
    id: row.id,
    title: row.title,
    category: row.category,
    docType: row.docType,
    personId: row.personId,
    issuedOn: row.issuedOn,
    expiresOn: row.expiresOn,
    originalLocation: row.originalLocation,
    notes: row.notes,
    reminderOffsetsDays: row.reminderOffsetsDays,
    status: row.status,
    sharedWithFamily: row.sharedWithFamily,
    ownerId: row.ownerId,
  );
}

@Riverpod(keepAlive: true)
ItemRepository itemRepository(Ref ref) => DriftItemRepository(ref.watch(appDatabaseProvider));
