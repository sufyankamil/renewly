import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_edit_view_model.g.dart';

/// Loads the subscription that the edit screen (`s-sub-form` in edit mode) starts from.
///
/// It reads the saved values once, so a change from elsewhere (a renewal rolling forward,
/// sync) doesn't overwrite what the user is typing. The form itself is
/// `SubscriptionFormViewModel`. Null means the subscription doesn't exist.
@riverpod
class SubscriptionEditViewModel extends _$SubscriptionEditViewModel {
  @override
  Future<Subscription?> build(String id) =>
      ref.watch(subscriptionRepositoryProvider).watch(id).first;
}
