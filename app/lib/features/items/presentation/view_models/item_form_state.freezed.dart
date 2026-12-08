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

 String get title; ItemCategory get category; DateTime? get issuedOn; DateTime? get expiresOn; String get originalLocation; String get notes;/// Days before the expiry date, largest first.
 List<int> get reminderOffsetsDays;/// The saved document being edited, or null for a new one. Fields the form doesn't show
/// (id, person, status) are kept from it on save.
 Item? get original;/// Errors stay hidden until the first save attempt.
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemFormState&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.issuedOn, _this.issuedOn) || other.issuedOn == _this.issuedOn)&&(identical(other.expiresOn, _this.expiresOn) || other.expiresOn == _this.expiresOn)&&(identical(other.originalLocation, _this.originalLocation) || other.originalLocation == _this.originalLocation)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.reminderOffsetsDays, _this.reminderOffsetsDays)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.showErrors, _this.showErrors) || other.showErrors == _this.showErrors)&&(identical(other.submission, _this.submission) || other.submission == _this.submission));
}


@override
int get hashCode {
  final _this = this as ItemFormState;
  return Object.hash(runtimeType,_this.title,_this.category,_this.issuedOn,_this.expiresOn,_this.originalLocation,_this.notes,const DeepCollectionEquality().hash(_this.reminderOffsetsDays),_this.original,_this.showErrors,_this.submission);
}

@override
String toString() {
  final _this = this as ItemFormState;
  return 'ItemFormState(title: ${_this.title}, category: ${_this.category}, issuedOn: ${_this.issuedOn}, expiresOn: ${_this.expiresOn}, originalLocation: ${_this.originalLocation}, notes: ${_this.notes}, reminderOffsetsDays: ${_this.reminderOffsetsDays}, original: ${_this.original}, showErrors: ${_this.showErrors}, submission: ${_this.submission})';
}


}

/// @nodoc
abstract mixin class $ItemFormStateCopyWith<$Res>  {
  factory $ItemFormStateCopyWith(ItemFormState value, $Res Function(ItemFormState) _then) = _$ItemFormStateCopyWithImpl;
@useResult
$Res call({
 String title, ItemCategory category, DateTime? issuedOn, DateTime? expiresOn, String originalLocation, String notes, List<int> reminderOffsetsDays, Item? original, bool showErrors, AsyncValue<void> submission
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
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? category = null,Object? issuedOn = freezed,Object? expiresOn = freezed,Object? originalLocation = null,Object? notes = null,Object? reminderOffsetsDays = null,Object? original = freezed,Object? showErrors = null,Object? submission = null,}) {
  return _then(ItemFormState(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ItemCategory,issuedOn: freezed == issuedOn ? _self.issuedOn : issuedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresOn: freezed == expiresOn ? _self.expiresOn : expiresOn // ignore: cast_nullable_to_non_nullable
as DateTime?,originalLocation: null == originalLocation ? _self.originalLocation : originalLocation // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,reminderOffsetsDays: null == reminderOffsetsDays ? _self.reminderOffsetsDays : reminderOffsetsDays // ignore: cast_nullable_to_non_nullable
as List<int>,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Item?,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  ItemCategory category,  DateTime? issuedOn,  DateTime? expiresOn,  String originalLocation,  String notes,  List<int> reminderOffsetsDays,  Item? original,  bool showErrors,  AsyncValue<void> submission)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemFormState() when $default != null:
return $default(_that.title,_that.category,_that.issuedOn,_that.expiresOn,_that.originalLocation,_that.notes,_that.reminderOffsetsDays,_that.original,_that.showErrors,_that.submission);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  ItemCategory category,  DateTime? issuedOn,  DateTime? expiresOn,  String originalLocation,  String notes,  List<int> reminderOffsetsDays,  Item? original,  bool showErrors,  AsyncValue<void> submission)  $default,) {final _that = this;
switch (_that) {
case _ItemFormState():
return $default(_that.title,_that.category,_that.issuedOn,_that.expiresOn,_that.originalLocation,_that.notes,_that.reminderOffsetsDays,_that.original,_that.showErrors,_that.submission);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  ItemCategory category,  DateTime? issuedOn,  DateTime? expiresOn,  String originalLocation,  String notes,  List<int> reminderOffsetsDays,  Item? original,  bool showErrors,  AsyncValue<void> submission)?  $default,) {final _that = this;
switch (_that) {
case _ItemFormState() when $default != null:
return $default(_that.title,_that.category,_that.issuedOn,_that.expiresOn,_that.originalLocation,_that.notes,_that.reminderOffsetsDays,_that.original,_that.showErrors,_that.submission);case _:
  return null;

}
}

}

/// @nodoc


class _ItemFormState extends ItemFormState {
  const _ItemFormState({this.title = '', this.category = ItemCategory.identity, this.issuedOn, this.expiresOn, this.originalLocation = '', this.notes = '',  List<int> reminderOffsetsDays = const [60, 30, 7], this.original, this.showErrors = false, this.submission = const AsyncData<void>(null)}): _reminderOffsetsDays = reminderOffsetsDays,super._();
  

@override@JsonKey() final  String title;
@override@JsonKey() final  ItemCategory category;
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

/// The saved document being edited, or null for a new one. Fields the form doesn't show
/// (id, person, status) are kept from it on save.
@override final  Item? original;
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemFormState&&(identical(other.title, title) || other.title == title)&&(identical(other.category, category) || other.category == category)&&(identical(other.issuedOn, issuedOn) || other.issuedOn == issuedOn)&&(identical(other.expiresOn, expiresOn) || other.expiresOn == expiresOn)&&(identical(other.originalLocation, originalLocation) || other.originalLocation == originalLocation)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.reminderOffsetsDays, _reminderOffsetsDays)&&(identical(other.original, original) || other.original == original)&&(identical(other.showErrors, showErrors) || other.showErrors == showErrors)&&(identical(other.submission, submission) || other.submission == submission));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,category,issuedOn,expiresOn,originalLocation,notes,const DeepCollectionEquality().hash(_reminderOffsetsDays),original,showErrors,submission);
}

@override
String toString() {
    return 'ItemFormState(title: $title, category: $category, issuedOn: $issuedOn, expiresOn: $expiresOn, originalLocation: $originalLocation, notes: $notes, reminderOffsetsDays: $reminderOffsetsDays, original: $original, showErrors: $showErrors, submission: $submission)';
}


}

/// @nodoc
abstract mixin class _$ItemFormStateCopyWith<$Res> implements $ItemFormStateCopyWith<$Res> {
  factory _$ItemFormStateCopyWith(_ItemFormState value, $Res Function(_ItemFormState) _then) = __$ItemFormStateCopyWithImpl;
@override @useResult
$Res call({
 String title, ItemCategory category, DateTime? issuedOn, DateTime? expiresOn, String originalLocation, String notes, List<int> reminderOffsetsDays, Item? original, bool showErrors, AsyncValue<void> submission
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
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? category = null,Object? issuedOn = freezed,Object? expiresOn = freezed,Object? originalLocation = null,Object? notes = null,Object? reminderOffsetsDays = null,Object? original = freezed,Object? showErrors = null,Object? submission = null,}) {
  return _then(_ItemFormState(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ItemCategory,issuedOn: freezed == issuedOn ? _self.issuedOn : issuedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresOn: freezed == expiresOn ? _self.expiresOn : expiresOn // ignore: cast_nullable_to_non_nullable
as DateTime?,originalLocation: null == originalLocation ? _self.originalLocation : originalLocation // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,reminderOffsetsDays: null == reminderOffsetsDays ? _self._reminderOffsetsDays : reminderOffsetsDays // ignore: cast_nullable_to_non_nullable
as List<int>,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Item?,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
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
