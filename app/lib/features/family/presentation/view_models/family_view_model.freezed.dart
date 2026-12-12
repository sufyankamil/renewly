// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'family_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FamilyState {

/// The user's family, or null when they aren't in one.
 Family? get family;/// Family sharing needs an account.
 bool get signedIn;
/// Create a copy of FamilyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FamilyStateCopyWith<FamilyState> get copyWith => _$FamilyStateCopyWithImpl<FamilyState>(this as FamilyState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FamilyState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FamilyState&&(identical(other.family, _this.family) || other.family == _this.family)&&(identical(other.signedIn, _this.signedIn) || other.signedIn == _this.signedIn));
}


@override
int get hashCode {
  final _this = this as FamilyState;
  return Object.hash(runtimeType,_this.family,_this.signedIn);
}

@override
String toString() {
  final _this = this as FamilyState;
  return 'FamilyState(family: ${_this.family}, signedIn: ${_this.signedIn})';
}


}

/// @nodoc
abstract mixin class $FamilyStateCopyWith<$Res>  {
  factory $FamilyStateCopyWith(FamilyState value, $Res Function(FamilyState) _then) = _$FamilyStateCopyWithImpl;
@useResult
$Res call({
 Family? family, bool signedIn
});




}
/// @nodoc
class _$FamilyStateCopyWithImpl<$Res>
    implements $FamilyStateCopyWith<$Res> {
  _$FamilyStateCopyWithImpl(this._self, this._then);

  final FamilyState _self;
  final $Res Function(FamilyState) _then;

/// Create a copy of FamilyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? family = freezed,Object? signedIn = null,}) {
  return _then(FamilyState(
family: freezed == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as Family?,signedIn: null == signedIn ? _self.signedIn : signedIn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FamilyState].
extension FamilyStatePatterns on FamilyState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FamilyState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FamilyState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FamilyState value)  $default,){
final _that = this;
switch (_that) {
case _FamilyState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FamilyState value)?  $default,){
final _that = this;
switch (_that) {
case _FamilyState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Family? family,  bool signedIn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FamilyState() when $default != null:
return $default(_that.family,_that.signedIn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Family? family,  bool signedIn)  $default,) {final _that = this;
switch (_that) {
case _FamilyState():
return $default(_that.family,_that.signedIn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Family? family,  bool signedIn)?  $default,) {final _that = this;
switch (_that) {
case _FamilyState() when $default != null:
return $default(_that.family,_that.signedIn);case _:
  return null;

}
}

}

/// @nodoc


class _FamilyState implements FamilyState {
  const _FamilyState({this.family, this.signedIn = false});
  

/// The user's family, or null when they aren't in one.
@override final  Family? family;
/// Family sharing needs an account.
@override@JsonKey() final  bool signedIn;

/// Create a copy of FamilyState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FamilyStateCopyWith<_FamilyState> get copyWith => __$FamilyStateCopyWithImpl<_FamilyState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FamilyState&&(identical(other.family, family) || other.family == family)&&(identical(other.signedIn, signedIn) || other.signedIn == signedIn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,family,signedIn);
}

@override
String toString() {
    return 'FamilyState(family: $family, signedIn: $signedIn)';
}


}

/// @nodoc
abstract mixin class _$FamilyStateCopyWith<$Res> implements $FamilyStateCopyWith<$Res> {
  factory _$FamilyStateCopyWith(_FamilyState value, $Res Function(_FamilyState) _then) = __$FamilyStateCopyWithImpl;
@override @useResult
$Res call({
 Family? family, bool signedIn
});




}
/// @nodoc
class __$FamilyStateCopyWithImpl<$Res>
    implements _$FamilyStateCopyWith<$Res> {
  __$FamilyStateCopyWithImpl(this._self, this._then);

  final _FamilyState _self;
  final $Res Function(_FamilyState) _then;

/// Create a copy of FamilyState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? family = freezed,Object? signedIn = null,}) {
  return _then(_FamilyState(
family: freezed == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as Family?,signedIn: null == signedIn ? _self.signedIn : signedIn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
