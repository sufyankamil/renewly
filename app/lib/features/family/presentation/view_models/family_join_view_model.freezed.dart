// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'family_join_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FamilyJoinState {

/// The family behind the code typed so far: data(null) until it looks like a code, then
/// loading, then the preview or a [FamilyException].
 AsyncValue<InvitePreview?> get preview;/// A first guess at the name the family sees, from the account's email.
 String get suggestedName;
/// Create a copy of FamilyJoinState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FamilyJoinStateCopyWith<FamilyJoinState> get copyWith => _$FamilyJoinStateCopyWithImpl<FamilyJoinState>(this as FamilyJoinState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FamilyJoinState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FamilyJoinState&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.suggestedName, _this.suggestedName) || other.suggestedName == _this.suggestedName));
}


@override
int get hashCode {
  final _this = this as FamilyJoinState;
  return Object.hash(runtimeType,_this.preview,_this.suggestedName);
}

@override
String toString() {
  final _this = this as FamilyJoinState;
  return 'FamilyJoinState(preview: ${_this.preview}, suggestedName: ${_this.suggestedName})';
}


}

/// @nodoc
abstract mixin class $FamilyJoinStateCopyWith<$Res>  {
  factory $FamilyJoinStateCopyWith(FamilyJoinState value, $Res Function(FamilyJoinState) _then) = _$FamilyJoinStateCopyWithImpl;
@useResult
$Res call({
 AsyncValue<InvitePreview?> preview, String suggestedName
});




}
/// @nodoc
class _$FamilyJoinStateCopyWithImpl<$Res>
    implements $FamilyJoinStateCopyWith<$Res> {
  _$FamilyJoinStateCopyWithImpl(this._self, this._then);

  final FamilyJoinState _self;
  final $Res Function(FamilyJoinState) _then;

/// Create a copy of FamilyJoinState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? preview = null,Object? suggestedName = null,}) {
  return _then(FamilyJoinState(
preview: null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as AsyncValue<InvitePreview?>,suggestedName: null == suggestedName ? _self.suggestedName : suggestedName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FamilyJoinState].
extension FamilyJoinStatePatterns on FamilyJoinState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FamilyJoinState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FamilyJoinState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FamilyJoinState value)  $default,){
final _that = this;
switch (_that) {
case _FamilyJoinState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FamilyJoinState value)?  $default,){
final _that = this;
switch (_that) {
case _FamilyJoinState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AsyncValue<InvitePreview?> preview,  String suggestedName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FamilyJoinState() when $default != null:
return $default(_that.preview,_that.suggestedName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AsyncValue<InvitePreview?> preview,  String suggestedName)  $default,) {final _that = this;
switch (_that) {
case _FamilyJoinState():
return $default(_that.preview,_that.suggestedName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AsyncValue<InvitePreview?> preview,  String suggestedName)?  $default,) {final _that = this;
switch (_that) {
case _FamilyJoinState() when $default != null:
return $default(_that.preview,_that.suggestedName);case _:
  return null;

}
}

}

/// @nodoc


class _FamilyJoinState implements FamilyJoinState {
  const _FamilyJoinState({this.preview = const AsyncData<InvitePreview?>(null), this.suggestedName = ''});
  

/// The family behind the code typed so far: data(null) until it looks like a code, then
/// loading, then the preview or a [FamilyException].
@override@JsonKey() final  AsyncValue<InvitePreview?> preview;
/// A first guess at the name the family sees, from the account's email.
@override@JsonKey() final  String suggestedName;

/// Create a copy of FamilyJoinState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FamilyJoinStateCopyWith<_FamilyJoinState> get copyWith => __$FamilyJoinStateCopyWithImpl<_FamilyJoinState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FamilyJoinState&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.suggestedName, suggestedName) || other.suggestedName == suggestedName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,preview,suggestedName);
}

@override
String toString() {
    return 'FamilyJoinState(preview: $preview, suggestedName: $suggestedName)';
}


}

/// @nodoc
abstract mixin class _$FamilyJoinStateCopyWith<$Res> implements $FamilyJoinStateCopyWith<$Res> {
  factory _$FamilyJoinStateCopyWith(_FamilyJoinState value, $Res Function(_FamilyJoinState) _then) = __$FamilyJoinStateCopyWithImpl;
@override @useResult
$Res call({
 AsyncValue<InvitePreview?> preview, String suggestedName
});




}
/// @nodoc
class __$FamilyJoinStateCopyWithImpl<$Res>
    implements _$FamilyJoinStateCopyWith<$Res> {
  __$FamilyJoinStateCopyWithImpl(this._self, this._then);

  final _FamilyJoinState _self;
  final $Res Function(_FamilyJoinState) _then;

/// Create a copy of FamilyJoinState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? preview = null,Object? suggestedName = null,}) {
  return _then(_FamilyJoinState(
preview: null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as AsyncValue<InvitePreview?>,suggestedName: null == suggestedName ? _self.suggestedName : suggestedName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
