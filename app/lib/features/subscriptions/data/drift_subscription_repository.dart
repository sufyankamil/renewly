import 'package:drift/drift.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/features/family/domain/shared_row_read_only.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/domain/subscription_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_subscription_repository.g.dart';

class DriftSubscriptionRepository implements SubscriptionRepository {
  new(this._db, {DateTime Function()? now}) : _now = now ?? (() => DateTime.now().toUtc());

  final AppDatabase _db;
  final DateTime Function() _now;

  @override
  Stream<List<Subscription>> watchActive() {
    final query = _db.select(_db.subscriptions)
      ..where((s) => s.deletedAt.isNull() & s.status.equalsValue(SubscriptionStatus.active))
      ..orderBy([(s) => OrderingTerm.asc(s.nextRenewalOn), (s) => OrderingTerm.asc(s.name)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<Subscription>> watchAll() {
    final query = _db.select(_db.subscriptions)..where((s) => s.deletedAt.isNull());
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<List<Subscription>> all() async {
    final query = _db.select(_db.subscriptions)
      ..where((s) => s.deletedAt.isNull() & s.ownerId.isNull());
    return (await query.get()).map(_toDomain).toList();
  }

  @override
  Stream<Subscription?> watch(String id) {
    final query = _db.select(_db.subscriptions)
      ..where((s) => s.id.equals(id) & s.deletedAt.isNull());
    return query.watchSingleOrNull().map((row) => row == null ? null : _toDomain(row));
  }

  @override
  Future<void> save(Subscription subscription) async {
    final problems = SubscriptionRules.validate(subscription);
    if (problems.isNotEmpty) throw InvalidSubscriptionException(problems);
    final shared = await (_db.select(
      _db.subscriptions,
    )..where((s) => s.id.equals(subscription.id) & s.ownerId.isNotNull())).getSingleOrNull();
    if (shared != null) throw const SharedRowReadOnlyException();

    // createdAt is left out: its default applies on insert and an update keeps it.
    await _db
        .into(_db.subscriptions)
        .insertOnConflictUpdate(
          SubscriptionsCompanion(
            id: Value(subscription.id),
            serviceKey: Value(subscription.serviceKey),
            name: Value(subscription.name.trim()),
            amountMinor: Value(subscription.amountMinor),
            currency: Value(subscription.currency),
            billingCycle: Value(subscription.billingCycle),
            cycleDays: Value(subscription.cycleDays),
            billingDay: Value(subscription.billingDay),
            nextRenewalOn: Value(subscription.nextRenewalOn),
            subscribedVia: Value(subscription.subscribedVia),
            paymentLabel: Value(subscription.paymentLabel),
            isTrial: Value(subscription.isTrial),
            trialEndsOn: Value(subscription.trialEndsOn),
            cancelUrl: Value(subscription.cancelUrl),
            cancelSteps: Value(subscription.cancelSteps),
            reminderOffsetDays: Value(subscription.reminderOffsetDays),
            status: Value(subscription.status),
            startedOn: Value(subscription.startedOn),
            sharedWithFamily: Value(subscription.sharedWithFamily),
            updatedAt: Value(_now()),
            deletedAt: const Value(null),
            syncState: const Value(SyncState.pending),
          ),
        );
  }

  @override
  Future<void> delete(String id) async {
    final now = _now();
    await (_db.update(_db.subscriptions)..where((s) => s.id.equals(id) & s.ownerId.isNull())).write(
      SubscriptionsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncState: const Value(SyncState.pending),
      ),
    );
  }

  static Subscription _toDomain(SubscriptionRow row) => Subscription(
    id: row.id,
    serviceKey: row.serviceKey,
    name: row.name,
    amountMinor: row.amountMinor,
    currency: row.currency,
    billingCycle: row.billingCycle,
    cycleDays: row.cycleDays,
    billingDay: row.billingDay,
    nextRenewalOn: row.nextRenewalOn,
    subscribedVia: row.subscribedVia,
    paymentLabel: row.paymentLabel,
    isTrial: row.isTrial,
    trialEndsOn: row.trialEndsOn,
    cancelUrl: row.cancelUrl,
    cancelSteps: row.cancelSteps,
    reminderOffsetDays: row.reminderOffsetDays,
    status: row.status,
    startedOn: row.startedOn,
    sharedWithFamily: row.sharedWithFamily,
    ownerId: row.ownerId,
  );
}

@Riverpod(keepAlive: true)
SubscriptionRepository subscriptionRepository(Ref ref) =>
    DriftSubscriptionRepository(ref.watch(appDatabaseProvider));
