import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

/// Turns documents and subscriptions into CSV files that open in Numbers, Excel and Google
/// Sheets (issue #74). Pure Dart.
///
/// - Column names and values such as categories use the same stable names as the database,
///   so the files can be read back by a future import.
/// - Dates are `YYYY-MM-DD`; money is a plain decimal amount plus its ISO 4217 currency.
/// - No scans, scan text or ids of other rows: only what the user typed.
/// - Files start with a UTF-8 byte order mark and use CRLF line ends, which Excel needs to
///   read non-ASCII text such as "₹" or Arabic correctly.
abstract final class ExportCsv {
  static const itemsFileName = 'documents.csv';
  static const subscriptionsFileName = 'subscriptions.csv';

  static const _bom = '﻿';
  static const _lineEnd = '\r\n';

  static const itemColumns = [
    'id',
    'title',
    'category',
    'doc_type',
    'issued_on',
    'expires_on',
    'original_location',
    'notes',
    'reminder_days_before',
    'status',
  ];

  static const subscriptionColumns = [
    'id',
    'name',
    'amount',
    'currency',
    'billing_cycle',
    'cycle_days',
    'next_renewal_on',
    'subscribed_via',
    'payment_label',
    'is_trial',
    'trial_ends_on',
    'started_on',
    'reminder_days_before',
    'cancel_url',
    'cancel_steps',
    'status',
  ];

  /// One row per document, oldest expiry first; documents with no expiry come last.
  static String items(List<Item> items) {
    final sorted = [...items]..sort((a, b) => _compareDates(a.expiresOn, b.expiresOn));
    return _table(itemColumns, [
      for (final item in sorted)
        [
          item.id,
          item.title,
          item.category.wire,
          item.docType,
          _date(item.issuedOn),
          _date(item.expiresOn),
          item.originalLocation,
          item.notes,
          item.reminderOffsetsDays.join(';'),
          item.status.wire,
        ],
    ]);
  }

  /// One row per subscription, next renewal first.
  static String subscriptions(List<Subscription> subscriptions) {
    final sorted = [...subscriptions]..sort((a, b) => a.nextRenewalOn.compareTo(b.nextRenewalOn));
    return _table(subscriptionColumns, [
      for (final s in sorted)
        [
          s.id,
          s.name,
          formatAmountMinor(s.amountMinor, s.currency),
          s.currency,
          s.billingCycle.wire,
          s.cycleDays?.toString(),
          _date(s.nextRenewalOn),
          s.subscribedVia.wire,
          s.paymentLabel,
          '${s.isTrial}',
          _date(s.trialEndsOn),
          _date(s.startedOn),
          '${s.reminderOffsetDays}',
          s.cancelUrl,
          s.cancelSteps,
          s.status.wire,
        ],
    ]);
  }

  /// Quotes [value] when it holds a comma, quote or line break, doubling inner quotes
  /// (RFC 4180). Text a spreadsheet would run as a formula (starting with `=`, `+`, `-`, `@`,
  /// tab or carriage return) gets a leading `'`, so a note such as `=HYPERLINK(...)` stays
  /// text. Null is an empty field.
  static String field(String? value) {
    if (value == null || value.isEmpty) return '';
    var text = value;
    if (_formulaStart.hasMatch(text)) text = "'$text";
    if (_needsQuotes.hasMatch(text)) return '"${text.replaceAll('"', '""')}"';
    return text;
  }

  static final _formulaStart = RegExp('^[=+\\-@\t\r]');
  static final _needsQuotes = RegExp('[",\r\n]');

  static String _table(List<String> columns, List<List<String?>> rows) {
    final buffer = StringBuffer(_bom)
      ..write(columns.join(','))
      ..write(_lineEnd);
    for (final row in rows) {
      buffer
        ..write(row.map(field).join(','))
        ..write(_lineEnd);
    }
    return buffer.toString();
  }

  static String? _date(DateTime? date) {
    if (date == null) return null;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-${two(date.day)}';
  }

  static int _compareDates(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }
}
