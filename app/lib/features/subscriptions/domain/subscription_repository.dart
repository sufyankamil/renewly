import 'package:renewly/features/family/domain/shared_row_read_only.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

abstract interface class SubscriptionRepository {
  /// Active, non-deleted subscriptions, soonest renewal first. Emits again on every change.
  Stream<List<Subscription>> watchActive();

  /// Every non-deleted subscription, cancelled ones included, in no particular order. Emits
  /// again on every change.
  Stream<List<Subscription>> watchAll();

  /// The user's own subscriptions that aren't deleted, cancelled ones included (for Export,
  /// issue #74). Subscriptions other family members shared are left out.
  Future<List<Subscription>> all();

  /// One subscription, or null if it doesn't exist or was deleted.
  Stream<Subscription?> watch(String id);

  /// Inserts or updates. Throws [InvalidSubscriptionException] if the rules aren't met, and
  /// [SharedRowReadOnlyException] for a subscription another family member shared.
  Future<void> save(Subscription subscription);

  /// Soft delete, so the deletion syncs to other devices. Does nothing to a subscription
  /// another family member shared.
  Future<void> delete(String id);
}
