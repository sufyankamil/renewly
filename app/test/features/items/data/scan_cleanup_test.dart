import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';
import 'package:renewly/features/items/data/scan_cleanup.dart';
import 'package:renewly/features/items/domain/item.dart';

import '../../../helpers/database.dart';
import '../../../helpers/items.dart';
import '../../../helpers/scans.dart';

void main() {
  test('removes scans whose document is deleted or was never saved', () async {
    final db = testDatabase();
    addTearDown(db.close);
    final store = InMemoryScanStore();
    final container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        scanStoreProvider.overrideWithValue(store),
      ],
    );
    final repository = DriftItemRepository(db);
    await repository.save(doc('Passport'));
    await repository.save(doc('Old warranty').copyWith(status: ItemStatus.archived));
    await repository.save(doc('Visa'));
    await repository.delete('visa');
    store.byItem
      ..['passport'] = ['p1']
      ..['old-warranty'] = ['w1']
      ..['visa'] = ['v1']
      ..['never-saved'] = ['n1'];

    await container.read(scanCleanupProvider.notifier).run();

    expect(store.byItem.keys, unorderedEquals(['passport', 'old-warranty']));
  });
}
