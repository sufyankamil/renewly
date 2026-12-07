import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/subscriptions/domain/service_catalog.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_pick_view_model.dart';

void main() {
  test('starts with the whole catalogue and filters as the user types', () {
    final container = ProviderContainer.test()
      ..listen(subscriptionPickViewModelProvider, (_, _) {});

    expect(container.read(subscriptionPickViewModelProvider).services, ServiceCatalog.popular);

    container.read(subscriptionPickViewModelProvider.notifier).search('spot');
    final state = container.read(subscriptionPickViewModelProvider);

    expect(state.query, 'spot');
    expect(state.services.map((s) => s.name), ['Spotify']);
  });
}
