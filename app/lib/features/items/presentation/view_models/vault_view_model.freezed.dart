// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VaultState {

/// Categories that hold at least one document, in the order the categories are listed.
 List<VaultGroup> get groups;
/// Create a copy of VaultState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultStateCopyWith<VaultState> get copyWith => _$VaultStateCopyWithImpl<VaultState>(this as VaultState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VaultState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultState&&const DeepCollectionEquality().equals(other.groups, _this.groups));
}


@override
int get hashCode {
  final _this = this as VaultState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.groups));
}

@override
String toString() {
  final _this = this as VaultState;
  return 'VaultState(groups: ${_this.groups})';
}


}

/// @nodoc
abstract mixin class $VaultStateCopyWith<$Res>  {
  factory $VaultStateCopyWith(VaultState value, $Res Function(VaultState) _then) = _$VaultStateCopyWithImpl;
@useResult
$Res call({
 List<VaultGroup> groups
});




}
/// @nodoc
class _$VaultStateCopyWithImpl<$Res>
    implements $VaultStateCopyWith<$Res> {
  _$VaultStateCopyWithImpl(this._self, this._then);

  final VaultState _self;
  final $Res Function(VaultState) _then;

/// Create a copy of VaultState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groups = null,}) {
  return _then(VaultState(
groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<VaultGroup>,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultState].
extension VaultStatePatterns on VaultState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultState value)  $default,){
final _that = this;
switch (_that) {
case _VaultState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultState value)?  $default,){
final _that = this;
switch (_that) {
case _VaultState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<VaultGroup> groups)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultState() when $default != null:
return $default(_that.groups);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<VaultGroup> groups)  $default,) {final _that = this;
switch (_that) {
case _VaultState():
return $default(_that.groups);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<VaultGroup> groups)?  $default,) {final _that = this;
switch (_that) {
case _VaultState() when $default != null:
return $default(_that.groups);case _:
  return null;

}
}

}

/// @nodoc


class _VaultState extends VaultState {
  const _VaultState({required  List<VaultGroup> groups}): _groups = groups,super._();
  

/// Categories that hold at least one document, in the order the categories are listed.
 final  List<VaultGroup> _groups;
/// Categories that hold at least one document, in the order the categories are listed.
@override List<VaultGroup> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}


/// Create a copy of VaultState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultStateCopyWith<_VaultState> get copyWith => __$VaultStateCopyWithImpl<_VaultState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultState&&const DeepCollectionEquality().equals(other.groups, _groups));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_groups));
}

@override
String toString() {
    return 'VaultState(groups: $groups)';
}


}

/// @nodoc
abstract mixin class _$VaultStateCopyWith<$Res> implements $VaultStateCopyWith<$Res> {
  factory _$VaultStateCopyWith(_VaultState value, $Res Function(_VaultState) _then) = __$VaultStateCopyWithImpl;
@override @useResult
$Res call({
 List<VaultGroup> groups
});




}
/// @nodoc
class __$VaultStateCopyWithImpl<$Res>
    implements _$VaultStateCopyWith<$Res> {
  __$VaultStateCopyWithImpl(this._self, this._then);

  final _VaultState _self;
  final $Res Function(_VaultState) _then;

/// Create a copy of VaultState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groups = null,}) {
  return _then(_VaultState(
groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<VaultGroup>,
  ));
}


}

// dart format on
