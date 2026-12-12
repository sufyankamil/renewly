import 'package:renewly/features/items/domain/item.dart';

/// What kind of document a scan looks like. Its name in the user's language is the suggested
/// document name, so the name never contains anything copied from the scan.
enum DocumentKind {
  passport(ItemCategory.identity),
  emiratesId(ItemCategory.identity),
  nationalId(ItemCategory.identity),
  drivingLicence(ItemCategory.identity),
  residencePermit(ItemCategory.identity),
  visa(ItemCategory.identity),
  vehicleRegistration(ItemCategory.vehicle),
  insurancePolicy(ItemCategory.insurance),
  healthCard(ItemCategory.health),
  warranty(ItemCategory.warranty),
  receipt(ItemCategory.warranty),
  tenancyContract(ItemCategory.home);

  new(this.category);

  final ItemCategory category;
}

/// A value read from a scan, and how sure the reading is, from 0 to 1.
final class ScanGuess<T> {
  const new(this.value, this.confidence);

  final T value;
  final double confidence;

  /// Sure enough to fill the field in. Anything less is left blank for the user.
  bool get confident => confidence >= ScanReading.threshold;

  @override
  String toString() => 'ScanGuess($value, $confidence)';
}

/// The details read from a scan's text (issue #62). Every field is a guess; the review form
/// fills in only the [ScanGuess.confident] ones and highlights the rest.
final class ScanReading {
  const new({this.kind, this.issuedOn, this.expiresOn});

  /// Guesses at or above this fill a field.
  static const threshold = 0.5;

  static const empty = ScanReading();

  final ScanGuess<DocumentKind>? kind;
  final ScanGuess<DateTime>? issuedOn;
  final ScanGuess<DateTime>? expiresOn;

  ScanGuess<ItemCategory>? get category {
    final guess = kind;
    return guess == null ? null : ScanGuess(guess.value.category, guess.confidence);
  }

  bool get isEmpty =>
      !(kind?.confident ?? false) &&
      !(issuedOn?.confident ?? false) &&
      !(expiresOn?.confident ?? false);
}

/// Reads document details from text recognised on a scan. Pure Dart and offline: dates,
/// and the kind of document from its wording. It never returns text copied from the scan,
/// so a document or ID number can't reach a field.
abstract final class ScanReader {
  static ScanReading read(String text, {required DateTime today}) {
    final upper = text.toUpperCase();
    final kind = _kind(upper);
    final (issued, expires) = _dates(upper, today: today, kind: kind?.value);
    return ScanReading(kind: kind, issuedOn: issued, expiresOn: expires);
  }

  // ---------------------------------------------------------------------------------------
  // Kind of document

  /// Wording that suggests each kind, with a weight: 3 names the document, 2 is typical of
  /// it, 1 is a weak hint (a receipt also says "VISA" when paid by card).
  static final _kindHints = <DocumentKind, List<(RegExp, int)>>{
    DocumentKind.passport: [(_w('PASSPORT|PASSEPORT|PASAPORTE'), 3), (_l('P<[A-Z]{3}'), 3)],
    DocumentKind.emiratesId: [(_w('EMIRATES ID|EMIRATES IDENTITY'), 3)],
    DocumentKind.nationalId: [(_w('NATIONAL ID(?:ENTITY)?|IDENTITY CARD|ID CARD'), 2)],
    DocumentKind.drivingLicence: [
      (_w("DRIVING LICEN[CS]E|DRIVER'?S LICEN[CS]E|DRIVING PERMIT"), 3),
    ],
    DocumentKind.residencePermit: [(_w('RESIDENCE PERMIT|RESIDENT PERMIT'), 3)],
    DocumentKind.visa: [(_w('VISA'), 1), (_w('ENTRY PERMIT|RESIDENCE VISA'), 3)],
    DocumentKind.vehicleRegistration: [
      (_w('VEHICLE REGISTRATION|MULKIYA|REGISTRATION CARD'), 3),
      (_w('CHASSIS|PLATE NO'), 2),
    ],
    DocumentKind.insurancePolicy: [
      (_w('INSURANCE POLICY|POLICY SCHEDULE|CERTIFICATE OF INSURANCE'), 3),
      (_w('INSURANCE'), 2),
      (_w('POLICY|PREMIUM|INSURED'), 1),
    ],
    DocumentKind.healthCard: [(_w('HEALTH CARD|MEDICAL CARD|HEALTH INSURANCE CARD'), 3)],
    DocumentKind.warranty: [(_w('WARRANTY'), 3), (_w('GUARANTEE'), 2)],
    DocumentKind.receipt: [
      (_w('TAX INVOICE|RECEIPT'), 3),
      (_w('INVOICE'), 2),
      (_w('TOTAL|VAT'), 1),
    ],
    DocumentKind.tenancyContract: [(_w('TENANCY CONTRACT|EJARI'), 3), (_w('TENANCY|LEASE'), 2)],
  };

  static ScanGuess<DocumentKind>? _kind(String upper) {
    final scores = <DocumentKind, int>{};
    for (final MapEntry(key: kind, value: hints) in _kindHints.entries) {
      var score = 0;
      for (final (pattern, weight) in hints) {
        if (pattern.hasMatch(upper)) score += weight;
      }
      if (score > 0) scores[kind] = score;
    }
    // A receipt that mentions a warranty is the warranty's proof: keep it as a warranty.
    if ((scores[DocumentKind.warranty] ?? 0) >= 3) scores.remove(DocumentKind.receipt);
    // "Emirates ID" also says "Identity Card": the more specific one wins.
    if (scores.containsKey(DocumentKind.emiratesId)) scores.remove(DocumentKind.nationalId);
    if (scores.isEmpty) return null;

    final ranked = scores.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final best = ranked.first;
    final second = ranked.length > 1 ? ranked[1].value : 0;
    if (best.value < 2) return ScanGuess(best.key, 0.3);
    final confidence = best.value >= 3 && best.value >= second * 2
        ? 0.9
        : best.value > second
        ? 0.6
        : 0.3;
    return ScanGuess(best.key, confidence);
  }

  /// Whole words or phrases, so "VISA" doesn't match "ADVISABLE".
  static RegExp _w(String alternatives) => RegExp('(?<![A-Z])(?:$alternatives)(?![A-Z])');

  /// At the start of a line.
  static RegExp _l(String pattern) => RegExp('^$pattern', multiLine: true);

  // ---------------------------------------------------------------------------------------
  // Dates

  static const _months = {
    'JAN': 1, 'FEB': 2, 'MAR': 3, 'APR': 4, 'MAY': 5, 'JUN': 6, //
    'JUL': 7, 'AUG': 8, 'SEP': 9, 'OCT': 10, 'NOV': 11, 'DEC': 12,
  };
  static const _month = r'(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)[A-Z]*\.?';

  // 26 APR 2027, 26-Apr-27, 26 APR/AVR 2027 (bilingual passports).
  static final _dayMonthYear = RegExp(
    r'(?<!\d)(\d{1,2})[ ./-]*' + _month + r'(?:\s*/\s*[A-Z]{3,4}\.?)?[ ./,-]*(\d{4}|\d{2})(?!\d)',
  );
  // April 26, 2027.
  static final _monthDayYear = RegExp(_month + r' (\d{1,2}),? (\d{4})(?!\d)');
  // 2027-04-26.
  static final _iso = RegExp(r'(?<!\d)(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})(?!\d)');
  // 26/04/2027, or 04/26/2027 when the day can't be first.
  static final _numeric = RegExp(r'(?<!\d)(\d{1,2})[-/.](\d{1,2})[-/.](\d{4})(?!\d)');

  static final _expiryLabel = RegExp(
    r'EXPIR|EXP\b|EXP\.|VALID\s*(?:UNTIL|TILL|THRU|THROUGH|UP\s*TO|TO)|VALIDITY|'
    r'WARRANTY\s*(?:UNTIL|END|PERIOD)|RENEWAL|END\s*DATE|DUE\s*DATE',
  );
  static final _issueLabel = RegExp(
    r'ISSUE|PURCHASE|INVOICE\s*DATE|BILL\s*DATE|START\s*DATE|EFFECTIVE|DATE\s*OF\s*SALE|'
    r'VALID\s*FROM|REGISTRATION\s*DATE',
  );
  static final _birthLabel = RegExp(r'BIRTH|\bDOB\b|D\.O\.B');

  static (ScanGuess<DateTime>?, ScanGuess<DateTime>?) _dates(
    String upper, {
    required DateTime today,
    required DocumentKind? kind,
  }) {
    final found = _findDates(upper, today);
    final expiries = <_FoundDate>[];
    final issues = <_FoundDate>[];
    final unlabelled = <_FoundDate>[];
    for (final date in found) {
      final label = date.label;
      if (_birthLabel.hasMatch(label)) continue;
      // An issue label and an expiry label in one context: the nearer one wins.
      final expiryAt = _lastMatch(_expiryLabel, label);
      final issueAt = _lastMatch(_issueLabel, label);
      if (expiryAt > issueAt) {
        expiries.add(date);
      } else if (issueAt > expiryAt) {
        issues.add(date);
      } else {
        unlabelled.add(date);
      }
    }

    ScanGuess<DateTime>? labelled(List<_FoundDate> dates, {required bool latest}) {
      if (dates.isEmpty) return null;
      dates.sort((a, b) => a.date.compareTo(b.date));
      final pick = latest ? dates.last : dates.first;
      return ScanGuess(pick.date, pick.ambiguous ? 0.7 : 0.9);
    }

    var expires = labelled(expiries, latest: true);
    var issued = labelled(issues, latest: false);

    // No labels: a lone date in the future is probably the expiry, and a lone date in the past
    // the issue (or purchase) date. Less sure, and not at all when there are several.
    final todayDate = DateTime(today.year, today.month, today.day);
    final future = [
      for (final d in unlabelled)
        if (d.date.isAfter(todayDate)) d,
    ];
    final past = [
      for (final d in unlabelled)
        if (!d.date.isAfter(todayDate)) d,
    ];
    if (expires == null && future.isNotEmpty) {
      future.sort((a, b) => a.date.compareTo(b.date));
      expires = ScanGuess(future.last.date, future.length == 1 ? 0.55 : 0.3);
    }
    if (issued == null && past.isNotEmpty) {
      past.sort((a, b) => a.date.compareTo(b.date));
      final proofOfPurchase = kind == DocumentKind.receipt || kind == DocumentKind.warranty;
      issued = ScanGuess(past.first.date, past.length == 1 && proofOfPurchase ? 0.55 : 0.35);
    }

    // The form refuses an issue date after the expiry date: keep the surer of the two.
    if (issued != null && expires != null && issued.value.isAfter(expires.value)) {
      if (issued.confidence > expires.confidence) {
        expires = null;
      } else {
        issued = null;
      }
    }
    return (issued, expires);
  }

  static int _lastMatch(RegExp pattern, String text) {
    var at = -1;
    for (final match in pattern.allMatches(text)) {
      at = match.end;
    }
    return at;
  }

  static List<_FoundDate> _findDates(String upper, DateTime today) {
    final lines = upper.split('\n');
    final results = <_FoundDate>[];
    for (var i = 0; i < lines.length; i++) {
      // Spaces stand in for matched dates, so a shorter pattern can't match inside them.
      var line = lines[i];
      void take(RegExp pattern, ({DateTime? date, bool ambiguous}) Function(Match) parse) {
        for (final match in pattern.allMatches(line).toList()) {
          final parsed = parse(match);
          final date = parsed.date;
          if (date != null && date.year >= 1950 && date.year <= today.year + 50) {
            results.add(
              _FoundDate(
                date,
                ambiguous: parsed.ambiguous,
                label: _labelBefore(lines, i, match.start),
              ),
            );
          }
        }
        line = line.replaceAllMapped(pattern, (m) => ' ' * m[0]!.length);
      }

      take(_dayMonthYear, (m) {
        final year = _year(m[3]!, today);
        return (date: _date(year, _months[m[2]]!, int.parse(m[1]!)), ambiguous: false);
      });
      take(_monthDayYear, (m) {
        return (date: _date(int.parse(m[3]!), _months[m[1]]!, int.parse(m[2]!)), ambiguous: false);
      });
      take(_iso, (m) {
        return (
          date: _date(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!)),
          ambiguous: false,
        );
      });
      take(_numeric, (m) {
        final first = int.parse(m[1]!);
        final second = int.parse(m[2]!);
        final year = int.parse(m[3]!);
        // Day first, as in most of the world, unless that can't be a date.
        if (first > 12 || second > 12) {
          return (
            date: first > 12 ? _date(year, second, first) : _date(year, first, second),
            ambiguous: false,
          );
        }
        return (date: _date(year, second, first), ambiguous: first != second);
      });
    }
    return results;
  }

  /// Text that labels a date: what comes before it on its line, or the line above when the
  /// date stands alone (passports put labels above the values).
  static String _labelBefore(List<String> lines, int index, int start) {
    final before = lines[index].substring(0, start);
    if (before.replaceAll(RegExp('[^A-Z]'), '').length >= 3) return before;
    return index > 0 ? '${lines[index - 1]} $before' : before;
  }

  static int _year(String digits, DateTime today) {
    final value = int.parse(digits);
    if (digits.length == 4) return value;
    // Two digits: the nearest century that keeps it within 50 years from now.
    final century = (today.year ~/ 100) * 100;
    final candidate = century + value;
    return candidate > today.year + 50 ? candidate - 100 : candidate;
  }

  /// Null for impossible dates such as 31 Feb.
  static DateTime? _date(int year, int month, int day) {
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final date = DateTime(year, month, day);
    return date.month == month && date.day == day ? date : null;
  }
}

final class _FoundDate {
  const new(this.date, {required this.ambiguous, required this.label});

  final DateTime date;

  /// 04/05/2027 could be 4 May or 5 April.
  final bool ambiguous;

  final String label;
}

/// Text read from a scan, made safe to keep (AGENTS.md §6: no document or ID numbers).
abstract final class ScanText {
  /// Machine-readable zone lines (`P<GBRDOE<<ALEX<<<<`), long runs of digits (ID and card
  /// numbers, even with spaces or dashes) and codes mixing letters with four or more digits
  /// (passport numbers) are replaced by `•••`. Words and dates stay, for search.
  static String redact(String text) {
    final lines = [
      for (final line in text.split('\n'))
        if (!line.contains('<<')) line,
    ];
    return lines
        .join('\n')
        .replaceAll(RegExp(r'(?<![\dA-Za-z])\d(?:[ -]?\d){7,}(?![\dA-Za-z])'), '•••')
        .replaceAll(
          RegExp(r'(?<![A-Za-z0-9])(?=(?:[A-Za-z]*\d){4})[A-Za-z0-9]{6,}(?![A-Za-z0-9])'),
          '•••',
        );
  }
}
