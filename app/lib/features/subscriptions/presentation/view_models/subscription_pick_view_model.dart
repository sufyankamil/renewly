import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/features/subscriptions/domain/service_catalog.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_pick_view_model.freezed.dart';
part 'subscription_pick_view_model.g.dart';

/// What the service picker (`s-sub-pick`) shows.
@freezed
abstract class SubscriptionPickState with _$SubscriptionPickState {
  const factory({@Default('') String query, @Default([]) List<Service> services}) =
      _SubscriptionPickState;
}

/// ViewModel for the service picker (`s-sub-pick`): filters the bundled catalogue.
@riverpod
class SubscriptionPickViewModel extends _$SubscriptionPickViewModel {
  @override
  SubscriptionPickState build() => const SubscriptionPickState(services: ServiceCatalog.popular);

  void search(String query) =>
      state = SubscriptionPickState(query: query, services: ServiceCatalog.search(query));
}
