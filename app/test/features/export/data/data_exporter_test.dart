import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/features/export/data/data_exporter.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

import '../../../helpers/database.dart';

void main() {
  late AppDatabase db;
  late Directory work;
  late DriftItemRepository items;
  late DriftSubscriptionRepository subscriptions;

  setUp(() {
    db = testDatabase();
    work = Directory.systemTemp.createTempSync('export_test');
    items = DriftItemRepository(db);
    subscriptions = DriftSubscriptionRepository(db);
  });

  tearDown(() async {
    await db.close();
    work.deleteSync(recursive: true);
  });

  Map<String, String> unzip(File file) => {
    for (final entry in ZipDecoder().decodeBytes(file.readAsBytesSync()))
      entry.name: utf8.decode(entry.content as List<int>),
  };

  test('writes one CSV per kind into a dated zip, leaving deleted rows out', () async {
    await items.save(Item(id: 'passport', title: 'Passport', expiresOn: DateTime(2027, 4, 26)));
    await items.save(const Item(id: 'old', title: 'Old visa', status: ItemStatus.archived));
    await items.save(const Item(id: 'gone', title: 'Deleted one'));
    await items.delete('gone');
    await subscriptions.save(
      Subscription(
        id: 'netflix',
        name: 'Netflix',
        amountMinor: 5600,
        currency: 'AED',
        nextRenewalOn: DateTime(2026, 12, 20),
      ),
    );

    final exporter = DataExporter(
      items: items,
      subscriptions: subscriptions,
      work: () async => work,
    );
    final file = await exporter.export(today: DateTime(2026, 12, 12));

    expect(file.path, endsWith('renewly-export-2026-12-12.zip'));
    final files = unzip(file);
    expect(files.keys, unorderedEquals(['documents.csv', 'subscriptions.csv']));
    expect(files['documents.csv'], contains('Passport'));
    expect(files['documents.csv'], contains('Old visa'), reason: 'archived documents too');
    expect(files['documents.csv'], isNot(contains('Deleted one')));
    expect(files['subscriptions.csv'], contains('Netflix,56.00,AED'));
  });

  test('a second export replaces the first', () async {
    final exporter = DataExporter(
      items: items,
      subscriptions: subscriptions,
      work: () async => work,
    );

    await exporter.export(today: DateTime(2026, 12, 11));
    final second = await exporter.export(today: DateTime(2026, 12, 12));

    expect(second.parent.listSync().map((f) => f.path.split('/').last), [
      'renewly-export-2026-12-12.zip',
    ]);
  });
}
