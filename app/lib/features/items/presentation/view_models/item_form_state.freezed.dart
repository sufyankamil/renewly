// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ItemFormState {

 String get title; ItemCategory get category;/// The document type key (ADR 0005), or null for none. May be a key from a newer app that
/// this version doesn't know: it is kept unless the user picks another.
 String? get docType;/// The types the picker offers, for where the user lives.
 List<DocumentType> get offeredTypes; DateTime? get issuedOn; DateTime? get expiresOn; String get originalLocation; String get notes;/// Days before the expiry date, largest first.
 List<int> get reminderOffsetsDays;/// Share with family (ADR 0004): the family sees it, read-only, and gets its reminders.
 bool get sharedWithFamily;/// Whether the user is in a family, so the share switch is shown.
 bool get inFamily;/// The saved document being edited, or null for a new one. Fields the form doesn't show
/// (id, person, status) are kept from it on save.
 Item? get original;/// Scanned page images, saved with the new document (`s-scan`). Empty when added by hand.
 List<String> get pages;/// True while the scanner is open.
 bool get scanning;/// True while the scan's text is being read.
 bool get reading;/// Fields filled in from the scan and not changed since: marked for the user to check.
 Set<ScanField> get fromScan;/// Fields the scan couldn't fill in, still empty: highlighted for the user to add.
 Set<ScanField> get notFound;/// AI reading of the scan's text, offered after the scan is read on the device.
 AiStatus get ai;/// Fields filled in by AI reading and not changed since: marked "AI" for the user to check.
 Set<ScanField> get fromAi;/// Errors stay hidden until the first save attempt.
 bool get showErrors;/// The last save: loading while writing, an error if it failed.
 AsyncValue<void> get submission;
/// Create a copy of ItemFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemFormStateCopyWith<ItemFormState> get copyWith => _$ItemFormStateCopyWithImpl<ItemFormState>(this as ItemFormState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ItemFormState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemFormState&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.docType, _this.docType) || other.docType == _this.docType)&&const DeepCollectionEquality().equals(other.offeredTypes, _this.offeredTypes)&&(identical(other.issuedOn, _this.issuedOn) || other.issuedOn == _this.issuedOn)&&(identical(other.expiresOn, _this.expiresOn) || other.expiresOn == _this.expiresOn)&&(identical(other.originalLocation, _this.originalLocation) || other.originalLocation == _this.originalLocation)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.reminderOffsetsDays, _this.reminderOffsetsDays)&&(identical(other.sharedWithFamily, _this.sharedWithFamily) || other.sharedWithFamily == _this.sharedWithFamily)&&(identical(other.inFamily, _this.inFamily) || other.inFamily == _this.inFamily)&&(identical(other.original, _this.original) || other.original == _this.original)&&const DeepCollectionEquality().equals(other.pages, _this.pages)&&(identical(other.scanning, _this.scanning) || other.scanning == _this.scanning)&&(identical(other.reading, _this.reading) || other.reading == _this.reading)&&const DeepCollectionEquality().equals(other.fromScan, _this.fromScan)&&const DeepCollectionEquality().equals(other.notFound, _this.notFound)&&(identical(other.ai, _this.ai) || other.ai == _this.ai)&&const DeepCollectionEquality().equals(other.fromAi, _this.fromAi)&&(identical(other.showErrors, _this.showErrors) || other.showErrors == _this.showErrors)&&(identical(other.submission, _this.submission) || other.submission == _this.submission));
}


@override
int get hashCode {
  final _this = this as ItemFormState;
  return Object.hashAll([runtimeType,_this.title,_this.category,_this.docType,const DeepCollectionEquality().hash(_this.offeredTypes),_this.issuedOn,_this.expiresOn,_this.originalLocation,_this.notes,const DeepCollectionEquality().hash(_this.reminderOffsetsDays),_this.sharedWithFamily,_this.inFamily,_this.original,const DeepCollectionEquality().hash(_this.pages),_this.scanning,_this.reading,const DeepCollectionEquality().hash(_this.fromScan),const DeepCollectionEquality().hash(_this.notFound),_this.ai,const DeepCollectionEquality().hash(_this.fromAi),_this.showErrors,_this.submission]);
}

@override
String toString() {
  final _this = this as ItemFormState;
  return 'ItemFormState(title: ${_this.title}, category: ${_this.category}, docType: ${_this.docType}, offeredTypes: ${_this.offeredTypes}, issuedOn: ${_this.issuedOn}, expiresOn: ${_this.expiresOn}, originalLocation: ${_this.originalLocation}, notes: ${_this.notes}, reminderOffsetsDays: ${_this.reminderOffsetsDays}, sharedWithFamily: ${_this.sharedWithFamily}, inFamily: ${_this.inFamily}, original: ${_this.original}, pages: ${_this.pages}, scanning: ${_this.scanning}, reading: ${_this.reading}, fromScan: ${_this.fromScan}, notFound: ${_this.notFound}, ai: ${_this.ai}, fromAi: ${_this.fromAi}, showErrors: ${_this.showErrors}, submission: ${_this.submission})';
}


}

/// @nodoc
abstract mixin class $ItemFormStateCopyWith<$Res>  {
  factory $ItemFormStateCopyWith(ItemFormState value, $Res Function(ItemFormState) _then) = _$ItemFormStateCopyWithImpl;
@useResult
$Res call({
 String title, ItemCategory category, String? docType, List<DocumentType> offeredTypes, DateTime? issuedOn, DateTime? expiresOn, String originalLocation, String notes, List<int> reminderOffsetsDays, bool sharedWithFamily, bool inFamily, Item? original, List<String> pages, bool scanning, bool reading, Set<ScanField> fromScan, Set<ScanField> notFound, AiStatus ai, Set<ScanField> fromAi, bool showErrors, AsyncValue<void> submission
});


$ItemCopyWith<$Res>? get original;

}
/// @nodoc
class _$ItemFormStateCopyWithImpl<$Res>
    implements $ItemFormStateCopyWith<$Res> {
  _$ItemFormStateCopyWithImpl(this._self, this._then);

  final ItemFormState _self;
  final $Res Function(ItemFormState) _then;

/// Create a copy of ItemFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? category = null,Object? docType = freezed,Object? offeredTypes = null,Object? issuedOn = freezed,Object? expiresOn = freezed,Object? originalLocation = null,Object? notes = null,Object? reminderOffsetsDays = null,Object? sharedWithFamily = null,Object? inFamily = null,Object? original = freezed,Object? pages = null,Object? scanning = null,Object? reading = null,Object? fromScan = null,Object? notFound = null,Object? ai = null,Object? fromAi = null,Object? showErrors = null,Object? submission = null,}) {
  return _then(ItemFormState(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ItemCategory,docType: freezed == docType ? _self.docType : docType // ignore: cast_nullable_to_non_nullable
as String?,offeredTypes: null == offeredTypes ? _self.offeredTypes : offeredTypes // ignore: cast_nullable_to_non_nullable
as List<DocumentType>,issuedOn: freezed == issuedOn ? _self.issuedOn : issuedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresOn: freezed == expiresOn ? _self.expiresOn : expiresOn // ignore: cast_nullable_to_non_nullable
as DateTime?,originalLocation: null == originalLocation ? _self.originalLocation : originalLocation // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,reminderOffsetsDays: null == reminderOffsetsDays ? _self.reminderOffsetsDays : reminderOffsetsDays // ignore: cast_nullable_to_non_nullable
as List<int>,sharedWithFamily: null == sharedWithFamily ? _self.sharedWithFamily : sharedWithFamily // ignore: cast_nullable_to_non_nullable
as bool,inFamily: null == inFamily ? _self.inFamily : inFamily // ignore: cast_nullable_to_non_nullable
as bool,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Item?,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as List<String>,scanning: null == scanning ? _self.scanning : scanning // ignore: cast_nullable_to_non_nullable
as bool,reading: null == reading ? _self.reading : reading // ignore: cast_nullable_to_non_nullable
as bool,fromScan: null == fromScan ? _self.fromScan : fromScan // ignore: cast_nullable_to_non_nullable
as Set<ScanField>,notFound: null == notFound ? _self.notFound : notFound // ignore: cast_nullable_to_non_nullable
as Set<ScanField>,ai: null == ai ? _self.ai : ai // ignore: cast_nullable_to_non_nullable
as AiStatus,fromAi: null == fromAi ? _self.fromAi : fromAi // ignore: cast_nullable_to_non_nullable
as Set<ScanField>,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,submission: null == submission ? _self.submission : submission // ignore: cast_nullable_to_non_nullable
as AsyncValue<void>,
  ));
}
/// Create a copy of ItemFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $ItemCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}


/// Adds pattern-matching-related methods to [ItemFormState].
extension ItemFormStatePatterns on ItemFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemFormState value)  $default,){
final _that = this;
switch (_that) {
case _ItemFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemFormState value)?  $default,){
final _that = this;
switch (_that) {
case _ItemFormState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  ItemCategory category,  String? docType,  List<DocumentType> offeredTypes,  DateTime? issuedOn,  DateTime? expiresOn,  String originalLocation,  String notes,  List<int> reminderOffsetsDays,  bool sharedWithFamily,  bool inFamily,  Item? original,  List<String> pages,  bool scanning,  bool reading,  Set<ScanField> fromScan,  Set<ScanField> notFound,  AiStatus ai,  Set<ScanField> fromAi,  bool showErrors,  AsyncValue<void> submission)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemFormState() when $default != null:
return $default(_that.title,_that.category,_that.docType,_that.offeredTypes,_that.issuedOn,_that.expiresOn,_that.originalLocation,_that.notes,_that.reminderOffsetsDays,_that.sharedWithFamily,_that.inFamily,_that.original,_that.pages,_that.scanning,_that.reading,_that.fromScan,_that.notFound,_that.ai,_that.fromAi,_that.showErrors,_that.submission);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  ItemCategory category,  String? docType,  List<DocumentType> offeredTypes,  DateTime? issuedOn,  DateTime? expiresOn,  String originalLocation,  String notes,  List<int> reminderOffsetsDays,  bool sharedWithFamily,  bool inFamily,  Item? original,  List<String> pages,  bool scanning,  bool reading,  Set<ScanField> fromScan,  Set<ScanField> notFound,  AiStatus ai,  Set<ScanField> fromAi,  bool showErrors,  AsyncValue<void> submission)  $default,) {final _that = this;
switch (_that) {
case _ItemFormState():
return $default(_that.title,_that.category,_that.docType,_that.offeredTypes,_that.issuedOn,_that.expiresOn,_that.originalLocation,_that.notes,_that.reminderOffsetsDays,_that.sharedWithFamily,_that.inFamily,_that.original,_that.pages,_that.scanning,_that.reading,_that.fromScan,_that.notFound,_that.ai,_that.fromAi,_that.showErrors,_that.submission);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  ItemCategory category,  String? docType,  List<DocumentType> offeredTypes,  DateTime? issuedOn,  DateTime? expiresOn,  String originalLocation,  String notes,  List<int> reminderOffsetsDays,  bool sharedWithFamily,  bool inFamily,  Item? original,  List<String> pages,  bool scanning,  bool reading,  Set<ScanField> fromScan,  Set<ScanField> notFound,  AiStatus ai,  Set<ScanField> fromAi,  bool showErrors,  AsyncValue<void> submission)?  $default,) {final _that = this;
switch (_that) {
case _ItemFormState() when $default != null:
return $default(_that.title,_that.category,_that.docType,_that.offeredTypes,_that.issuedOn,_that.expiresOn,_that.originalLocation,_that.notes,_that.reminderOffsetsDays,_that.sharedWithFamily,_that.inFamily,_that.original,_that.pages,_that.scanning,_that.reading,_that.fromScan,_that.notFound,_that.ai,_that.fromAi,_that.showErrors,_that.submission);case _:
  return null;

}
}

}

/// @nodoc


class _ItemFormState extends ItemFormState {
  const _ItemFormState({this.title = '', this.category = ItemCategory.identity, this.docType,  List<DocumentType> offeredTypes = const <DocumentType>[], this.issuedOn, this.expiresOn, this.originalLocation = '', this.notes = '',  List<int> reminderOffsetsDays = const [60, 30, 7], this.sharedWithFamily = false, this.inFamily = false, this.original,  List<String> pages = const [], this.scanning = false, this.reading = false,  Set<ScanField> fromScan = const <ScanField>{},  Set<ScanField> notFound = const <ScanField>{}, this.ai = AiStatus.off,  Set<ScanField> fromAi = const <ScanField>{}, this.showErrors = false, this.submission = const AsyncData<void>(null)}): _offeredTypes = offeredTypes,_reminderOffsetsDays = reminderOffsetsDays,_pages = pages,_fromScan = fromScan,_notFound = notFound,_fromAi = fromAi,super._();
  

@override@JsonKey() final  String title;
@override@JsonKey() final  ItemCategory category;
/// The document type key (ADR 0005), or null for none. May be a key from a newer app that
/// this version doesn't know: it is kept unless the user picks another.
@override final  String? docType;
/// The types the picker offers, for where the user lives.
 final  List<DocumentType> _offeredTypes;
/// The types the picker offers, for where the user lives.
@override@JsonKey() List<DocumentType> get offeredTypes {
  if (_offeredTypes is EqualUnmodifiableListView) return _offeredTypes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_offeredTypes);
}

@override final  DateTime? issuedOn;
@override final  DateTime? expiresOn;
@override@JsonKey() final  String originalLocation;
@override@JsonKey() final  String notes;
/// Days before the expiry date, largest first.
 final  List<int> _reminderOffsetsDays;
/// Days before the expiry date, largest first.
@override@JsonKey() List<int> get reminderOffsetsDays {
  if (_reminderOffsetsDays is EqualUnmodifiableListView) return _reminderOffsetsDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reminderOffsetsDays);
}

/// Share with family (ADR 0004): the family sees it, read-only, and gets its reminders.
@override@JsonKey() final  bool sharedWithFamily;
/// Whether the user is in a family, so the share switch is shown.
@override@JsonKey() final  bool inFamily;
/// The saved document being edited, or null for a new one. Fields the form doesn't show
/// (id, person, status) are kept from it on save.
@override final  Item? original;
/// Scanned page images, saved with the new document (`s-scan`). Empty when added by hand.
 final  List<String> _pages;
/// Scanned page images, saved with the new document (`s-scan`). Empty when added by hand.
@override@JsonKey() List<String> get pages {
  if (_pages is EqualUnmodifiableListView) return _pages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pages);
}

/// True while the scanner is open.
@override@JsonKey() final  bool scanning;
/// True while the scan's text is being read.
@override@JsonKey() final  bool reading;
/// Fields filled in from the scan and not changed since: marked for the user to check.
 final  Set<ScanField> _fromScan;
/// Fields filled in from the scan and not changed since: marked for the user to check.
@override@JsonKey() Set<ScanField> get fromScan {
  if (_fromScan is EqualUnmodifiableSetView) return _fromScan;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_fromScan);
}

/// Fields the scan couldn't fill in, still empty: highlighted for the user to add.
 final  Set<ScanField> _notFound;
/// Fields the scan couldn't fill in, still empty: highlighted for the user to add.
@override@JsonKey() Set<ScanField> get notFound {
  if (_notFound is EqualUnmodifiableSetView) return _notFound;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_notFound);
}

/// AI reading of the scan's text, offered after the scan is read on the device.
@override@JsonKey() final  AiStatus ai;
/// Fields filled in by AI reading and not changed since: marked "AI" for the user to check.
 final  Set<ScanField> _fromAi;
/// Fields filled in by AI reading and not changed since: marked "AI" for the user to check.
@override@JsonKey() Set<ScanField> get fromAi {
  if (_fromAi is EqualUnmodifiableSetView) return _fromAi;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_fromAi);
}

/// Errors stay hidden until the first save attempt.
@override@JsonKey() final  bool showErrors;
/// The last save: loading while writing, an error if it failed.
@override@JsonKey() final  AsyncValue<void> submission;

/// Create a copy of ItemFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemFormStateCopyWith<_ItemFormState> get copyWith => __$ItemFormStateCopyWithImpl<_ItemFormState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemFormState&&(identical(other.title, title) || other.title == title)&&(identical(other.category, category) || other.category == category)&&(identical(other.docType, docType) || other.docType == docType)&&const DeepCollectionEquality().equals(other.offeredTypes, _offeredTypes)&&(identical(other.issuedOn, issuedOn) || other.issuedOn == issuedOn)&&(identical(other.expiresOn, expiresOn) || other.expiresOn == expiresOn)&&(identical(other.originalLocation, originalLocation) || other.originalLocation == originalLocation)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.reminderOffsetsDays, _reminderOffsetsDays)&&(identical(other.sharedWithFamily, sharedWithFamily) || other.sharedWithFamily == sharedWithFamily)&&(identical(other.inFamily, inFamily) || other.inFamily == inFamily)&&(identical(other.original, original) || other.original == original)&&const DeepCollectionEquality().equals(other.pages, _pages)&&(identical(other.scanning, scanning) || other.scanning == scanning)&&(identical(other.reading, reading) || other.reading == reading)&&const DeepCollectionEquality().equals(other.fromScan, _fromScan)&&const DeepCollectionEquality().equals(other.notFound, _notFound)&&(identical(other.ai, ai) || other.ai == ai)&&const DeepCollectionEquality().equals(other.fromAi, _fromAi)&&(identical(other.showErrors, showErrors) || other.showErrors == showErrors)&&(identical(other.submission, submission) || other.submission == submission));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,title,category,docType,const DeepCollectionEquality().hash(_offeredTypes),issuedOn,expiresOn,originalLocation,notes,const DeepCollectionEquality().hash(_reminderOffsetsDays),sharedWithFamily,inFamily,original,const DeepCollectionEquality().hash(_pages),scanning,reading,const DeepCollectionEquality().hash(_fromScan),const DeepCollectionEquality().hash(_notFound),ai,const DeepCollectionEquality().hash(_fromAi),showErrors,submission]);
}

@override
String toString() {
    return 'ItemFormState(title: $title, category: $category, docType: $docType, offeredTypes: $offeredTypes, issuedOn: $issuedOn, expiresOn: $expiresOn, originalLocation: $originalLocation, notes: $notes, reminderOffsetsDays: $reminderOffsetsDays, sharedWithFamily: $sharedWithFamily, inFamily: $inFamily, original: $original, pages: $pages, scanning: $scanning, reading: $reading, fromScan: $fromScan, notFound: $notFound, ai: $ai, fromAi: $fromAi, showErrors: $showErrors, submission: $submission)';
}


}

/// @nodoc
abstract mixin class _$ItemFormStateCopyWith<$Res> implements $ItemFormStateCopyWith<$Res> {
  factory _$ItemFormStateCopyWith(_ItemFormState value, $Res Function(_ItemFormState) _then) = __$ItemFormStateCopyWithImpl;
@override @useResult
$Res call({
 String title, ItemCategory category, String? docType, List<DocumentType> offeredTypes, DateTime? issuedOn, DateTime? expiresOn, String originalLocation, String notes, List<int> reminderOffsetsDays, bool sharedWithFamily, bool inFamily, Item? original, List<String> pages, bool scanning, bool reading, Set<ScanField> fromScan, Set<ScanField> notFound, AiStatus ai, Set<ScanField> fromAi, bool showErrors, AsyncValue<void> submission
});


@override $ItemCopyWith<$Res>? get original;

}
/// @nodoc
class __$ItemFormStateCopyWithImpl<$Res>
    implements _$ItemFormStateCopyWith<$Res> {
  __$ItemFormStateCopyWithImpl(this._self, this._then);

  final _ItemFormState _self;
  final $Res Function(_ItemFormState) _then;

/// Create a copy of ItemFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? category = null,Object? docType = freezed,Object? offeredTypes = null,Object? issuedOn = freezed,Object? expiresOn = freezed,Object? originalLocation = null,Object? notes = null,Object? reminderOffsetsDays = null,Object? sharedWithFamily = null,Object? inFamily = null,Object? original = freezed,Object? pages = null,Object? scanning = null,Object? reading = null,Object? fromScan = null,Object? notFound = null,Object? ai = null,Object? fromAi = null,Object? showErrors = null,Object? submission = null,}) {
  return _then(_ItemFormState(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ItemCategory,docType: freezed == docType ? _self.docType : docType // ignore: cast_nullable_to_non_nullable
as String?,offeredTypes: null == offeredTypes ? _self._offeredTypes : offeredTypes // ignore: cast_nullable_to_non_nullable
as List<DocumentType>,issuedOn: freezed == issuedOn ? _self.issuedOn : issuedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresOn: freezed == expiresOn ? _self.expiresOn : expiresOn // ignore: cast_nullable_to_non_nullable
as DateTime?,originalLocation: null == originalLocation ? _self.originalLocation : originalLocation // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,reminderOffsetsDays: null == reminderOffsetsDays ? _self._reminderOffsetsDays : reminderOffsetsDays // ignore: cast_nullable_to_non_nullable
as List<int>,sharedWithFamily: null == sharedWithFamily ? _self.sharedWithFamily : sharedWithFamily // ignore: cast_nullable_to_non_nullable
as bool,inFamily: null == inFamily ? _self.inFamily : inFamily // ignore: cast_nullable_to_non_nullable
as bool,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Item?,pages: null == pages ? _self._pages : pages // ignore: cast_nullable_to_non_nullable
as List<String>,scanning: null == scanning ? _self.scanning : scanning // ignore: cast_nullable_to_non_nullable
as bool,reading: null == reading ? _self.reading : reading // ignore: cast_nullable_to_non_nullable
as bool,fromScan: null == fromScan ? _self._fromScan : fromScan // ignore: cast_nullable_to_non_nullable
as Set<ScanField>,notFound: null == notFound ? _self._notFound : notFound // ignore: cast_nullable_to_non_nullable
as Set<ScanField>,ai: null == ai ? _self.ai : ai // ignore: cast_nullable_to_non_nullable
as AiStatus,fromAi: null == fromAi ? _self._fromAi : fromAi // ignore: cast_nullable_to_non_nullable
as Set<ScanField>,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,submission: null == submission ? _self.submission : submission // ignore: cast_nullable_to_non_nullable
as AsyncValue<void>,
  ));
}

/// Create a copy of ItemFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $ItemCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

// dart format on
