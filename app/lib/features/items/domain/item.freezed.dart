// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Item {

 String get id; String get title; ItemCategory get category;/// A key from the document type catalogue (`DocumentType.wire`, ADR 0005), or null for an
/// untyped document. A key this version doesn't know is kept as it is.
 String? get docType; String? get personId; DateTime? get issuedOn; DateTime? get expiresOn;/// Where the physical original is kept, e.g. "Bedroom drawer".
 String? get originalLocation; String? get notes; List<int> get reminderOffsetsDays; ItemStatus get status;/// The family can see it, read-only (ADR 0004). Set by the owner.
 bool get sharedWithFamily;/// Null when it's the user's own. Otherwise the family member who shared it: a read-only
/// copy that can't be saved or deleted here.
 String? get ownerId;
/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemCopyWith<Item> get copyWith => _$ItemCopyWithImpl<Item>(this as Item, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Item;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Item&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.docType, _this.docType) || other.docType == _this.docType)&&(identical(other.personId, _this.personId) || other.personId == _this.personId)&&(identical(other.issuedOn, _this.issuedOn) || other.issuedOn == _this.issuedOn)&&(identical(other.expiresOn, _this.expiresOn) || other.expiresOn == _this.expiresOn)&&(identical(other.originalLocation, _this.originalLocation) || other.originalLocation == _this.originalLocation)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.reminderOffsetsDays, _this.reminderOffsetsDays)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.sharedWithFamily, _this.sharedWithFamily) || other.sharedWithFamily == _this.sharedWithFamily)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId));
}


@override
int get hashCode {
  final _this = this as Item;
  return Object.hash(runtimeType,_this.id,_this.title,_this.category,_this.docType,_this.personId,_this.issuedOn,_this.expiresOn,_this.originalLocation,_this.notes,const DeepCollectionEquality().hash(_this.reminderOffsetsDays),_this.status,_this.sharedWithFamily,_this.ownerId);
}

@override
String toString() {
  final _this = this as Item;
  return 'Item(id: ${_this.id}, title: ${_this.title}, category: ${_this.category}, docType: ${_this.docType}, personId: ${_this.personId}, issuedOn: ${_this.issuedOn}, expiresOn: ${_this.expiresOn}, originalLocation: ${_this.originalLocation}, notes: ${_this.notes}, reminderOffsetsDays: ${_this.reminderOffsetsDays}, status: ${_this.status}, sharedWithFamily: ${_this.sharedWithFamily}, ownerId: ${_this.ownerId})';
}


}

/// @nodoc
abstract mixin class $ItemCopyWith<$Res>  {
  factory $ItemCopyWith(Item value, $Res Function(Item) _then) = _$ItemCopyWithImpl;
@useResult
$Res call({
 String id, String title, ItemCategory category, String? docType, String? personId, DateTime? issuedOn, DateTime? expiresOn, String? originalLocation, String? notes, List<int> reminderOffsetsDays, ItemStatus status, bool sharedWithFamily, String? ownerId
});




}
/// @nodoc
class _$ItemCopyWithImpl<$Res>
    implements $ItemCopyWith<$Res> {
  _$ItemCopyWithImpl(this._self, this._then);

  final Item _self;
  final $Res Function(Item) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? category = null,Object? docType = freezed,Object? personId = freezed,Object? issuedOn = freezed,Object? expiresOn = freezed,Object? originalLocation = freezed,Object? notes = freezed,Object? reminderOffsetsDays = null,Object? status = null,Object? sharedWithFamily = null,Object? ownerId = freezed,}) {
  return _then(Item(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ItemCategory,docType: freezed == docType ? _self.docType : docType // ignore: cast_nullable_to_non_nullable
as String?,personId: freezed == personId ? _self.personId : personId // ignore: cast_nullable_to_non_nullable
as String?,issuedOn: freezed == issuedOn ? _self.issuedOn : issuedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresOn: freezed == expiresOn ? _self.expiresOn : expiresOn // ignore: cast_nullable_to_non_nullable
as DateTime?,originalLocation: freezed == originalLocation ? _self.originalLocation : originalLocation // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,reminderOffsetsDays: null == reminderOffsetsDays ? _self.reminderOffsetsDays : reminderOffsetsDays // ignore: cast_nullable_to_non_nullable
as List<int>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ItemStatus,sharedWithFamily: null == sharedWithFamily ? _self.sharedWithFamily : sharedWithFamily // ignore: cast_nullable_to_non_nullable
as bool,ownerId: freezed == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Item].
extension ItemPatterns on Item {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Item value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Item() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Item value)  $default,){
final _that = this;
switch (_that) {
case _Item():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Item value)?  $default,){
final _that = this;
switch (_that) {
case _Item() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  ItemCategory category,  String? docType,  String? personId,  DateTime? issuedOn,  DateTime? expiresOn,  String? originalLocation,  String? notes,  List<int> reminderOffsetsDays,  ItemStatus status,  bool sharedWithFamily,  String? ownerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Item() when $default != null:
return $default(_that.id,_that.title,_that.category,_that.docType,_that.personId,_that.issuedOn,_that.expiresOn,_that.originalLocation,_that.notes,_that.reminderOffsetsDays,_that.status,_that.sharedWithFamily,_that.ownerId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  ItemCategory category,  String? docType,  String? personId,  DateTime? issuedOn,  DateTime? expiresOn,  String? originalLocation,  String? notes,  List<int> reminderOffsetsDays,  ItemStatus status,  bool sharedWithFamily,  String? ownerId)  $default,) {final _that = this;
switch (_that) {
case _Item():
return $default(_that.id,_that.title,_that.category,_that.docType,_that.personId,_that.issuedOn,_that.expiresOn,_that.originalLocation,_that.notes,_that.reminderOffsetsDays,_that.status,_that.sharedWithFamily,_that.ownerId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  ItemCategory category,  String? docType,  String? personId,  DateTime? issuedOn,  DateTime? expiresOn,  String? originalLocation,  String? notes,  List<int> reminderOffsetsDays,  ItemStatus status,  bool sharedWithFamily,  String? ownerId)?  $default,) {final _that = this;
switch (_that) {
case _Item() when $default != null:
return $default(_that.id,_that.title,_that.category,_that.docType,_that.personId,_that.issuedOn,_that.expiresOn,_that.originalLocation,_that.notes,_that.reminderOffsetsDays,_that.status,_that.sharedWithFamily,_that.ownerId);case _:
  return null;

}
}

}

/// @nodoc


class _Item implements Item {
  const _Item({required this.id, required this.title, this.category = ItemCategory.other, this.docType, this.personId, this.issuedOn, this.expiresOn, this.originalLocation, this.notes,  List<int> reminderOffsetsDays = const [60, 30, 7], this.status = ItemStatus.active, this.sharedWithFamily = false, this.ownerId}): _reminderOffsetsDays = reminderOffsetsDays;
  

@override final  String id;
@override final  String title;
@override@JsonKey() final  ItemCategory category;
/// A key from the document type catalogue (`DocumentType.wire`, ADR 0005), or null for an
/// untyped document. A key this version doesn't know is kept as it is.
@override final  String? docType;
@override final  String? personId;
@override final  DateTime? issuedOn;
@override final  DateTime? expiresOn;
/// Where the physical original is kept, e.g. "Bedroom drawer".
@override final  String? originalLocation;
@override final  String? notes;
 final  List<int> _reminderOffsetsDays;
@override@JsonKey() List<int> get reminderOffsetsDays {
  if (_reminderOffsetsDays is EqualUnmodifiableListView) return _reminderOffsetsDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reminderOffsetsDays);
}

@override@JsonKey() final  ItemStatus status;
/// The family can see it, read-only (ADR 0004). Set by the owner.
@override@JsonKey() final  bool sharedWithFamily;
/// Null when it's the user's own. Otherwise the family member who shared it: a read-only
/// copy that can't be saved or deleted here.
@override final  String? ownerId;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemCopyWith<_Item> get copyWith => __$ItemCopyWithImpl<_Item>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Item&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.category, category) || other.category == category)&&(identical(other.docType, docType) || other.docType == docType)&&(identical(other.personId, personId) || other.personId == personId)&&(identical(other.issuedOn, issuedOn) || other.issuedOn == issuedOn)&&(identical(other.expiresOn, expiresOn) || other.expiresOn == expiresOn)&&(identical(other.originalLocation, originalLocation) || other.originalLocation == originalLocation)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.reminderOffsetsDays, _reminderOffsetsDays)&&(identical(other.status, status) || other.status == status)&&(identical(other.sharedWithFamily, sharedWithFamily) || other.sharedWithFamily == sharedWithFamily)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,category,docType,personId,issuedOn,expiresOn,originalLocation,notes,const DeepCollectionEquality().hash(_reminderOffsetsDays),status,sharedWithFamily,ownerId);
}

@override
String toString() {
    return 'Item(id: $id, title: $title, category: $category, docType: $docType, personId: $personId, issuedOn: $issuedOn, expiresOn: $expiresOn, originalLocation: $originalLocation, notes: $notes, reminderOffsetsDays: $reminderOffsetsDays, status: $status, sharedWithFamily: $sharedWithFamily, ownerId: $ownerId)';
}


}

/// @nodoc
abstract mixin class _$ItemCopyWith<$Res> implements $ItemCopyWith<$Res> {
  factory _$ItemCopyWith(_Item value, $Res Function(_Item) _then) = __$ItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, ItemCategory category, String? docType, String? personId, DateTime? issuedOn, DateTime? expiresOn, String? originalLocation, String? notes, List<int> reminderOffsetsDays, ItemStatus status, bool sharedWithFamily, String? ownerId
});




}
/// @nodoc
class __$ItemCopyWithImpl<$Res>
    implements _$ItemCopyWith<$Res> {
  __$ItemCopyWithImpl(this._self, this._then);

  final _Item _self;
  final $Res Function(_Item) _then;

/// Create a copy of Item
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? category = null,Object? docType = freezed,Object? personId = freezed,Object? issuedOn = freezed,Object? expiresOn = freezed,Object? originalLocation = freezed,Object? notes = freezed,Object? reminderOffsetsDays = null,Object? status = null,Object? sharedWithFamily = null,Object? ownerId = freezed,}) {
  return _then(_Item(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ItemCategory,docType: freezed == docType ? _self.docType : docType // ignore: cast_nullable_to_non_nullable
as String?,personId: freezed == personId ? _self.personId : personId // ignore: cast_nullable_to_non_nullable
as String?,issuedOn: freezed == issuedOn ? _self.issuedOn : issuedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresOn: freezed == expiresOn ? _self.expiresOn : expiresOn // ignore: cast_nullable_to_non_nullable
as DateTime?,originalLocation: freezed == originalLocation ? _self.originalLocation : originalLocation // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,reminderOffsetsDays: null == reminderOffsetsDays ? _self._reminderOffsetsDays : reminderOffsetsDays // ignore: cast_nullable_to_non_nullable
as List<int>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ItemStatus,sharedWithFamily: null == sharedWithFamily ? _self.sharedWithFamily : sharedWithFamily // ignore: cast_nullable_to_non_nullable
as bool,ownerId: freezed == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
