// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PeopleTable extends People with TableInfo<$PeopleTable, PersonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeopleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('pending'),
      ).withConverter<SyncState>($PeopleTable.$convertersyncState);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 80),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PersonKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('person'),
  ).withConverter<PersonKind>($PeopleTable.$converterkind);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    ownerId,
    syncState,
    name,
    kind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'people';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      syncState: $PeopleTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      kind: $PeopleTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
    );
  }

  @override
  $PeopleTable createAlias(String alias) {
    return $PeopleTable(attachedDatabase, alias);
  }

  static TypeConverter<SyncState, String> $convertersyncState = const WireEnumConverter<SyncState>(
    SyncState.values,
  );
  static TypeConverter<PersonKind, String> $converterkind = const WireEnumConverter<PersonKind>(
    PersonKind.values,
  );
}

class PersonRow extends DataClass implements Insertable<PersonRow> {
  /// UUID v7, generated on the device.
  final String id;
  final DateTime createdAt;

  /// Set by the device on every change; decides last-write-wins during sync.
  final DateTime updatedAt;

  /// Soft delete, so deletions reach other devices.
  final DateTime? deletedAt;

  /// Null for the signed-in user's own rows. For a row another family member shared, their
  /// user id: a read-only copy that is never pushed (ADR 0004). Since schema v4.
  final String? ownerId;
  final SyncState syncState;
  final String name;
  final PersonKind kind;
  const PersonRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.ownerId,
    required this.syncState,
    required this.name,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    {
      map['sync_state'] = Variable<String>($PeopleTable.$convertersyncState.toSql(syncState));
    }
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>($PeopleTable.$converterkind.toSql(kind));
    }
    return map;
  }

  PeopleCompanion toCompanion(bool nullToAbsent) {
    return PeopleCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      ownerId: ownerId == null && nullToAbsent ? const Value.absent() : Value(ownerId),
      syncState: Value(syncState),
      name: Value(name),
      kind: Value(kind),
    );
  }

  factory PersonRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      syncState: serializer.fromJson<SyncState>(json['syncState']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<PersonKind>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'ownerId': serializer.toJson<String?>(ownerId),
      'syncState': serializer.toJson<SyncState>(syncState),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<PersonKind>(kind),
    };
  }

  PersonRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> ownerId = const Value.absent(),
    SyncState? syncState,
    String? name,
    PersonKind? kind,
  }) => PersonRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    syncState: syncState ?? this.syncState,
    name: name ?? this.name,
    kind: kind ?? this.kind,
  );
  PersonRow copyWithCompanion(PeopleCompanion data) {
    return PersonRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('ownerId: $ownerId, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, deletedAt, ownerId, syncState, name, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.ownerId == this.ownerId &&
          other.syncState == this.syncState &&
          other.name == this.name &&
          other.kind == this.kind);
}

class PeopleCompanion extends UpdateCompanion<PersonRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> ownerId;
  final Value<SyncState> syncState;
  final Value<String> name;
  final Value<PersonKind> kind;
  final Value<int> rowid;
  const PeopleCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.syncState = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeopleCompanion.insert({
    required String id,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.syncState = const Value.absent(),
    required String name,
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<PersonRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? ownerId,
    Expression<String>? syncState,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (ownerId != null) 'owner_id': ownerId,
      if (syncState != null) 'sync_state': syncState,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeopleCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? ownerId,
    Value<SyncState>? syncState,
    Value<String>? name,
    Value<PersonKind>? kind,
    Value<int>? rowid,
  }) {
    return PeopleCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      ownerId: ownerId ?? this.ownerId,
      syncState: syncState ?? this.syncState,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>($PeopleTable.$convertersyncState.toSql(syncState.value));
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($PeopleTable.$converterkind.toSql(kind.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeopleCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('ownerId: $ownerId, ')
          ..write('syncState: $syncState, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemsTable extends Items with TableInfo<$ItemsTable, ItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('pending'),
      ).withConverter<SyncState>($ItemsTable.$convertersyncState);
  static const VerificationMeta _personIdMeta = const VerificationMeta('personId');
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES people (id)'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 120),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ItemCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('other'),
      ).withConverter<ItemCategory>($ItemsTable.$convertercategory);
  static const VerificationMeta _docTypeMeta = const VerificationMeta('docType');
  @override
  late final GeneratedColumn<String> docType = GeneratedColumn<String>(
    'doc_type',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 60),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> issuedOn = GeneratedColumn<String>(
    'issued_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($ItemsTable.$converterissuedOnn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> expiresOn =
      GeneratedColumn<String>(
        'expires_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ItemsTable.$converterexpiresOnn);
  static const VerificationMeta _originalLocationMeta = const VerificationMeta('originalLocation');
  @override
  late final GeneratedColumn<String> originalLocation = GeneratedColumn<String>(
    'original_location',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 120),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 2000),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> reminderOffsetsDays =
      GeneratedColumn<String>(
        'reminder_offsets_days',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[60,30,7]'),
      ).withConverter<List<int>>($ItemsTable.$converterreminderOffsetsDays);
  @override
  late final GeneratedColumnWithTypeConverter<ItemStatus, String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  ).withConverter<ItemStatus>($ItemsTable.$converterstatus);
  static const VerificationMeta _sharedWithFamilyMeta = const VerificationMeta('sharedWithFamily');
  @override
  late final GeneratedColumn<bool> sharedWithFamily = GeneratedColumn<bool>(
    'shared_with_family',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("shared_with_family" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    ownerId,
    syncState,
    personId,
    title,
    category,
    docType,
    issuedOn,
    expiresOn,
    originalLocation,
    notes,
    reminderOffsetsDays,
    status,
    sharedWithFamily,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(Insertable<ItemRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('doc_type')) {
      context.handle(_docTypeMeta, docType.isAcceptableOrUnknown(data['doc_type']!, _docTypeMeta));
    }
    if (data.containsKey('original_location')) {
      context.handle(
        _originalLocationMeta,
        originalLocation.isAcceptableOrUnknown(data['original_location']!, _originalLocationMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(_notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('shared_with_family')) {
      context.handle(
        _sharedWithFamilyMeta,
        sharedWithFamily.isAcceptableOrUnknown(data['shared_with_family']!, _sharedWithFamilyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      syncState: $ItemsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: $ItemsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      ),
      docType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doc_type'],
      ),
      issuedOn: $ItemsTable.$converterissuedOnn.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}issued_on']),
      ),
      expiresOn: $ItemsTable.$converterexpiresOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}expires_on'],
        ),
      ),
      originalLocation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_location'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      reminderOffsetsDays: $ItemsTable.$converterreminderOffsetsDays.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reminder_offsets_days'],
        )!,
      ),
      status: $ItemsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      ),
      sharedWithFamily: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}shared_with_family'],
      )!,
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<SyncState, String> $convertersyncState = const WireEnumConverter<SyncState>(
    SyncState.values,
  );
  static TypeConverter<ItemCategory, String> $convertercategory =
      const WireEnumConverter<ItemCategory>(ItemCategory.values);
  static TypeConverter<DateTime, String> $converterissuedOn = const DateOnlyConverter();
  static TypeConverter<DateTime?, String?> $converterissuedOnn = NullAwareTypeConverter.wrap(
    $converterissuedOn,
  );
  static TypeConverter<DateTime, String> $converterexpiresOn = const DateOnlyConverter();
  static TypeConverter<DateTime?, String?> $converterexpiresOnn = NullAwareTypeConverter.wrap(
    $converterexpiresOn,
  );
  static TypeConverter<List<int>, String> $converterreminderOffsetsDays = const IntListConverter();
  static TypeConverter<ItemStatus, String> $converterstatus = const WireEnumConverter<ItemStatus>(
    ItemStatus.values,
  );
}

class ItemRow extends DataClass implements Insertable<ItemRow> {
  /// UUID v7, generated on the device.
  final String id;
  final DateTime createdAt;

  /// Set by the device on every change; decides last-write-wins during sync.
  final DateTime updatedAt;

  /// Soft delete, so deletions reach other devices.
  final DateTime? deletedAt;

  /// Null for the signed-in user's own rows. For a row another family member shared, their
  /// user id: a read-only copy that is never pushed (ADR 0004). Since schema v4.
  final String? ownerId;
  final SyncState syncState;
  final String? personId;
  final String title;
  final ItemCategory category;

  /// A document type key (ADR 0005), kept as text so keys from a newer app survive. Since
  /// schema v5.
  final String? docType;
  final DateTime? issuedOn;
  final DateTime? expiresOn;
  final String? originalLocation;
  final String? notes;
  final List<int> reminderOffsetsDays;
  final ItemStatus status;

  /// Set by the owner: the family can see this row (ADR 0004). Since schema v4.
  final bool sharedWithFamily;
  const ItemRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.ownerId,
    required this.syncState,
    this.personId,
    required this.title,
    required this.category,
    this.docType,
    this.issuedOn,
    this.expiresOn,
    this.originalLocation,
    this.notes,
    required this.reminderOffsetsDays,
    required this.status,
    required this.sharedWithFamily,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    {
      map['sync_state'] = Variable<String>($ItemsTable.$convertersyncState.toSql(syncState));
    }
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    map['title'] = Variable<String>(title);
    {
      map['category'] = Variable<String>($ItemsTable.$convertercategory.toSql(category));
    }
    if (!nullToAbsent || docType != null) {
      map['doc_type'] = Variable<String>(docType);
    }
    if (!nullToAbsent || issuedOn != null) {
      map['issued_on'] = Variable<String>($ItemsTable.$converterissuedOnn.toSql(issuedOn));
    }
    if (!nullToAbsent || expiresOn != null) {
      map['expires_on'] = Variable<String>($ItemsTable.$converterexpiresOnn.toSql(expiresOn));
    }
    if (!nullToAbsent || originalLocation != null) {
      map['original_location'] = Variable<String>(originalLocation);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    {
      map['reminder_offsets_days'] = Variable<String>(
        $ItemsTable.$converterreminderOffsetsDays.toSql(reminderOffsetsDays),
      );
    }
    {
      map['status'] = Variable<String>($ItemsTable.$converterstatus.toSql(status));
    }
    map['shared_with_family'] = Variable<bool>(sharedWithFamily);
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      ownerId: ownerId == null && nullToAbsent ? const Value.absent() : Value(ownerId),
      syncState: Value(syncState),
      personId: personId == null && nullToAbsent ? const Value.absent() : Value(personId),
      title: Value(title),
      category: Value(category),
      docType: docType == null && nullToAbsent ? const Value.absent() : Value(docType),
      issuedOn: issuedOn == null && nullToAbsent ? const Value.absent() : Value(issuedOn),
      expiresOn: expiresOn == null && nullToAbsent ? const Value.absent() : Value(expiresOn),
      originalLocation: originalLocation == null && nullToAbsent
          ? const Value.absent()
          : Value(originalLocation),
      notes: notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      reminderOffsetsDays: Value(reminderOffsetsDays),
      status: Value(status),
      sharedWithFamily: Value(sharedWithFamily),
    );
  }

  factory ItemRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      syncState: serializer.fromJson<SyncState>(json['syncState']),
      personId: serializer.fromJson<String?>(json['personId']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<ItemCategory>(json['category']),
      docType: serializer.fromJson<String?>(json['docType']),
      issuedOn: serializer.fromJson<DateTime?>(json['issuedOn']),
      expiresOn: serializer.fromJson<DateTime?>(json['expiresOn']),
      originalLocation: serializer.fromJson<String?>(json['originalLocation']),
      notes: serializer.fromJson<String?>(json['notes']),
      reminderOffsetsDays: serializer.fromJson<List<int>>(json['reminderOffsetsDays']),
      status: serializer.fromJson<ItemStatus>(json['status']),
      sharedWithFamily: serializer.fromJson<bool>(json['sharedWithFamily']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'ownerId': serializer.toJson<String?>(ownerId),
      'syncState': serializer.toJson<SyncState>(syncState),
      'personId': serializer.toJson<String?>(personId),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<ItemCategory>(category),
      'docType': serializer.toJson<String?>(docType),
      'issuedOn': serializer.toJson<DateTime?>(issuedOn),
      'expiresOn': serializer.toJson<DateTime?>(expiresOn),
      'originalLocation': serializer.toJson<String?>(originalLocation),
      'notes': serializer.toJson<String?>(notes),
      'reminderOffsetsDays': serializer.toJson<List<int>>(reminderOffsetsDays),
      'status': serializer.toJson<ItemStatus>(status),
      'sharedWithFamily': serializer.toJson<bool>(sharedWithFamily),
    };
  }

  ItemRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> ownerId = const Value.absent(),
    SyncState? syncState,
    Value<String?> personId = const Value.absent(),
    String? title,
    ItemCategory? category,
    Value<String?> docType = const Value.absent(),
    Value<DateTime?> issuedOn = const Value.absent(),
    Value<DateTime?> expiresOn = const Value.absent(),
    Value<String?> originalLocation = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    List<int>? reminderOffsetsDays,
    ItemStatus? status,
    bool? sharedWithFamily,
  }) => ItemRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    syncState: syncState ?? this.syncState,
    personId: personId.present ? personId.value : this.personId,
    title: title ?? this.title,
    category: category ?? this.category,
    docType: docType.present ? docType.value : this.docType,
    issuedOn: issuedOn.present ? issuedOn.value : this.issuedOn,
    expiresOn: expiresOn.present ? expiresOn.value : this.expiresOn,
    originalLocation: originalLocation.present ? originalLocation.value : this.originalLocation,
    notes: notes.present ? notes.value : this.notes,
    reminderOffsetsDays: reminderOffsetsDays ?? this.reminderOffsetsDays,
    status: status ?? this.status,
    sharedWithFamily: sharedWithFamily ?? this.sharedWithFamily,
  );
  ItemRow copyWithCompanion(ItemsCompanion data) {
    return ItemRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      personId: data.personId.present ? data.personId.value : this.personId,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      docType: data.docType.present ? data.docType.value : this.docType,
      issuedOn: data.issuedOn.present ? data.issuedOn.value : this.issuedOn,
      expiresOn: data.expiresOn.present ? data.expiresOn.value : this.expiresOn,
      originalLocation: data.originalLocation.present
          ? data.originalLocation.value
          : this.originalLocation,
      notes: data.notes.present ? data.notes.value : this.notes,
      reminderOffsetsDays: data.reminderOffsetsDays.present
          ? data.reminderOffsetsDays.value
          : this.reminderOffsetsDays,
      status: data.status.present ? data.status.value : this.status,
      sharedWithFamily: data.sharedWithFamily.present
          ? data.sharedWithFamily.value
          : this.sharedWithFamily,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('ownerId: $ownerId, ')
          ..write('syncState: $syncState, ')
          ..write('personId: $personId, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('docType: $docType, ')
          ..write('issuedOn: $issuedOn, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('originalLocation: $originalLocation, ')
          ..write('notes: $notes, ')
          ..write('reminderOffsetsDays: $reminderOffsetsDays, ')
          ..write('status: $status, ')
          ..write('sharedWithFamily: $sharedWithFamily')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    ownerId,
    syncState,
    personId,
    title,
    category,
    docType,
    issuedOn,
    expiresOn,
    originalLocation,
    notes,
    reminderOffsetsDays,
    status,
    sharedWithFamily,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.ownerId == this.ownerId &&
          other.syncState == this.syncState &&
          other.personId == this.personId &&
          other.title == this.title &&
          other.category == this.category &&
          other.docType == this.docType &&
          other.issuedOn == this.issuedOn &&
          other.expiresOn == this.expiresOn &&
          other.originalLocation == this.originalLocation &&
          other.notes == this.notes &&
          other.reminderOffsetsDays == this.reminderOffsetsDays &&
          other.status == this.status &&
          other.sharedWithFamily == this.sharedWithFamily);
}

class ItemsCompanion extends UpdateCompanion<ItemRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> ownerId;
  final Value<SyncState> syncState;
  final Value<String?> personId;
  final Value<String> title;
  final Value<ItemCategory> category;
  final Value<String?> docType;
  final Value<DateTime?> issuedOn;
  final Value<DateTime?> expiresOn;
  final Value<String?> originalLocation;
  final Value<String?> notes;
  final Value<List<int>> reminderOffsetsDays;
  final Value<ItemStatus> status;
  final Value<bool> sharedWithFamily;
  final Value<int> rowid;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.syncState = const Value.absent(),
    this.personId = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.docType = const Value.absent(),
    this.issuedOn = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.originalLocation = const Value.absent(),
    this.notes = const Value.absent(),
    this.reminderOffsetsDays = const Value.absent(),
    this.status = const Value.absent(),
    this.sharedWithFamily = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemsCompanion.insert({
    required String id,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.syncState = const Value.absent(),
    this.personId = const Value.absent(),
    required String title,
    this.category = const Value.absent(),
    this.docType = const Value.absent(),
    this.issuedOn = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.originalLocation = const Value.absent(),
    this.notes = const Value.absent(),
    this.reminderOffsetsDays = const Value.absent(),
    this.status = const Value.absent(),
    this.sharedWithFamily = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<ItemRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? ownerId,
    Expression<String>? syncState,
    Expression<String>? personId,
    Expression<String>? title,
    Expression<String>? category,
    Expression<String>? docType,
    Expression<String>? issuedOn,
    Expression<String>? expiresOn,
    Expression<String>? originalLocation,
    Expression<String>? notes,
    Expression<String>? reminderOffsetsDays,
    Expression<String>? status,
    Expression<bool>? sharedWithFamily,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (ownerId != null) 'owner_id': ownerId,
      if (syncState != null) 'sync_state': syncState,
      if (personId != null) 'person_id': personId,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (docType != null) 'doc_type': docType,
      if (issuedOn != null) 'issued_on': issuedOn,
      if (expiresOn != null) 'expires_on': expiresOn,
      if (originalLocation != null) 'original_location': originalLocation,
      if (notes != null) 'notes': notes,
      if (reminderOffsetsDays != null) 'reminder_offsets_days': reminderOffsetsDays,
      if (status != null) 'status': status,
      if (sharedWithFamily != null) 'shared_with_family': sharedWithFamily,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? ownerId,
    Value<SyncState>? syncState,
    Value<String?>? personId,
    Value<String>? title,
    Value<ItemCategory>? category,
    Value<String?>? docType,
    Value<DateTime?>? issuedOn,
    Value<DateTime?>? expiresOn,
    Value<String?>? originalLocation,
    Value<String?>? notes,
    Value<List<int>>? reminderOffsetsDays,
    Value<ItemStatus>? status,
    Value<bool>? sharedWithFamily,
    Value<int>? rowid,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      ownerId: ownerId ?? this.ownerId,
      syncState: syncState ?? this.syncState,
      personId: personId ?? this.personId,
      title: title ?? this.title,
      category: category ?? this.category,
      docType: docType ?? this.docType,
      issuedOn: issuedOn ?? this.issuedOn,
      expiresOn: expiresOn ?? this.expiresOn,
      originalLocation: originalLocation ?? this.originalLocation,
      notes: notes ?? this.notes,
      reminderOffsetsDays: reminderOffsetsDays ?? this.reminderOffsetsDays,
      status: status ?? this.status,
      sharedWithFamily: sharedWithFamily ?? this.sharedWithFamily,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>($ItemsTable.$convertersyncState.toSql(syncState.value));
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>($ItemsTable.$convertercategory.toSql(category.value));
    }
    if (docType.present) {
      map['doc_type'] = Variable<String>(docType.value);
    }
    if (issuedOn.present) {
      map['issued_on'] = Variable<String>($ItemsTable.$converterissuedOnn.toSql(issuedOn.value));
    }
    if (expiresOn.present) {
      map['expires_on'] = Variable<String>($ItemsTable.$converterexpiresOnn.toSql(expiresOn.value));
    }
    if (originalLocation.present) {
      map['original_location'] = Variable<String>(originalLocation.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (reminderOffsetsDays.present) {
      map['reminder_offsets_days'] = Variable<String>(
        $ItemsTable.$converterreminderOffsetsDays.toSql(reminderOffsetsDays.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>($ItemsTable.$converterstatus.toSql(status.value));
    }
    if (sharedWithFamily.present) {
      map['shared_with_family'] = Variable<bool>(sharedWithFamily.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('ownerId: $ownerId, ')
          ..write('syncState: $syncState, ')
          ..write('personId: $personId, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('docType: $docType, ')
          ..write('issuedOn: $issuedOn, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('originalLocation: $originalLocation, ')
          ..write('notes: $notes, ')
          ..write('reminderOffsetsDays: $reminderOffsetsDays, ')
          ..write('status: $status, ')
          ..write('sharedWithFamily: $sharedWithFamily, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubscriptionsTable extends Subscriptions
    with TableInfo<$SubscriptionsTable, SubscriptionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('pending'),
      ).withConverter<SyncState>($SubscriptionsTable.$convertersyncState);
  static const VerificationMeta _serviceKeyMeta = const VerificationMeta('serviceKey');
  @override
  late final GeneratedColumn<String> serviceKey = GeneratedColumn<String>(
    'service_key',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 60),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 80),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta('amountMinor');
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 3),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BillingCycle, String> billingCycle =
      GeneratedColumn<String>(
        'billing_cycle',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('monthly'),
      ).withConverter<BillingCycle>($SubscriptionsTable.$converterbillingCycle);
  static const VerificationMeta _cycleDaysMeta = const VerificationMeta('cycleDays');
  @override
  late final GeneratedColumn<int> cycleDays = GeneratedColumn<int>(
    'cycle_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billingDayMeta = const VerificationMeta('billingDay');
  @override
  late final GeneratedColumn<int> billingDay = GeneratedColumn<int>(
    'billing_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> nextRenewalOn =
      GeneratedColumn<String>(
        'next_renewal_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SubscriptionsTable.$converternextRenewalOn);
  @override
  late final GeneratedColumnWithTypeConverter<SubscribedVia, String> subscribedVia =
      GeneratedColumn<String>(
        'subscribed_via',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('other'),
      ).withConverter<SubscribedVia>($SubscriptionsTable.$convertersubscribedVia);
  static const VerificationMeta _paymentLabelMeta = const VerificationMeta('paymentLabel');
  @override
  late final GeneratedColumn<String> paymentLabel = GeneratedColumn<String>(
    'payment_label',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 60),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isTrialMeta = const VerificationMeta('isTrial');
  @override
  late final GeneratedColumn<bool> isTrial = GeneratedColumn<bool>(
    'is_trial',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_trial" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> trialEndsOn =
      GeneratedColumn<String>(
        'trial_ends_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SubscriptionsTable.$convertertrialEndsOnn);
  static const VerificationMeta _cancelUrlMeta = const VerificationMeta('cancelUrl');
  @override
  late final GeneratedColumn<String> cancelUrl = GeneratedColumn<String>(
    'cancel_url',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelStepsMeta = const VerificationMeta('cancelSteps');
  @override
  late final GeneratedColumn<String> cancelSteps = GeneratedColumn<String>(
    'cancel_steps',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 1000),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderOffsetDaysMeta = const VerificationMeta(
    'reminderOffsetDays',
  );
  @override
  late final GeneratedColumn<int> reminderOffsetDays = GeneratedColumn<int>(
    'reminder_offset_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SubscriptionStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('active'),
      ).withConverter<SubscriptionStatus>($SubscriptionsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> startedOn =
      GeneratedColumn<String>(
        'started_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SubscriptionsTable.$converterstartedOnn);
  static const VerificationMeta _sharedWithFamilyMeta = const VerificationMeta('sharedWithFamily');
  @override
  late final GeneratedColumn<bool> sharedWithFamily = GeneratedColumn<bool>(
    'shared_with_family',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("shared_with_family" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    ownerId,
    syncState,
    serviceKey,
    name,
    amountMinor,
    currency,
    billingCycle,
    cycleDays,
    billingDay,
    nextRenewalOn,
    subscribedVia,
    paymentLabel,
    isTrial,
    trialEndsOn,
    cancelUrl,
    cancelSteps,
    reminderOffsetDays,
    status,
    startedOn,
    sharedWithFamily,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubscriptionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    }
    if (data.containsKey('service_key')) {
      context.handle(
        _serviceKeyMeta,
        serviceKey.isAcceptableOrUnknown(data['service_key']!, _serviceKeyMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(data['amount_minor']!, _amountMinorMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('cycle_days')) {
      context.handle(
        _cycleDaysMeta,
        cycleDays.isAcceptableOrUnknown(data['cycle_days']!, _cycleDaysMeta),
      );
    }
    if (data.containsKey('billing_day')) {
      context.handle(
        _billingDayMeta,
        billingDay.isAcceptableOrUnknown(data['billing_day']!, _billingDayMeta),
      );
    }
    if (data.containsKey('payment_label')) {
      context.handle(
        _paymentLabelMeta,
        paymentLabel.isAcceptableOrUnknown(data['payment_label']!, _paymentLabelMeta),
      );
    }
    if (data.containsKey('is_trial')) {
      context.handle(_isTrialMeta, isTrial.isAcceptableOrUnknown(data['is_trial']!, _isTrialMeta));
    }
    if (data.containsKey('cancel_url')) {
      context.handle(
        _cancelUrlMeta,
        cancelUrl.isAcceptableOrUnknown(data['cancel_url']!, _cancelUrlMeta),
      );
    }
    if (data.containsKey('cancel_steps')) {
      context.handle(
        _cancelStepsMeta,
        cancelSteps.isAcceptableOrUnknown(data['cancel_steps']!, _cancelStepsMeta),
      );
    }
    if (data.containsKey('reminder_offset_days')) {
      context.handle(
        _reminderOffsetDaysMeta,
        reminderOffsetDays.isAcceptableOrUnknown(
          data['reminder_offset_days']!,
          _reminderOffsetDaysMeta,
        ),
      );
    }
    if (data.containsKey('shared_with_family')) {
      context.handle(
        _sharedWithFamilyMeta,
        sharedWithFamily.isAcceptableOrUnknown(data['shared_with_family']!, _sharedWithFamilyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubscriptionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubscriptionRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      syncState: $SubscriptionsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
      serviceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_key'],
      ),
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      billingCycle: $SubscriptionsTable.$converterbillingCycle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}billing_cycle'],
        )!,
      ),
      cycleDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_days'],
      ),
      billingDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}billing_day'],
      ),
      nextRenewalOn: $SubscriptionsTable.$converternextRenewalOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}next_renewal_on'],
        )!,
      ),
      subscribedVia: $SubscriptionsTable.$convertersubscribedVia.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}subscribed_via'],
        )!,
      ),
      paymentLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_label'],
      ),
      isTrial: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_trial'],
      )!,
      trialEndsOn: $SubscriptionsTable.$convertertrialEndsOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}trial_ends_on'],
        ),
      ),
      cancelUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cancel_url'],
      ),
      cancelSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cancel_steps'],
      ),
      reminderOffsetDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_offset_days'],
      )!,
      status: $SubscriptionsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      ),
      startedOn: $SubscriptionsTable.$converterstartedOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}started_on'],
        ),
      ),
      sharedWithFamily: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}shared_with_family'],
      )!,
    );
  }

  @override
  $SubscriptionsTable createAlias(String alias) {
    return $SubscriptionsTable(attachedDatabase, alias);
  }

  static TypeConverter<SyncState, String> $convertersyncState = const WireEnumConverter<SyncState>(
    SyncState.values,
  );
  static TypeConverter<BillingCycle, String> $converterbillingCycle =
      const WireEnumConverter<BillingCycle>(BillingCycle.values);
  static TypeConverter<DateTime, String> $converternextRenewalOn = const DateOnlyConverter();
  static TypeConverter<SubscribedVia, String> $convertersubscribedVia =
      const WireEnumConverter<SubscribedVia>(SubscribedVia.values);
  static TypeConverter<DateTime, String> $convertertrialEndsOn = const DateOnlyConverter();
  static TypeConverter<DateTime?, String?> $convertertrialEndsOnn = NullAwareTypeConverter.wrap(
    $convertertrialEndsOn,
  );
  static TypeConverter<SubscriptionStatus, String> $converterstatus =
      const WireEnumConverter<SubscriptionStatus>(SubscriptionStatus.values);
  static TypeConverter<DateTime, String> $converterstartedOn = const DateOnlyConverter();
  static TypeConverter<DateTime?, String?> $converterstartedOnn = NullAwareTypeConverter.wrap(
    $converterstartedOn,
  );
}

class SubscriptionRow extends DataClass implements Insertable<SubscriptionRow> {
  /// UUID v7, generated on the device.
  final String id;
  final DateTime createdAt;

  /// Set by the device on every change; decides last-write-wins during sync.
  final DateTime updatedAt;

  /// Soft delete, so deletions reach other devices.
  final DateTime? deletedAt;

  /// Null for the signed-in user's own rows. For a row another family member shared, their
  /// user id: a read-only copy that is never pushed (ADR 0004). Since schema v4.
  final String? ownerId;
  final SyncState syncState;
  final String? serviceKey;
  final String name;
  final int amountMinor;
  final String currency;
  final BillingCycle billingCycle;
  final int? cycleDays;

  /// Day of the month (1 to 31) monthly and yearly cycles renew on (issue #30). Schema v2.
  final int? billingDay;
  final DateTime nextRenewalOn;
  final SubscribedVia subscribedVia;
  final String? paymentLabel;
  final bool isTrial;
  final DateTime? trialEndsOn;
  final String? cancelUrl;
  final String? cancelSteps;
  final int reminderOffsetDays;
  final SubscriptionStatus status;
  final DateTime? startedOn;

  /// Set by the owner: the family can see this row (ADR 0004). Since schema v4.
  final bool sharedWithFamily;
  const SubscriptionRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.ownerId,
    required this.syncState,
    this.serviceKey,
    required this.name,
    required this.amountMinor,
    required this.currency,
    required this.billingCycle,
    this.cycleDays,
    this.billingDay,
    required this.nextRenewalOn,
    required this.subscribedVia,
    this.paymentLabel,
    required this.isTrial,
    this.trialEndsOn,
    this.cancelUrl,
    this.cancelSteps,
    required this.reminderOffsetDays,
    required this.status,
    this.startedOn,
    required this.sharedWithFamily,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    {
      map['sync_state'] = Variable<String>(
        $SubscriptionsTable.$convertersyncState.toSql(syncState),
      );
    }
    if (!nullToAbsent || serviceKey != null) {
      map['service_key'] = Variable<String>(serviceKey);
    }
    map['name'] = Variable<String>(name);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency'] = Variable<String>(currency);
    {
      map['billing_cycle'] = Variable<String>(
        $SubscriptionsTable.$converterbillingCycle.toSql(billingCycle),
      );
    }
    if (!nullToAbsent || cycleDays != null) {
      map['cycle_days'] = Variable<int>(cycleDays);
    }
    if (!nullToAbsent || billingDay != null) {
      map['billing_day'] = Variable<int>(billingDay);
    }
    {
      map['next_renewal_on'] = Variable<String>(
        $SubscriptionsTable.$converternextRenewalOn.toSql(nextRenewalOn),
      );
    }
    {
      map['subscribed_via'] = Variable<String>(
        $SubscriptionsTable.$convertersubscribedVia.toSql(subscribedVia),
      );
    }
    if (!nullToAbsent || paymentLabel != null) {
      map['payment_label'] = Variable<String>(paymentLabel);
    }
    map['is_trial'] = Variable<bool>(isTrial);
    if (!nullToAbsent || trialEndsOn != null) {
      map['trial_ends_on'] = Variable<String>(
        $SubscriptionsTable.$convertertrialEndsOnn.toSql(trialEndsOn),
      );
    }
    if (!nullToAbsent || cancelUrl != null) {
      map['cancel_url'] = Variable<String>(cancelUrl);
    }
    if (!nullToAbsent || cancelSteps != null) {
      map['cancel_steps'] = Variable<String>(cancelSteps);
    }
    map['reminder_offset_days'] = Variable<int>(reminderOffsetDays);
    {
      map['status'] = Variable<String>($SubscriptionsTable.$converterstatus.toSql(status));
    }
    if (!nullToAbsent || startedOn != null) {
      map['started_on'] = Variable<String>(
        $SubscriptionsTable.$converterstartedOnn.toSql(startedOn),
      );
    }
    map['shared_with_family'] = Variable<bool>(sharedWithFamily);
    return map;
  }

  SubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      ownerId: ownerId == null && nullToAbsent ? const Value.absent() : Value(ownerId),
      syncState: Value(syncState),
      serviceKey: serviceKey == null && nullToAbsent ? const Value.absent() : Value(serviceKey),
      name: Value(name),
      amountMinor: Value(amountMinor),
      currency: Value(currency),
      billingCycle: Value(billingCycle),
      cycleDays: cycleDays == null && nullToAbsent ? const Value.absent() : Value(cycleDays),
      billingDay: billingDay == null && nullToAbsent ? const Value.absent() : Value(billingDay),
      nextRenewalOn: Value(nextRenewalOn),
      subscribedVia: Value(subscribedVia),
      paymentLabel: paymentLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentLabel),
      isTrial: Value(isTrial),
      trialEndsOn: trialEndsOn == null && nullToAbsent ? const Value.absent() : Value(trialEndsOn),
      cancelUrl: cancelUrl == null && nullToAbsent ? const Value.absent() : Value(cancelUrl),
      cancelSteps: cancelSteps == null && nullToAbsent ? const Value.absent() : Value(cancelSteps),
      reminderOffsetDays: Value(reminderOffsetDays),
      status: Value(status),
      startedOn: startedOn == null && nullToAbsent ? const Value.absent() : Value(startedOn),
      sharedWithFamily: Value(sharedWithFamily),
    );
  }

  factory SubscriptionRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubscriptionRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      syncState: serializer.fromJson<SyncState>(json['syncState']),
      serviceKey: serializer.fromJson<String?>(json['serviceKey']),
      name: serializer.fromJson<String>(json['name']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      billingCycle: serializer.fromJson<BillingCycle>(json['billingCycle']),
      cycleDays: serializer.fromJson<int?>(json['cycleDays']),
      billingDay: serializer.fromJson<int?>(json['billingDay']),
      nextRenewalOn: serializer.fromJson<DateTime>(json['nextRenewalOn']),
      subscribedVia: serializer.fromJson<SubscribedVia>(json['subscribedVia']),
      paymentLabel: serializer.fromJson<String?>(json['paymentLabel']),
      isTrial: serializer.fromJson<bool>(json['isTrial']),
      trialEndsOn: serializer.fromJson<DateTime?>(json['trialEndsOn']),
      cancelUrl: serializer.fromJson<String?>(json['cancelUrl']),
      cancelSteps: serializer.fromJson<String?>(json['cancelSteps']),
      reminderOffsetDays: serializer.fromJson<int>(json['reminderOffsetDays']),
      status: serializer.fromJson<SubscriptionStatus>(json['status']),
      startedOn: serializer.fromJson<DateTime?>(json['startedOn']),
      sharedWithFamily: serializer.fromJson<bool>(json['sharedWithFamily']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'ownerId': serializer.toJson<String?>(ownerId),
      'syncState': serializer.toJson<SyncState>(syncState),
      'serviceKey': serializer.toJson<String?>(serviceKey),
      'name': serializer.toJson<String>(name),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'currency': serializer.toJson<String>(currency),
      'billingCycle': serializer.toJson<BillingCycle>(billingCycle),
      'cycleDays': serializer.toJson<int?>(cycleDays),
      'billingDay': serializer.toJson<int?>(billingDay),
      'nextRenewalOn': serializer.toJson<DateTime>(nextRenewalOn),
      'subscribedVia': serializer.toJson<SubscribedVia>(subscribedVia),
      'paymentLabel': serializer.toJson<String?>(paymentLabel),
      'isTrial': serializer.toJson<bool>(isTrial),
      'trialEndsOn': serializer.toJson<DateTime?>(trialEndsOn),
      'cancelUrl': serializer.toJson<String?>(cancelUrl),
      'cancelSteps': serializer.toJson<String?>(cancelSteps),
      'reminderOffsetDays': serializer.toJson<int>(reminderOffsetDays),
      'status': serializer.toJson<SubscriptionStatus>(status),
      'startedOn': serializer.toJson<DateTime?>(startedOn),
      'sharedWithFamily': serializer.toJson<bool>(sharedWithFamily),
    };
  }

  SubscriptionRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> ownerId = const Value.absent(),
    SyncState? syncState,
    Value<String?> serviceKey = const Value.absent(),
    String? name,
    int? amountMinor,
    String? currency,
    BillingCycle? billingCycle,
    Value<int?> cycleDays = const Value.absent(),
    Value<int?> billingDay = const Value.absent(),
    DateTime? nextRenewalOn,
    SubscribedVia? subscribedVia,
    Value<String?> paymentLabel = const Value.absent(),
    bool? isTrial,
    Value<DateTime?> trialEndsOn = const Value.absent(),
    Value<String?> cancelUrl = const Value.absent(),
    Value<String?> cancelSteps = const Value.absent(),
    int? reminderOffsetDays,
    SubscriptionStatus? status,
    Value<DateTime?> startedOn = const Value.absent(),
    bool? sharedWithFamily,
  }) => SubscriptionRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    syncState: syncState ?? this.syncState,
    serviceKey: serviceKey.present ? serviceKey.value : this.serviceKey,
    name: name ?? this.name,
    amountMinor: amountMinor ?? this.amountMinor,
    currency: currency ?? this.currency,
    billingCycle: billingCycle ?? this.billingCycle,
    cycleDays: cycleDays.present ? cycleDays.value : this.cycleDays,
    billingDay: billingDay.present ? billingDay.value : this.billingDay,
    nextRenewalOn: nextRenewalOn ?? this.nextRenewalOn,
    subscribedVia: subscribedVia ?? this.subscribedVia,
    paymentLabel: paymentLabel.present ? paymentLabel.value : this.paymentLabel,
    isTrial: isTrial ?? this.isTrial,
    trialEndsOn: trialEndsOn.present ? trialEndsOn.value : this.trialEndsOn,
    cancelUrl: cancelUrl.present ? cancelUrl.value : this.cancelUrl,
    cancelSteps: cancelSteps.present ? cancelSteps.value : this.cancelSteps,
    reminderOffsetDays: reminderOffsetDays ?? this.reminderOffsetDays,
    status: status ?? this.status,
    startedOn: startedOn.present ? startedOn.value : this.startedOn,
    sharedWithFamily: sharedWithFamily ?? this.sharedWithFamily,
  );
  SubscriptionRow copyWithCompanion(SubscriptionsCompanion data) {
    return SubscriptionRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      serviceKey: data.serviceKey.present ? data.serviceKey.value : this.serviceKey,
      name: data.name.present ? data.name.value : this.name,
      amountMinor: data.amountMinor.present ? data.amountMinor.value : this.amountMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      billingCycle: data.billingCycle.present ? data.billingCycle.value : this.billingCycle,
      cycleDays: data.cycleDays.present ? data.cycleDays.value : this.cycleDays,
      billingDay: data.billingDay.present ? data.billingDay.value : this.billingDay,
      nextRenewalOn: data.nextRenewalOn.present ? data.nextRenewalOn.value : this.nextRenewalOn,
      subscribedVia: data.subscribedVia.present ? data.subscribedVia.value : this.subscribedVia,
      paymentLabel: data.paymentLabel.present ? data.paymentLabel.value : this.paymentLabel,
      isTrial: data.isTrial.present ? data.isTrial.value : this.isTrial,
      trialEndsOn: data.trialEndsOn.present ? data.trialEndsOn.value : this.trialEndsOn,
      cancelUrl: data.cancelUrl.present ? data.cancelUrl.value : this.cancelUrl,
      cancelSteps: data.cancelSteps.present ? data.cancelSteps.value : this.cancelSteps,
      reminderOffsetDays: data.reminderOffsetDays.present
          ? data.reminderOffsetDays.value
          : this.reminderOffsetDays,
      status: data.status.present ? data.status.value : this.status,
      startedOn: data.startedOn.present ? data.startedOn.value : this.startedOn,
      sharedWithFamily: data.sharedWithFamily.present
          ? data.sharedWithFamily.value
          : this.sharedWithFamily,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('ownerId: $ownerId, ')
          ..write('syncState: $syncState, ')
          ..write('serviceKey: $serviceKey, ')
          ..write('name: $name, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('cycleDays: $cycleDays, ')
          ..write('billingDay: $billingDay, ')
          ..write('nextRenewalOn: $nextRenewalOn, ')
          ..write('subscribedVia: $subscribedVia, ')
          ..write('paymentLabel: $paymentLabel, ')
          ..write('isTrial: $isTrial, ')
          ..write('trialEndsOn: $trialEndsOn, ')
          ..write('cancelUrl: $cancelUrl, ')
          ..write('cancelSteps: $cancelSteps, ')
          ..write('reminderOffsetDays: $reminderOffsetDays, ')
          ..write('status: $status, ')
          ..write('startedOn: $startedOn, ')
          ..write('sharedWithFamily: $sharedWithFamily')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    deletedAt,
    ownerId,
    syncState,
    serviceKey,
    name,
    amountMinor,
    currency,
    billingCycle,
    cycleDays,
    billingDay,
    nextRenewalOn,
    subscribedVia,
    paymentLabel,
    isTrial,
    trialEndsOn,
    cancelUrl,
    cancelSteps,
    reminderOffsetDays,
    status,
    startedOn,
    sharedWithFamily,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubscriptionRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.ownerId == this.ownerId &&
          other.syncState == this.syncState &&
          other.serviceKey == this.serviceKey &&
          other.name == this.name &&
          other.amountMinor == this.amountMinor &&
          other.currency == this.currency &&
          other.billingCycle == this.billingCycle &&
          other.cycleDays == this.cycleDays &&
          other.billingDay == this.billingDay &&
          other.nextRenewalOn == this.nextRenewalOn &&
          other.subscribedVia == this.subscribedVia &&
          other.paymentLabel == this.paymentLabel &&
          other.isTrial == this.isTrial &&
          other.trialEndsOn == this.trialEndsOn &&
          other.cancelUrl == this.cancelUrl &&
          other.cancelSteps == this.cancelSteps &&
          other.reminderOffsetDays == this.reminderOffsetDays &&
          other.status == this.status &&
          other.startedOn == this.startedOn &&
          other.sharedWithFamily == this.sharedWithFamily);
}

class SubscriptionsCompanion extends UpdateCompanion<SubscriptionRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> ownerId;
  final Value<SyncState> syncState;
  final Value<String?> serviceKey;
  final Value<String> name;
  final Value<int> amountMinor;
  final Value<String> currency;
  final Value<BillingCycle> billingCycle;
  final Value<int?> cycleDays;
  final Value<int?> billingDay;
  final Value<DateTime> nextRenewalOn;
  final Value<SubscribedVia> subscribedVia;
  final Value<String?> paymentLabel;
  final Value<bool> isTrial;
  final Value<DateTime?> trialEndsOn;
  final Value<String?> cancelUrl;
  final Value<String?> cancelSteps;
  final Value<int> reminderOffsetDays;
  final Value<SubscriptionStatus> status;
  final Value<DateTime?> startedOn;
  final Value<bool> sharedWithFamily;
  final Value<int> rowid;
  const SubscriptionsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.syncState = const Value.absent(),
    this.serviceKey = const Value.absent(),
    this.name = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.cycleDays = const Value.absent(),
    this.billingDay = const Value.absent(),
    this.nextRenewalOn = const Value.absent(),
    this.subscribedVia = const Value.absent(),
    this.paymentLabel = const Value.absent(),
    this.isTrial = const Value.absent(),
    this.trialEndsOn = const Value.absent(),
    this.cancelUrl = const Value.absent(),
    this.cancelSteps = const Value.absent(),
    this.reminderOffsetDays = const Value.absent(),
    this.status = const Value.absent(),
    this.startedOn = const Value.absent(),
    this.sharedWithFamily = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubscriptionsCompanion.insert({
    required String id,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.syncState = const Value.absent(),
    this.serviceKey = const Value.absent(),
    required String name,
    this.amountMinor = const Value.absent(),
    required String currency,
    this.billingCycle = const Value.absent(),
    this.cycleDays = const Value.absent(),
    this.billingDay = const Value.absent(),
    required DateTime nextRenewalOn,
    this.subscribedVia = const Value.absent(),
    this.paymentLabel = const Value.absent(),
    this.isTrial = const Value.absent(),
    this.trialEndsOn = const Value.absent(),
    this.cancelUrl = const Value.absent(),
    this.cancelSteps = const Value.absent(),
    this.reminderOffsetDays = const Value.absent(),
    this.status = const Value.absent(),
    this.startedOn = const Value.absent(),
    this.sharedWithFamily = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       currency = Value(currency),
       nextRenewalOn = Value(nextRenewalOn);
  static Insertable<SubscriptionRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? ownerId,
    Expression<String>? syncState,
    Expression<String>? serviceKey,
    Expression<String>? name,
    Expression<int>? amountMinor,
    Expression<String>? currency,
    Expression<String>? billingCycle,
    Expression<int>? cycleDays,
    Expression<int>? billingDay,
    Expression<String>? nextRenewalOn,
    Expression<String>? subscribedVia,
    Expression<String>? paymentLabel,
    Expression<bool>? isTrial,
    Expression<String>? trialEndsOn,
    Expression<String>? cancelUrl,
    Expression<String>? cancelSteps,
    Expression<int>? reminderOffsetDays,
    Expression<String>? status,
    Expression<String>? startedOn,
    Expression<bool>? sharedWithFamily,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (ownerId != null) 'owner_id': ownerId,
      if (syncState != null) 'sync_state': syncState,
      if (serviceKey != null) 'service_key': serviceKey,
      if (name != null) 'name': name,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currency != null) 'currency': currency,
      if (billingCycle != null) 'billing_cycle': billingCycle,
      if (cycleDays != null) 'cycle_days': cycleDays,
      if (billingDay != null) 'billing_day': billingDay,
      if (nextRenewalOn != null) 'next_renewal_on': nextRenewalOn,
      if (subscribedVia != null) 'subscribed_via': subscribedVia,
      if (paymentLabel != null) 'payment_label': paymentLabel,
      if (isTrial != null) 'is_trial': isTrial,
      if (trialEndsOn != null) 'trial_ends_on': trialEndsOn,
      if (cancelUrl != null) 'cancel_url': cancelUrl,
      if (cancelSteps != null) 'cancel_steps': cancelSteps,
      if (reminderOffsetDays != null) 'reminder_offset_days': reminderOffsetDays,
      if (status != null) 'status': status,
      if (startedOn != null) 'started_on': startedOn,
      if (sharedWithFamily != null) 'shared_with_family': sharedWithFamily,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubscriptionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? ownerId,
    Value<SyncState>? syncState,
    Value<String?>? serviceKey,
    Value<String>? name,
    Value<int>? amountMinor,
    Value<String>? currency,
    Value<BillingCycle>? billingCycle,
    Value<int?>? cycleDays,
    Value<int?>? billingDay,
    Value<DateTime>? nextRenewalOn,
    Value<SubscribedVia>? subscribedVia,
    Value<String?>? paymentLabel,
    Value<bool>? isTrial,
    Value<DateTime?>? trialEndsOn,
    Value<String?>? cancelUrl,
    Value<String?>? cancelSteps,
    Value<int>? reminderOffsetDays,
    Value<SubscriptionStatus>? status,
    Value<DateTime?>? startedOn,
    Value<bool>? sharedWithFamily,
    Value<int>? rowid,
  }) {
    return SubscriptionsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      ownerId: ownerId ?? this.ownerId,
      syncState: syncState ?? this.syncState,
      serviceKey: serviceKey ?? this.serviceKey,
      name: name ?? this.name,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      billingCycle: billingCycle ?? this.billingCycle,
      cycleDays: cycleDays ?? this.cycleDays,
      billingDay: billingDay ?? this.billingDay,
      nextRenewalOn: nextRenewalOn ?? this.nextRenewalOn,
      subscribedVia: subscribedVia ?? this.subscribedVia,
      paymentLabel: paymentLabel ?? this.paymentLabel,
      isTrial: isTrial ?? this.isTrial,
      trialEndsOn: trialEndsOn ?? this.trialEndsOn,
      cancelUrl: cancelUrl ?? this.cancelUrl,
      cancelSteps: cancelSteps ?? this.cancelSteps,
      reminderOffsetDays: reminderOffsetDays ?? this.reminderOffsetDays,
      status: status ?? this.status,
      startedOn: startedOn ?? this.startedOn,
      sharedWithFamily: sharedWithFamily ?? this.sharedWithFamily,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $SubscriptionsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    if (serviceKey.present) {
      map['service_key'] = Variable<String>(serviceKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (billingCycle.present) {
      map['billing_cycle'] = Variable<String>(
        $SubscriptionsTable.$converterbillingCycle.toSql(billingCycle.value),
      );
    }
    if (cycleDays.present) {
      map['cycle_days'] = Variable<int>(cycleDays.value);
    }
    if (billingDay.present) {
      map['billing_day'] = Variable<int>(billingDay.value);
    }
    if (nextRenewalOn.present) {
      map['next_renewal_on'] = Variable<String>(
        $SubscriptionsTable.$converternextRenewalOn.toSql(nextRenewalOn.value),
      );
    }
    if (subscribedVia.present) {
      map['subscribed_via'] = Variable<String>(
        $SubscriptionsTable.$convertersubscribedVia.toSql(subscribedVia.value),
      );
    }
    if (paymentLabel.present) {
      map['payment_label'] = Variable<String>(paymentLabel.value);
    }
    if (isTrial.present) {
      map['is_trial'] = Variable<bool>(isTrial.value);
    }
    if (trialEndsOn.present) {
      map['trial_ends_on'] = Variable<String>(
        $SubscriptionsTable.$convertertrialEndsOnn.toSql(trialEndsOn.value),
      );
    }
    if (cancelUrl.present) {
      map['cancel_url'] = Variable<String>(cancelUrl.value);
    }
    if (cancelSteps.present) {
      map['cancel_steps'] = Variable<String>(cancelSteps.value);
    }
    if (reminderOffsetDays.present) {
      map['reminder_offset_days'] = Variable<int>(reminderOffsetDays.value);
    }
    if (status.present) {
      map['status'] = Variable<String>($SubscriptionsTable.$converterstatus.toSql(status.value));
    }
    if (startedOn.present) {
      map['started_on'] = Variable<String>(
        $SubscriptionsTable.$converterstartedOnn.toSql(startedOn.value),
      );
    }
    if (sharedWithFamily.present) {
      map['shared_with_family'] = Variable<bool>(sharedWithFamily.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('ownerId: $ownerId, ')
          ..write('syncState: $syncState, ')
          ..write('serviceKey: $serviceKey, ')
          ..write('name: $name, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('cycleDays: $cycleDays, ')
          ..write('billingDay: $billingDay, ')
          ..write('nextRenewalOn: $nextRenewalOn, ')
          ..write('subscribedVia: $subscribedVia, ')
          ..write('paymentLabel: $paymentLabel, ')
          ..write('isTrial: $isTrial, ')
          ..write('trialEndsOn: $trialEndsOn, ')
          ..write('cancelUrl: $cancelUrl, ')
          ..write('cancelSteps: $cancelSteps, ')
          ..write('reminderOffsetDays: $reminderOffsetDays, ')
          ..write('status: $status, ')
          ..write('startedOn: $startedOn, ')
          ..write('sharedWithFamily: $sharedWithFamily, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsTable extends UserSettings with TableInfo<$UserSettingsTable, UserSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> defaultDocOffsetsDays =
      GeneratedColumn<String>(
        'default_doc_offsets_days',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[60,30,7]'),
      ).withConverter<List<int>>($UserSettingsTable.$converterdefaultDocOffsetsDays);
  static const VerificationMeta _defaultSubOffsetDaysMeta = const VerificationMeta(
    'defaultSubOffsetDays',
  );
  @override
  late final GeneratedColumn<int> defaultSubOffsetDays = GeneratedColumn<int>(
    'default_sub_offset_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _reminderTimeMeta = const VerificationMeta('reminderTime');
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
    'reminder_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('09:00'),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 3),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backupProviderMeta = const VerificationMeta('backupProvider');
  @override
  late final GeneratedColumn<String> backupProvider = GeneratedColumn<String>(
    'backup_provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _documentRemindersMeta = const VerificationMeta(
    'documentReminders',
  );
  @override
  late final GeneratedColumn<bool> documentReminders = GeneratedColumn<bool>(
    'document_reminders',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("document_reminders" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _subscriptionRemindersMeta = const VerificationMeta(
    'subscriptionReminders',
  );
  @override
  late final GeneratedColumn<bool> subscriptionReminders = GeneratedColumn<bool>(
    'subscription_reminders',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("subscription_reminders" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncState, String> syncState =
      GeneratedColumn<String>(
        'sync_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('pending'),
      ).withConverter<SyncState>($UserSettingsTable.$convertersyncState);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    defaultDocOffsetsDays,
    defaultSubOffsetDays,
    reminderTime,
    currency,
    backupProvider,
    documentReminders,
    subscriptionReminders,
    updatedAt,
    syncState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('default_sub_offset_days')) {
      context.handle(
        _defaultSubOffsetDaysMeta,
        defaultSubOffsetDays.isAcceptableOrUnknown(
          data['default_sub_offset_days']!,
          _defaultSubOffsetDaysMeta,
        ),
      );
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
        _reminderTimeMeta,
        reminderTime.isAcceptableOrUnknown(data['reminder_time']!, _reminderTimeMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('backup_provider')) {
      context.handle(
        _backupProviderMeta,
        backupProvider.isAcceptableOrUnknown(data['backup_provider']!, _backupProviderMeta),
      );
    }
    if (data.containsKey('document_reminders')) {
      context.handle(
        _documentRemindersMeta,
        documentReminders.isAcceptableOrUnknown(
          data['document_reminders']!,
          _documentRemindersMeta,
        ),
      );
    }
    if (data.containsKey('subscription_reminders')) {
      context.handle(
        _subscriptionRemindersMeta,
        subscriptionReminders.isAcceptableOrUnknown(
          data['subscription_reminders']!,
          _subscriptionRemindersMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSettingsRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      defaultDocOffsetsDays: $UserSettingsTable.$converterdefaultDocOffsetsDays.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}default_doc_offsets_days'],
        )!,
      ),
      defaultSubOffsetDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_sub_offset_days'],
      )!,
      reminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_time'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      ),
      backupProvider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}backup_provider'],
      )!,
      documentReminders: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}document_reminders'],
      )!,
      subscriptionReminders: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}subscription_reminders'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncState: $UserSettingsTable.$convertersyncState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_state'],
        )!,
      ),
    );
  }

  @override
  $UserSettingsTable createAlias(String alias) {
    return $UserSettingsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int>, String> $converterdefaultDocOffsetsDays =
      const IntListConverter();
  static TypeConverter<SyncState, String> $convertersyncState = const WireEnumConverter<SyncState>(
    SyncState.values,
  );
}

class UserSettingsRow extends DataClass implements Insertable<UserSettingsRow> {
  final int id;
  final List<int> defaultDocOffsetsDays;
  final int defaultSubOffsetDays;

  /// Local time of day for reminders, `HH:mm`.
  final String reminderTime;

  /// ISO 4217 currency for new subscriptions. Null follows the device's region. Nullable
  /// since schema v2.
  final String? currency;
  final String backupProvider;

  /// Whether documents get expiry reminders (#73). Since schema v3.
  final bool documentReminders;

  /// Whether subscriptions get renewal and trial reminders (#73). Since schema v3.
  final bool subscriptionReminders;
  final DateTime updatedAt;
  final SyncState syncState;
  const UserSettingsRow({
    required this.id,
    required this.defaultDocOffsetsDays,
    required this.defaultSubOffsetDays,
    required this.reminderTime,
    this.currency,
    required this.backupProvider,
    required this.documentReminders,
    required this.subscriptionReminders,
    required this.updatedAt,
    required this.syncState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['default_doc_offsets_days'] = Variable<String>(
        $UserSettingsTable.$converterdefaultDocOffsetsDays.toSql(defaultDocOffsetsDays),
      );
    }
    map['default_sub_offset_days'] = Variable<int>(defaultSubOffsetDays);
    map['reminder_time'] = Variable<String>(reminderTime);
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    map['backup_provider'] = Variable<String>(backupProvider);
    map['document_reminders'] = Variable<bool>(documentReminders);
    map['subscription_reminders'] = Variable<bool>(subscriptionReminders);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    {
      map['sync_state'] = Variable<String>($UserSettingsTable.$convertersyncState.toSql(syncState));
    }
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(
      id: Value(id),
      defaultDocOffsetsDays: Value(defaultDocOffsetsDays),
      defaultSubOffsetDays: Value(defaultSubOffsetDays),
      reminderTime: Value(reminderTime),
      currency: currency == null && nullToAbsent ? const Value.absent() : Value(currency),
      backupProvider: Value(backupProvider),
      documentReminders: Value(documentReminders),
      subscriptionReminders: Value(subscriptionReminders),
      updatedAt: Value(updatedAt),
      syncState: Value(syncState),
    );
  }

  factory UserSettingsRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      defaultDocOffsetsDays: serializer.fromJson<List<int>>(json['defaultDocOffsetsDays']),
      defaultSubOffsetDays: serializer.fromJson<int>(json['defaultSubOffsetDays']),
      reminderTime: serializer.fromJson<String>(json['reminderTime']),
      currency: serializer.fromJson<String?>(json['currency']),
      backupProvider: serializer.fromJson<String>(json['backupProvider']),
      documentReminders: serializer.fromJson<bool>(json['documentReminders']),
      subscriptionReminders: serializer.fromJson<bool>(json['subscriptionReminders']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncState: serializer.fromJson<SyncState>(json['syncState']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'defaultDocOffsetsDays': serializer.toJson<List<int>>(defaultDocOffsetsDays),
      'defaultSubOffsetDays': serializer.toJson<int>(defaultSubOffsetDays),
      'reminderTime': serializer.toJson<String>(reminderTime),
      'currency': serializer.toJson<String?>(currency),
      'backupProvider': serializer.toJson<String>(backupProvider),
      'documentReminders': serializer.toJson<bool>(documentReminders),
      'subscriptionReminders': serializer.toJson<bool>(subscriptionReminders),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncState': serializer.toJson<SyncState>(syncState),
    };
  }

  UserSettingsRow copyWith({
    int? id,
    List<int>? defaultDocOffsetsDays,
    int? defaultSubOffsetDays,
    String? reminderTime,
    Value<String?> currency = const Value.absent(),
    String? backupProvider,
    bool? documentReminders,
    bool? subscriptionReminders,
    DateTime? updatedAt,
    SyncState? syncState,
  }) => UserSettingsRow(
    id: id ?? this.id,
    defaultDocOffsetsDays: defaultDocOffsetsDays ?? this.defaultDocOffsetsDays,
    defaultSubOffsetDays: defaultSubOffsetDays ?? this.defaultSubOffsetDays,
    reminderTime: reminderTime ?? this.reminderTime,
    currency: currency.present ? currency.value : this.currency,
    backupProvider: backupProvider ?? this.backupProvider,
    documentReminders: documentReminders ?? this.documentReminders,
    subscriptionReminders: subscriptionReminders ?? this.subscriptionReminders,
    updatedAt: updatedAt ?? this.updatedAt,
    syncState: syncState ?? this.syncState,
  );
  UserSettingsRow copyWithCompanion(UserSettingsCompanion data) {
    return UserSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      defaultDocOffsetsDays: data.defaultDocOffsetsDays.present
          ? data.defaultDocOffsetsDays.value
          : this.defaultDocOffsetsDays,
      defaultSubOffsetDays: data.defaultSubOffsetDays.present
          ? data.defaultSubOffsetDays.value
          : this.defaultSubOffsetDays,
      reminderTime: data.reminderTime.present ? data.reminderTime.value : this.reminderTime,
      currency: data.currency.present ? data.currency.value : this.currency,
      backupProvider: data.backupProvider.present ? data.backupProvider.value : this.backupProvider,
      documentReminders: data.documentReminders.present
          ? data.documentReminders.value
          : this.documentReminders,
      subscriptionReminders: data.subscriptionReminders.present
          ? data.subscriptionReminders.value
          : this.subscriptionReminders,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsRow(')
          ..write('id: $id, ')
          ..write('defaultDocOffsetsDays: $defaultDocOffsetsDays, ')
          ..write('defaultSubOffsetDays: $defaultSubOffsetDays, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('currency: $currency, ')
          ..write('backupProvider: $backupProvider, ')
          ..write('documentReminders: $documentReminders, ')
          ..write('subscriptionReminders: $subscriptionReminders, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncState: $syncState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    defaultDocOffsetsDays,
    defaultSubOffsetDays,
    reminderTime,
    currency,
    backupProvider,
    documentReminders,
    subscriptionReminders,
    updatedAt,
    syncState,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSettingsRow &&
          other.id == this.id &&
          other.defaultDocOffsetsDays == this.defaultDocOffsetsDays &&
          other.defaultSubOffsetDays == this.defaultSubOffsetDays &&
          other.reminderTime == this.reminderTime &&
          other.currency == this.currency &&
          other.backupProvider == this.backupProvider &&
          other.documentReminders == this.documentReminders &&
          other.subscriptionReminders == this.subscriptionReminders &&
          other.updatedAt == this.updatedAt &&
          other.syncState == this.syncState);
}

class UserSettingsCompanion extends UpdateCompanion<UserSettingsRow> {
  final Value<int> id;
  final Value<List<int>> defaultDocOffsetsDays;
  final Value<int> defaultSubOffsetDays;
  final Value<String> reminderTime;
  final Value<String?> currency;
  final Value<String> backupProvider;
  final Value<bool> documentReminders;
  final Value<bool> subscriptionReminders;
  final Value<DateTime> updatedAt;
  final Value<SyncState> syncState;
  const UserSettingsCompanion({
    this.id = const Value.absent(),
    this.defaultDocOffsetsDays = const Value.absent(),
    this.defaultSubOffsetDays = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.currency = const Value.absent(),
    this.backupProvider = const Value.absent(),
    this.documentReminders = const Value.absent(),
    this.subscriptionReminders = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncState = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.defaultDocOffsetsDays = const Value.absent(),
    this.defaultSubOffsetDays = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.currency = const Value.absent(),
    this.backupProvider = const Value.absent(),
    this.documentReminders = const Value.absent(),
    this.subscriptionReminders = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncState = const Value.absent(),
  });
  static Insertable<UserSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? defaultDocOffsetsDays,
    Expression<int>? defaultSubOffsetDays,
    Expression<String>? reminderTime,
    Expression<String>? currency,
    Expression<String>? backupProvider,
    Expression<bool>? documentReminders,
    Expression<bool>? subscriptionReminders,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncState,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (defaultDocOffsetsDays != null) 'default_doc_offsets_days': defaultDocOffsetsDays,
      if (defaultSubOffsetDays != null) 'default_sub_offset_days': defaultSubOffsetDays,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (currency != null) 'currency': currency,
      if (backupProvider != null) 'backup_provider': backupProvider,
      if (documentReminders != null) 'document_reminders': documentReminders,
      if (subscriptionReminders != null) 'subscription_reminders': subscriptionReminders,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncState != null) 'sync_state': syncState,
    });
  }

  UserSettingsCompanion copyWith({
    Value<int>? id,
    Value<List<int>>? defaultDocOffsetsDays,
    Value<int>? defaultSubOffsetDays,
    Value<String>? reminderTime,
    Value<String?>? currency,
    Value<String>? backupProvider,
    Value<bool>? documentReminders,
    Value<bool>? subscriptionReminders,
    Value<DateTime>? updatedAt,
    Value<SyncState>? syncState,
  }) {
    return UserSettingsCompanion(
      id: id ?? this.id,
      defaultDocOffsetsDays: defaultDocOffsetsDays ?? this.defaultDocOffsetsDays,
      defaultSubOffsetDays: defaultSubOffsetDays ?? this.defaultSubOffsetDays,
      reminderTime: reminderTime ?? this.reminderTime,
      currency: currency ?? this.currency,
      backupProvider: backupProvider ?? this.backupProvider,
      documentReminders: documentReminders ?? this.documentReminders,
      subscriptionReminders: subscriptionReminders ?? this.subscriptionReminders,
      updatedAt: updatedAt ?? this.updatedAt,
      syncState: syncState ?? this.syncState,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (defaultDocOffsetsDays.present) {
      map['default_doc_offsets_days'] = Variable<String>(
        $UserSettingsTable.$converterdefaultDocOffsetsDays.toSql(defaultDocOffsetsDays.value),
      );
    }
    if (defaultSubOffsetDays.present) {
      map['default_sub_offset_days'] = Variable<int>(defaultSubOffsetDays.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (backupProvider.present) {
      map['backup_provider'] = Variable<String>(backupProvider.value);
    }
    if (documentReminders.present) {
      map['document_reminders'] = Variable<bool>(documentReminders.value);
    }
    if (subscriptionReminders.present) {
      map['subscription_reminders'] = Variable<bool>(subscriptionReminders.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(
        $UserSettingsTable.$convertersyncState.toSql(syncState.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsCompanion(')
          ..write('id: $id, ')
          ..write('defaultDocOffsetsDays: $defaultDocOffsetsDays, ')
          ..write('defaultSubOffsetDays: $defaultSubOffsetDays, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('currency: $currency, ')
          ..write('backupProvider: $backupProvider, ')
          ..write('documentReminders: $documentReminders, ')
          ..write('subscriptionReminders: $subscriptionReminders, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncState: $syncState')
          ..write(')'))
        .toString();
  }
}

class $FamiliesTable extends Families with TableInfo<$FamiliesTable, FamilyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamiliesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resetAtMeta = const VerificationMeta('resetAt');
  @override
  late final GeneratedColumn<DateTime> resetAt = GeneratedColumn<DateTime>(
    'reset_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, resetAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'families';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('reset_at')) {
      context.handle(_resetAtMeta, resetAt.isAcceptableOrUnknown(data['reset_at']!, _resetAtMeta));
    } else if (isInserting) {
      context.missing(_resetAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FamilyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilyRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      resetAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reset_at'],
      )!,
    );
  }

  @override
  $FamiliesTable createAlias(String alias) {
    return $FamiliesTable(attachedDatabase, alias);
  }
}

class FamilyRow extends DataClass implements Insertable<FamilyRow> {
  final String id;
  final String name;

  /// The server's marker for "pull the other members' rows again".
  final DateTime resetAt;
  const FamilyRow({required this.id, required this.name, required this.resetAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['reset_at'] = Variable<DateTime>(resetAt);
    return map;
  }

  FamiliesCompanion toCompanion(bool nullToAbsent) {
    return FamiliesCompanion(id: Value(id), name: Value(name), resetAt: Value(resetAt));
  }

  factory FamilyRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilyRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      resetAt: serializer.fromJson<DateTime>(json['resetAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'resetAt': serializer.toJson<DateTime>(resetAt),
    };
  }

  FamilyRow copyWith({String? id, String? name, DateTime? resetAt}) =>
      FamilyRow(id: id ?? this.id, name: name ?? this.name, resetAt: resetAt ?? this.resetAt);
  FamilyRow copyWithCompanion(FamiliesCompanion data) {
    return FamilyRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      resetAt: data.resetAt.present ? data.resetAt.value : this.resetAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilyRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('resetAt: $resetAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, resetAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilyRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.resetAt == this.resetAt);
}

class FamiliesCompanion extends UpdateCompanion<FamilyRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> resetAt;
  final Value<int> rowid;
  const FamiliesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.resetAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamiliesCompanion.insert({
    required String id,
    required String name,
    required DateTime resetAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       resetAt = Value(resetAt);
  static Insertable<FamilyRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? resetAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (resetAt != null) 'reset_at': resetAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamiliesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? resetAt,
    Value<int>? rowid,
  }) {
    return FamiliesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      resetAt: resetAt ?? this.resetAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (resetAt.present) {
      map['reset_at'] = Variable<DateTime>(resetAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamiliesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('resetAt: $resetAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FamilyMembersTable extends FamilyMembers
    with TableInfo<$FamilyMembersTable, FamilyMemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamilyMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta('familyId');
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _joinedAtMeta = const VerificationMeta('joinedAt');
  @override
  late final GeneratedColumn<DateTime> joinedAt = GeneratedColumn<DateTime>(
    'joined_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, familyId, displayName, role, joinedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'family_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilyMemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(data['display_name']!, _displayNameMeta),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(_roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('joined_at')) {
      context.handle(
        _joinedAtMeta,
        joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  FamilyMemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilyMemberRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      role: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      joinedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}joined_at'],
      )!,
    );
  }

  @override
  $FamilyMembersTable createAlias(String alias) {
    return $FamilyMembersTable(attachedDatabase, alias);
  }
}

class FamilyMemberRow extends DataClass implements Insertable<FamilyMemberRow> {
  final String userId;
  final String familyId;
  final String displayName;

  /// `owner` or `member`.
  final String role;
  final DateTime joinedAt;
  const FamilyMemberRow({
    required this.userId,
    required this.familyId,
    required this.displayName,
    required this.role,
    required this.joinedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['family_id'] = Variable<String>(familyId);
    map['display_name'] = Variable<String>(displayName);
    map['role'] = Variable<String>(role);
    map['joined_at'] = Variable<DateTime>(joinedAt);
    return map;
  }

  FamilyMembersCompanion toCompanion(bool nullToAbsent) {
    return FamilyMembersCompanion(
      userId: Value(userId),
      familyId: Value(familyId),
      displayName: Value(displayName),
      role: Value(role),
      joinedAt: Value(joinedAt),
    );
  }

  factory FamilyMemberRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilyMemberRow(
      userId: serializer.fromJson<String>(json['userId']),
      familyId: serializer.fromJson<String>(json['familyId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      role: serializer.fromJson<String>(json['role']),
      joinedAt: serializer.fromJson<DateTime>(json['joinedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'familyId': serializer.toJson<String>(familyId),
      'displayName': serializer.toJson<String>(displayName),
      'role': serializer.toJson<String>(role),
      'joinedAt': serializer.toJson<DateTime>(joinedAt),
    };
  }

  FamilyMemberRow copyWith({
    String? userId,
    String? familyId,
    String? displayName,
    String? role,
    DateTime? joinedAt,
  }) => FamilyMemberRow(
    userId: userId ?? this.userId,
    familyId: familyId ?? this.familyId,
    displayName: displayName ?? this.displayName,
    role: role ?? this.role,
    joinedAt: joinedAt ?? this.joinedAt,
  );
  FamilyMemberRow copyWithCompanion(FamilyMembersCompanion data) {
    return FamilyMemberRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      displayName: data.displayName.present ? data.displayName.value : this.displayName,
      role: data.role.present ? data.role.value : this.role,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilyMemberRow(')
          ..write('userId: $userId, ')
          ..write('familyId: $familyId, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('joinedAt: $joinedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, familyId, displayName, role, joinedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilyMemberRow &&
          other.userId == this.userId &&
          other.familyId == this.familyId &&
          other.displayName == this.displayName &&
          other.role == this.role &&
          other.joinedAt == this.joinedAt);
}

class FamilyMembersCompanion extends UpdateCompanion<FamilyMemberRow> {
  final Value<String> userId;
  final Value<String> familyId;
  final Value<String> displayName;
  final Value<String> role;
  final Value<DateTime> joinedAt;
  final Value<int> rowid;
  const FamilyMembersCompanion({
    this.userId = const Value.absent(),
    this.familyId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.role = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamilyMembersCompanion.insert({
    required String userId,
    required String familyId,
    required String displayName,
    required String role,
    required DateTime joinedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       familyId = Value(familyId),
       displayName = Value(displayName),
       role = Value(role),
       joinedAt = Value(joinedAt);
  static Insertable<FamilyMemberRow> custom({
    Expression<String>? userId,
    Expression<String>? familyId,
    Expression<String>? displayName,
    Expression<String>? role,
    Expression<DateTime>? joinedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (familyId != null) 'family_id': familyId,
      if (displayName != null) 'display_name': displayName,
      if (role != null) 'role': role,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamilyMembersCompanion copyWith({
    Value<String>? userId,
    Value<String>? familyId,
    Value<String>? displayName,
    Value<String>? role,
    Value<DateTime>? joinedAt,
    Value<int>? rowid,
  }) {
    return FamilyMembersCompanion(
      userId: userId ?? this.userId,
      familyId: familyId ?? this.familyId,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      joinedAt: joinedAt ?? this.joinedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<DateTime>(joinedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamilyMembersCompanion(')
          ..write('userId: $userId, ')
          ..write('familyId: $familyId, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PeopleTable people = $PeopleTable(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $SubscriptionsTable subscriptions = $SubscriptionsTable(this);
  late final $UserSettingsTable userSettings = $UserSettingsTable(this);
  late final $FamiliesTable families = $FamiliesTable(this);
  late final $FamilyMembersTable familyMembers = $FamilyMembersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    people,
    items,
    subscriptions,
    userSettings,
    families,
    familyMembers,
  ];
  @override
  DriftDatabaseOptions get options => const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$PeopleTableCreateCompanionBuilder = PeopleCompanion Function({
  required String id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> ownerId,
  Value<SyncState> syncState,
  required String name,
  Value<PersonKind> kind,
  Value<int> rowid,
});
typedef $$PeopleTableUpdateCompanionBuilder = PeopleCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> ownerId,
  Value<SyncState> syncState,
  Value<String> name,
  Value<PersonKind> kind,
  Value<int> rowid,
});

final class $$PeopleTableReferences extends BaseReferences<_$AppDatabase, $PeopleTable, PersonRow> {
  $$PeopleTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ItemsTable, List<ItemRow>> _itemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.items, aliasName: 'people__id__items__person_id');

  $$ItemsTableProcessedTableManager get itemsRefs {
    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PeopleTableFilterComposer extends Composer<_$AppDatabase, $PeopleTable> {
  $$PeopleTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<PersonKind, PersonKind, String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> itemsRefs(Expression<bool> Function($$ItemsTableFilterComposer f) f) {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.personId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PeopleTableOrderingComposer extends Composer<_$AppDatabase, $PeopleTable> {
  $$PeopleTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));
}

class $$PeopleTableAnnotationComposer extends Composer<_$AppDatabase, $PeopleTable> {
  $$PeopleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PersonKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  Expression<T> itemsRefs<T extends Object>(
    Expression<T> Function($$ItemsTableAnnotationComposer a) f,
  ) {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.personId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PeopleTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeopleTable,
          PersonRow,
          $$PeopleTableFilterComposer,
          $$PeopleTableOrderingComposer,
          $$PeopleTableAnnotationComposer,
          $$PeopleTableCreateCompanionBuilder,
          $$PeopleTableUpdateCompanionBuilder,
          (PersonRow, $$PeopleTableReferences),
          PersonRow,
          PrefetchHooks Function({bool itemsRefs})
        > {
  $$PeopleTableTableManager(_$AppDatabase db, $PeopleTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PeopleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PeopleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeopleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<PersonKind> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeopleCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                ownerId: ownerId,
                syncState: syncState,
                name: name,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                required String name,
                Value<PersonKind> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeopleCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                ownerId: ownerId,
                syncState: syncState,
                name: name,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeopleTable, PersonRow>(table),
                  $$PeopleTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (itemsRefs) db.items],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (itemsRefs)
                    await $_getPrefetchedDataByColumns<
                      PersonRow,
                      $PeopleTable,
                      ItemRow,
                      $ItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PeopleTableReferences._itemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PeopleTableReferences(db, table, p0).itemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'person_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PeopleTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeopleTable,
      PersonRow,
      $$PeopleTableFilterComposer,
      $$PeopleTableOrderingComposer,
      $$PeopleTableAnnotationComposer,
      $$PeopleTableCreateCompanionBuilder,
      $$PeopleTableUpdateCompanionBuilder,
      (PersonRow, $$PeopleTableReferences),
      PersonRow,
      PrefetchHooks Function({bool itemsRefs})
    >;
typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  required String id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> ownerId,
  Value<SyncState> syncState,
  Value<String?> personId,
  required String title,
  Value<ItemCategory> category,
  Value<String?> docType,
  Value<DateTime?> issuedOn,
  Value<DateTime?> expiresOn,
  Value<String?> originalLocation,
  Value<String?> notes,
  Value<List<int>> reminderOffsetsDays,
  Value<ItemStatus> status,
  Value<bool> sharedWithFamily,
  Value<int> rowid,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> ownerId,
  Value<SyncState> syncState,
  Value<String?> personId,
  Value<String> title,
  Value<ItemCategory> category,
  Value<String?> docType,
  Value<DateTime?> issuedOn,
  Value<DateTime?> expiresOn,
  Value<String?> originalLocation,
  Value<String?> notes,
  Value<List<int>> reminderOffsetsDays,
  Value<ItemStatus> status,
  Value<bool> sharedWithFamily,
  Value<int> rowid,
});

final class $$ItemsTableReferences extends BaseReferences<_$AppDatabase, $ItemsTable, ItemRow> {
  $$ItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PeopleTable _personIdTable(_$AppDatabase db) =>
      db.people.createAlias('items__person_id__people__id');

  $$PeopleTableProcessedTableManager? get personId {
    final $_column = $_itemColumn<String>('person_id');
    if ($_column == null) return null;
    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<ItemCategory, ItemCategory, String> get category =>
      $composableBuilder(
        column: $table.category,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get docType =>
      $composableBuilder(column: $table.docType, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get issuedOn => $composableBuilder(
    column: $table.issuedOn,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get originalLocation => $composableBuilder(
    column: $table.originalLocation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<int>, List<int>, String> get reminderOffsetsDays =>
      $composableBuilder(
        column: $table.reminderOffsetsDays,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ItemStatus, ItemStatus, String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get sharedWithFamily => $composableBuilder(
    column: $table.sharedWithFamily,
    builder: (column) => ColumnFilters(column),
  );

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableOrderingComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get docType =>
      $composableBuilder(column: $table.docType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get issuedOn =>
      $composableBuilder(column: $table.issuedOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get originalLocation => $composableBuilder(
    column: $table.originalLocation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderOffsetsDays => $composableBuilder(
    column: $table.reminderOffsetsDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get sharedWithFamily => $composableBuilder(
    column: $table.sharedWithFamily,
    builder: (column) => ColumnOrderings(column),
  );

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableAnnotationComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ItemCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get docType =>
      $composableBuilder(column: $table.docType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get issuedOn =>
      $composableBuilder(column: $table.issuedOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => column);

  GeneratedColumn<String> get originalLocation =>
      $composableBuilder(column: $table.originalLocation, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get reminderOffsetsDays =>
      $composableBuilder(column: $table.reminderOffsetsDays, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ItemStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get sharedWithFamily =>
      $composableBuilder(column: $table.sharedWithFamily, builder: (column) => column);

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemsTable,
          ItemRow,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (ItemRow, $$ItemsTableReferences),
          ItemRow,
          PrefetchHooks Function({bool personId})
        > {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<ItemCategory> category = const Value.absent(),
                Value<String?> docType = const Value.absent(),
                Value<DateTime?> issuedOn = const Value.absent(),
                Value<DateTime?> expiresOn = const Value.absent(),
                Value<String?> originalLocation = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<List<int>> reminderOffsetsDays = const Value.absent(),
                Value<ItemStatus> status = const Value.absent(),
                Value<bool> sharedWithFamily = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                ownerId: ownerId,
                syncState: syncState,
                personId: personId,
                title: title,
                category: category,
                docType: docType,
                issuedOn: issuedOn,
                expiresOn: expiresOn,
                originalLocation: originalLocation,
                notes: notes,
                reminderOffsetsDays: reminderOffsetsDays,
                status: status,
                sharedWithFamily: sharedWithFamily,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                required String title,
                Value<ItemCategory> category = const Value.absent(),
                Value<String?> docType = const Value.absent(),
                Value<DateTime?> issuedOn = const Value.absent(),
                Value<DateTime?> expiresOn = const Value.absent(),
                Value<String?> originalLocation = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<List<int>> reminderOffsetsDays = const Value.absent(),
                Value<ItemStatus> status = const Value.absent(),
                Value<bool> sharedWithFamily = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                ownerId: ownerId,
                syncState: syncState,
                personId: personId,
                title: title,
                category: category,
                docType: docType,
                issuedOn: issuedOn,
                expiresOn: expiresOn,
                originalLocation: originalLocation,
                notes: notes,
                reminderOffsetsDays: reminderOffsetsDays,
                status: status,
                sharedWithFamily: sharedWithFamily,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemsTable, ItemRow>(table),
                  $$ItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.personId,
                        referencedTable: $$ItemsTableReferences._personIdTable(db),
                        referencedColumn: $$ItemsTableReferences._personIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemsTable,
      ItemRow,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (ItemRow, $$ItemsTableReferences),
      ItemRow,
      PrefetchHooks Function({bool personId})
    >;
typedef $$SubscriptionsTableCreateCompanionBuilder = SubscriptionsCompanion Function({
  required String id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> ownerId,
  Value<SyncState> syncState,
  Value<String?> serviceKey,
  required String name,
  Value<int> amountMinor,
  required String currency,
  Value<BillingCycle> billingCycle,
  Value<int?> cycleDays,
  Value<int?> billingDay,
  required DateTime nextRenewalOn,
  Value<SubscribedVia> subscribedVia,
  Value<String?> paymentLabel,
  Value<bool> isTrial,
  Value<DateTime?> trialEndsOn,
  Value<String?> cancelUrl,
  Value<String?> cancelSteps,
  Value<int> reminderOffsetDays,
  Value<SubscriptionStatus> status,
  Value<DateTime?> startedOn,
  Value<bool> sharedWithFamily,
  Value<int> rowid,
});
typedef $$SubscriptionsTableUpdateCompanionBuilder = SubscriptionsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> ownerId,
  Value<SyncState> syncState,
  Value<String?> serviceKey,
  Value<String> name,
  Value<int> amountMinor,
  Value<String> currency,
  Value<BillingCycle> billingCycle,
  Value<int?> cycleDays,
  Value<int?> billingDay,
  Value<DateTime> nextRenewalOn,
  Value<SubscribedVia> subscribedVia,
  Value<String?> paymentLabel,
  Value<bool> isTrial,
  Value<DateTime?> trialEndsOn,
  Value<String?> cancelUrl,
  Value<String?> cancelSteps,
  Value<int> reminderOffsetDays,
  Value<SubscriptionStatus> status,
  Value<DateTime?> startedOn,
  Value<bool> sharedWithFamily,
  Value<int> rowid,
});

class $$SubscriptionsTableFilterComposer extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get serviceKey =>
      $composableBuilder(column: $table.serviceKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<BillingCycle, BillingCycle, String> get billingCycle =>
      $composableBuilder(
        column: $table.billingCycle,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get cycleDays =>
      $composableBuilder(column: $table.cycleDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get billingDay =>
      $composableBuilder(column: $table.billingDay, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get nextRenewalOn =>
      $composableBuilder(
        column: $table.nextRenewalOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<SubscribedVia, SubscribedVia, String> get subscribedVia =>
      $composableBuilder(
        column: $table.subscribedVia,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get paymentLabel =>
      $composableBuilder(column: $table.paymentLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isTrial =>
      $composableBuilder(column: $table.isTrial, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get trialEndsOn => $composableBuilder(
    column: $table.trialEndsOn,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get cancelUrl =>
      $composableBuilder(column: $table.cancelUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cancelSteps =>
      $composableBuilder(column: $table.cancelSteps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderOffsetDays => $composableBuilder(
    column: $table.reminderOffsetDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SubscriptionStatus, SubscriptionStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get startedOn => $composableBuilder(
    column: $table.startedOn,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get sharedWithFamily => $composableBuilder(
    column: $table.sharedWithFamily,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SubscriptionsTableOrderingComposer extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serviceKey =>
      $composableBuilder(column: $table.serviceKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get billingCycle =>
      $composableBuilder(column: $table.billingCycle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cycleDays =>
      $composableBuilder(column: $table.cycleDays, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get billingDay =>
      $composableBuilder(column: $table.billingDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nextRenewalOn => $composableBuilder(
    column: $table.nextRenewalOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subscribedVia => $composableBuilder(
    column: $table.subscribedVia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentLabel =>
      $composableBuilder(column: $table.paymentLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isTrial =>
      $composableBuilder(column: $table.isTrial, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trialEndsOn =>
      $composableBuilder(column: $table.trialEndsOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cancelUrl =>
      $composableBuilder(column: $table.cancelUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cancelSteps =>
      $composableBuilder(column: $table.cancelSteps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderOffsetDays => $composableBuilder(
    column: $table.reminderOffsetDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startedOn =>
      $composableBuilder(column: $table.startedOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get sharedWithFamily => $composableBuilder(
    column: $table.sharedWithFamily,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubscriptionsTableAnnotationComposer extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get serviceKey =>
      $composableBuilder(column: $table.serviceKey, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BillingCycle, String> get billingCycle =>
      $composableBuilder(column: $table.billingCycle, builder: (column) => column);

  GeneratedColumn<int> get cycleDays =>
      $composableBuilder(column: $table.cycleDays, builder: (column) => column);

  GeneratedColumn<int> get billingDay =>
      $composableBuilder(column: $table.billingDay, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get nextRenewalOn =>
      $composableBuilder(column: $table.nextRenewalOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SubscribedVia, String> get subscribedVia =>
      $composableBuilder(column: $table.subscribedVia, builder: (column) => column);

  GeneratedColumn<String> get paymentLabel =>
      $composableBuilder(column: $table.paymentLabel, builder: (column) => column);

  GeneratedColumn<bool> get isTrial =>
      $composableBuilder(column: $table.isTrial, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get trialEndsOn =>
      $composableBuilder(column: $table.trialEndsOn, builder: (column) => column);

  GeneratedColumn<String> get cancelUrl =>
      $composableBuilder(column: $table.cancelUrl, builder: (column) => column);

  GeneratedColumn<String> get cancelSteps =>
      $composableBuilder(column: $table.cancelSteps, builder: (column) => column);

  GeneratedColumn<int> get reminderOffsetDays =>
      $composableBuilder(column: $table.reminderOffsetDays, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SubscriptionStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get startedOn =>
      $composableBuilder(column: $table.startedOn, builder: (column) => column);

  GeneratedColumn<bool> get sharedWithFamily =>
      $composableBuilder(column: $table.sharedWithFamily, builder: (column) => column);
}

class $$SubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubscriptionsTable,
          SubscriptionRow,
          $$SubscriptionsTableFilterComposer,
          $$SubscriptionsTableOrderingComposer,
          $$SubscriptionsTableAnnotationComposer,
          $$SubscriptionsTableCreateCompanionBuilder,
          $$SubscriptionsTableUpdateCompanionBuilder,
          (SubscriptionRow, BaseReferences<_$AppDatabase, $SubscriptionsTable, SubscriptionRow>),
          SubscriptionRow,
          PrefetchHooks Function()
        > {
  $$SubscriptionsTableTableManager(_$AppDatabase db, $SubscriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubscriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String?> serviceKey = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<BillingCycle> billingCycle = const Value.absent(),
                Value<int?> cycleDays = const Value.absent(),
                Value<int?> billingDay = const Value.absent(),
                Value<DateTime> nextRenewalOn = const Value.absent(),
                Value<SubscribedVia> subscribedVia = const Value.absent(),
                Value<String?> paymentLabel = const Value.absent(),
                Value<bool> isTrial = const Value.absent(),
                Value<DateTime?> trialEndsOn = const Value.absent(),
                Value<String?> cancelUrl = const Value.absent(),
                Value<String?> cancelSteps = const Value.absent(),
                Value<int> reminderOffsetDays = const Value.absent(),
                Value<SubscriptionStatus> status = const Value.absent(),
                Value<DateTime?> startedOn = const Value.absent(),
                Value<bool> sharedWithFamily = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubscriptionsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                ownerId: ownerId,
                syncState: syncState,
                serviceKey: serviceKey,
                name: name,
                amountMinor: amountMinor,
                currency: currency,
                billingCycle: billingCycle,
                cycleDays: cycleDays,
                billingDay: billingDay,
                nextRenewalOn: nextRenewalOn,
                subscribedVia: subscribedVia,
                paymentLabel: paymentLabel,
                isTrial: isTrial,
                trialEndsOn: trialEndsOn,
                cancelUrl: cancelUrl,
                cancelSteps: cancelSteps,
                reminderOffsetDays: reminderOffsetDays,
                status: status,
                startedOn: startedOn,
                sharedWithFamily: sharedWithFamily,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
                Value<String?> serviceKey = const Value.absent(),
                required String name,
                Value<int> amountMinor = const Value.absent(),
                required String currency,
                Value<BillingCycle> billingCycle = const Value.absent(),
                Value<int?> cycleDays = const Value.absent(),
                Value<int?> billingDay = const Value.absent(),
                required DateTime nextRenewalOn,
                Value<SubscribedVia> subscribedVia = const Value.absent(),
                Value<String?> paymentLabel = const Value.absent(),
                Value<bool> isTrial = const Value.absent(),
                Value<DateTime?> trialEndsOn = const Value.absent(),
                Value<String?> cancelUrl = const Value.absent(),
                Value<String?> cancelSteps = const Value.absent(),
                Value<int> reminderOffsetDays = const Value.absent(),
                Value<SubscriptionStatus> status = const Value.absent(),
                Value<DateTime?> startedOn = const Value.absent(),
                Value<bool> sharedWithFamily = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubscriptionsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                ownerId: ownerId,
                syncState: syncState,
                serviceKey: serviceKey,
                name: name,
                amountMinor: amountMinor,
                currency: currency,
                billingCycle: billingCycle,
                cycleDays: cycleDays,
                billingDay: billingDay,
                nextRenewalOn: nextRenewalOn,
                subscribedVia: subscribedVia,
                paymentLabel: paymentLabel,
                isTrial: isTrial,
                trialEndsOn: trialEndsOn,
                cancelUrl: cancelUrl,
                cancelSteps: cancelSteps,
                reminderOffsetDays: reminderOffsetDays,
                status: status,
                startedOn: startedOn,
                sharedWithFamily: sharedWithFamily,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubscriptionsTable, SubscriptionRow>(table),
                  BaseReferences<_$AppDatabase, $SubscriptionsTable, SubscriptionRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubscriptionsTable,
      SubscriptionRow,
      $$SubscriptionsTableFilterComposer,
      $$SubscriptionsTableOrderingComposer,
      $$SubscriptionsTableAnnotationComposer,
      $$SubscriptionsTableCreateCompanionBuilder,
      $$SubscriptionsTableUpdateCompanionBuilder,
      (SubscriptionRow, BaseReferences<_$AppDatabase, $SubscriptionsTable, SubscriptionRow>),
      SubscriptionRow,
      PrefetchHooks Function()
    >;
typedef $$UserSettingsTableCreateCompanionBuilder = UserSettingsCompanion Function({
  Value<int> id,
  Value<List<int>> defaultDocOffsetsDays,
  Value<int> defaultSubOffsetDays,
  Value<String> reminderTime,
  Value<String?> currency,
  Value<String> backupProvider,
  Value<bool> documentReminders,
  Value<bool> subscriptionReminders,
  Value<DateTime> updatedAt,
  Value<SyncState> syncState,
});
typedef $$UserSettingsTableUpdateCompanionBuilder = UserSettingsCompanion Function({
  Value<int> id,
  Value<List<int>> defaultDocOffsetsDays,
  Value<int> defaultSubOffsetDays,
  Value<String> reminderTime,
  Value<String?> currency,
  Value<String> backupProvider,
  Value<bool> documentReminders,
  Value<bool> subscriptionReminders,
  Value<DateTime> updatedAt,
  Value<SyncState> syncState,
});

class $$UserSettingsTableFilterComposer extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<int>, List<int>, String> get defaultDocOffsetsDays =>
      $composableBuilder(
        column: $table.defaultDocOffsetsDays,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get defaultSubOffsetDays => $composableBuilder(
    column: $table.defaultSubOffsetDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderTime =>
      $composableBuilder(column: $table.reminderTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get backupProvider =>
      $composableBuilder(column: $table.backupProvider, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get documentReminders => $composableBuilder(
    column: $table.documentReminders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get subscriptionReminders => $composableBuilder(
    column: $table.subscriptionReminders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncState, SyncState, String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$UserSettingsTableOrderingComposer extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get defaultDocOffsetsDays => $composableBuilder(
    column: $table.defaultDocOffsetsDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultSubOffsetDays => $composableBuilder(
    column: $table.defaultSubOffsetDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderTime =>
      $composableBuilder(column: $table.reminderTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get backupProvider => $composableBuilder(
    column: $table.backupProvider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get documentReminders => $composableBuilder(
    column: $table.documentReminders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get subscriptionReminders => $composableBuilder(
    column: $table.subscriptionReminders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => ColumnOrderings(column));
}

class $$UserSettingsTableAnnotationComposer extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get defaultDocOffsetsDays =>
      $composableBuilder(column: $table.defaultDocOffsetsDays, builder: (column) => column);

  GeneratedColumn<int> get defaultSubOffsetDays =>
      $composableBuilder(column: $table.defaultSubOffsetDays, builder: (column) => column);

  GeneratedColumn<String> get reminderTime =>
      $composableBuilder(column: $table.reminderTime, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get backupProvider =>
      $composableBuilder(column: $table.backupProvider, builder: (column) => column);

  GeneratedColumn<bool> get documentReminders =>
      $composableBuilder(column: $table.documentReminders, builder: (column) => column);

  GeneratedColumn<bool> get subscriptionReminders =>
      $composableBuilder(column: $table.subscriptionReminders, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncState, String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);
}

class $$UserSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserSettingsTable,
          UserSettingsRow,
          $$UserSettingsTableFilterComposer,
          $$UserSettingsTableOrderingComposer,
          $$UserSettingsTableAnnotationComposer,
          $$UserSettingsTableCreateCompanionBuilder,
          $$UserSettingsTableUpdateCompanionBuilder,
          (UserSettingsRow, BaseReferences<_$AppDatabase, $UserSettingsTable, UserSettingsRow>),
          UserSettingsRow,
          PrefetchHooks Function()
        > {
  $$UserSettingsTableTableManager(_$AppDatabase db, $UserSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$UserSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$UserSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<List<int>> defaultDocOffsetsDays = const Value.absent(),
                Value<int> defaultSubOffsetDays = const Value.absent(),
                Value<String> reminderTime = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String> backupProvider = const Value.absent(),
                Value<bool> documentReminders = const Value.absent(),
                Value<bool> subscriptionReminders = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
              }) => UserSettingsCompanion(
                id: id,
                defaultDocOffsetsDays: defaultDocOffsetsDays,
                defaultSubOffsetDays: defaultSubOffsetDays,
                reminderTime: reminderTime,
                currency: currency,
                backupProvider: backupProvider,
                documentReminders: documentReminders,
                subscriptionReminders: subscriptionReminders,
                updatedAt: updatedAt,
                syncState: syncState,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<List<int>> defaultDocOffsetsDays = const Value.absent(),
                Value<int> defaultSubOffsetDays = const Value.absent(),
                Value<String> reminderTime = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String> backupProvider = const Value.absent(),
                Value<bool> documentReminders = const Value.absent(),
                Value<bool> subscriptionReminders = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<SyncState> syncState = const Value.absent(),
              }) => UserSettingsCompanion.insert(
                id: id,
                defaultDocOffsetsDays: defaultDocOffsetsDays,
                defaultSubOffsetDays: defaultSubOffsetDays,
                reminderTime: reminderTime,
                currency: currency,
                backupProvider: backupProvider,
                documentReminders: documentReminders,
                subscriptionReminders: subscriptionReminders,
                updatedAt: updatedAt,
                syncState: syncState,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserSettingsTable, UserSettingsRow>(table),
                  BaseReferences<_$AppDatabase, $UserSettingsTable, UserSettingsRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserSettingsTable,
      UserSettingsRow,
      $$UserSettingsTableFilterComposer,
      $$UserSettingsTableOrderingComposer,
      $$UserSettingsTableAnnotationComposer,
      $$UserSettingsTableCreateCompanionBuilder,
      $$UserSettingsTableUpdateCompanionBuilder,
      (UserSettingsRow, BaseReferences<_$AppDatabase, $UserSettingsTable, UserSettingsRow>),
      UserSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$FamiliesTableCreateCompanionBuilder = FamiliesCompanion Function({
  required String id,
  required String name,
  required DateTime resetAt,
  Value<int> rowid,
});
typedef $$FamiliesTableUpdateCompanionBuilder = FamiliesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<DateTime> resetAt,
  Value<int> rowid,
});

class $$FamiliesTableFilterComposer extends Composer<_$AppDatabase, $FamiliesTable> {
  $$FamiliesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get resetAt =>
      $composableBuilder(column: $table.resetAt, builder: (column) => ColumnFilters(column));
}

class $$FamiliesTableOrderingComposer extends Composer<_$AppDatabase, $FamiliesTable> {
  $$FamiliesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get resetAt =>
      $composableBuilder(column: $table.resetAt, builder: (column) => ColumnOrderings(column));
}

class $$FamiliesTableAnnotationComposer extends Composer<_$AppDatabase, $FamiliesTable> {
  $$FamiliesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get resetAt =>
      $composableBuilder(column: $table.resetAt, builder: (column) => column);
}

class $$FamiliesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FamiliesTable,
          FamilyRow,
          $$FamiliesTableFilterComposer,
          $$FamiliesTableOrderingComposer,
          $$FamiliesTableAnnotationComposer,
          $$FamiliesTableCreateCompanionBuilder,
          $$FamiliesTableUpdateCompanionBuilder,
          (FamilyRow, BaseReferences<_$AppDatabase, $FamiliesTable, FamilyRow>),
          FamilyRow,
          PrefetchHooks Function()
        > {
  $$FamiliesTableTableManager(_$AppDatabase db, $FamiliesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$FamiliesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$FamiliesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamiliesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<DateTime> resetAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => FamiliesCompanion(id: id, name: name, resetAt: resetAt, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String name,
            required DateTime resetAt,
            Value<int> rowid = const Value.absent(),
          }) => FamiliesCompanion.insert(id: id, name: name, resetAt: resetAt, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamiliesTable, FamilyRow>(table),
                  BaseReferences<_$AppDatabase, $FamiliesTable, FamilyRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FamiliesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FamiliesTable,
      FamilyRow,
      $$FamiliesTableFilterComposer,
      $$FamiliesTableOrderingComposer,
      $$FamiliesTableAnnotationComposer,
      $$FamiliesTableCreateCompanionBuilder,
      $$FamiliesTableUpdateCompanionBuilder,
      (FamilyRow, BaseReferences<_$AppDatabase, $FamiliesTable, FamilyRow>),
      FamilyRow,
      PrefetchHooks Function()
    >;
typedef $$FamilyMembersTableCreateCompanionBuilder = FamilyMembersCompanion Function({
  required String userId,
  required String familyId,
  required String displayName,
  required String role,
  required DateTime joinedAt,
  Value<int> rowid,
});
typedef $$FamilyMembersTableUpdateCompanionBuilder = FamilyMembersCompanion Function({
  Value<String> userId,
  Value<String> familyId,
  Value<String> displayName,
  Value<String> role,
  Value<DateTime> joinedAt,
  Value<int> rowid,
});

class $$FamilyMembersTableFilterComposer extends Composer<_$AppDatabase, $FamilyMembersTable> {
  $$FamilyMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName =>
      $composableBuilder(column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => ColumnFilters(column));
}

class $$FamilyMembersTableOrderingComposer extends Composer<_$AppDatabase, $FamilyMembersTable> {
  $$FamilyMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName =>
      $composableBuilder(column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => ColumnOrderings(column));
}

class $$FamilyMembersTableAnnotationComposer extends Composer<_$AppDatabase, $FamilyMembersTable> {
  $$FamilyMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get displayName =>
      $composableBuilder(column: $table.displayName, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);
}

class $$FamilyMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FamilyMembersTable,
          FamilyMemberRow,
          $$FamilyMembersTableFilterComposer,
          $$FamilyMembersTableOrderingComposer,
          $$FamilyMembersTableAnnotationComposer,
          $$FamilyMembersTableCreateCompanionBuilder,
          $$FamilyMembersTableUpdateCompanionBuilder,
          (FamilyMemberRow, BaseReferences<_$AppDatabase, $FamilyMembersTable, FamilyMemberRow>),
          FamilyMemberRow,
          PrefetchHooks Function()
        > {
  $$FamilyMembersTableTableManager(_$AppDatabase db, $FamilyMembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$FamilyMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamilyMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamilyMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<DateTime> joinedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamilyMembersCompanion(
                userId: userId,
                familyId: familyId,
                displayName: displayName,
                role: role,
                joinedAt: joinedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String familyId,
                required String displayName,
                required String role,
                required DateTime joinedAt,
                Value<int> rowid = const Value.absent(),
              }) => FamilyMembersCompanion.insert(
                userId: userId,
                familyId: familyId,
                displayName: displayName,
                role: role,
                joinedAt: joinedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamilyMembersTable, FamilyMemberRow>(table),
                  BaseReferences<_$AppDatabase, $FamilyMembersTable, FamilyMemberRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FamilyMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FamilyMembersTable,
      FamilyMemberRow,
      $$FamilyMembersTableFilterComposer,
      $$FamilyMembersTableOrderingComposer,
      $$FamilyMembersTableAnnotationComposer,
      $$FamilyMembersTableCreateCompanionBuilder,
      $$FamilyMembersTableUpdateCompanionBuilder,
      (FamilyMemberRow, BaseReferences<_$AppDatabase, $FamilyMembersTable, FamilyMemberRow>),
      FamilyMemberRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PeopleTableTableManager get people => $$PeopleTableTableManager(_db, _db.people);
  $$ItemsTableTableManager get items => $$ItemsTableTableManager(_db, _db.items);
  $$SubscriptionsTableTableManager get subscriptions =>
      $$SubscriptionsTableTableManager(_db, _db.subscriptions);
  $$UserSettingsTableTableManager get userSettings =>
      $$UserSettingsTableTableManager(_db, _db.userSettings);
  $$FamiliesTableTableManager get families => $$FamiliesTableTableManager(_db, _db.families);
  $$FamilyMembersTableTableManager get familyMembers =>
      $$FamilyMembersTableTableManager(_db, _db.familyMembers);
}

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'44154e51c3f3079ee293d8ad0ebd1e17cca871ed';
