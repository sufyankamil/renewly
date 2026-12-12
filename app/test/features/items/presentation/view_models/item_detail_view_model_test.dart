import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';
import 'package:renewly/features/items/presentation/view_models/item_detail_view_model.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/due_items.dart';
import '../../../../helpers/items.dart';
import '../../../../helpers/scans.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late InMemoryScanStore scans;
  final provider = itemDetailViewModelProvider('passport');

  setUp(() async {
    db = testDatabase();
    scans = InMemoryScanStore();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        todayProvider.overrideWithValue(testToday),
        scanStoreProvider.overrideWithValue(scans),
      ],
    )..listen(provider, (_, _) {});
  });

  tearDown(() => db.close());

  Future<ItemDetailState?> load() => container.read(provider.future);

  test('shows the days left until expiry', () async {
    await DriftItemRepository(db).save(doc('Passport', inDays: 40));
    final detail = await load();
    expect(detail!.item.title, 'Passport');
    expect(detail.daysLeft, 40);
  });

  test('has no days left without an expiry date, and a negative count once expired', () async {
    await DriftItemRepository(db).save(doc('Passport'));
    expect((await load())!.daysLeft, isNull);

    await DriftItemRepository(db).save(doc('Passport', inDays: -3));
    await pumpEventQueue();
    expect(container.read(provider).value!.daysLeft, -3);
  });

  test('emits null for a document that does not exist', () async {
    expect(await load(), isNull);
  });

  test('marking as renewed moves the expiry date', () async {
    await DriftItemRepository(db).save(doc('Passport', inDays: 5, issuedOn: DateTime(2017)));
    await load();
    final ok = await container.read(provider.notifier).markRenewed(DateTime(2036, 12));
    expect(ok, isTrue);
    final item = await DriftItemRepository(db).watch('passport').first;
    expect(item!.expiresOn, DateTime(2036, 12));
    expect(item.issuedOn, DateTime(2017));
  });

  test('a renewal earlier than the issue date clears the issue date', () async {
    await DriftItemRepository(db).save(doc('Passport', inDays: 5, issuedOn: DateTime(2026, 12)));
    await load();
    await container.read(provider.notifier).markRenewed(DateTime(2026, 11, 30));
    final item = await DriftItemRepository(db).watch('passport').first;
    expect(item!.issuedOn, isNull);
  });

  test('delete removes the document', () async {
    await DriftItemRepository(db).save(doc('Passport', inDays: 5));
    await load();
    expect(await container.read(provider.notifier).delete(), isTrue);
    expect(await DriftItemRepository(db).watch('passport').first, isNull);
  });

  test('has no pages without a scan', () async {
    await DriftItemRepository(db).save(doc('Passport'));
    expect((await load())!.pages, isEmpty);
  });

  test('shows the scanned pages in order', () async {
    scans.byItem['passport'] = ['/scans/passport/page-001.jpg', '/scans/passport/page-002.jpg'];
    await DriftItemRepository(db).save(doc('Passport'));
    // Pages are read when the screen opens; setUp already opened it.
    container.invalidate(provider);
    expect((await load())!.pages, scans.byItem['passport']);
  });

  test('deleting the document deletes its scan on this device', () async {
    scans.byItem
      ..['passport'] = ['/scans/passport/page-001.jpg']
      ..['visa'] = ['/scans/visa/page-001.jpg'];
    await DriftItemRepository(db).save(doc('Passport'));
    await load();

    expect(await container.read(provider.notifier).delete(), isTrue);

    expect(scans.byItem.keys, ['visa']);
  });
}
