import 'package:freezed_annotation/freezed_annotation.dart';

part 'due_item.freezed.dart';

/// What kind of thing is due. Drives the icon and the detail screen it opens.
enum DueItemKind { document, subscription }

/// A row on the Home timeline: anything with a date that needs attention.
///
/// Built by repositories from documents and subscriptions; the timeline never needs the full
/// record.
@freezed
abstract class DueItem with _$DueItem {
  const factory({
    required String id,
    required String title,
    required DueItemKind kind,
    required DateTime dueOn,
    String? subtitle,

    /// A subscription's price, in minor units of [currency] (#98).
    int? amountMinor,
    String? currency,

    /// Where a document's original is kept (#98).
    String? location,

    /// Shared by another family member (ADR 0004): read-only, marked on the row.
    @Default(false) bool shared,
  }) = _DueItem;
}
