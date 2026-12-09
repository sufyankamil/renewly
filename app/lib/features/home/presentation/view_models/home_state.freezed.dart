// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeState {

 List<DueItem> get overdue; List<DueItem> get thisWeek; List<DueItem> get thisMonth; List<DueItem> get later;/// The user said no to notifications and has something to be reminded about.
 bool get notificationsOff;
/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeStateCopyWith<HomeState> get copyWith => _$HomeStateCopyWithImpl<HomeState>(this as HomeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HomeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeState&&const DeepCollectionEquality().equals(other.overdue, _this.overdue)&&const DeepCollectionEquality().equals(other.thisWeek, _this.thisWeek)&&const DeepCollectionEquality().equals(other.thisMonth, _this.thisMonth)&&const DeepCollectionEquality().equals(other.later, _this.later)&&(identical(other.notificationsOff, _this.notificationsOff) || other.notificationsOff == _this.notificationsOff));
}


@override
int get hashCode {
  final _this = this as HomeState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.overdue),const DeepCollectionEquality().hash(_this.thisWeek),const DeepCollectionEquality().hash(_this.thisMonth),const DeepCollectionEquality().hash(_this.later),_this.notificationsOff);
}

@override
String toString() {
  final _this = this as HomeState;
  return 'HomeState(overdue: ${_this.overdue}, thisWeek: ${_this.thisWeek}, thisMonth: ${_this.thisMonth}, later: ${_this.later}, notificationsOff: ${_this.notificationsOff})';
}


}

/// @nodoc
abstract mixin class $HomeStateCopyWith<$Res>  {
  factory $HomeStateCopyWith(HomeState value, $Res Function(HomeState) _then) = _$HomeStateCopyWithImpl;
@useResult
$Res call({
 List<DueItem> overdue, List<DueItem> thisWeek, List<DueItem> thisMonth, List<DueItem> later, bool notificationsOff
});




}
/// @nodoc
class _$HomeStateCopyWithImpl<$Res>
    implements $HomeStateCopyWith<$Res> {
  _$HomeStateCopyWithImpl(this._self, this._then);

  final HomeState _self;
  final $Res Function(HomeState) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? overdue = null,Object? thisWeek = null,Object? thisMonth = null,Object? later = null,Object? notificationsOff = null,}) {
  return _then(HomeState(
overdue: null == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as List<DueItem>,thisWeek: null == thisWeek ? _self.thisWeek : thisWeek // ignore: cast_nullable_to_non_nullable
as List<DueItem>,thisMonth: null == thisMonth ? _self.thisMonth : thisMonth // ignore: cast_nullable_to_non_nullable
as List<DueItem>,later: null == later ? _self.later : later // ignore: cast_nullable_to_non_nullable
as List<DueItem>,notificationsOff: null == notificationsOff ? _self.notificationsOff : notificationsOff // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeState].
extension HomeStatePatterns on HomeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeState value)  $default,){
final _that = this;
switch (_that) {
case _HomeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeState value)?  $default,){
final _that = this;
switch (_that) {
case _HomeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<DueItem> overdue,  List<DueItem> thisWeek,  List<DueItem> thisMonth,  List<DueItem> later,  bool notificationsOff)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeState() when $default != null:
return $default(_that.overdue,_that.thisWeek,_that.thisMonth,_that.later,_that.notificationsOff);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<DueItem> overdue,  List<DueItem> thisWeek,  List<DueItem> thisMonth,  List<DueItem> later,  bool notificationsOff)  $default,) {final _that = this;
switch (_that) {
case _HomeState():
return $default(_that.overdue,_that.thisWeek,_that.thisMonth,_that.later,_that.notificationsOff);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<DueItem> overdue,  List<DueItem> thisWeek,  List<DueItem> thisMonth,  List<DueItem> later,  bool notificationsOff)?  $default,) {final _that = this;
switch (_that) {
case _HomeState() when $default != null:
return $default(_that.overdue,_that.thisWeek,_that.thisMonth,_that.later,_that.notificationsOff);case _:
  return null;

}
}

}

/// @nodoc


class _HomeState extends HomeState {
  const _HomeState({ List<DueItem> overdue = const [],  List<DueItem> thisWeek = const [],  List<DueItem> thisMonth = const [],  List<DueItem> later = const [], this.notificationsOff = false}): _overdue = overdue,_thisWeek = thisWeek,_thisMonth = thisMonth,_later = later,super._();
  

 final  List<DueItem> _overdue;
@override@JsonKey() List<DueItem> get overdue {
  if (_overdue is EqualUnmodifiableListView) return _overdue;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_overdue);
}

 final  List<DueItem> _thisWeek;
@override@JsonKey() List<DueItem> get thisWeek {
  if (_thisWeek is EqualUnmodifiableListView) return _thisWeek;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_thisWeek);
}

 final  List<DueItem> _thisMonth;
@override@JsonKey() List<DueItem> get thisMonth {
  if (_thisMonth is EqualUnmodifiableListView) return _thisMonth;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_thisMonth);
}

 final  List<DueItem> _later;
@override@JsonKey() List<DueItem> get later {
  if (_later is EqualUnmodifiableListView) return _later;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_later);
}

/// The user said no to notifications and has something to be reminded about.
@override@JsonKey() final  bool notificationsOff;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeStateCopyWith<_HomeState> get copyWith => __$HomeStateCopyWithImpl<_HomeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeState&&const DeepCollectionEquality().equals(other.overdue, _overdue)&&const DeepCollectionEquality().equals(other.thisWeek, _thisWeek)&&const DeepCollectionEquality().equals(other.thisMonth, _thisMonth)&&const DeepCollectionEquality().equals(other.later, _later)&&(identical(other.notificationsOff, notificationsOff) || other.notificationsOff == notificationsOff));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_overdue),const DeepCollectionEquality().hash(_thisWeek),const DeepCollectionEquality().hash(_thisMonth),const DeepCollectionEquality().hash(_later),notificationsOff);
}

@override
String toString() {
    return 'HomeState(overdue: $overdue, thisWeek: $thisWeek, thisMonth: $thisMonth, later: $later, notificationsOff: $notificationsOff)';
}


}

/// @nodoc
abstract mixin class _$HomeStateCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory _$HomeStateCopyWith(_HomeState value, $Res Function(_HomeState) _then) = __$HomeStateCopyWithImpl;
@override @useResult
$Res call({
 List<DueItem> overdue, List<DueItem> thisWeek, List<DueItem> thisMonth, List<DueItem> later, bool notificationsOff
});




}
/// @nodoc
class __$HomeStateCopyWithImpl<$Res>
    implements _$HomeStateCopyWith<$Res> {
  __$HomeStateCopyWithImpl(this._self, this._then);

  final _HomeState _self;
  final $Res Function(_HomeState) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? overdue = null,Object? thisWeek = null,Object? thisMonth = null,Object? later = null,Object? notificationsOff = null,}) {
  return _then(_HomeState(
overdue: null == overdue ? _self._overdue : overdue // ignore: cast_nullable_to_non_nullable
as List<DueItem>,thisWeek: null == thisWeek ? _self._thisWeek : thisWeek // ignore: cast_nullable_to_non_nullable
as List<DueItem>,thisMonth: null == thisMonth ? _self._thisMonth : thisMonth // ignore: cast_nullable_to_non_nullable
as List<DueItem>,later: null == later ? _self._later : later // ignore: cast_nullable_to_non_nullable
as List<DueItem>,notificationsOff: null == notificationsOff ? _self.notificationsOff : notificationsOff // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
