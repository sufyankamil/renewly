import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/search/domain/search.dart';
import 'package:renewly/features/search/presentation/view_models/search_view_model.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/due_items.dart';
import '../../../../helpers/items.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = testDatabase();
    await DriftItemRepository(db).save(doc('Passport', inDays: 20));
    await DriftSubscriptionRepository(db).save(subscriptionDue('Netflix', inDays: 3));
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        todayProvider.overrideWithValue(testToday),
      ],
    )..listen(searchViewModelProvider, (_, _) {});
  });

  tearDown(() => db.close());

  test('starts idle', () async {
    final state = await container.read(searchViewModelProvider.future);
    expect(state.isIdle, isTrue);
    expect(state.hits, isEmpty);
  });

  test('searches as the user types, with category names in their language', () async {
    await container.read(searchViewModelProvider.future);
    container
        .read(searchViewModelProvider.notifier)
        .search('identity', categoryLabel: (c) => c.wire);
    expect(container.read(searchViewModelProvider).value!.hits.single.title, 'Passport');

    container.read(searchViewModelProvider.notifier).search('net', categoryLabel: (c) => c.wire);
    expect(container.read(searchViewModelProvider).value!.hits.single.title, 'Netflix');
  });

  test('a chip on its own lists what it names', () async {
    await container.read(searchViewModelProvider.future);
    container.read(searchViewModelProvider.notifier).setFilter(SearchFilter.subscriptions);
    final state = container.read(searchViewModelProvider).value!;
    expect(state.isIdle, isFalse);
    expect(state.hits.map((h) => h.title), ['Netflix']);
  });
}
