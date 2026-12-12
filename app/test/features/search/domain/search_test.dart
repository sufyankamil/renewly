import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/search/domain/search.dart';

import '../../../helpers/due_items.dart';
import '../../../helpers/items.dart';

void main() {
  final items = [
    doc('Passport', inDays: 200, notes: 'Renew at the embassy'),
    doc('Car insurance', inDays: 20, category: ItemCategory.insurance),
    doc('Old visa', inDays: -5, originalLocation: 'Blue folder'),
    doc('Laptop receipt', category: ItemCategory.warranty),
  ];
  final subscriptions = [
    subscriptionDue('Netflix', inDays: 3, paymentLabel: 'Visa ending 4821'),
    subscriptionDue('Spotify', inDays: 9),
  ];

  List<String> titles(String query, [SearchFilter filter = SearchFilter.all]) => Search.run(
    query: query,
    filter: filter,
    items: items,
    subscriptions: subscriptions,
    today: testToday,
    categoryLabel: (c) => c == ItemCategory.warranty ? 'Warranties & receipts' : c.wire,
  ).map((hit) => hit.title).toList();

  test('finds nothing until something is typed', () {
    expect(titles(''), isEmpty);
    expect(titles('   '), isEmpty);
  });

  test('matches names, notes, where the original is, and categories, ignoring case', () {
    expect(titles('passport'), ['Passport']);
    expect(titles('EMBASSY'), ['Passport']);
    expect(titles('blue folder'), ['Old visa']);
    expect(titles('warranties'), ['Laptop receipt']);
    expect(titles('insurance'), ['Car insurance']);
  });

  test('needs every word to match', () {
    expect(titles('car insurance'), ['Car insurance']);
    expect(titles('car passport'), isEmpty);
  });

  test('searches subscriptions by name and payment label, soonest first', () {
    expect(titles('visa'), ['Old visa', 'Netflix']);
  });

  test('filters by kind and lists everything of that kind when nothing is typed', () {
    expect(titles('', SearchFilter.documents), [
      'Old visa',
      'Car insurance',
      'Passport',
      'Laptop receipt',
    ]);
    expect(titles('', SearchFilter.subscriptions), ['Netflix', 'Spotify']);
    expect(titles('', SearchFilter.expired), ['Old visa']);
    expect(titles('visa', SearchFilter.subscriptions), ['Netflix']);
  });

  test('marks expired documents', () {
    final hits = Search.run(
      query: 'visa',
      filter: SearchFilter.documents,
      items: items,
      subscriptions: subscriptions,
      today: testToday,
      categoryLabel: (c) => c.wire,
    );
    expect(hits.single.expired, isTrue);
    expect(hits.single.kind, SearchHitKind.document);
  });

  group('scan text (#75)', () {
    final scanned = doc('Warranty', category: ItemCategory.warranty, inDays: 300);
    final texts = {scanned.id: 'SAMSUNG\nWARRANTY CARD\nQLED 4K Smart TV\nSharaf DG, Dubai Mall'};

    List<SearchHit> run(String query, [SearchFilter filter = SearchFilter.all]) => Search.run(
      query: query,
      filter: filter,
      items: [...items, scanned],
      subscriptions: subscriptions,
      today: testToday,
      categoryLabel: (c) => c.wire,
      scanTexts: texts,
    );

    test('finds a document by words only on its scan, and says so', () {
      final hit = run('samsung tv').single;
      expect(hit.title, 'Warranty');
      expect(hit.onScan, isTrue);
    });

    test('words can be split between the details and the scan', () {
      final hit = run('warranty dubai').single;
      expect(hit.title, 'Warranty');
      expect(hit.onScan, isTrue, reason: 'it took the scan to match every word');
    });

    test('a match on the details is not marked as found on the scan', () {
      expect(run('warranty').map((hit) => hit.onScan), everyElement(isFalse));
      expect(run('passport').single.onScan, isFalse);
    });

    test('a chip on its own lists documents without marking them', () {
      expect(run('', SearchFilter.documents).where((hit) => hit.onScan), isEmpty);
    });

    test('documents without a scan and subscriptions never match on scan text', () {
      expect(run('sharaf').map((hit) => hit.title), ['Warranty']);
      expect(run('samsung', SearchFilter.subscriptions), isEmpty);
    });
  });
}
