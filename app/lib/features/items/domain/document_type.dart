import 'package:renewly/core/utils/wire_value.dart';
import 'package:renewly/features/items/domain/item.dart';

/// Where the user lives (Settings → Where you live, ADR 0005). It decides which
/// country-specific document types the type picker offers. Kept on this device only.
enum HomeCountry implements WireValue {
  unitedArabEmirates('AE'),
  saudiArabia('SA'),
  other('other');

  new(this.wire);

  /// The ISO 3166-1 alpha-2 code, or `other`.
  @override
  final String wire;

  /// The country for a region code such as `AE` (any case), or [other].
  static HomeCountry fromRegion(String? code) {
    final upper = code?.toUpperCase();
    return values.firstWhere((c) => c != other && c.wire == upper, orElse: () => other);
  }
}

/// One thing usually needed to renew a document, shown as a checklist (#117).
enum ChecklistStep {
  currentDocument,
  photo,
  applicationForm,
  fee,
  proofOfAddress,
  validInsurance,
  vehicleInspection,
  eyeTest,
}

/// "This type needs [type] valid for at least [minValidDays] days on its start-by date"
/// (ADR 0005, #118).
final class DocumentDependency {
  const new(this.type, {this.minValidDays = 0});

  final DocumentType type;
  final int minValidDays;
}

/// The catalogue of document types built into the app (ADR 0005). Pure data: no server, no
/// remote config. Labels and checklist text are in l10n (`docType*`, `checklist*`).
///
/// Lead times are typical estimates of how long a renewal takes, in days; the app tells
/// people to confirm with the issuing authority. Global types use cautious defaults, because
/// the time depends on who issues them. Country-specific types (#119) cite an official source
/// and the date it was checked, next to their entry.
///
/// Never change a [wire] key once released: it is stored and synced (`items.doc_type`).
enum DocumentType implements WireValue {
  passport(
    'passport',
    ItemCategory.identity,
    leadTimeDays: 60,
    checklist: [
      ChecklistStep.currentDocument,
      ChecklistStep.photo,
      ChecklistStep.applicationForm,
      ChecklistStep.fee,
    ],
  ),
  nationalId(
    'national_id',
    ItemCategory.identity,
    leadTimeDays: 30,
    checklist: [ChecklistStep.currentDocument, ChecklistStep.photo, ChecklistStep.fee],
  ),
  drivingLicence(
    'driving_licence',
    ItemCategory.identity,
    leadTimeDays: 14,
    checklist: [
      ChecklistStep.currentDocument,
      ChecklistStep.photo,
      ChecklistStep.eyeTest,
      ChecklistStep.fee,
    ],
  ),
  carRegistration(
    'car_registration',
    ItemCategory.vehicle,
    leadTimeDays: 14,
    checklist: [
      ChecklistStep.currentDocument,
      ChecklistStep.validInsurance,
      ChecklistStep.vehicleInspection,
      ChecklistStep.fee,
    ],
  ),
  carInsurance(
    'car_insurance',
    ItemCategory.insurance,
    leadTimeDays: 14,
    checklist: [ChecklistStep.currentDocument, ChecklistStep.fee],
  ),
  healthInsurance(
    'health_insurance',
    ItemCategory.health,
    leadTimeDays: 14,
    checklist: [ChecklistStep.currentDocument, ChecklistStep.fee],
  );

  new(
    this.wire,
    this.category, {
    required this.leadTimeDays,
    // Country-specific types arrive with #119.
    // ignore: unused_element_parameter
    this.country,
    this.checklist = const [],
  });

  @override
  final String wire;

  /// The category a document of this type gets when it is picked.
  final ItemCategory category;

  /// The country that issues it, or null for a type found everywhere.
  final HomeCountry? country;

  /// Typical days a renewal takes, from starting it to holding the new document.
  final int leadTimeDays;

  /// What is usually needed to renew it.
  final List<ChecklistStep> checklist;

  /// Documents that must be valid to renew this one (#118).
  List<DocumentDependency> get requires => switch (this) {
    // Most places won't renew a registration without insurance in force.
    carRegistration => const [DocumentDependency(carInsurance)],
    passport || nationalId || drivingLicence || carInsurance || healthInsurance => const [],
  };

  /// The type stored as [key], or null for none or for a key this version doesn't know
  /// (from a newer app). The caller keeps an unknown key as it is.
  static DocumentType? fromWire(String? key) {
    if (key == null) return null;
    for (final type in values) {
      if (type.wire == key) return type;
    }
    return null;
  }

  /// The types offered to someone living in [country]: theirs first, then the global ones,
  /// each in catalogue order.
  static List<DocumentType> offeredIn(HomeCountry country) => [
    for (final type in values)
      if (type.country != null && type.country == country) type,
    for (final type in values)
      if (type.country == null) type,
  ];

  /// Reminders to suggest when this type is picked, from [choices] (days before expiry): one
  /// two weeks before the renewal should start, one when it should start, and a last one a
  /// week before expiry.
  List<int> suggestedReminders(List<int> choices) {
    final sorted = [...choices]..sort();
    int atLeast(int days) => sorted.firstWhere((c) => c >= days, orElse: () => sorted.last);
    final picked = {atLeast(leadTimeDays + 14), atLeast(leadTimeDays), atLeast(7)};
    return picked.toList()..sort((a, b) => b - a);
  }
}
