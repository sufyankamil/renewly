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

  group('relevance (#98)', () {
    final pool = [
      doc('Indian passport', inDays: 40),
      doc('Passport', inDays: 200),
      doc('Car papers', inDays: 10, notes: 'Keep with the passport copy'),
      doc('Expired passport', inDays: -30),
      doc('Warranty', category: ItemCategory.warranty, inDays: 300),
    ];
    final scans = {'warranty': 'Bought with passport no. AB1234567 at Sharaf DG on 12/03/2026'};

    List<SearchHit> run(String query) => Search.run(
      query: query,
      filter: SearchFilter.all,
      items: pool,
      subscriptions: const [],
      today: testToday,
      categoryLabel: (c) => c.wire,
      scanTexts: scans,
    );

    test('the name beats the details, which beat the scan; the whole name comes first', () {
      expect(run('passport').map((hit) => hit.title), [
        'Passport',
        'Indian passport',
        'Expired passport',
        'Car papers',
        'Warranty',
      ]);
    });

    test('the start of the name beats the start of a word, which beats anywhere', () {
      final titles = run('pa').map((hit) => hit.title).toList();
      expect(titles.indexOf('Passport'), lessThan(titles.indexOf('Indian passport')));
      expect(titles.indexOf('Car papers'), lessThan(titles.indexOf('Indian passport')));
    });

    test('ties go to what is still active, then the soonest date', () {
      final titles = run('passport').map((hit) => hit.title).toList();
      expect(titles.indexOf('Indian passport'), lessThan(titles.indexOf('Expired passport')));
    });

    test('the top result is the best match only when it clearly beats the next', () {
      final hits = run('passport');
      expect(hits.first.best, isTrue, reason: 'only it starts with what was typed');
      expect(hits.skip(1).where((hit) => hit.best), isEmpty);

      // Every match is inside a name, none at its start: nothing stands out.
      expect(run('port').where((hit) => hit.best), isEmpty);
      // One result has nothing to beat.
      expect(run('sharaf').single.best, isFalse);
    });

    test('marks the matched letters in the name, preferring the start of a word', () {
      final hit = run('passport').firstWhere((hit) => hit.title == 'Indian passport');
      expect(hit.titleMatches, [(start: 7, end: 15)]);
      final both = run('car pap').single;
      expect(both.titleMatches, [(start: 0, end: 3), (start: 4, end: 7)]);
    });

    test('a scan match shows an excerpt with numbers hidden', () {
      final hit = run('sharaf').single;
      expect(hit.onScan, isTrue);
      expect(hit.excerpt, isNot(contains('1234567')));
      expect(hit.excerpt, isNot(contains('2026')));
      expect(hit.excerpt, contains('•••'));
      expect(hit.excerpt, contains('Sharaf'));
      final match = hit.excerptMatches.single;
      expect(hit.excerpt!.substring(match.start, match.end), 'Sharaf');
    });

    test('one character does not search the scans', () {
      // "g" is only on the warranty's scan ("Bought", "DG").
      expect(run('g'), isEmpty);
      expect(run('dg').map((hit) => hit.title), ['Warranty']);
    });
  });
}
