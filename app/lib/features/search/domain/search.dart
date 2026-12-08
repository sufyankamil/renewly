import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

/// The chips above the search results (`s-search`).
enum SearchFilter { all, documents, subscriptions, expired }

enum SearchHitKind { document, subscription }

/// One search result. Its `category` is set for documents only.
typedef SearchHit = ({
  SearchHitKind kind,
  String id,
  String title,
  ItemCategory? category,
  DateTime? dueOn,
  bool expired,
});

/// Offline search over documents and subscriptions (`s-search`). Pure Dart.
abstract final class Search {
  /// Finds what matches [query] and [filter].
  ///
  /// Every word of the query must appear, ignoring case, in a document's name, notes, category
  /// or where its original is kept, or in a subscription's name or payment label. An empty
  /// query finds nothing under [SearchFilter.all] and everything under the other filters, so
  /// a chip on its own lists what it names. Results come soonest date first, then A to Z.
  static List<SearchHit> run({
    required String query,
    required SearchFilter filter,
    required List<Item> items,
    required List<Subscription> subscriptions,
    required DateTime today,
    required String Function(ItemCategory) categoryLabel,
  }) {
    final words = query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty && filter == SearchFilter.all) return const [];
    bool matches(List<String?> fields) {
      final text = fields.whereType<String>().join('\n').toLowerCase();
      return words.every(text.contains);
    }

    final hits = <SearchHit>[
      if (filter != SearchFilter.subscriptions)
        for (final item in items)
          if (_expired(item.expiresOn, today) || filter != SearchFilter.expired)
            if (matches([
              item.title,
              item.notes,
              item.originalLocation,
              categoryLabel(item.category),
            ]))
              (
                kind: SearchHitKind.document,
                id: item.id,
                title: item.title,
                category: item.category,
                dueOn: item.expiresOn,
                expired: _expired(item.expiresOn, today),
              ),
      if (filter == SearchFilter.all || filter == SearchFilter.subscriptions)
        for (final sub in subscriptions)
          if (matches([sub.name, sub.paymentLabel]))
            (
              kind: SearchHitKind.subscription,
              id: sub.id,
              title: sub.name,
              category: null,
              dueOn: sub.isTrial ? (sub.trialEndsOn ?? sub.nextRenewalOn) : sub.nextRenewalOn,
              expired: false,
            ),
    ];
    return hits..sort(_byDateThenTitle);
  }

  static bool _expired(DateTime? expiresOn, DateTime today) =>
      expiresOn != null && daysBetween(today, expiresOn) < 0;

  static int _byDateThenTitle(SearchHit a, SearchHit b) {
    final ad = a.dueOn;
    final bd = b.dueOn;
    if (ad != null && bd != null && ad != bd) return ad.compareTo(bd);
    if (ad == null && bd != null) return 1;
    if (ad != null && bd == null) return -1;
    final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
    return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
  }
}
