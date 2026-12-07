// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription_pick_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SubscriptionPickState {

 String get query; List<Service> get services;
/// Create a copy of SubscriptionPickState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionPickStateCopyWith<SubscriptionPickState> get copyWith => _$SubscriptionPickStateCopyWithImpl<SubscriptionPickState>(this as SubscriptionPickState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SubscriptionPickState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionPickState&&(identical(other.query, _this.query) || other.query == _this.query)&&const DeepCollectionEquality().equals(other.services, _this.services));
}


@override
int get hashCode {
  final _this = this as SubscriptionPickState;
  return Object.hash(runtimeType,_this.query,const DeepCollectionEquality().hash(_this.services));
}

@override
String toString() {
  final _this = this as SubscriptionPickState;
  return 'SubscriptionPickState(query: ${_this.query}, services: ${_this.services})';
}


}

/// @nodoc
abstract mixin class $SubscriptionPickStateCopyWith<$Res>  {
  factory $SubscriptionPickStateCopyWith(SubscriptionPickState value, $Res Function(SubscriptionPickState) _then) = _$SubscriptionPickStateCopyWithImpl;
@useResult
$Res call({
 String query, List<Service> services
});




}
/// @nodoc
class _$SubscriptionPickStateCopyWithImpl<$Res>
    implements $SubscriptionPickStateCopyWith<$Res> {
  _$SubscriptionPickStateCopyWithImpl(this._self, this._then);

  final SubscriptionPickState _self;
  final $Res Function(SubscriptionPickState) _then;

/// Create a copy of SubscriptionPickState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? services = null,}) {
  return _then(SubscriptionPickState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<Service>,
  ));
}

}


/// Adds pattern-matching-related methods to [SubscriptionPickState].
extension SubscriptionPickStatePatterns on SubscriptionPickState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionPickState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionPickState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionPickState value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionPickState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionPickState value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionPickState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  List<Service> services)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionPickState() when $default != null:
return $default(_that.query,_that.services);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  List<Service> services)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionPickState():
return $default(_that.query,_that.services);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  List<Service> services)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionPickState() when $default != null:
return $default(_that.query,_that.services);case _:
  return null;

}
}

}

/// @nodoc


class _SubscriptionPickState implements SubscriptionPickState {
  const _SubscriptionPickState({this.query = '',  List<Service> services = const []}): _services = services;
  

@override@JsonKey() final  String query;
 final  List<Service> _services;
@override@JsonKey() List<Service> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}


/// Create a copy of SubscriptionPickState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionPickStateCopyWith<_SubscriptionPickState> get copyWith => __$SubscriptionPickStateCopyWithImpl<_SubscriptionPickState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionPickState&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.services, _services));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,const DeepCollectionEquality().hash(_services));
}

@override
String toString() {
    return 'SubscriptionPickState(query: $query, services: $services)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionPickStateCopyWith<$Res> implements $SubscriptionPickStateCopyWith<$Res> {
  factory _$SubscriptionPickStateCopyWith(_SubscriptionPickState value, $Res Function(_SubscriptionPickState) _then) = __$SubscriptionPickStateCopyWithImpl;
@override @useResult
$Res call({
 String query, List<Service> services
});




}
/// @nodoc
class __$SubscriptionPickStateCopyWithImpl<$Res>
    implements _$SubscriptionPickStateCopyWith<$Res> {
  __$SubscriptionPickStateCopyWithImpl(this._self, this._then);

  final _SubscriptionPickState _self;
  final $Res Function(_SubscriptionPickState) _then;

/// Create a copy of SubscriptionPickState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? services = null,}) {
  return _then(_SubscriptionPickState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<Service>,
  ));
}


}

// dart format on
