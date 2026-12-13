import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/core/utils/wire_value.dart';

part 'item.freezed.dart';

enum ItemCategory implements WireValue {
  identity('identity'),
  vehicle('vehicle'),
  insurance('insurance'),
  warranty('warranty'),
  home('home'),
  health('health'),
  other('other');

  new(this.wire);

  @override
  final String wire;
}

enum ItemStatus implements WireValue {
  active('active'),
  renewed('renewed'),
  archived('archived');

  new(this.wire);

  @override
  final String wire;
}

/// A document, warranty or receipt (`s-review`, `s-doc-detail`).
///
/// Holds details only. Images and scanned text are stored as device files (a later issue)
/// and never sync.
@freezed
abstract class Item with _$Item {
  const factory({
    required String id,
    required String title,
    @Default(ItemCategory.other) ItemCategory category,

    /// A key from the document type catalogue (`DocumentType.wire`, ADR 0005), or null for an
    /// untyped document. A key this version doesn't know is kept as it is.
    String? docType,
    String? personId,
    DateTime? issuedOn,
    DateTime? expiresOn,

    /// Where the physical original is kept, e.g. "Bedroom drawer".
    String? originalLocation,
    String? notes,
    @Default([60, 30, 7]) List<int> reminderOffsetsDays,
    @Default(ItemStatus.active) ItemStatus status,

    /// The family can see it, read-only (ADR 0004). Set by the owner.
    @Default(false) bool sharedWithFamily,

    /// Null when it's the user's own. Otherwise the family member who shared it: a read-only
    /// copy that can't be saved or deleted here.
    String? ownerId,
  }) = _Item;
}

enum ItemProblem {
  emptyTitle,
  issuedAfterExpiry,
  reminderOffsetOutOfRange,
  tooManyReminders,
  invalidDocType,
}

/// Mirrors the Supabase `items` constraints.
abstract final class ItemRules {
  static List<ItemProblem> validate(Item item) => [
    if (item.title.trim().isEmpty || item.title.length > 120) ItemProblem.emptyTitle,
    if (item.issuedOn != null && item.expiresOn != null && item.issuedOn!.isAfter(item.expiresOn!))
      ItemProblem.issuedAfterExpiry,
    if (item.reminderOffsetsDays.any((d) => d < 0 || d > 365)) ItemProblem.reminderOffsetOutOfRange,
    if (item.reminderOffsetsDays.length > 10) ItemProblem.tooManyReminders,
    if (item.docType case final type? when type.isEmpty || type.length > 60)
      ItemProblem.invalidDocType,
  ];
}

class InvalidItemException implements Exception {
  const new(this.problems);

  final List<ItemProblem> problems;

  @override
  String toString() => 'InvalidItemException($problems)';
}
