import 'package:drift/drift.dart';
import 'package:renewly/core/database/converters.dart';
import 'package:renewly/core/database/sync_state.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/people/domain/person_kind.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

// Mirrors supabase/migrations/*_init_schema.sql. Keep the two in step: same tables, same
// column meanings, same stored enum values. Local-only: `sync_state`, `owner_id`, and the
// `families` and `family_members` copies (refreshed from the server on every sync).

/// Columns every synced table has (AGENTS.md §5).
mixin SyncColumns on Table {
  /// UUID v7, generated on the device.
  TextColumn get id => text()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Set by the device on every change; decides last-write-wins during sync.
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  /// Soft delete, so deletions reach other devices.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// Null for the signed-in user's own rows. For a row another family member shared, their
  /// user id: a read-only copy that is never pushed (ADR 0004). Since schema v4.
  TextColumn get ownerId => text().nullable()();

  TextColumn get syncState => text()
      .map(const WireEnumConverter<SyncState>(SyncState.values))
      .withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PersonRow')
class People extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 80)();

  TextColumn get kind => text()
      .map(const WireEnumConverter<PersonKind>(PersonKind.values))
      .withDefault(const Constant('person'))();
}

@DataClassName('ItemRow')
class Items extends Table with SyncColumns {
  TextColumn get personId => text().nullable().references(People, #id)();

  TextColumn get title => text().withLength(min: 1, max: 120)();

  TextColumn get category => text()
      .map(const WireEnumConverter<ItemCategory>(ItemCategory.values))
      .withDefault(const Constant('other'))();

  /// A document type key (ADR 0005), kept as text so keys from a newer app survive. Since
  /// schema v5.
  TextColumn get docType => text().withLength(max: 60).nullable()();

  TextColumn get issuedOn => text().map(const DateOnlyConverter()).nullable()();

  TextColumn get expiresOn => text().map(const DateOnlyConverter()).nullable()();

  TextColumn get originalLocation => text().withLength(max: 120).nullable()();

  TextColumn get notes => text().withLength(max: 2000).nullable()();

  TextColumn get reminderOffsetsDays =>
      text().map(const IntListConverter()).withDefault(const Constant('[60,30,7]'))();

  TextColumn get status => text()
      .map(const WireEnumConverter<ItemStatus>(ItemStatus.values))
      .withDefault(const Constant('active'))();

  /// Set by the owner: the family can see this row (ADR 0004). Since schema v4.
  BoolColumn get sharedWithFamily => boolean().withDefault(const Constant(false))();
}

@DataClassName('SubscriptionRow')
class Subscriptions extends Table with SyncColumns {
  TextColumn get serviceKey => text().withLength(max: 60).nullable()();

  TextColumn get name => text().withLength(min: 1, max: 80)();

  IntColumn get amountMinor => integer().withDefault(const Constant(0))();

  TextColumn get currency => text().withLength(min: 3, max: 3)();

  TextColumn get billingCycle => text()
      .map(const WireEnumConverter<BillingCycle>(BillingCycle.values))
      .withDefault(const Constant('monthly'))();

  IntColumn get cycleDays => integer().nullable()();

  /// Day of the month (1 to 31) monthly and yearly cycles renew on (issue #30). Schema v2.
  IntColumn get billingDay => integer().nullable()();

  TextColumn get nextRenewalOn => text().map(const DateOnlyConverter())();

  TextColumn get subscribedVia => text()
      .map(const WireEnumConverter<SubscribedVia>(SubscribedVia.values))
      .withDefault(const Constant('other'))();

  TextColumn get paymentLabel => text().withLength(max: 60).nullable()();

  BoolColumn get isTrial => boolean().withDefault(const Constant(false))();

  TextColumn get trialEndsOn => text().map(const DateOnlyConverter()).nullable()();

  TextColumn get cancelUrl => text().withLength(max: 500).nullable()();

  TextColumn get cancelSteps => text().withLength(max: 1000).nullable()();

  IntColumn get reminderOffsetDays => integer().withDefault(const Constant(3))();

  TextColumn get status => text()
      .map(const WireEnumConverter<SubscriptionStatus>(SubscriptionStatus.values))
      .withDefault(const Constant('active'))();

  TextColumn get startedOn => text().map(const DateOnlyConverter()).nullable()();

  /// Set by the owner: the family can see this row (ADR 0004). Since schema v4.
  BoolColumn get sharedWithFamily => boolean().withDefault(const Constant(false))();
}

/// The signed-in user's family, copied from the server on every sync (at most one row).
/// Since schema v4.
@DataClassName('FamilyRow')
class Families extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  /// The server's marker for "pull the other members' rows again".
  DateTimeColumn get resetAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Members of the user's family, copied from the server on every sync. Gives shared rows a
/// name ("Shared by Sara") while offline. Since schema v4.
@DataClassName('FamilyMemberRow')
class FamilyMembers extends Table {
  TextColumn get userId => text()();

  TextColumn get familyId => text()();

  TextColumn get displayName => text()();

  /// `owner` or `member`.
  TextColumn get role => text()();

  DateTimeColumn get joinedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {userId};
}

/// One row (id = 1): this device's preferences. Linked to the user on sign-in.
@DataClassName('UserSettingsRow')
class UserSettings extends Table {
  // drift reads the column reference in check() at build time; it is not a runtime recursion.
  // ignore: recursive_getters
  IntColumn get id => integer().withDefault(const Constant(1)).check(id.equals(1))();

  TextColumn get defaultDocOffsetsDays =>
      text().map(const IntListConverter()).withDefault(const Constant('[60,30,7]'))();

  IntColumn get defaultSubOffsetDays => integer().withDefault(const Constant(3))();

  /// Local time of day for reminders, `HH:mm`.
  TextColumn get reminderTime => text().withDefault(const Constant('09:00'))();

  /// ISO 4217 currency for new subscriptions. Null follows the device's region. Nullable
  /// since schema v2.
  TextColumn get currency => text().withLength(min: 3, max: 3).nullable()();

  TextColumn get backupProvider => text().withDefault(const Constant('none'))();

  /// Whether documents get expiry reminders (#73). Since schema v3.
  BoolColumn get documentReminders => boolean().withDefault(const Constant(true))();

  /// Whether subscriptions get renewal and trial reminders (#73). Since schema v3.
  BoolColumn get subscriptionReminders => boolean().withDefault(const Constant(true))();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  TextColumn get syncState => text()
      .map(const WireEnumConverter<SyncState>(SyncState.values))
      .withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
