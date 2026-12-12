import 'package:renewly/core/utils/due_date.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

/// The chips above the search results (`s-search`).
enum SearchFilter { all, documents, subscriptions, expired }

enum SearchHitKind { document, subscription }

/// Where a result matched, best first. A result's match is its weakest word's.
enum SearchMatch { title, details, scan }

/// Characters `start` (inclusive) to `end` (exclusive) of a text: a match to show in bold.
typedef SearchRange = ({int start, int end});

/// One search result. Its `category` is set for documents only. `onScan` is true for a
/// document found only through the text read from its scan; `excerpt` then shows the scan text
/// around the match, with number-like text hidden. `titleMatches` and `excerptMatches` are the
/// characters to show in bold (`SearchRange`). `best` marks the one result that clearly beats the rest.
typedef SearchHit = ({
  SearchHitKind kind,
  String id,
  String title,
  ItemCategory? category,
  DateTime? dueOn,
  bool expired,
  bool onScan,
  List<SearchRange> titleMatches,
  String? excerpt,
  List<SearchRange> excerptMatches,
  bool best,
});

/// Offline search over documents and subscriptions (`s-search`). Pure Dart.
abstract final class Search {
  /// Scan text is searched only from this many characters: one letter is on every scan.
  static const minScanQuery = 2;

  /// Characters of scan text kept on each side of the match in an excerpt.
  static const excerptContext = 28;

  /// Finds what matches [query] and [filter], most relevant first (#98).
  ///
  /// Every word of the query must appear, ignoring case, in a document's name, notes, category
  /// or where its original is kept, or in a subscription's name or payment label. An empty
  /// query finds nothing under [SearchFilter.all] and everything under the other filters, so
  /// a chip on its own lists what it names, soonest date first.
  ///
  /// A document also matches on the text read from its scan, from [scanTexts] by item id
  /// (#75), once the query has [minScanQuery] characters. That text was redacted before it was
  /// kept and stays on the device.
  ///
  /// Relevance: a match in the name beats one in the other details, which beats one on the
  /// scan; within a field, the whole name beats its start, which beats the start of a word,
  /// which beats anywhere. Ties go to what's still active, then the soonest date, then A to Z.
  static List<SearchHit> run({
    required String query,
    required SearchFilter filter,
    required List<Item> items,
    required List<Subscription> subscriptions,
    required DateTime today,
    required String Function(ItemCategory) categoryLabel,
    Map<String, String> scanTexts = const {},
  }) {
    final phrase = query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final words = phrase.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty && filter == SearchFilter.all) return const [];
    final searchScans = phrase.length >= minScanQuery;

    final scored = <_Scored>[];

    void add({
      required SearchHitKind kind,
      required String id,
      required String title,
      required List<String?> details,
      required DateTime? dueOn,
      required bool expired,
      required bool active,
      ItemCategory? category,
      String? scan,
    }) {
      final score = _score(
        phrase,
        words,
        title,
        details.whereType<String>().toList(),
        searchScans ? scan : null,
      );
      if (score == null) return;
      final onScan = score.match == SearchMatch.scan;
      final excerpt = onScan ? _excerpt(scan!, words) : null;
      scored.add(
        _Scored(
          hit: (
            kind: kind,
            id: id,
            title: title,
            category: category,
            dueOn: dueOn,
            expired: expired,
            onScan: onScan,
            titleMatches: _ranges(title, words),
            excerpt: excerpt,
            excerptMatches: excerpt == null ? const [] : _ranges(excerpt, words),
            best: false,
          ),
          points: score.points,
          match: score.match,
          titleStarts: phrase.isNotEmpty && title.toLowerCase().startsWith(phrase),
          // A chip on its own lists by date only, expired documents included.
          active: active || words.isEmpty,
        ),
      );
    }

    if (filter != SearchFilter.subscriptions) {
      for (final item in items) {
        final expired = _expired(item.expiresOn, today);
        if (filter == SearchFilter.expired && !expired) continue;
        add(
          kind: SearchHitKind.document,
          id: item.id,
          title: item.title,
          category: item.category,
          details: [item.notes, item.originalLocation, categoryLabel(item.category)],
          scan: scanTexts[item.id],
          dueOn: item.expiresOn,
          expired: expired,
          active: !expired,
        );
      }
    }
    if (filter == SearchFilter.all || filter == SearchFilter.subscriptions) {
      for (final sub in subscriptions) {
        add(
          kind: SearchHitKind.subscription,
          id: sub.id,
          title: sub.name,
          details: [sub.paymentLabel],
          dueOn: sub.isTrial ? (sub.trialEndsOn ?? sub.nextRenewalOn) : sub.nextRenewalOn,
          expired: false,
          active: sub.status == SubscriptionStatus.active,
        );
      }
    }

    scored.sort(_byRelevance);
    final hits = [for (final s in scored) s.hit];
    if (words.isNotEmpty && scored.length >= 2 && _clearlyBest(scored[0], scored[1])) {
      final top = hits.first;
      hits[0] = (
        kind: top.kind,
        id: top.id,
        title: top.title,
        category: top.category,
        dueOn: top.dueOn,
        expired: top.expired,
        onScan: top.onScan,
        titleMatches: top.titleMatches,
        excerpt: top.excerpt,
        excerptMatches: top.excerptMatches,
        best: true,
      );
    }
    return hits;
  }

  // The top result is marked only when it matched somewhere better than the next one, or both
  // matched the name but only the top one starts with what was typed.
  static bool _clearlyBest(_Scored top, _Scored next) =>
      top.match.index < next.match.index ||
      (top.match == SearchMatch.title &&
          next.match == SearchMatch.title &&
          top.titleStarts &&
          !next.titleStarts);

  /// Null when a word matches nowhere. With no words, everything matches equally.
  static ({int points, SearchMatch match})? _score(
    String phrase,
    List<String> words,
    String title,
    List<String> details,
    String? scan,
  ) {
    if (words.isEmpty) return (points: 0, match: SearchMatch.title);
    final lowTitle = title.toLowerCase();
    final lowDetails = details.join('\n').toLowerCase();
    final lowScan = scan?.toLowerCase();
    var points = 0;
    var match = SearchMatch.title;
    for (final word in words) {
      int wordPoints;
      SearchMatch where;
      if (_place(lowTitle, word) case final place?) {
        (wordPoints, where) = (300 + place, SearchMatch.title);
      } else if (_place(lowDetails, word) case final place?) {
        (wordPoints, where) = (100 + place, SearchMatch.details);
      } else if (_place(lowScan ?? '', word) case final place? when lowScan != null) {
        (wordPoints, where) = (10 + place, SearchMatch.scan);
      } else {
        return null;
      }
      points += wordPoints;
      if (where.index > match.index) match = where;
    }
    if (lowTitle == phrase) {
      points += 1000;
    } else if (lowTitle.startsWith(phrase)) {
      points += 500;
    }
    return (points: points, match: match);
  }

  /// How well [word] sits in [text]: 50 at the start of a word, 0 anywhere else, null if not
  /// there at all.
  static int? _place(String text, String word) {
    var at = text.indexOf(word);
    if (at < 0) return null;
    while (at >= 0) {
      if (at == 0 || !_isLetterOrDigit(text.codeUnitAt(at - 1))) return 50;
      at = text.indexOf(word, at + 1);
    }
    return 0;
  }

  static bool _isLetterOrDigit(int unit) {
    final char = String.fromCharCode(unit);
    return char.toLowerCase() != char.toUpperCase() || (unit >= 48 && unit <= 57);
  }

  /// The first place each word appears in [text], preferring the start of a word, merged where
  /// they overlap. Empty when lower-casing changes the text's length (some scripts), so the
  /// ranges never point at the wrong letters.
  static List<SearchRange> _ranges(String text, List<String> words) {
    final low = text.toLowerCase();
    if (low.length != text.length || words.isEmpty) return const [];
    final ranges = <SearchRange>[];
    for (final word in words) {
      var at = low.indexOf(word);
      if (at < 0) continue;
      var pick = at;
      while (at >= 0) {
        if (at == 0 || !_isLetterOrDigit(low.codeUnitAt(at - 1))) {
          pick = at;
          break;
        }
        at = low.indexOf(word, at + 1);
      }
      ranges.add((start: pick, end: pick + word.length));
    }
    ranges.sort((a, b) => a.start.compareTo(b.start));
    final merged = <SearchRange>[];
    for (final r in ranges) {
      if (merged.isNotEmpty && r.start <= merged.last.end) {
        final last = merged.removeLast();
        merged.add((start: last.start, end: r.end > last.end ? r.end : last.end));
      } else {
        merged.add(r);
      }
    }
    return merged;
  }

  /// The scan text around the first word's match, on one line, cut at word boundaries. Any
  /// word with 3 or more digits (a document or card number, a date) shows as "•••", so a
  /// number never appears on screen.
  static String _excerpt(String scan, List<String> words) {
    final flat = scan.replaceAll(RegExp(r'\s+'), ' ').trim();
    final low = flat.toLowerCase();
    var at = -1;
    for (final word in words) {
      at = low.indexOf(word);
      if (at >= 0) break;
    }
    if (at < 0) at = 0;
    var start = at - excerptContext;
    var end = at + (words.isEmpty ? 0 : words.first.length) + excerptContext;
    if (start <= 0) {
      start = 0;
    } else {
      final space = flat.indexOf(' ', start);
      start = space >= 0 && space < at ? space + 1 : start;
    }
    if (end >= flat.length) {
      end = flat.length;
    } else {
      final space = flat.lastIndexOf(' ', end);
      end = space > at ? space : end;
    }
    final masked = flat
        .substring(start, end)
        .split(' ')
        .map((w) => RegExp(r'\d').allMatches(w).length >= 3 ? '•••' : w)
        .join(' ');
    return '${start > 0 ? '…' : ''}$masked${end < flat.length ? '…' : ''}';
  }

  static bool _expired(DateTime? expiresOn, DateTime today) =>
      expiresOn != null && daysBetween(today, expiresOn) < 0;

  static int _byRelevance(_Scored a, _Scored b) {
    if (a.points != b.points) return b.points.compareTo(a.points);
    if (a.active != b.active) return a.active ? -1 : 1;
    final ad = a.hit.dueOn;
    final bd = b.hit.dueOn;
    if (ad != null && bd != null && ad != bd) return ad.compareTo(bd);
    if (ad == null && bd != null) return 1;
    if (ad != null && bd == null) return -1;
    final byTitle = a.hit.title.toLowerCase().compareTo(b.hit.title.toLowerCase());
    return byTitle != 0 ? byTitle : a.hit.id.compareTo(b.hit.id);
  }
}

class _Scored {
  const new({
    required this.hit,
    required this.points,
    required this.match,
    required this.titleStarts,
    required this.active,
  });

  final SearchHit hit;
  final int points;
  final SearchMatch match;
  final bool titleStarts;
  final bool active;
}
